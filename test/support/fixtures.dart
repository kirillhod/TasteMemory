import 'package:tastememory/core/models/models.dart';

/// Shared builders for pure-core tests (merge, export format, sync invariants).
final DateTime t0 = DateTime.utc(2026, 12, 24, 12);

DateTime at(int minutes) => t0.add(Duration(minutes: minutes));

Product gtinProduct(
  String gtin14, {
  String? name,
  ProductSource source = ProductSource.off,
  DateTime? createdAt,
}) => Product(
  localId: 'local-$gtin14',
  gtin: gtin14,
  name: name ?? 'Товар $gtin14',
  source: source,
  createdAt: createdAt ?? t0,
);

Product manualProduct(
  String uuid, {
  String? name,
  DateTime? createdAt,
}) => Product(
  localId: uuid,
  name: name ?? 'Домашний $uuid',
  source: ProductSource.manual,
  createdAt: createdAt ?? t0,
);

Verdict verdict({
  required String author,
  required String productRef,
  Space space = Space.group,
  VerdictValue value = VerdictValue.buy,
  int version = 1,
  bool deleted = false,
  int? stars,
  String? note,
  DateTime? updatedAt,
}) => Verdict(
  authorId: author,
  productRef: productRef,
  space: space,
  value: value,
  stars: stars,
  note: note,
  updatedAt: updatedAt ?? t0,
  version: version,
  deleted: deleted,
);

GroupMember member(
  String id, {
  String? name,
  String emoji = '🙂',
  MemberRole role = MemberRole.editor,
  DateTime? joinedAt,
  DateTime? leftAt,
}) => GroupMember(
  id: id,
  name: name ?? 'Участник $id',
  emoji: emoji,
  role: role,
  joinedAt: joinedAt ?? t0,
  leftAt: leftAt,
);

GroupManifest manifest({
  String groupId = 'group-1',
  String name = 'Семья',
  String key = 'secret-key',
  List<GroupMember>? members,
}) => GroupManifest(
  groupId: groupId,
  name: name,
  key: key,
  members:
      members ??
      <GroupMember>[
        member('me', name: 'Я', role: MemberRole.owner),
      ],
);

AuthorProfile author(String id, {String? name, String emoji = '🙂'}) =>
    AuthorProfile(id: id, name: name ?? 'Автор $id', emoji: emoji);
