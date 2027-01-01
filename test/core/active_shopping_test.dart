import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/active_shopping.dart';
import 'package:tastememory/core/models/models.dart';

ShoppingList _list(String id, {Space space = Space.personal, String groupId = ''}) =>
    ShoppingList(
      id: id,
      name: id,
      space: space,
      groupId: groupId,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );

void main() {
  test('selectActiveShoppingListIds keeps only trips of the context', () {
    final List<ShoppingList> lists = <ShoppingList>[
      _list('personal'),
      _list('group-a', space: Space.group, groupId: 'a'),
      _list('group-b', space: Space.group, groupId: 'b'),
    ];
    const List<String> active = <String>['personal', 'group-a', 'group-b'];

    expect(
      selectActiveShoppingListIds(
        activeIds: active,
        lists: lists,
        space: Space.personal,
      ),
      <String>['personal'],
    );
    expect(
      selectActiveShoppingListIds(
        activeIds: active,
        lists: lists,
        space: Space.group,
        groupId: 'a',
      ),
      <String>['group-a'],
    );
    expect(
      selectActiveShoppingListIds(
        activeIds: active,
        lists: lists,
        space: Space.group,
        groupId: 'missing',
      ),
      isEmpty,
    );
  });

  test('selectActiveShoppingListTarget prefers the explicit target else latest', () {
    expect(selectActiveShoppingListTarget(ids: const <String>[]), isNull);
    expect(
      selectActiveShoppingListTarget(ids: <String>['a', 'b'], preferred: 'a'),
      'a',
    );
    expect(
      selectActiveShoppingListTarget(ids: <String>['a', 'b'], preferred: 'gone'),
      'b',
    );
    expect(
      selectActiveShoppingListTarget(ids: <String>['a', 'b']),
      'b',
    );
  });
}
