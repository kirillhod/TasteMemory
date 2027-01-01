// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Product _$ProductFromJson(Map<String, dynamic> json) => _Product(
  localId: json['local_id'] as String,
  gtin: json['gtin'] as String?,
  name: json['name'] as String,
  brand: json['brand'] as String?,
  photoPath: json['photo_path'] as String?,
  photoHash: json['photo_hash'] as String?,
  imageUrl: json['image_url'] as String?,
  ingredients: json['ingredients'] as String?,
  allergens: json['allergens'] as String?,
  quantity: json['quantity'] as String?,
  categories: json['categories'] as String?,
  manufacturer: json['manufacturer'] as String?,
  origin: json['origin'] as String?,
  source: $enumDecode(_$ProductSourceEnumMap, json['source']),
  userEdited: json['user_edited'] as bool? ?? false,
  schemaVersion: (json['schema_version'] as num?)?.toInt() ?? kSchemaVersion,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ProductToJson(_Product instance) => <String, dynamic>{
  'local_id': instance.localId,
  'gtin': instance.gtin,
  'name': instance.name,
  'brand': instance.brand,
  'photo_path': instance.photoPath,
  'photo_hash': instance.photoHash,
  'image_url': instance.imageUrl,
  'ingredients': instance.ingredients,
  'allergens': instance.allergens,
  'quantity': instance.quantity,
  'categories': instance.categories,
  'manufacturer': instance.manufacturer,
  'origin': instance.origin,
  'source': _$ProductSourceEnumMap[instance.source]!,
  'user_edited': instance.userEdited,
  'schema_version': instance.schemaVersion,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

const _$ProductSourceEnumMap = {
  ProductSource.off: 'off',
  ProductSource.manual: 'manual',
};

_Verdict _$VerdictFromJson(Map<String, dynamic> json) => _Verdict(
  authorId: json['author_id'] as String,
  productRef: json['product_ref'] as String,
  space: $enumDecode(_$SpaceEnumMap, json['space']),
  value: $enumDecode(_$VerdictValueEnumMap, json['value']),
  stars: (json['stars'] as num?)?.toInt(),
  note: json['note'] as String?,
  updatedAt: DateTime.parse(json['updated_at'] as String),
  version: (json['version'] as num).toInt(),
  deleted: json['deleted'] as bool? ?? false,
  schemaVersion: (json['schema_version'] as num?)?.toInt() ?? kSchemaVersion,
);

Map<String, dynamic> _$VerdictToJson(_Verdict instance) => <String, dynamic>{
  'author_id': instance.authorId,
  'product_ref': instance.productRef,
  'space': _$SpaceEnumMap[instance.space]!,
  'value': _$VerdictValueEnumMap[instance.value]!,
  'stars': instance.stars,
  'note': instance.note,
  'updated_at': instance.updatedAt.toIso8601String(),
  'version': instance.version,
  'deleted': instance.deleted,
  'schema_version': instance.schemaVersion,
};

const _$SpaceEnumMap = {Space.personal: 'personal', Space.group: 'group'};

const _$VerdictValueEnumMap = {
  VerdictValue.buy: 'buy',
  VerdictValue.neutral: 'neutral',
  VerdictValue.never: 'never',
};

_AuthorProfile _$AuthorProfileFromJson(Map<String, dynamic> json) =>
    _AuthorProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String? ?? '🙂',
      avatar: json['avatar'] as String?,
      schemaVersion:
          (json['schema_version'] as num?)?.toInt() ?? kSchemaVersion,
    );

Map<String, dynamic> _$AuthorProfileToJson(_AuthorProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'emoji': instance.emoji,
      'avatar': instance.avatar,
      'schema_version': instance.schemaVersion,
    };

_GroupMember _$GroupMemberFromJson(Map<String, dynamic> json) => _GroupMember(
  id: json['id'] as String,
  name: json['name'] as String,
  emoji: json['emoji'] as String? ?? '🙂',
  avatar: json['avatar'] as String?,
  role: $enumDecode(_$MemberRoleEnumMap, json['role']),
  joinedAt: DateTime.parse(json['joined_at'] as String),
  leftAt: json['left_at'] == null
      ? null
      : DateTime.parse(json['left_at'] as String),
  roleUpdatedAt: json['role_updated_at'] == null
      ? null
      : DateTime.parse(json['role_updated_at'] as String),
  membershipUpdatedAt: json['membership_updated_at'] == null
      ? null
      : DateTime.parse(json['membership_updated_at'] as String),
  removedAt: json['removed_at'] == null
      ? null
      : DateTime.parse(json['removed_at'] as String),
  profileUpdatedAt: json['profile_updated_at'] == null
      ? null
      : DateTime.parse(json['profile_updated_at'] as String),
);

Map<String, dynamic> _$GroupMemberToJson(_GroupMember instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'emoji': instance.emoji,
      'avatar': instance.avatar,
      'role': _$MemberRoleEnumMap[instance.role]!,
      'joined_at': instance.joinedAt.toIso8601String(),
      'left_at': instance.leftAt?.toIso8601String(),
      'role_updated_at': instance.roleUpdatedAt?.toIso8601String(),
      'membership_updated_at': instance.membershipUpdatedAt?.toIso8601String(),
      'removed_at': instance.removedAt?.toIso8601String(),
      'profile_updated_at': instance.profileUpdatedAt?.toIso8601String(),
    };

const _$MemberRoleEnumMap = {
  MemberRole.owner: 'owner',
  MemberRole.editor: 'editor',
  MemberRole.viewer: 'viewer',
};

_GroupManifest _$GroupManifestFromJson(Map<String, dynamic> json) =>
    _GroupManifest(
      groupId: json['group_id'] as String,
      name: json['name'] as String,
      key: json['key'] as String,
      emoji: json['emoji'] as String? ?? kDefaultGroupEmoji,
      avatar: json['avatar'] as String?,
      members: (json['members'] as List<dynamic>)
          .map((e) => GroupMember.fromJson(e as Map<String, dynamic>))
          .toList(),
      nameUpdatedAt: json['name_updated_at'] == null
          ? null
          : DateTime.parse(json['name_updated_at'] as String),
      profileUpdatedAt: json['profile_updated_at'] == null
          ? null
          : DateTime.parse(json['profile_updated_at'] as String),
      schemaVersion:
          (json['schema_version'] as num?)?.toInt() ?? kSchemaVersion,
    );

Map<String, dynamic> _$GroupManifestToJson(_GroupManifest instance) =>
    <String, dynamic>{
      'group_id': instance.groupId,
      'name': instance.name,
      'key': instance.key,
      'emoji': instance.emoji,
      'avatar': instance.avatar,
      'members': instance.members.map((e) => e.toJson()).toList(),
      'name_updated_at': instance.nameUpdatedAt?.toIso8601String(),
      'profile_updated_at': instance.profileUpdatedAt?.toIso8601String(),
      'schema_version': instance.schemaVersion,
    };

_CodeAlias _$CodeAliasFromJson(Map<String, dynamic> json) => _CodeAlias(
  code: json['code'] as String,
  productRef: json['product_ref'] as String,
  kind: $enumDecode(_$CodeKindEnumMap, json['kind']),
  createdAt: DateTime.parse(json['created_at'] as String),
  schemaVersion: (json['schema_version'] as num?)?.toInt() ?? kSchemaVersion,
);

Map<String, dynamic> _$CodeAliasToJson(_CodeAlias instance) =>
    <String, dynamic>{
      'code': instance.code,
      'product_ref': instance.productRef,
      'kind': _$CodeKindEnumMap[instance.kind]!,
      'created_at': instance.createdAt.toIso8601String(),
      'schema_version': instance.schemaVersion,
    };

const _$CodeKindEnumMap = {CodeKind.weight: 'weight', CodeKind.extra: 'extra'};

_ShoppingList _$ShoppingListFromJson(
  Map<String, dynamic> json,
) => _ShoppingList(
  id: json['id'] as String,
  name: json['name'] as String,
  space: $enumDecodeNullable(_$SpaceEnumMap, json['space']) ?? Space.personal,
  groupId: json['group_id'] as String? ?? '',
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  version: (json['version'] as num?)?.toInt() ?? 1,
  deleted: json['deleted'] as bool? ?? false,
  schemaVersion: (json['schema_version'] as num?)?.toInt() ?? kSchemaVersion,
);

Map<String, dynamic> _$ShoppingListToJson(_ShoppingList instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'space': _$SpaceEnumMap[instance.space]!,
      'group_id': instance.groupId,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'version': instance.version,
      'deleted': instance.deleted,
      'schema_version': instance.schemaVersion,
    };

_ShoppingItem _$ShoppingItemFromJson(Map<String, dynamic> json) =>
    _ShoppingItem(
      id: json['id'] as String,
      listId: json['list_id'] as String,
      productRef: json['product_ref'] as String,
      qtyNeeded: (json['qty_needed'] as num?)?.toInt() ?? 1,
      unit: json['unit'] as String?,
      assigneeId: json['assignee_id'] as String?,
      note: json['note'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      version: (json['version'] as num?)?.toInt() ?? 1,
      deleted: json['deleted'] as bool? ?? false,
      schemaVersion:
          (json['schema_version'] as num?)?.toInt() ?? kSchemaVersion,
    );

Map<String, dynamic> _$ShoppingItemToJson(_ShoppingItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'list_id': instance.listId,
      'product_ref': instance.productRef,
      'qty_needed': instance.qtyNeeded,
      'unit': instance.unit,
      'assignee_id': instance.assigneeId,
      'note': instance.note,
      'sort_order': instance.sortOrder,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'version': instance.version,
      'deleted': instance.deleted,
      'schema_version': instance.schemaVersion,
    };

_ExportBundle _$ExportBundleFromJson(Map<String, dynamic> json) =>
    _ExportBundle(
      format: json['format'] as String? ?? kExportFormat,
      schemaVersion:
          (json['schema_version'] as num?)?.toInt() ?? kSchemaVersion,
      exportedAt: DateTime.parse(json['exported_at'] as String),
      exportKind: $enumDecode(_$ExportKindEnumMap, json['export_kind']),
      manifest: json['manifest'] == null
          ? null
          : GroupManifest.fromJson(json['manifest'] as Map<String, dynamic>),
      profile: json['profile'] == null
          ? null
          : AuthorProfile.fromJson(json['profile'] as Map<String, dynamic>),
      authors:
          (json['authors'] as List<dynamic>?)
              ?.map((e) => AuthorProfile.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <AuthorProfile>[],
      products:
          (json['products'] as List<dynamic>?)
              ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Product>[],
      aliases:
          (json['aliases'] as List<dynamic>?)
              ?.map((e) => CodeAlias.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CodeAlias>[],
      verdicts:
          (json['verdicts'] as List<dynamic>?)
              ?.map((e) => Verdict.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Verdict>[],
      shoppingLists:
          (json['shopping_lists'] as List<dynamic>?)
              ?.map((e) => ShoppingList.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ShoppingList>[],
      shoppingItems:
          (json['shopping_items'] as List<dynamic>?)
              ?.map((e) => ShoppingItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ShoppingItem>[],
    );

Map<String, dynamic> _$ExportBundleToJson(_ExportBundle instance) =>
    <String, dynamic>{
      'format': instance.format,
      'schema_version': instance.schemaVersion,
      'exported_at': instance.exportedAt.toIso8601String(),
      'export_kind': _$ExportKindEnumMap[instance.exportKind]!,
      'manifest': instance.manifest?.toJson(),
      'profile': instance.profile?.toJson(),
      'authors': instance.authors.map((e) => e.toJson()).toList(),
      'products': instance.products.map((e) => e.toJson()).toList(),
      'aliases': instance.aliases.map((e) => e.toJson()).toList(),
      'verdicts': instance.verdicts.map((e) => e.toJson()).toList(),
      'shopping_lists': instance.shoppingLists.map((e) => e.toJson()).toList(),
      'shopping_items': instance.shoppingItems.map((e) => e.toJson()).toList(),
    };

const _$ExportKindEnumMap = {
  ExportKind.group: 'group',
  ExportKind.personalBackup: 'personal_backup',
};
