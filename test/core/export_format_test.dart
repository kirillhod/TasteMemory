import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/export_format.dart';

import '../support/fixtures.dart';

void main() {
  const String gtin = '04605825007430';

  ExportBundle groupBundle({
    List<Verdict>? verdicts,
    List<Product>? products,
    List<CodeAlias>? aliases,
    List<AuthorProfile>? authors,
    GroupManifest? manifestOverride,
    List<ShoppingList>? shoppingLists,
    List<ShoppingItem>? shoppingItems,
  }) {
    final GroupManifest m = manifestOverride ??
        manifest(
          members: <GroupMember>[
            member('me', name: 'Me', role: MemberRole.owner),
            member('mom', name: 'Мама', emoji: '👩', role: MemberRole.editor),
          ],
        );
    return ExportBundle(
      exportedAt: t0,
      exportKind: ExportKind.group,
      manifest: m,
      authors: authors ??
          <AuthorProfile>[author('me', name: 'Me'), author('mom', name: 'Мама')],
      products: products ?? <Product>[gtinProduct(gtin, name: 'Йогурт')],
      aliases: aliases ??
          <CodeAlias>[
            CodeAlias(
              code: '2010003007911',
              productRef: gtin,
              kind: CodeKind.weight,
              createdAt: t0,
            ),
          ],
      verdicts: verdicts ??
          <Verdict>[
            verdict(author: 'me', productRef: gtin, stars: 5, note: 'Клубничный'),
            verdict(author: 'mom', productRef: gtin, value: VerdictValue.never),
          ],
      shoppingLists: shoppingLists ?? const <ShoppingList>[],
      shoppingItems: shoppingItems ?? const <ShoppingItem>[],
    );
  }

  Map<String, dynamic> mapOf(ExportBundle bundle) =>
      jsonDecode(encodeExportBundle(bundle)) as Map<String, dynamic>;

  ImportProblem? problemOf(String source) {
    try {
      decodeExportBundle(source);
      return null;
    } on ImportFormatException catch (e) {
      return e.problem;
    }
  }

  ImportIssue? issueOf(String source) {
    try {
      decodeExportBundle(source);
      return null;
    } on ImportFormatException catch (e) {
      return e.issue;
    }
  }

  group('encode / decode round trip', () {
    test('group bundle survives a JSON round trip', () {
      final ExportBundle original = groupBundle();
      final String encoded = encodeExportBundle(original);
      final ExportBundle decoded = decodeExportBundle(encoded);
      expect(decoded, original);
    });

    test('personal backup round trip', () {
      final ExportBundle original = ExportBundle(
        exportedAt: t0,
        exportKind: ExportKind.personalBackup,
        authors: <AuthorProfile>[author('me', name: 'Me')],
        products: <Product>[manualProduct('uuid-1', name: 'Домашний суп')],
        verdicts: <Verdict>[
          verdict(
            author: 'me',
            productRef: 'uuid-1',
            space: Space.personal,
            note: 'Личное — никогда не покидает телефон',
          ),
        ],
      );
      expect(decodeExportBundle(encodeExportBundle(original)), original);
    });

    test('device-local photo_path is never written to a bundle (ADR-052)', () {
      final String hash = List<String>.filled(64, 'a').join();
      final Product withPhoto = gtinProduct(gtin, name: 'Йогурт').copyWith(
        photoPath: '/data/user/0/com.kirillhod.tastememory/app_flutter/photos/uuid.webp',
        photoHash: hash,
      );
      final ExportBundle bundle = groupBundle(products: <Product>[withPhoto]);
      final Map<String, dynamic> json = mapOf(bundle);
      final Map<String, dynamic> product =
          (json['products'] as List<dynamic>).single as Map<String, dynamic>;
      expect(product['photo_path'], isNull);
      expect(product['photo_hash'], hash);
      final ExportBundle decoded = decodeExportBundle(encodeExportBundle(bundle));
      expect(decoded.products.single.photoPath, isNull);
      expect(decoded.products.single.photoHash, hash);
    });

    test('uses snake_case keys and schema_version in files (invariant 5)', () {
      final Map<String, dynamic> json = mapOf(groupBundle());
      expect(json['format'], 'tastememory.export');
      expect(json['schema_version'], 1);
      expect(json['export_kind'], 'group');
      final Map<String, dynamic> manifestJson =
          json['manifest'] as Map<String, dynamic>;
      expect(manifestJson['group_id'], 'group-1');
      final Map<String, dynamic> verdictJson =
          (json['verdicts'] as List<dynamic>).first as Map<String, dynamic>;
      expect(verdictJson['author_id'], 'me');
      expect(verdictJson['product_ref'], gtin);
      expect(verdictJson['space'], 'group');
      expect(verdictJson['value'], 'buy');
      expect(verdictJson['schema_version'], 1);
      expect(verdictJson.containsKey('updated_at'), isTrue);
    });

    test('group bundle round trip keeps shopping lists and lines without takenQty (ADR-040)', () {
      final ExportBundle original = groupBundle(
        shoppingLists: <ShoppingList>[
          shoppingList(name: 'Выходные', version: 2),
        ],
        shoppingItems: <ShoppingItem>[
          shoppingItem(
            id: 'item-1',
            productRef: gtin,
            qtyNeeded: 3,
            unit: 'pcs',
            assigneeId: 'mom',
            note: 'Клубника',
            sortOrder: 1,
          ),
        ],
      );
      final String encoded = encodeExportBundle(original);
      final ExportBundle decoded = decodeExportBundle(encoded);
      expect(decoded, original);
      final Map<String, dynamic> json = mapOf(original);
      expect(json.containsKey('shopping_lists'), isTrue);
      expect(json.containsKey('shopping_items'), isTrue);
      final Map<String, dynamic> listJson =
          (json['shopping_lists'] as List<dynamic>).single as Map<String, dynamic>;
      expect(listJson['group_id'], 'group-1');
      expect(listJson['version'], 2);
      expect(listJson['deleted'], isFalse);
      final Map<String, dynamic> itemJson =
          (json['shopping_items'] as List<dynamic>).single as Map<String, dynamic>;
      expect(itemJson['list_id'], 'list-1');
      expect(itemJson['assignee_id'], 'mom');
      expect(itemJson['qty_needed'], 3);
      expect(itemJson.containsKey('taken_qty'), isFalse);

      // Even a hand-built item with local progress never serializes takenQty.
      final ExportBundle withProgress = groupBundle(
        shoppingItems: <ShoppingItem>[
          shoppingItem(productRef: gtin, takenQty: 2),
        ],
      );
      expect(encodeExportBundle(withProgress), isNot(contains('taken_qty')));
    });

    test('user_edited product flag round trips and defaults false in old files (ADR-041)', () {
      final Product edited = gtinProduct(gtin, name: 'Мой йогурт').copyWith(
        ingredients: 'Молоко',
        userEdited: true,
      );
      final ExportBundle bundle = groupBundle(
        products: <Product>[edited],
        aliases: <CodeAlias>[],
        verdicts: <Verdict>[verdict(author: 'me', productRef: gtin)],
      );
      final String encoded = encodeExportBundle(bundle);
      final ExportBundle decoded = decodeExportBundle(encoded);
      expect(decoded.products.single.userEdited, isTrue);
      expect(decoded.products.single.ingredients, 'Молоко');
      expect(mapOf(bundle)['products'][0]['user_edited'], isTrue);

      // An older file without the field parses with the safe default.
      final Map<String, dynamic> legacy = mapOf(groupBundle());
      ((legacy['products'] as List<dynamic>).single as Map<String, dynamic>)
          .remove('user_edited');
      final ExportBundle legacyDecoded =
          decodeExportBundle(jsonEncode(legacy));
      expect(legacyDecoded.products.single.userEdited, isFalse);
    });

    test('canonicalJson sorts keys recursively', () {
      expect(
        canonicalJson(<String, Object?>{
          'b': 1,
          'a': <String, Object?>{'z': true, 'y': null},
        }),
        '{"a":{"y":null,"z":true},"b":1}',
      );
    });
  });

  group('honest refusal of newer / older / broken files (invariant 5, test 16)', () {
    test('newer schema version is refused even with unknown fields', () {
      final Map<String, dynamic> json = mapOf(groupBundle())
        ..['schema_version'] = 2
        ..['future_field'] = <String, Object?>{'x': 1};
      final ImportProblem? problem = problemOf(jsonEncode(json));
      expect(problem, ImportProblem.newerSchema);
    });

    test('older schema version is refused', () {
      final Map<String, dynamic> json = mapOf(groupBundle())..['schema_version'] = 0;
      expect(problemOf(jsonEncode(json)), ImportProblem.olderSchema);
    });

    test('missing or non-integer schema version is invalid data', () {
      expect(
        problemOf(jsonEncode(mapOf(groupBundle())..remove('schema_version'))),
        ImportProblem.invalidData,
      );
      expect(
        problemOf(jsonEncode(mapOf(groupBundle())..['schema_version'] = '1')),
        ImportProblem.invalidData,
      );
    });

    test('broken JSON, non-object and foreign files are refused', () {
      expect(problemOf('{not json'), ImportProblem.brokenJson);
      expect(problemOf('{"format": '), ImportProblem.brokenJson);
      expect(problemOf('[1, 2, 3]'), ImportProblem.notAnObject);
      expect(problemOf('"string"'), ImportProblem.notAnObject);
      expect(
        problemOf(jsonEncode(<String, Object?>{'format': 'other.app', 'schema_version': 1})),
        ImportProblem.unsupportedFormat,
      );
    });

    test('entity with a newer schema version is refused', () {
      final Map<String, dynamic> json = mapOf(groupBundle());
      ((json['verdicts'] as List<dynamic>).first as Map<String, dynamic>)['schema_version'] = 2;
      expect(problemOf(jsonEncode(json)), ImportProblem.invalidData);
    });
  });

  group('privacy: group bundles never carry personal data (invariant 2)', () {
    test('a group bundle containing a personal verdict is malformed', () {
      final ExportBundle bundle = groupBundle(
        verdicts: <Verdict>[
          verdict(author: 'me', productRef: gtin),
          verdict(
            author: 'me',
            productRef: gtin,
            space: Space.personal,
            note: 'секрет',
          ),
        ],
      );
      expect(() => decodeExportBundle(encodeExportBundle(bundle)), throwsA(isA<ImportFormatException>()));
    });

    test('a personal backup containing a group verdict is malformed', () {
      final ExportBundle bundle = ExportBundle(
        exportedAt: t0,
        exportKind: ExportKind.personalBackup,
        authors: <AuthorProfile>[author('me')],
        products: <Product>[gtinProduct(gtin)],
        verdicts: <Verdict>[verdict(author: 'me', productRef: gtin)],
      );
      expect(problemOf(encodeExportBundle(bundle)), ImportProblem.invalidData);
    });

    test('a group bundle without manifest is malformed', () {
      final ExportBundle bundle = ExportBundle(
        exportedAt: t0,
        exportKind: ExportKind.group,
        authors: <AuthorProfile>[author('me')],
        products: <Product>[gtinProduct(gtin)],
        verdicts: <Verdict>[verdict(author: 'me', productRef: gtin)],
      );
      expect(problemOf(encodeExportBundle(bundle)), ImportProblem.invalidData);
    });

    test('a group bundle containing a personal shopping list is malformed (ADR-040)', () {
      final ExportBundle bundle = groupBundle(
        shoppingLists: <ShoppingList>[
          shoppingList(space: Space.personal, groupId: ''),
        ],
      );
      expect(
        issueOf(encodeExportBundle(bundle)),
        ImportIssue.groupHasPersonalShoppingLists,
      );
    });

    test('a group bundle list of another group is malformed (ADR-040)', () {
      final ExportBundle bundle = groupBundle(
        shoppingLists: <ShoppingList>[
          shoppingList(groupId: 'other-group'),
        ],
      );
      expect(
        issueOf(encodeExportBundle(bundle)),
        ImportIssue.shoppingListWrongGroup,
      );
    });

    test('a personal backup containing shopping lists or lines is malformed (ADR-040)', () {
      final ExportBundle withList = ExportBundle(
        exportedAt: t0,
        exportKind: ExportKind.personalBackup,
        authors: <AuthorProfile>[author('me')],
        products: <Product>[gtinProduct(gtin)],
        verdicts: <Verdict>[
          verdict(author: 'me', productRef: gtin, space: Space.personal),
        ],
        shoppingLists: <ShoppingList>[
          shoppingList(space: Space.personal, groupId: ''),
        ],
      );
      expect(
        issueOf(encodeExportBundle(withList)),
        ImportIssue.personalBackupHasShoppingLists,
      );
      final ExportBundle withItem = ExportBundle(
        exportedAt: t0,
        exportKind: ExportKind.personalBackup,
        authors: <AuthorProfile>[author('me')],
        products: <Product>[gtinProduct(gtin)],
        verdicts: <Verdict>[
          verdict(author: 'me', productRef: gtin, space: Space.personal),
        ],
        shoppingItems: <ShoppingItem>[shoppingItem(productRef: gtin)],
      );
      expect(
        issueOf(encodeExportBundle(withItem)),
        ImportIssue.personalBackupHasShoppingLists,
      );
    });

    test('a personal backup with a manifest is malformed', () {
      final ExportBundle bundle = ExportBundle(
        exportedAt: t0,
        exportKind: ExportKind.personalBackup,
        manifest: manifest(),
        authors: <AuthorProfile>[author('me')],
        products: <Product>[gtinProduct(gtin)],
        verdicts: <Verdict>[
          verdict(author: 'me', productRef: gtin, space: Space.personal),
        ],
      );
      expect(problemOf(encodeExportBundle(bundle)), ImportProblem.invalidData);
    });
  });

  group('data validation', () {
    test('verdict must reference an author from the file', () {
      final ExportBundle bundle = groupBundle(
        verdicts: <Verdict>[verdict(author: 'ghost', productRef: gtin)],
      );
      expect(problemOf(encodeExportBundle(bundle)), ImportProblem.invalidData);
    });

    test('verdict must reference a product from the file', () {
      final ExportBundle bundle = groupBundle(
        verdicts: <Verdict>[verdict(author: 'me', productRef: '00000000000000')],
      );
      expect(problemOf(encodeExportBundle(bundle)), ImportProblem.invalidData);
    });

    test('verdict author must be a member of the manifest', () {
      final ExportBundle bundle = groupBundle(
        authors: <AuthorProfile>[author('me', name: 'Me'), author('mom', name: 'Мама'), author('stranger')],
        verdicts: <Verdict>[verdict(author: 'stranger', productRef: gtin)],
      );
      expect(problemOf(encodeExportBundle(bundle)), ImportProblem.invalidData);
    });

    test('duplicate verdicts for the same author/product/space are rejected', () {
      final ExportBundle bundle = groupBundle(
        verdicts: <Verdict>[
          verdict(author: 'me', productRef: gtin, version: 1),
          verdict(author: 'me', productRef: gtin, version: 2),
        ],
      );
      expect(problemOf(encodeExportBundle(bundle)), ImportProblem.invalidData);
    });

    test('stars outside 1..5 and version below 1 are rejected', () {
      expect(
        problemOf(encodeExportBundle(groupBundle(
          verdicts: <Verdict>[verdict(author: 'me', productRef: gtin, stars: 6)],
        ))),
        ImportProblem.invalidData,
      );
      expect(
        problemOf(encodeExportBundle(groupBundle(
          verdicts: <Verdict>[verdict(author: 'me', productRef: gtin, version: 0)],
        ))),
        ImportProblem.invalidData,
      );
    });

    test('invalid GTIN or duplicate product refs are rejected', () {
      expect(
        problemOf(encodeExportBundle(groupBundle(
          products: <Product>[gtinProduct('04605825007431')],
          aliases: <CodeAlias>[],
          verdicts: <Verdict>[verdict(author: 'me', productRef: '04605825007431')],
        ))),
        ImportProblem.invalidData,
      );
      final Product dup = gtinProduct(gtin);
      expect(
        problemOf(encodeExportBundle(groupBundle(
          products: <Product>[dup, dup.copyWith(localId: 'other-local-id')],
        ))),
        ImportProblem.invalidData,
      );
    });

    test('validation failures carry a structured ImportIssue for localization', () {
      expect(issueOf('{"format":"tastememory.export"}'), ImportIssue.missingSchemaVersion);
      expect(
        issueOf(encodeExportBundle(groupBundle(
          products: <Product>[gtinProduct('04605825007431')],
          aliases: <CodeAlias>[],
          verdicts: <Verdict>[verdict(author: 'me', productRef: '04605825007431')],
        ))),
        ImportIssue.productInvalidGtin,
      );
      expect(
        issueOf(encodeExportBundle(groupBundle(
          verdicts: <Verdict>[verdict(author: 'me', productRef: gtin, stars: 6)],
        ))),
        ImportIssue.verdictInvalidStars,
      );
    });

    test('oversized or malformed avatars are rejected with a structured issue', () {
      final String huge =
          'data:image/png;base64,${base64Encode(List<int>.filled(300 * 1024, 1))}';
      expect(
        issueOf(encodeExportBundle(groupBundle(
          authors: <AuthorProfile>[
            author('me', name: 'Me').copyWith(avatar: huge),
            author('mom', name: 'Mom'),
          ],
        ))),
        ImportIssue.avatarInvalid,
      );
      expect(
        issueOf(encodeExportBundle(groupBundle(
          manifestOverride: manifest(
            members: <GroupMember>[
              member('me', name: 'Me', role: MemberRole.owner).copyWith(
                avatar: 'data:image/png;base64,%%%',
              ),
              member('mom', name: 'Mom', role: MemberRole.editor),
            ],
          ),
        ))),
        ImportIssue.avatarInvalid,
      );
    });

    test('alias must point to a product and be unique', () {
      final CodeAlias bad = CodeAlias(
        code: '2010003007911',
        productRef: 'missing-product',
        kind: CodeKind.weight,
        createdAt: t0,
      );
      expect(
        problemOf(encodeExportBundle(groupBundle(aliases: <CodeAlias>[bad]))),
        ImportProblem.invalidData,
      );
      final CodeAlias good = CodeAlias(
        code: '2010003007911',
        productRef: gtin,
        kind: CodeKind.weight,
        createdAt: t0,
      );
      expect(
        problemOf(encodeExportBundle(groupBundle(aliases: <CodeAlias>[good, good]))),
        ImportProblem.invalidData,
      );
    });

    test('shopping list and line references are validated with structured issues', () {
      expect(
        issueOf(encodeExportBundle(groupBundle(
          shoppingLists: <ShoppingList>[shoppingList(name: '  ')],
        ))),
        ImportIssue.shoppingListMissingIdentity,
      );
      expect(
        issueOf(encodeExportBundle(groupBundle(
          shoppingLists: <ShoppingList>[shoppingList(version: 0)],
        ))),
        ImportIssue.shoppingListInvalidVersion,
      );
      expect(
        issueOf(encodeExportBundle(groupBundle(
          shoppingLists: <ShoppingList>[shoppingList(), shoppingList(name: 'Другой')],
        ))),
        ImportIssue.duplicateShoppingList,
      );
      // A line must reference a list and a product that are in the file.
      expect(
        issueOf(encodeExportBundle(groupBundle(
          shoppingLists: <ShoppingList>[shoppingList()],
          shoppingItems: <ShoppingItem>[shoppingItem(listId: 'missing-list', productRef: gtin)],
        ))),
        ImportIssue.shoppingItemMissingList,
      );
      expect(
        issueOf(encodeExportBundle(groupBundle(
          shoppingLists: <ShoppingList>[shoppingList()],
          shoppingItems: <ShoppingItem>[
            shoppingItem(productRef: '00000000000000'),
          ],
        ))),
        ImportIssue.shoppingItemMissingProduct,
      );
      expect(
        issueOf(encodeExportBundle(groupBundle(
          shoppingLists: <ShoppingList>[shoppingList()],
          shoppingItems: <ShoppingItem>[shoppingItem(productRef: gtin, qtyNeeded: 0)],
        ))),
        ImportIssue.shoppingItemInvalidQty,
      );
      expect(
        issueOf(encodeExportBundle(groupBundle(
          shoppingLists: <ShoppingList>[shoppingList()],
          shoppingItems: <ShoppingItem>[shoppingItem(productRef: gtin, version: 0)],
        ))),
        ImportIssue.shoppingItemInvalidVersion,
      );
      // Duplicate line ids and duplicate (list_id, product_ref) lines are rejected.
      expect(
        issueOf(encodeExportBundle(groupBundle(
          shoppingLists: <ShoppingList>[shoppingList()],
          shoppingItems: <ShoppingItem>[
            shoppingItem(id: 'same', productRef: gtin),
            shoppingItem(id: 'same', productRef: gtin, version: 2),
          ],
        ))),
        ImportIssue.duplicateShoppingItem,
      );
      expect(
        issueOf(encodeExportBundle(groupBundle(
          shoppingLists: <ShoppingList>[shoppingList()],
          shoppingItems: <ShoppingItem>[
            shoppingItem(id: 'a', productRef: gtin),
            shoppingItem(id: 'b', productRef: gtin),
          ],
        ))),
        ImportIssue.duplicateShoppingItem,
      );
      // Product metadata referenced only by a list line is valid in the file.
      expect(
        decodeExportBundle(encodeExportBundle(groupBundle(
          shoppingLists: <ShoppingList>[shoppingList()],
          shoppingItems: <ShoppingItem>[
            shoppingItem(productRef: '04605825007430'),
          ],
        ))).shoppingItems,
        hasLength(1),
      );
    });

    test('enum wire values are stable strings', () {
      final Map<String, dynamic> json = mapOf(groupBundle());
      final Map<String, dynamic> aliasJson =
          (json['aliases'] as List<dynamic>).first as Map<String, dynamic>;
      expect(aliasJson['kind'], 'weight');
      final Map<String, dynamic> productJson =
          (json['products'] as List<dynamic>).first as Map<String, dynamic>;
      expect(productJson['source'], 'off');
    });
  });
}
