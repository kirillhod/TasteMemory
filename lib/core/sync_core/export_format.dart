import 'dart:convert';

import '../gtin/gtin.dart';
import '../models/models.dart';

/// Why a JSON export could not be accepted. Any of these rejects the WHOLE
/// file before a single row is written (atomic refusal, invariant 5, test 16).
enum ImportProblem {
  brokenJson,
  notAnObject,
  unsupportedFormat,
  newerSchema,
  olderSchema,
  invalidData,
}

class ImportFormatException implements Exception {
  const ImportFormatException(this.problem, this.message);

  final ImportProblem problem;
  final String message;

  @override
  String toString() => 'ImportFormatException(${problem.name}): $message';
}

/// Stable JSON encoding with recursively sorted object keys.
///
/// Used for deterministic tie-breaking in merges and for comparing states in
/// commutativity/idempotence tests.
String canonicalJson(Object? value) => jsonEncode(_canonicalize(value));

Object? _canonicalize(Object? value) {
  if (value is Map) {
    final List<String> keys = value.keys.map((Object? k) => k.toString()).toList()
      ..sort();
    return <String, Object?>{
      for (final String key in keys) key: _canonicalize(value[key]),
    };
  }
  if (value is List) {
    return value.map<Object?>(_canonicalize).toList();
  }
  return value;
}

/// Human-readable bundle encoding for files ("подарок базы").
String encodeExportBundle(ExportBundle bundle) =>
    const JsonEncoder.withIndent('  ').convert(bundle.toJson());

/// Decodes and fully validates a bundle. Pure: no database, no I/O side effects.
ExportBundle decodeExportBundle(String source) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException catch (error) {
    throw ImportFormatException(
      ImportProblem.brokenJson,
      'Файл не является корректным JSON: ${error.message}',
    );
  }
  if (decoded is! Map<String, dynamic>) {
    throw const ImportFormatException(
      ImportProblem.notAnObject,
      'Ожидался JSON-объект в корне файла.',
    );
  }
  return validateExportMap(decoded);
}

/// Validates the raw map before/after typed deserialization.
ExportBundle validateExportMap(Map<String, dynamic> json) {
  if (json['format'] != kExportFormat) {
    throw const ImportFormatException(
      ImportProblem.unsupportedFormat,
      'Это не файл TasteMemory.',
    );
  }
  final Object? schema = json['schema_version'];
  if (schema is! int) {
    throw const ImportFormatException(
      ImportProblem.invalidData,
      'В файле нет номера версии схемы.',
    );
  }
  if (schema > kSchemaVersion) {
    throw ImportFormatException(
      ImportProblem.newerSchema,
      'Файл создан более новой версией TasteMemory (схема $schema, поддерживается $kSchemaVersion). Обновите приложение.',
    );
  }
  if (schema < 1) {
    throw ImportFormatException(
      ImportProblem.olderSchema,
      'Файл использует неподдерживаемую старую схему ($schema).',
    );
  }

  final ExportBundle bundle;
  try {
    bundle = ExportBundle.fromJson(json);
  } on Object catch (error) {
    throw ImportFormatException(
      ImportProblem.invalidData,
      'Не удалось разобрать данные файла: $error',
    );
  }
  _validateBundle(bundle);
  return bundle;
}

void _validateBundle(ExportBundle bundle) {
  Never fail(String message) =>
      throw ImportFormatException(ImportProblem.invalidData, message);

  if (bundle.schemaVersion != kSchemaVersion) {
    fail('Неподдерживаемая версия схемы файла: ${bundle.schemaVersion}.');
  }
  if (bundle.aliases.any((CodeAlias a) => a.schemaVersion != kSchemaVersion) ||
      bundle.products.any((Product p) => p.schemaVersion != kSchemaVersion) ||
      bundle.verdicts.any((Verdict v) => v.schemaVersion != kSchemaVersion) ||
      bundle.authors.any((AuthorProfile a) => a.schemaVersion != kSchemaVersion) ||
      (bundle.manifest != null &&
          bundle.manifest!.schemaVersion != kSchemaVersion)) {
    fail('Файл содержит данные несовместимой версии схемы.');
  }

  switch (bundle.exportKind) {
    case ExportKind.group:
      if (bundle.manifest == null) {
        fail('Экспорт группы должен содержать манифест группы.');
      }
      if (bundle.verdicts.any((Verdict v) => v.space != Space.group)) {
        // Physical privacy: a group bundle with personal verdicts is malformed.
        fail('Экспорт группы не может содержать личные вердикты.');
      }
    case ExportKind.personalBackup:
      if (bundle.manifest != null) {
        fail('Личный бэкап не должен содержать данные группы.');
      }
      if (bundle.verdicts.any((Verdict v) => v.space != Space.personal)) {
        fail('Личный бэкап не может содержать групповые вердикты.');
      }
  }

  // --- Products -------------------------------------------------------------
  final Set<String> productRefs = <String>{};
  for (final Product product in bundle.products) {
    if (product.localId.isEmpty || product.name.trim().isEmpty) {
      fail('Товар без идентификатора или названия.');
    }
    final String? gtin = product.gtin;
    if (gtin != null) {
      if (gtin.length != 14 ||
          !RegExp(r'^[0-9]{14}$').hasMatch(gtin) ||
          !isValidGtin(gtin)) {
        fail('Товар ${product.localId} содержит некорректный GTIN-14.');
      }
    }
    final String? photoHash = product.photoHash;
    if (photoHash != null && !RegExp(r'^[0-9a-f]{64}$').hasMatch(photoHash)) {
      fail('Товар ${product.ref} содержит некорректный photo_hash.');
    }
    if (!productRefs.add(product.ref)) {
      fail('Товар ${product.ref} встречается в файле дважды.');
    }
  }

  // --- Authors --------------------------------------------------------------
  final Set<String> authorIds = <String>{};
  for (final AuthorProfile author in bundle.authors) {
    if (author.id.isEmpty || author.name.trim().isEmpty) {
      fail('Автор без идентификатора или имени.');
    }
    if (!authorIds.add(author.id)) {
      fail('Автор ${author.id} встречается в файле дважды.');
    }
  }

  // --- Manifest (group) -----------------------------------------------------
  final Set<String> memberIds = <String>{};
  final GroupManifest? manifest = bundle.manifest;
  if (manifest != null) {
    if (manifest.groupId.isEmpty || manifest.key.isEmpty || manifest.name.isEmpty) {
      fail('Манифест группы неполный.');
    }
    for (final GroupMember member in manifest.members) {
      if (member.id.isEmpty || member.name.trim().isEmpty) {
        fail('Участник группы без идентификатора или имени.');
      }
      if (!memberIds.add(member.id)) {
        fail('Участник ${member.id} встречается в манифесте дважды.');
      }
    }
  }

  // --- Verdicts -------------------------------------------------------------
  final Set<String> verdictKeys = <String>{};
  for (final Verdict verdict in bundle.verdicts) {
    if (verdict.authorId.isEmpty || verdict.productRef.isEmpty) {
      fail('Вердикт без автора или товара.');
    }
    if (verdict.version < 1) {
      fail('Вердикт с некорректной версией.');
    }
    if (verdict.stars != null && (verdict.stars! < 1 || verdict.stars! > 5)) {
      fail('Оценка звёздами должна быть от 1 до 5.');
    }
    if (!authorIds.contains(verdict.authorId)) {
      fail('Вердикт ссылается на неизвестного автора ${verdict.authorId}.');
    }
    if (!productRefs.contains(verdict.productRef)) {
      fail('Вердикт ссылается на отсутствующий товар ${verdict.productRef}.');
    }
    if (manifest != null && !memberIds.contains(verdict.authorId)) {
      fail('Вердикт автора ${verdict.authorId} не входит в манифест группы.');
    }
    if (!verdictKeys.add(
      verdictKey(verdict.authorId, verdict.productRef, verdict.space),
    )) {
      fail('В файле два вердикта одного автора на один товар.');
    }
  }

  // --- Aliases --------------------------------------------------------------
  final Set<String> aliasCodes = <String>{};
  for (final CodeAlias alias in bundle.aliases) {
    if (alias.code.isEmpty) {
      fail('Пустой дополнительный код.');
    }
    if (!productRefs.contains(alias.productRef)) {
      fail('Код ${alias.code} ссылается на отсутствующий товар.');
    }
    if (!aliasCodes.add(alias.code)) {
      fail('Код ${alias.code} встречается в файле дважды.');
    }
  }
}
