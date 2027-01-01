import 'dart:convert';

import '../models/models.dart';
import 'setting_keys.dart';

/// Parses the local set of shopping lists with an active trip (ADR-055).
///
/// Lists in progress are device-local and never exported. New installs use
/// `active_shopping_list_ids` (JSON array); an install from before v0.21 only
/// has the single `active_shopping_list_id` and is migrated lazily to a
/// one-element set.
List<String> activeShoppingListIdsFromSettings(Map<String, String>? settings) {
  if (settings == null) {
    return const <String>[];
  }
  final String? raw = settings[SettingKeys.activeShoppingListIds];
  if (raw != null) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List<Object?>) {
        final List<String> ids = <String>[];
        for (final Object? item in decoded) {
          if (item is String && item.isNotEmpty && !ids.contains(item)) {
            ids.add(item);
          }
        }
        return ids;
      }
    } on FormatException {
      // Broken value: fall through to the legacy single-id fallback.
    }
    // Broken/non-list value: fall through to the legacy single-id fallback.
  }
  final String legacy = settings[SettingKeys.activeShoppingListId] ?? '';
  return legacy.isEmpty ? const <String>[] : <String>[legacy];
}

String encodeActiveShoppingListIds(Iterable<String> ids) {
  final List<String> unique = <String>[];
  for (final String id in ids) {
    if (id.isNotEmpty && !unique.contains(id)) {
      unique.add(id);
    }
  }
  return jsonEncode(unique);
}

/// Active trip ids of [space]/[groupId] in their persisted order. Lists of
/// another space or group are never valid targets for this context.
List<String> selectActiveShoppingListIds({
  required List<String> activeIds,
  required Iterable<ShoppingList> lists,
  required Space space,
  String? groupId,
}) {
  final List<ShoppingList> available = lists.toList(growable: false);
  return activeIds
      .where(
        (String id) => available.any(
          (ShoppingList l) =>
              l.id == id &&
              l.space == space &&
              (space == Space.personal || l.groupId == groupId),
        ),
      )
      .toList();
}

/// Explicit scanner target wins when it is among [ids], otherwise the latest
/// active trip of the context. Returns `null` without active trips.
String? selectActiveShoppingListTarget({
  required List<String> ids,
  String? preferred,
}) {
  if (ids.isEmpty) {
    return null;
  }
  if (preferred != null && ids.contains(preferred)) {
    return preferred;
  }
  return ids.last;
}
