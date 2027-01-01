// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Product {

@JsonKey(name: 'local_id') String get localId; String? get gtin; String get name; String? get brand;@JsonKey(name: 'photo_path') String? get photoPath;/// SHA-256 (lowercase hex) of the local photo bytes; the photo file is
/// addressed by this hash in sync folders/ZIP archives (ADR-026).
@JsonKey(name: 'photo_hash') String? get photoHash;@JsonKey(name: 'image_url') String? get imageUrl;/// Optional Open Food Facts details (filled asynchronously when online;
/// never edited by hand, synced with the product metadata).
 String? get ingredients; String? get allergens; String? get quantity; String? get categories; String? get manufacturer; String? get origin; ProductSource get source;/// True once the user edited the product card by hand: OFF enrichment must
/// never overwrite or refill its fields, and merge treats the edited record
/// as authoritative (ADR-041).
@JsonKey(name: 'user_edited') bool get userEdited;@JsonKey(name: 'schema_version') int get schemaVersion;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCopyWith<Product> get copyWith => _$ProductCopyWithImpl<Product>(this as Product, _$identity);

  /// Serializes this Product to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Product;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Product&&(identical(other.localId, _this.localId) || other.localId == _this.localId)&&(identical(other.gtin, _this.gtin) || other.gtin == _this.gtin)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.brand, _this.brand) || other.brand == _this.brand)&&(identical(other.photoPath, _this.photoPath) || other.photoPath == _this.photoPath)&&(identical(other.photoHash, _this.photoHash) || other.photoHash == _this.photoHash)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.ingredients, _this.ingredients) || other.ingredients == _this.ingredients)&&(identical(other.allergens, _this.allergens) || other.allergens == _this.allergens)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.categories, _this.categories) || other.categories == _this.categories)&&(identical(other.manufacturer, _this.manufacturer) || other.manufacturer == _this.manufacturer)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.userEdited, _this.userEdited) || other.userEdited == _this.userEdited)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Product;
  return Object.hash(runtimeType,_this.localId,_this.gtin,_this.name,_this.brand,_this.photoPath,_this.photoHash,_this.imageUrl,_this.ingredients,_this.allergens,_this.quantity,_this.categories,_this.manufacturer,_this.origin,_this.source,_this.userEdited,_this.schemaVersion,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Product;
  return 'Product(localId: ${_this.localId}, gtin: ${_this.gtin}, name: ${_this.name}, brand: ${_this.brand}, photoPath: ${_this.photoPath}, photoHash: ${_this.photoHash}, imageUrl: ${_this.imageUrl}, ingredients: ${_this.ingredients}, allergens: ${_this.allergens}, quantity: ${_this.quantity}, categories: ${_this.categories}, manufacturer: ${_this.manufacturer}, origin: ${_this.origin}, source: ${_this.source}, userEdited: ${_this.userEdited}, schemaVersion: ${_this.schemaVersion}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ProductCopyWith<$Res>  {
  factory $ProductCopyWith(Product value, $Res Function(Product) _then) = _$ProductCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'local_id') String localId, String? gtin, String name, String? brand,@JsonKey(name: 'photo_path') String? photoPath,@JsonKey(name: 'photo_hash') String? photoHash,@JsonKey(name: 'image_url') String? imageUrl, String? ingredients, String? allergens, String? quantity, String? categories, String? manufacturer, String? origin, ProductSource source,@JsonKey(name: 'user_edited') bool userEdited,@JsonKey(name: 'schema_version') int schemaVersion,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class _$ProductCopyWithImpl<$Res>
    implements $ProductCopyWith<$Res> {
  _$ProductCopyWithImpl(this._self, this._then);

  final Product _self;
  final $Res Function(Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? localId = null,Object? gtin = freezed,Object? name = null,Object? brand = freezed,Object? photoPath = freezed,Object? photoHash = freezed,Object? imageUrl = freezed,Object? ingredients = freezed,Object? allergens = freezed,Object? quantity = freezed,Object? categories = freezed,Object? manufacturer = freezed,Object? origin = freezed,Object? source = null,Object? userEdited = null,Object? schemaVersion = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(Product(
localId: null == localId ? _self.localId : localId // ignore: cast_nullable_to_non_nullable
as String,gtin: freezed == gtin ? _self.gtin : gtin // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,photoHash: freezed == photoHash ? _self.photoHash : photoHash // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,ingredients: freezed == ingredients ? _self.ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as String?,allergens: freezed == allergens ? _self.allergens : allergens // ignore: cast_nullable_to_non_nullable
as String?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String?,categories: freezed == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as String?,manufacturer: freezed == manufacturer ? _self.manufacturer : manufacturer // ignore: cast_nullable_to_non_nullable
as String?,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ProductSource,userEdited: null == userEdited ? _self.userEdited : userEdited // ignore: cast_nullable_to_non_nullable
as bool,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Product].
extension ProductPatterns on Product {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Product value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Product value)  $default,){
final _that = this;
switch (_that) {
case _Product():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Product value)?  $default,){
final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'local_id')  String localId,  String? gtin,  String name,  String? brand, @JsonKey(name: 'photo_path')  String? photoPath, @JsonKey(name: 'photo_hash')  String? photoHash, @JsonKey(name: 'image_url')  String? imageUrl,  String? ingredients,  String? allergens,  String? quantity,  String? categories,  String? manufacturer,  String? origin,  ProductSource source, @JsonKey(name: 'user_edited')  bool userEdited, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.localId,_that.gtin,_that.name,_that.brand,_that.photoPath,_that.photoHash,_that.imageUrl,_that.ingredients,_that.allergens,_that.quantity,_that.categories,_that.manufacturer,_that.origin,_that.source,_that.userEdited,_that.schemaVersion,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'local_id')  String localId,  String? gtin,  String name,  String? brand, @JsonKey(name: 'photo_path')  String? photoPath, @JsonKey(name: 'photo_hash')  String? photoHash, @JsonKey(name: 'image_url')  String? imageUrl,  String? ingredients,  String? allergens,  String? quantity,  String? categories,  String? manufacturer,  String? origin,  ProductSource source, @JsonKey(name: 'user_edited')  bool userEdited, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Product():
return $default(_that.localId,_that.gtin,_that.name,_that.brand,_that.photoPath,_that.photoHash,_that.imageUrl,_that.ingredients,_that.allergens,_that.quantity,_that.categories,_that.manufacturer,_that.origin,_that.source,_that.userEdited,_that.schemaVersion,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'local_id')  String localId,  String? gtin,  String name,  String? brand, @JsonKey(name: 'photo_path')  String? photoPath, @JsonKey(name: 'photo_hash')  String? photoHash, @JsonKey(name: 'image_url')  String? imageUrl,  String? ingredients,  String? allergens,  String? quantity,  String? categories,  String? manufacturer,  String? origin,  ProductSource source, @JsonKey(name: 'user_edited')  bool userEdited, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.localId,_that.gtin,_that.name,_that.brand,_that.photoPath,_that.photoHash,_that.imageUrl,_that.ingredients,_that.allergens,_that.quantity,_that.categories,_that.manufacturer,_that.origin,_that.source,_that.userEdited,_that.schemaVersion,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Product extends Product {
  const _Product({@JsonKey(name: 'local_id') required this.localId, this.gtin, required this.name, this.brand, @JsonKey(name: 'photo_path') this.photoPath, @JsonKey(name: 'photo_hash') this.photoHash, @JsonKey(name: 'image_url') this.imageUrl, this.ingredients, this.allergens, this.quantity, this.categories, this.manufacturer, this.origin, required this.source, @JsonKey(name: 'user_edited') this.userEdited = false, @JsonKey(name: 'schema_version') this.schemaVersion = kSchemaVersion, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): super._();
  factory _Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);

@override@JsonKey(name: 'local_id') final  String localId;
@override final  String? gtin;
@override final  String name;
@override final  String? brand;
@override@JsonKey(name: 'photo_path') final  String? photoPath;
/// SHA-256 (lowercase hex) of the local photo bytes; the photo file is
/// addressed by this hash in sync folders/ZIP archives (ADR-026).
@override@JsonKey(name: 'photo_hash') final  String? photoHash;
@override@JsonKey(name: 'image_url') final  String? imageUrl;
/// Optional Open Food Facts details (filled asynchronously when online;
/// never edited by hand, synced with the product metadata).
@override final  String? ingredients;
@override final  String? allergens;
@override final  String? quantity;
@override final  String? categories;
@override final  String? manufacturer;
@override final  String? origin;
@override final  ProductSource source;
/// True once the user edited the product card by hand: OFF enrichment must
/// never overwrite or refill its fields, and merge treats the edited record
/// as authoritative (ADR-041).
@override@JsonKey(name: 'user_edited') final  bool userEdited;
@override@JsonKey(name: 'schema_version') final  int schemaVersion;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCopyWith<_Product> get copyWith => __$ProductCopyWithImpl<_Product>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Product&&(identical(other.localId, localId) || other.localId == localId)&&(identical(other.gtin, gtin) || other.gtin == gtin)&&(identical(other.name, name) || other.name == name)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath)&&(identical(other.photoHash, photoHash) || other.photoHash == photoHash)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.ingredients, ingredients) || other.ingredients == ingredients)&&(identical(other.allergens, allergens) || other.allergens == allergens)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.categories, categories) || other.categories == categories)&&(identical(other.manufacturer, manufacturer) || other.manufacturer == manufacturer)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.source, source) || other.source == source)&&(identical(other.userEdited, userEdited) || other.userEdited == userEdited)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,localId,gtin,name,brand,photoPath,photoHash,imageUrl,ingredients,allergens,quantity,categories,manufacturer,origin,source,userEdited,schemaVersion,createdAt,updatedAt);
}

@override
String toString() {
    return 'Product(localId: $localId, gtin: $gtin, name: $name, brand: $brand, photoPath: $photoPath, photoHash: $photoHash, imageUrl: $imageUrl, ingredients: $ingredients, allergens: $allergens, quantity: $quantity, categories: $categories, manufacturer: $manufacturer, origin: $origin, source: $source, userEdited: $userEdited, schemaVersion: $schemaVersion, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ProductCopyWith<$Res> implements $ProductCopyWith<$Res> {
  factory _$ProductCopyWith(_Product value, $Res Function(_Product) _then) = __$ProductCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'local_id') String localId, String? gtin, String name, String? brand,@JsonKey(name: 'photo_path') String? photoPath,@JsonKey(name: 'photo_hash') String? photoHash,@JsonKey(name: 'image_url') String? imageUrl, String? ingredients, String? allergens, String? quantity, String? categories, String? manufacturer, String? origin, ProductSource source,@JsonKey(name: 'user_edited') bool userEdited,@JsonKey(name: 'schema_version') int schemaVersion,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});




}
/// @nodoc
class __$ProductCopyWithImpl<$Res>
    implements _$ProductCopyWith<$Res> {
  __$ProductCopyWithImpl(this._self, this._then);

  final _Product _self;
  final $Res Function(_Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? localId = null,Object? gtin = freezed,Object? name = null,Object? brand = freezed,Object? photoPath = freezed,Object? photoHash = freezed,Object? imageUrl = freezed,Object? ingredients = freezed,Object? allergens = freezed,Object? quantity = freezed,Object? categories = freezed,Object? manufacturer = freezed,Object? origin = freezed,Object? source = null,Object? userEdited = null,Object? schemaVersion = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(_Product(
localId: null == localId ? _self.localId : localId // ignore: cast_nullable_to_non_nullable
as String,gtin: freezed == gtin ? _self.gtin : gtin // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,photoHash: freezed == photoHash ? _self.photoHash : photoHash // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,ingredients: freezed == ingredients ? _self.ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as String?,allergens: freezed == allergens ? _self.allergens : allergens // ignore: cast_nullable_to_non_nullable
as String?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String?,categories: freezed == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as String?,manufacturer: freezed == manufacturer ? _self.manufacturer : manufacturer // ignore: cast_nullable_to_non_nullable
as String?,origin: freezed == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ProductSource,userEdited: null == userEdited ? _self.userEdited : userEdited // ignore: cast_nullable_to_non_nullable
as bool,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$Verdict {

@JsonKey(name: 'author_id') String get authorId;@JsonKey(name: 'product_ref') String get productRef; Space get space; VerdictValue get value; int? get stars; String? get note;@JsonKey(name: 'updated_at') DateTime get updatedAt; int get version; bool get deleted;@JsonKey(name: 'schema_version') int get schemaVersion;
/// Create a copy of Verdict
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerdictCopyWith<Verdict> get copyWith => _$VerdictCopyWithImpl<Verdict>(this as Verdict, _$identity);

  /// Serializes this Verdict to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Verdict;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Verdict&&(identical(other.authorId, _this.authorId) || other.authorId == _this.authorId)&&(identical(other.productRef, _this.productRef) || other.productRef == _this.productRef)&&(identical(other.space, _this.space) || other.space == _this.space)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.stars, _this.stars) || other.stars == _this.stars)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Verdict;
  return Object.hash(runtimeType,_this.authorId,_this.productRef,_this.space,_this.value,_this.stars,_this.note,_this.updatedAt,_this.version,_this.deleted,_this.schemaVersion);
}

@override
String toString() {
  final _this = this as Verdict;
  return 'Verdict(authorId: ${_this.authorId}, productRef: ${_this.productRef}, space: ${_this.space}, value: ${_this.value}, stars: ${_this.stars}, note: ${_this.note}, updatedAt: ${_this.updatedAt}, version: ${_this.version}, deleted: ${_this.deleted}, schemaVersion: ${_this.schemaVersion})';
}


}

/// @nodoc
abstract mixin class $VerdictCopyWith<$Res>  {
  factory $VerdictCopyWith(Verdict value, $Res Function(Verdict) _then) = _$VerdictCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'author_id') String authorId,@JsonKey(name: 'product_ref') String productRef, Space space, VerdictValue value, int? stars, String? note,@JsonKey(name: 'updated_at') DateTime updatedAt, int version, bool deleted,@JsonKey(name: 'schema_version') int schemaVersion
});




}
/// @nodoc
class _$VerdictCopyWithImpl<$Res>
    implements $VerdictCopyWith<$Res> {
  _$VerdictCopyWithImpl(this._self, this._then);

  final Verdict _self;
  final $Res Function(Verdict) _then;

/// Create a copy of Verdict
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? authorId = null,Object? productRef = null,Object? space = null,Object? value = null,Object? stars = freezed,Object? note = freezed,Object? updatedAt = null,Object? version = null,Object? deleted = null,Object? schemaVersion = null,}) {
  return _then(Verdict(
authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,productRef: null == productRef ? _self.productRef : productRef // ignore: cast_nullable_to_non_nullable
as String,space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as Space,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as VerdictValue,stars: freezed == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Verdict].
extension VerdictPatterns on Verdict {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Verdict value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Verdict() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Verdict value)  $default,){
final _that = this;
switch (_that) {
case _Verdict():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Verdict value)?  $default,){
final _that = this;
switch (_that) {
case _Verdict() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'author_id')  String authorId, @JsonKey(name: 'product_ref')  String productRef,  Space space,  VerdictValue value,  int? stars,  String? note, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version,  bool deleted, @JsonKey(name: 'schema_version')  int schemaVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Verdict() when $default != null:
return $default(_that.authorId,_that.productRef,_that.space,_that.value,_that.stars,_that.note,_that.updatedAt,_that.version,_that.deleted,_that.schemaVersion);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'author_id')  String authorId, @JsonKey(name: 'product_ref')  String productRef,  Space space,  VerdictValue value,  int? stars,  String? note, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version,  bool deleted, @JsonKey(name: 'schema_version')  int schemaVersion)  $default,) {final _that = this;
switch (_that) {
case _Verdict():
return $default(_that.authorId,_that.productRef,_that.space,_that.value,_that.stars,_that.note,_that.updatedAt,_that.version,_that.deleted,_that.schemaVersion);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'author_id')  String authorId, @JsonKey(name: 'product_ref')  String productRef,  Space space,  VerdictValue value,  int? stars,  String? note, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version,  bool deleted, @JsonKey(name: 'schema_version')  int schemaVersion)?  $default,) {final _that = this;
switch (_that) {
case _Verdict() when $default != null:
return $default(_that.authorId,_that.productRef,_that.space,_that.value,_that.stars,_that.note,_that.updatedAt,_that.version,_that.deleted,_that.schemaVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Verdict implements Verdict {
  const _Verdict({@JsonKey(name: 'author_id') required this.authorId, @JsonKey(name: 'product_ref') required this.productRef, required this.space, required this.value, this.stars, this.note, @JsonKey(name: 'updated_at') required this.updatedAt, required this.version, this.deleted = false, @JsonKey(name: 'schema_version') this.schemaVersion = kSchemaVersion});
  factory _Verdict.fromJson(Map<String, dynamic> json) => _$VerdictFromJson(json);

@override@JsonKey(name: 'author_id') final  String authorId;
@override@JsonKey(name: 'product_ref') final  String productRef;
@override final  Space space;
@override final  VerdictValue value;
@override final  int? stars;
@override final  String? note;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override final  int version;
@override@JsonKey() final  bool deleted;
@override@JsonKey(name: 'schema_version') final  int schemaVersion;

/// Create a copy of Verdict
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerdictCopyWith<_Verdict> get copyWith => __$VerdictCopyWithImpl<_Verdict>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VerdictToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Verdict&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.productRef, productRef) || other.productRef == productRef)&&(identical(other.space, space) || other.space == space)&&(identical(other.value, value) || other.value == value)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.note, note) || other.note == note)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,authorId,productRef,space,value,stars,note,updatedAt,version,deleted,schemaVersion);
}

@override
String toString() {
    return 'Verdict(authorId: $authorId, productRef: $productRef, space: $space, value: $value, stars: $stars, note: $note, updatedAt: $updatedAt, version: $version, deleted: $deleted, schemaVersion: $schemaVersion)';
}


}

/// @nodoc
abstract mixin class _$VerdictCopyWith<$Res> implements $VerdictCopyWith<$Res> {
  factory _$VerdictCopyWith(_Verdict value, $Res Function(_Verdict) _then) = __$VerdictCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'author_id') String authorId,@JsonKey(name: 'product_ref') String productRef, Space space, VerdictValue value, int? stars, String? note,@JsonKey(name: 'updated_at') DateTime updatedAt, int version, bool deleted,@JsonKey(name: 'schema_version') int schemaVersion
});




}
/// @nodoc
class __$VerdictCopyWithImpl<$Res>
    implements _$VerdictCopyWith<$Res> {
  __$VerdictCopyWithImpl(this._self, this._then);

  final _Verdict _self;
  final $Res Function(_Verdict) _then;

/// Create a copy of Verdict
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? authorId = null,Object? productRef = null,Object? space = null,Object? value = null,Object? stars = freezed,Object? note = freezed,Object? updatedAt = null,Object? version = null,Object? deleted = null,Object? schemaVersion = null,}) {
  return _then(_Verdict(
authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,productRef: null == productRef ? _self.productRef : productRef // ignore: cast_nullable_to_non_nullable
as String,space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as Space,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as VerdictValue,stars: freezed == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$AuthorProfile {

 String get id; String get name; String get emoji;/// Optional custom avatar: a small JPEG as a data URI (base64), so it is
/// self-contained in open JSON exports/manifests.
 String? get avatar;@JsonKey(name: 'schema_version') int get schemaVersion;/// Local-only: when data from this author last arrived in the active group
/// (injected from GroupFreshness by the UI provider). Drives the "> 24 h"
/// freshness line; never written to files.
@JsonKey(includeFromJson: false, includeToJson: false) DateTime? get lastReceivedAt;
/// Create a copy of AuthorProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthorProfileCopyWith<AuthorProfile> get copyWith => _$AuthorProfileCopyWithImpl<AuthorProfile>(this as AuthorProfile, _$identity);

  /// Serializes this AuthorProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthorProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthorProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.lastReceivedAt, _this.lastReceivedAt) || other.lastReceivedAt == _this.lastReceivedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthorProfile;
  return Object.hash(runtimeType,_this.id,_this.name,_this.emoji,_this.avatar,_this.schemaVersion,_this.lastReceivedAt);
}

@override
String toString() {
  final _this = this as AuthorProfile;
  return 'AuthorProfile(id: ${_this.id}, name: ${_this.name}, emoji: ${_this.emoji}, avatar: ${_this.avatar}, schemaVersion: ${_this.schemaVersion}, lastReceivedAt: ${_this.lastReceivedAt})';
}


}

/// @nodoc
abstract mixin class $AuthorProfileCopyWith<$Res>  {
  factory $AuthorProfileCopyWith(AuthorProfile value, $Res Function(AuthorProfile) _then) = _$AuthorProfileCopyWithImpl;
@useResult
$Res call({
 String id, String name, String emoji, String? avatar,@JsonKey(name: 'schema_version') int schemaVersion,@JsonKey(includeFromJson: false, includeToJson: false) DateTime? lastReceivedAt
});




}
/// @nodoc
class _$AuthorProfileCopyWithImpl<$Res>
    implements $AuthorProfileCopyWith<$Res> {
  _$AuthorProfileCopyWithImpl(this._self, this._then);

  final AuthorProfile _self;
  final $Res Function(AuthorProfile) _then;

/// Create a copy of AuthorProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? emoji = null,Object? avatar = freezed,Object? schemaVersion = null,Object? lastReceivedAt = freezed,}) {
  return _then(AuthorProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,lastReceivedAt: freezed == lastReceivedAt ? _self.lastReceivedAt : lastReceivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthorProfile].
extension AuthorProfilePatterns on AuthorProfile {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthorProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthorProfile() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthorProfile value)  $default,){
final _that = this;
switch (_that) {
case _AuthorProfile():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthorProfile value)?  $default,){
final _that = this;
switch (_that) {
case _AuthorProfile() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String emoji,  String? avatar, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(includeFromJson: false, includeToJson: false)  DateTime? lastReceivedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthorProfile() when $default != null:
return $default(_that.id,_that.name,_that.emoji,_that.avatar,_that.schemaVersion,_that.lastReceivedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String emoji,  String? avatar, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(includeFromJson: false, includeToJson: false)  DateTime? lastReceivedAt)  $default,) {final _that = this;
switch (_that) {
case _AuthorProfile():
return $default(_that.id,_that.name,_that.emoji,_that.avatar,_that.schemaVersion,_that.lastReceivedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String emoji,  String? avatar, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(includeFromJson: false, includeToJson: false)  DateTime? lastReceivedAt)?  $default,) {final _that = this;
switch (_that) {
case _AuthorProfile() when $default != null:
return $default(_that.id,_that.name,_that.emoji,_that.avatar,_that.schemaVersion,_that.lastReceivedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuthorProfile implements AuthorProfile {
  const _AuthorProfile({required this.id, required this.name, this.emoji = '🙂', this.avatar, @JsonKey(name: 'schema_version') this.schemaVersion = kSchemaVersion, @JsonKey(includeFromJson: false, includeToJson: false) this.lastReceivedAt});
  factory _AuthorProfile.fromJson(Map<String, dynamic> json) => _$AuthorProfileFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String emoji;
/// Optional custom avatar: a small JPEG as a data URI (base64), so it is
/// self-contained in open JSON exports/manifests.
@override final  String? avatar;
@override@JsonKey(name: 'schema_version') final  int schemaVersion;
/// Local-only: when data from this author last arrived in the active group
/// (injected from GroupFreshness by the UI provider). Drives the "> 24 h"
/// freshness line; never written to files.
@override@JsonKey(includeFromJson: false, includeToJson: false) final  DateTime? lastReceivedAt;

/// Create a copy of AuthorProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthorProfileCopyWith<_AuthorProfile> get copyWith => __$AuthorProfileCopyWithImpl<_AuthorProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthorProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthorProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.avatar, avatar) || other.avatar == avatar)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.lastReceivedAt, lastReceivedAt) || other.lastReceivedAt == lastReceivedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,emoji,avatar,schemaVersion,lastReceivedAt);
}

@override
String toString() {
    return 'AuthorProfile(id: $id, name: $name, emoji: $emoji, avatar: $avatar, schemaVersion: $schemaVersion, lastReceivedAt: $lastReceivedAt)';
}


}

/// @nodoc
abstract mixin class _$AuthorProfileCopyWith<$Res> implements $AuthorProfileCopyWith<$Res> {
  factory _$AuthorProfileCopyWith(_AuthorProfile value, $Res Function(_AuthorProfile) _then) = __$AuthorProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String emoji, String? avatar,@JsonKey(name: 'schema_version') int schemaVersion,@JsonKey(includeFromJson: false, includeToJson: false) DateTime? lastReceivedAt
});




}
/// @nodoc
class __$AuthorProfileCopyWithImpl<$Res>
    implements _$AuthorProfileCopyWith<$Res> {
  __$AuthorProfileCopyWithImpl(this._self, this._then);

  final _AuthorProfile _self;
  final $Res Function(_AuthorProfile) _then;

/// Create a copy of AuthorProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? emoji = null,Object? avatar = freezed,Object? schemaVersion = null,Object? lastReceivedAt = freezed,}) {
  return _then(_AuthorProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,lastReceivedAt: freezed == lastReceivedAt ? _self.lastReceivedAt : lastReceivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$GroupMember {

 String get id; String get name; String get emoji;/// Optional custom avatar (small JPEG data URI), shared via the manifest.
 String? get avatar; MemberRole get role;@JsonKey(name: 'joined_at') DateTime get joinedAt;@JsonKey(name: 'left_at') DateTime? get leftAt;/// Local soft-action timestamp for deterministic role change sync.
@JsonKey(name: 'role_updated_at') DateTime? get roleUpdatedAt;/// Local soft-action timestamp for deterministic leave/rejoin sync
/// (absent in older manifests; legacy left records fall back to [leftAt]).
@JsonKey(name: 'membership_updated_at') DateTime? get membershipUpdatedAt;/// Soft-removal timestamp set by the active group owner (ADR-080). A
/// removed member is hidden from the participant list; their group verdicts
/// are deleted and stale copies cannot resurrect them.
@JsonKey(name: 'removed_at') DateTime? get removedAt;/// When this member's own name/emoji/avatar last changed, for deterministic
/// profile-field sync between devices (absent in older manifests). Ties or
/// missing timestamps fall back to a commutative canonical-value order.
@JsonKey(name: 'profile_updated_at') DateTime? get profileUpdatedAt;
/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupMemberCopyWith<GroupMember> get copyWith => _$GroupMemberCopyWithImpl<GroupMember>(this as GroupMember, _$identity);

  /// Serializes this GroupMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GroupMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupMember&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.leftAt, _this.leftAt) || other.leftAt == _this.leftAt)&&(identical(other.roleUpdatedAt, _this.roleUpdatedAt) || other.roleUpdatedAt == _this.roleUpdatedAt)&&(identical(other.membershipUpdatedAt, _this.membershipUpdatedAt) || other.membershipUpdatedAt == _this.membershipUpdatedAt)&&(identical(other.removedAt, _this.removedAt) || other.removedAt == _this.removedAt)&&(identical(other.profileUpdatedAt, _this.profileUpdatedAt) || other.profileUpdatedAt == _this.profileUpdatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GroupMember;
  return Object.hash(runtimeType,_this.id,_this.name,_this.emoji,_this.avatar,_this.role,_this.joinedAt,_this.leftAt,_this.roleUpdatedAt,_this.membershipUpdatedAt,_this.removedAt,_this.profileUpdatedAt);
}

@override
String toString() {
  final _this = this as GroupMember;
  return 'GroupMember(id: ${_this.id}, name: ${_this.name}, emoji: ${_this.emoji}, avatar: ${_this.avatar}, role: ${_this.role}, joinedAt: ${_this.joinedAt}, leftAt: ${_this.leftAt}, roleUpdatedAt: ${_this.roleUpdatedAt}, membershipUpdatedAt: ${_this.membershipUpdatedAt}, removedAt: ${_this.removedAt}, profileUpdatedAt: ${_this.profileUpdatedAt})';
}


}

/// @nodoc
abstract mixin class $GroupMemberCopyWith<$Res>  {
  factory $GroupMemberCopyWith(GroupMember value, $Res Function(GroupMember) _then) = _$GroupMemberCopyWithImpl;
@useResult
$Res call({
 String id, String name, String emoji, String? avatar, MemberRole role,@JsonKey(name: 'joined_at') DateTime joinedAt,@JsonKey(name: 'left_at') DateTime? leftAt,@JsonKey(name: 'role_updated_at') DateTime? roleUpdatedAt,@JsonKey(name: 'membership_updated_at') DateTime? membershipUpdatedAt,@JsonKey(name: 'removed_at') DateTime? removedAt,@JsonKey(name: 'profile_updated_at') DateTime? profileUpdatedAt
});




}
/// @nodoc
class _$GroupMemberCopyWithImpl<$Res>
    implements $GroupMemberCopyWith<$Res> {
  _$GroupMemberCopyWithImpl(this._self, this._then);

  final GroupMember _self;
  final $Res Function(GroupMember) _then;

/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? emoji = null,Object? avatar = freezed,Object? role = null,Object? joinedAt = null,Object? leftAt = freezed,Object? roleUpdatedAt = freezed,Object? membershipUpdatedAt = freezed,Object? removedAt = freezed,Object? profileUpdatedAt = freezed,}) {
  return _then(GroupMember(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,leftAt: freezed == leftAt ? _self.leftAt : leftAt // ignore: cast_nullable_to_non_nullable
as DateTime?,roleUpdatedAt: freezed == roleUpdatedAt ? _self.roleUpdatedAt : roleUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,membershipUpdatedAt: freezed == membershipUpdatedAt ? _self.membershipUpdatedAt : membershipUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,removedAt: freezed == removedAt ? _self.removedAt : removedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,profileUpdatedAt: freezed == profileUpdatedAt ? _self.profileUpdatedAt : profileUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupMember].
extension GroupMemberPatterns on GroupMember {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupMember() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupMember value)  $default,){
final _that = this;
switch (_that) {
case _GroupMember():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupMember value)?  $default,){
final _that = this;
switch (_that) {
case _GroupMember() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String emoji,  String? avatar,  MemberRole role, @JsonKey(name: 'joined_at')  DateTime joinedAt, @JsonKey(name: 'left_at')  DateTime? leftAt, @JsonKey(name: 'role_updated_at')  DateTime? roleUpdatedAt, @JsonKey(name: 'membership_updated_at')  DateTime? membershipUpdatedAt, @JsonKey(name: 'removed_at')  DateTime? removedAt, @JsonKey(name: 'profile_updated_at')  DateTime? profileUpdatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupMember() when $default != null:
return $default(_that.id,_that.name,_that.emoji,_that.avatar,_that.role,_that.joinedAt,_that.leftAt,_that.roleUpdatedAt,_that.membershipUpdatedAt,_that.removedAt,_that.profileUpdatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String emoji,  String? avatar,  MemberRole role, @JsonKey(name: 'joined_at')  DateTime joinedAt, @JsonKey(name: 'left_at')  DateTime? leftAt, @JsonKey(name: 'role_updated_at')  DateTime? roleUpdatedAt, @JsonKey(name: 'membership_updated_at')  DateTime? membershipUpdatedAt, @JsonKey(name: 'removed_at')  DateTime? removedAt, @JsonKey(name: 'profile_updated_at')  DateTime? profileUpdatedAt)  $default,) {final _that = this;
switch (_that) {
case _GroupMember():
return $default(_that.id,_that.name,_that.emoji,_that.avatar,_that.role,_that.joinedAt,_that.leftAt,_that.roleUpdatedAt,_that.membershipUpdatedAt,_that.removedAt,_that.profileUpdatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String emoji,  String? avatar,  MemberRole role, @JsonKey(name: 'joined_at')  DateTime joinedAt, @JsonKey(name: 'left_at')  DateTime? leftAt, @JsonKey(name: 'role_updated_at')  DateTime? roleUpdatedAt, @JsonKey(name: 'membership_updated_at')  DateTime? membershipUpdatedAt, @JsonKey(name: 'removed_at')  DateTime? removedAt, @JsonKey(name: 'profile_updated_at')  DateTime? profileUpdatedAt)?  $default,) {final _that = this;
switch (_that) {
case _GroupMember() when $default != null:
return $default(_that.id,_that.name,_that.emoji,_that.avatar,_that.role,_that.joinedAt,_that.leftAt,_that.roleUpdatedAt,_that.membershipUpdatedAt,_that.removedAt,_that.profileUpdatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GroupMember implements GroupMember {
  const _GroupMember({required this.id, required this.name, this.emoji = '🙂', this.avatar, required this.role, @JsonKey(name: 'joined_at') required this.joinedAt, @JsonKey(name: 'left_at') this.leftAt, @JsonKey(name: 'role_updated_at') this.roleUpdatedAt, @JsonKey(name: 'membership_updated_at') this.membershipUpdatedAt, @JsonKey(name: 'removed_at') this.removedAt, @JsonKey(name: 'profile_updated_at') this.profileUpdatedAt});
  factory _GroupMember.fromJson(Map<String, dynamic> json) => _$GroupMemberFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String emoji;
/// Optional custom avatar (small JPEG data URI), shared via the manifest.
@override final  String? avatar;
@override final  MemberRole role;
@override@JsonKey(name: 'joined_at') final  DateTime joinedAt;
@override@JsonKey(name: 'left_at') final  DateTime? leftAt;
/// Local soft-action timestamp for deterministic role change sync.
@override@JsonKey(name: 'role_updated_at') final  DateTime? roleUpdatedAt;
/// Local soft-action timestamp for deterministic leave/rejoin sync
/// (absent in older manifests; legacy left records fall back to [leftAt]).
@override@JsonKey(name: 'membership_updated_at') final  DateTime? membershipUpdatedAt;
/// Soft-removal timestamp set by the active group owner (ADR-080). A
/// removed member is hidden from the participant list; their group verdicts
/// are deleted and stale copies cannot resurrect them.
@override@JsonKey(name: 'removed_at') final  DateTime? removedAt;
/// When this member's own name/emoji/avatar last changed, for deterministic
/// profile-field sync between devices (absent in older manifests). Ties or
/// missing timestamps fall back to a commutative canonical-value order.
@override@JsonKey(name: 'profile_updated_at') final  DateTime? profileUpdatedAt;

/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupMemberCopyWith<_GroupMember> get copyWith => __$GroupMemberCopyWithImpl<_GroupMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GroupMemberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupMember&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.avatar, avatar) || other.avatar == avatar)&&(identical(other.role, role) || other.role == role)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.leftAt, leftAt) || other.leftAt == leftAt)&&(identical(other.roleUpdatedAt, roleUpdatedAt) || other.roleUpdatedAt == roleUpdatedAt)&&(identical(other.membershipUpdatedAt, membershipUpdatedAt) || other.membershipUpdatedAt == membershipUpdatedAt)&&(identical(other.removedAt, removedAt) || other.removedAt == removedAt)&&(identical(other.profileUpdatedAt, profileUpdatedAt) || other.profileUpdatedAt == profileUpdatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,emoji,avatar,role,joinedAt,leftAt,roleUpdatedAt,membershipUpdatedAt,removedAt,profileUpdatedAt);
}

@override
String toString() {
    return 'GroupMember(id: $id, name: $name, emoji: $emoji, avatar: $avatar, role: $role, joinedAt: $joinedAt, leftAt: $leftAt, roleUpdatedAt: $roleUpdatedAt, membershipUpdatedAt: $membershipUpdatedAt, removedAt: $removedAt, profileUpdatedAt: $profileUpdatedAt)';
}


}

/// @nodoc
abstract mixin class _$GroupMemberCopyWith<$Res> implements $GroupMemberCopyWith<$Res> {
  factory _$GroupMemberCopyWith(_GroupMember value, $Res Function(_GroupMember) _then) = __$GroupMemberCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String emoji, String? avatar, MemberRole role,@JsonKey(name: 'joined_at') DateTime joinedAt,@JsonKey(name: 'left_at') DateTime? leftAt,@JsonKey(name: 'role_updated_at') DateTime? roleUpdatedAt,@JsonKey(name: 'membership_updated_at') DateTime? membershipUpdatedAt,@JsonKey(name: 'removed_at') DateTime? removedAt,@JsonKey(name: 'profile_updated_at') DateTime? profileUpdatedAt
});




}
/// @nodoc
class __$GroupMemberCopyWithImpl<$Res>
    implements _$GroupMemberCopyWith<$Res> {
  __$GroupMemberCopyWithImpl(this._self, this._then);

  final _GroupMember _self;
  final $Res Function(_GroupMember) _then;

/// Create a copy of GroupMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? emoji = null,Object? avatar = freezed,Object? role = null,Object? joinedAt = null,Object? leftAt = freezed,Object? roleUpdatedAt = freezed,Object? membershipUpdatedAt = freezed,Object? removedAt = freezed,Object? profileUpdatedAt = freezed,}) {
  return _then(_GroupMember(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberRole,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,leftAt: freezed == leftAt ? _self.leftAt : leftAt // ignore: cast_nullable_to_non_nullable
as DateTime?,roleUpdatedAt: freezed == roleUpdatedAt ? _self.roleUpdatedAt : roleUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,membershipUpdatedAt: freezed == membershipUpdatedAt ? _self.membershipUpdatedAt : membershipUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,removedAt: freezed == removedAt ? _self.removedAt : removedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,profileUpdatedAt: freezed == profileUpdatedAt ? _self.profileUpdatedAt : profileUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$GroupManifest {

@JsonKey(name: 'group_id') String get groupId; String get name; String get key;/// Group emoji shown as the fallback group avatar (same scheme as a user
/// profile: optional custom photo [avatar], emoji fallback).
 String get emoji;/// Optional custom group avatar (small JPEG/WebP data URI), shared via the
/// manifest and exported like member avatars.
 String? get avatar; List<GroupMember> get members;/// When the group name was last changed (for deterministic name sync
/// between devices of the same group; absent in older files).
@JsonKey(name: 'name_updated_at') DateTime? get nameUpdatedAt;/// When the group emoji/avatar was last changed (independent deterministic
/// profile sync between devices of the same group).
@JsonKey(name: 'profile_updated_at') DateTime? get profileUpdatedAt;@JsonKey(name: 'schema_version') int get schemaVersion;
/// Create a copy of GroupManifest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupManifestCopyWith<GroupManifest> get copyWith => _$GroupManifestCopyWithImpl<GroupManifest>(this as GroupManifest, _$identity);

  /// Serializes this GroupManifest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GroupManifest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupManifest&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&const DeepCollectionEquality().equals(other.members, _this.members)&&(identical(other.nameUpdatedAt, _this.nameUpdatedAt) || other.nameUpdatedAt == _this.nameUpdatedAt)&&(identical(other.profileUpdatedAt, _this.profileUpdatedAt) || other.profileUpdatedAt == _this.profileUpdatedAt)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GroupManifest;
  return Object.hash(runtimeType,_this.groupId,_this.name,_this.key,_this.emoji,_this.avatar,const DeepCollectionEquality().hash(_this.members),_this.nameUpdatedAt,_this.profileUpdatedAt,_this.schemaVersion);
}

@override
String toString() {
  final _this = this as GroupManifest;
  return 'GroupManifest(groupId: ${_this.groupId}, name: ${_this.name}, key: ${_this.key}, emoji: ${_this.emoji}, avatar: ${_this.avatar}, members: ${_this.members}, nameUpdatedAt: ${_this.nameUpdatedAt}, profileUpdatedAt: ${_this.profileUpdatedAt}, schemaVersion: ${_this.schemaVersion})';
}


}

/// @nodoc
abstract mixin class $GroupManifestCopyWith<$Res>  {
  factory $GroupManifestCopyWith(GroupManifest value, $Res Function(GroupManifest) _then) = _$GroupManifestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'group_id') String groupId, String name, String key, String emoji, String? avatar, List<GroupMember> members,@JsonKey(name: 'name_updated_at') DateTime? nameUpdatedAt,@JsonKey(name: 'profile_updated_at') DateTime? profileUpdatedAt,@JsonKey(name: 'schema_version') int schemaVersion
});




}
/// @nodoc
class _$GroupManifestCopyWithImpl<$Res>
    implements $GroupManifestCopyWith<$Res> {
  _$GroupManifestCopyWithImpl(this._self, this._then);

  final GroupManifest _self;
  final $Res Function(GroupManifest) _then;

/// Create a copy of GroupManifest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupId = null,Object? name = null,Object? key = null,Object? emoji = null,Object? avatar = freezed,Object? members = null,Object? nameUpdatedAt = freezed,Object? profileUpdatedAt = freezed,Object? schemaVersion = null,}) {
  return _then(GroupManifest(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<GroupMember>,nameUpdatedAt: freezed == nameUpdatedAt ? _self.nameUpdatedAt : nameUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,profileUpdatedAt: freezed == profileUpdatedAt ? _self.profileUpdatedAt : profileUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupManifest].
extension GroupManifestPatterns on GroupManifest {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupManifest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupManifest() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupManifest value)  $default,){
final _that = this;
switch (_that) {
case _GroupManifest():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupManifest value)?  $default,){
final _that = this;
switch (_that) {
case _GroupManifest() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'group_id')  String groupId,  String name,  String key,  String emoji,  String? avatar,  List<GroupMember> members, @JsonKey(name: 'name_updated_at')  DateTime? nameUpdatedAt, @JsonKey(name: 'profile_updated_at')  DateTime? profileUpdatedAt, @JsonKey(name: 'schema_version')  int schemaVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupManifest() when $default != null:
return $default(_that.groupId,_that.name,_that.key,_that.emoji,_that.avatar,_that.members,_that.nameUpdatedAt,_that.profileUpdatedAt,_that.schemaVersion);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'group_id')  String groupId,  String name,  String key,  String emoji,  String? avatar,  List<GroupMember> members, @JsonKey(name: 'name_updated_at')  DateTime? nameUpdatedAt, @JsonKey(name: 'profile_updated_at')  DateTime? profileUpdatedAt, @JsonKey(name: 'schema_version')  int schemaVersion)  $default,) {final _that = this;
switch (_that) {
case _GroupManifest():
return $default(_that.groupId,_that.name,_that.key,_that.emoji,_that.avatar,_that.members,_that.nameUpdatedAt,_that.profileUpdatedAt,_that.schemaVersion);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'group_id')  String groupId,  String name,  String key,  String emoji,  String? avatar,  List<GroupMember> members, @JsonKey(name: 'name_updated_at')  DateTime? nameUpdatedAt, @JsonKey(name: 'profile_updated_at')  DateTime? profileUpdatedAt, @JsonKey(name: 'schema_version')  int schemaVersion)?  $default,) {final _that = this;
switch (_that) {
case _GroupManifest() when $default != null:
return $default(_that.groupId,_that.name,_that.key,_that.emoji,_that.avatar,_that.members,_that.nameUpdatedAt,_that.profileUpdatedAt,_that.schemaVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GroupManifest implements GroupManifest {
  const _GroupManifest({@JsonKey(name: 'group_id') required this.groupId, required this.name, required this.key, this.emoji = kDefaultGroupEmoji, this.avatar, required  List<GroupMember> members, @JsonKey(name: 'name_updated_at') this.nameUpdatedAt, @JsonKey(name: 'profile_updated_at') this.profileUpdatedAt, @JsonKey(name: 'schema_version') this.schemaVersion = kSchemaVersion}): _members = members;
  factory _GroupManifest.fromJson(Map<String, dynamic> json) => _$GroupManifestFromJson(json);

@override@JsonKey(name: 'group_id') final  String groupId;
@override final  String name;
@override final  String key;
/// Group emoji shown as the fallback group avatar (same scheme as a user
/// profile: optional custom photo [avatar], emoji fallback).
@override@JsonKey() final  String emoji;
/// Optional custom group avatar (small JPEG/WebP data URI), shared via the
/// manifest and exported like member avatars.
@override final  String? avatar;
 final  List<GroupMember> _members;
@override List<GroupMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}

/// When the group name was last changed (for deterministic name sync
/// between devices of the same group; absent in older files).
@override@JsonKey(name: 'name_updated_at') final  DateTime? nameUpdatedAt;
/// When the group emoji/avatar was last changed (independent deterministic
/// profile sync between devices of the same group).
@override@JsonKey(name: 'profile_updated_at') final  DateTime? profileUpdatedAt;
@override@JsonKey(name: 'schema_version') final  int schemaVersion;

/// Create a copy of GroupManifest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupManifestCopyWith<_GroupManifest> get copyWith => __$GroupManifestCopyWithImpl<_GroupManifest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GroupManifestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupManifest&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.name, name) || other.name == name)&&(identical(other.key, key) || other.key == key)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.avatar, avatar) || other.avatar == avatar)&&const DeepCollectionEquality().equals(other.members, _members)&&(identical(other.nameUpdatedAt, nameUpdatedAt) || other.nameUpdatedAt == nameUpdatedAt)&&(identical(other.profileUpdatedAt, profileUpdatedAt) || other.profileUpdatedAt == profileUpdatedAt)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,groupId,name,key,emoji,avatar,const DeepCollectionEquality().hash(_members),nameUpdatedAt,profileUpdatedAt,schemaVersion);
}

@override
String toString() {
    return 'GroupManifest(groupId: $groupId, name: $name, key: $key, emoji: $emoji, avatar: $avatar, members: $members, nameUpdatedAt: $nameUpdatedAt, profileUpdatedAt: $profileUpdatedAt, schemaVersion: $schemaVersion)';
}


}

/// @nodoc
abstract mixin class _$GroupManifestCopyWith<$Res> implements $GroupManifestCopyWith<$Res> {
  factory _$GroupManifestCopyWith(_GroupManifest value, $Res Function(_GroupManifest) _then) = __$GroupManifestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'group_id') String groupId, String name, String key, String emoji, String? avatar, List<GroupMember> members,@JsonKey(name: 'name_updated_at') DateTime? nameUpdatedAt,@JsonKey(name: 'profile_updated_at') DateTime? profileUpdatedAt,@JsonKey(name: 'schema_version') int schemaVersion
});




}
/// @nodoc
class __$GroupManifestCopyWithImpl<$Res>
    implements _$GroupManifestCopyWith<$Res> {
  __$GroupManifestCopyWithImpl(this._self, this._then);

  final _GroupManifest _self;
  final $Res Function(_GroupManifest) _then;

/// Create a copy of GroupManifest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupId = null,Object? name = null,Object? key = null,Object? emoji = null,Object? avatar = freezed,Object? members = null,Object? nameUpdatedAt = freezed,Object? profileUpdatedAt = freezed,Object? schemaVersion = null,}) {
  return _then(_GroupManifest(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<GroupMember>,nameUpdatedAt: freezed == nameUpdatedAt ? _self.nameUpdatedAt : nameUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,profileUpdatedAt: freezed == profileUpdatedAt ? _self.profileUpdatedAt : profileUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$CodeAlias {

 String get code;@JsonKey(name: 'product_ref') String get productRef; CodeKind get kind;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'schema_version') int get schemaVersion;
/// Create a copy of CodeAlias
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeAliasCopyWith<CodeAlias> get copyWith => _$CodeAliasCopyWithImpl<CodeAlias>(this as CodeAlias, _$identity);

  /// Serializes this CodeAlias to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CodeAlias;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeAlias&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.productRef, _this.productRef) || other.productRef == _this.productRef)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CodeAlias;
  return Object.hash(runtimeType,_this.code,_this.productRef,_this.kind,_this.createdAt,_this.schemaVersion);
}

@override
String toString() {
  final _this = this as CodeAlias;
  return 'CodeAlias(code: ${_this.code}, productRef: ${_this.productRef}, kind: ${_this.kind}, createdAt: ${_this.createdAt}, schemaVersion: ${_this.schemaVersion})';
}


}

/// @nodoc
abstract mixin class $CodeAliasCopyWith<$Res>  {
  factory $CodeAliasCopyWith(CodeAlias value, $Res Function(CodeAlias) _then) = _$CodeAliasCopyWithImpl;
@useResult
$Res call({
 String code,@JsonKey(name: 'product_ref') String productRef, CodeKind kind,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'schema_version') int schemaVersion
});




}
/// @nodoc
class _$CodeAliasCopyWithImpl<$Res>
    implements $CodeAliasCopyWith<$Res> {
  _$CodeAliasCopyWithImpl(this._self, this._then);

  final CodeAlias _self;
  final $Res Function(CodeAlias) _then;

/// Create a copy of CodeAlias
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? productRef = null,Object? kind = null,Object? createdAt = null,Object? schemaVersion = null,}) {
  return _then(CodeAlias(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,productRef: null == productRef ? _self.productRef : productRef // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CodeKind,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CodeAlias].
extension CodeAliasPatterns on CodeAlias {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CodeAlias value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CodeAlias() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CodeAlias value)  $default,){
final _that = this;
switch (_that) {
case _CodeAlias():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CodeAlias value)?  $default,){
final _that = this;
switch (_that) {
case _CodeAlias() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code, @JsonKey(name: 'product_ref')  String productRef,  CodeKind kind, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'schema_version')  int schemaVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CodeAlias() when $default != null:
return $default(_that.code,_that.productRef,_that.kind,_that.createdAt,_that.schemaVersion);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code, @JsonKey(name: 'product_ref')  String productRef,  CodeKind kind, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'schema_version')  int schemaVersion)  $default,) {final _that = this;
switch (_that) {
case _CodeAlias():
return $default(_that.code,_that.productRef,_that.kind,_that.createdAt,_that.schemaVersion);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code, @JsonKey(name: 'product_ref')  String productRef,  CodeKind kind, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'schema_version')  int schemaVersion)?  $default,) {final _that = this;
switch (_that) {
case _CodeAlias() when $default != null:
return $default(_that.code,_that.productRef,_that.kind,_that.createdAt,_that.schemaVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CodeAlias implements CodeAlias {
  const _CodeAlias({required this.code, @JsonKey(name: 'product_ref') required this.productRef, required this.kind, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'schema_version') this.schemaVersion = kSchemaVersion});
  factory _CodeAlias.fromJson(Map<String, dynamic> json) => _$CodeAliasFromJson(json);

@override final  String code;
@override@JsonKey(name: 'product_ref') final  String productRef;
@override final  CodeKind kind;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'schema_version') final  int schemaVersion;

/// Create a copy of CodeAlias
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CodeAliasCopyWith<_CodeAlias> get copyWith => __$CodeAliasCopyWithImpl<_CodeAlias>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CodeAliasToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeAlias&&(identical(other.code, code) || other.code == code)&&(identical(other.productRef, productRef) || other.productRef == productRef)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,productRef,kind,createdAt,schemaVersion);
}

@override
String toString() {
    return 'CodeAlias(code: $code, productRef: $productRef, kind: $kind, createdAt: $createdAt, schemaVersion: $schemaVersion)';
}


}

/// @nodoc
abstract mixin class _$CodeAliasCopyWith<$Res> implements $CodeAliasCopyWith<$Res> {
  factory _$CodeAliasCopyWith(_CodeAlias value, $Res Function(_CodeAlias) _then) = __$CodeAliasCopyWithImpl;
@override @useResult
$Res call({
 String code,@JsonKey(name: 'product_ref') String productRef, CodeKind kind,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'schema_version') int schemaVersion
});




}
/// @nodoc
class __$CodeAliasCopyWithImpl<$Res>
    implements _$CodeAliasCopyWith<$Res> {
  __$CodeAliasCopyWithImpl(this._self, this._then);

  final _CodeAlias _self;
  final $Res Function(_CodeAlias) _then;

/// Create a copy of CodeAlias
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? productRef = null,Object? kind = null,Object? createdAt = null,Object? schemaVersion = null,}) {
  return _then(_CodeAlias(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,productRef: null == productRef ? _self.productRef : productRef // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CodeKind,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ShoppingList {

 String get id; String get name; Space get space;@JsonKey(name: 'group_id') String get groupId;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt; int get version; bool get deleted;@JsonKey(name: 'schema_version') int get schemaVersion;
/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShoppingListCopyWith<ShoppingList> get copyWith => _$ShoppingListCopyWithImpl<ShoppingList>(this as ShoppingList, _$identity);

  /// Serializes this ShoppingList to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShoppingList;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShoppingList&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.space, _this.space) || other.space == _this.space)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShoppingList;
  return Object.hash(runtimeType,_this.id,_this.name,_this.space,_this.groupId,_this.createdAt,_this.updatedAt,_this.version,_this.deleted,_this.schemaVersion);
}

@override
String toString() {
  final _this = this as ShoppingList;
  return 'ShoppingList(id: ${_this.id}, name: ${_this.name}, space: ${_this.space}, groupId: ${_this.groupId}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, version: ${_this.version}, deleted: ${_this.deleted}, schemaVersion: ${_this.schemaVersion})';
}


}

/// @nodoc
abstract mixin class $ShoppingListCopyWith<$Res>  {
  factory $ShoppingListCopyWith(ShoppingList value, $Res Function(ShoppingList) _then) = _$ShoppingListCopyWithImpl;
@useResult
$Res call({
 String id, String name, Space space,@JsonKey(name: 'group_id') String groupId,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version, bool deleted,@JsonKey(name: 'schema_version') int schemaVersion
});




}
/// @nodoc
class _$ShoppingListCopyWithImpl<$Res>
    implements $ShoppingListCopyWith<$Res> {
  _$ShoppingListCopyWithImpl(this._self, this._then);

  final ShoppingList _self;
  final $Res Function(ShoppingList) _then;

/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? space = null,Object? groupId = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,Object? deleted = null,Object? schemaVersion = null,}) {
  return _then(ShoppingList(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as Space,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ShoppingList].
extension ShoppingListPatterns on ShoppingList {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShoppingList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShoppingList value)  $default,){
final _that = this;
switch (_that) {
case _ShoppingList():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShoppingList value)?  $default,){
final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  Space space, @JsonKey(name: 'group_id')  String groupId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version,  bool deleted, @JsonKey(name: 'schema_version')  int schemaVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
return $default(_that.id,_that.name,_that.space,_that.groupId,_that.createdAt,_that.updatedAt,_that.version,_that.deleted,_that.schemaVersion);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  Space space, @JsonKey(name: 'group_id')  String groupId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version,  bool deleted, @JsonKey(name: 'schema_version')  int schemaVersion)  $default,) {final _that = this;
switch (_that) {
case _ShoppingList():
return $default(_that.id,_that.name,_that.space,_that.groupId,_that.createdAt,_that.updatedAt,_that.version,_that.deleted,_that.schemaVersion);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  Space space, @JsonKey(name: 'group_id')  String groupId, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version,  bool deleted, @JsonKey(name: 'schema_version')  int schemaVersion)?  $default,) {final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
return $default(_that.id,_that.name,_that.space,_that.groupId,_that.createdAt,_that.updatedAt,_that.version,_that.deleted,_that.schemaVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShoppingList implements ShoppingList {
  const _ShoppingList({required this.id, required this.name, this.space = Space.personal, @JsonKey(name: 'group_id') this.groupId = '', @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, this.version = 1, this.deleted = false, @JsonKey(name: 'schema_version') this.schemaVersion = kSchemaVersion});
  factory _ShoppingList.fromJson(Map<String, dynamic> json) => _$ShoppingListFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  Space space;
@override@JsonKey(name: 'group_id') final  String groupId;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override@JsonKey() final  int version;
@override@JsonKey() final  bool deleted;
@override@JsonKey(name: 'schema_version') final  int schemaVersion;

/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShoppingListCopyWith<_ShoppingList> get copyWith => __$ShoppingListCopyWithImpl<_ShoppingList>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShoppingListToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShoppingList&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.space, space) || other.space == space)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,space,groupId,createdAt,updatedAt,version,deleted,schemaVersion);
}

@override
String toString() {
    return 'ShoppingList(id: $id, name: $name, space: $space, groupId: $groupId, createdAt: $createdAt, updatedAt: $updatedAt, version: $version, deleted: $deleted, schemaVersion: $schemaVersion)';
}


}

/// @nodoc
abstract mixin class _$ShoppingListCopyWith<$Res> implements $ShoppingListCopyWith<$Res> {
  factory _$ShoppingListCopyWith(_ShoppingList value, $Res Function(_ShoppingList) _then) = __$ShoppingListCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, Space space,@JsonKey(name: 'group_id') String groupId,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version, bool deleted,@JsonKey(name: 'schema_version') int schemaVersion
});




}
/// @nodoc
class __$ShoppingListCopyWithImpl<$Res>
    implements _$ShoppingListCopyWith<$Res> {
  __$ShoppingListCopyWithImpl(this._self, this._then);

  final _ShoppingList _self;
  final $Res Function(_ShoppingList) _then;

/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? space = null,Object? groupId = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,Object? deleted = null,Object? schemaVersion = null,}) {
  return _then(_ShoppingList(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,space: null == space ? _self.space : space // ignore: cast_nullable_to_non_nullable
as Space,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ShoppingItem {

 String get id;@JsonKey(name: 'list_id') String get listId;@JsonKey(name: 'product_ref') String get productRef;@JsonKey(name: 'qty_needed') int get qtyNeeded; String? get unit;@JsonKey(name: 'assignee_id') String? get assigneeId; String? get note;@JsonKey(name: 'sort_order') int get sortOrder;@JsonKey(includeFromJson: false, includeToJson: false) int get takenQty;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt; int get version; bool get deleted;@JsonKey(name: 'schema_version') int get schemaVersion;
/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShoppingItemCopyWith<ShoppingItem> get copyWith => _$ShoppingItemCopyWithImpl<ShoppingItem>(this as ShoppingItem, _$identity);

  /// Serializes this ShoppingItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShoppingItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShoppingItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.listId, _this.listId) || other.listId == _this.listId)&&(identical(other.productRef, _this.productRef) || other.productRef == _this.productRef)&&(identical(other.qtyNeeded, _this.qtyNeeded) || other.qtyNeeded == _this.qtyNeeded)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.assigneeId, _this.assigneeId) || other.assigneeId == _this.assigneeId)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.takenQty, _this.takenQty) || other.takenQty == _this.takenQty)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShoppingItem;
  return Object.hash(runtimeType,_this.id,_this.listId,_this.productRef,_this.qtyNeeded,_this.unit,_this.assigneeId,_this.note,_this.sortOrder,_this.takenQty,_this.createdAt,_this.updatedAt,_this.version,_this.deleted,_this.schemaVersion);
}

@override
String toString() {
  final _this = this as ShoppingItem;
  return 'ShoppingItem(id: ${_this.id}, listId: ${_this.listId}, productRef: ${_this.productRef}, qtyNeeded: ${_this.qtyNeeded}, unit: ${_this.unit}, assigneeId: ${_this.assigneeId}, note: ${_this.note}, sortOrder: ${_this.sortOrder}, takenQty: ${_this.takenQty}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, version: ${_this.version}, deleted: ${_this.deleted}, schemaVersion: ${_this.schemaVersion})';
}


}

/// @nodoc
abstract mixin class $ShoppingItemCopyWith<$Res>  {
  factory $ShoppingItemCopyWith(ShoppingItem value, $Res Function(ShoppingItem) _then) = _$ShoppingItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'list_id') String listId,@JsonKey(name: 'product_ref') String productRef,@JsonKey(name: 'qty_needed') int qtyNeeded, String? unit,@JsonKey(name: 'assignee_id') String? assigneeId, String? note,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(includeFromJson: false, includeToJson: false) int takenQty,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version, bool deleted,@JsonKey(name: 'schema_version') int schemaVersion
});




}
/// @nodoc
class _$ShoppingItemCopyWithImpl<$Res>
    implements $ShoppingItemCopyWith<$Res> {
  _$ShoppingItemCopyWithImpl(this._self, this._then);

  final ShoppingItem _self;
  final $Res Function(ShoppingItem) _then;

/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? listId = null,Object? productRef = null,Object? qtyNeeded = null,Object? unit = freezed,Object? assigneeId = freezed,Object? note = freezed,Object? sortOrder = null,Object? takenQty = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,Object? deleted = null,Object? schemaVersion = null,}) {
  return _then(ShoppingItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,listId: null == listId ? _self.listId : listId // ignore: cast_nullable_to_non_nullable
as String,productRef: null == productRef ? _self.productRef : productRef // ignore: cast_nullable_to_non_nullable
as String,qtyNeeded: null == qtyNeeded ? _self.qtyNeeded : qtyNeeded // ignore: cast_nullable_to_non_nullable
as int,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,takenQty: null == takenQty ? _self.takenQty : takenQty // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ShoppingItem].
extension ShoppingItemPatterns on ShoppingItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShoppingItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShoppingItem value)  $default,){
final _that = this;
switch (_that) {
case _ShoppingItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShoppingItem value)?  $default,){
final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'list_id')  String listId, @JsonKey(name: 'product_ref')  String productRef, @JsonKey(name: 'qty_needed')  int qtyNeeded,  String? unit, @JsonKey(name: 'assignee_id')  String? assigneeId,  String? note, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(includeFromJson: false, includeToJson: false)  int takenQty, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version,  bool deleted, @JsonKey(name: 'schema_version')  int schemaVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
return $default(_that.id,_that.listId,_that.productRef,_that.qtyNeeded,_that.unit,_that.assigneeId,_that.note,_that.sortOrder,_that.takenQty,_that.createdAt,_that.updatedAt,_that.version,_that.deleted,_that.schemaVersion);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'list_id')  String listId, @JsonKey(name: 'product_ref')  String productRef, @JsonKey(name: 'qty_needed')  int qtyNeeded,  String? unit, @JsonKey(name: 'assignee_id')  String? assigneeId,  String? note, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(includeFromJson: false, includeToJson: false)  int takenQty, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version,  bool deleted, @JsonKey(name: 'schema_version')  int schemaVersion)  $default,) {final _that = this;
switch (_that) {
case _ShoppingItem():
return $default(_that.id,_that.listId,_that.productRef,_that.qtyNeeded,_that.unit,_that.assigneeId,_that.note,_that.sortOrder,_that.takenQty,_that.createdAt,_that.updatedAt,_that.version,_that.deleted,_that.schemaVersion);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'list_id')  String listId, @JsonKey(name: 'product_ref')  String productRef, @JsonKey(name: 'qty_needed')  int qtyNeeded,  String? unit, @JsonKey(name: 'assignee_id')  String? assigneeId,  String? note, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(includeFromJson: false, includeToJson: false)  int takenQty, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version,  bool deleted, @JsonKey(name: 'schema_version')  int schemaVersion)?  $default,) {final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
return $default(_that.id,_that.listId,_that.productRef,_that.qtyNeeded,_that.unit,_that.assigneeId,_that.note,_that.sortOrder,_that.takenQty,_that.createdAt,_that.updatedAt,_that.version,_that.deleted,_that.schemaVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShoppingItem extends ShoppingItem {
  const _ShoppingItem({required this.id, @JsonKey(name: 'list_id') required this.listId, @JsonKey(name: 'product_ref') required this.productRef, @JsonKey(name: 'qty_needed') this.qtyNeeded = 1, this.unit, @JsonKey(name: 'assignee_id') this.assigneeId, this.note, @JsonKey(name: 'sort_order') this.sortOrder = 0, @JsonKey(includeFromJson: false, includeToJson: false) this.takenQty = 0, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, this.version = 1, this.deleted = false, @JsonKey(name: 'schema_version') this.schemaVersion = kSchemaVersion}): super._();
  factory _ShoppingItem.fromJson(Map<String, dynamic> json) => _$ShoppingItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'list_id') final  String listId;
@override@JsonKey(name: 'product_ref') final  String productRef;
@override@JsonKey(name: 'qty_needed') final  int qtyNeeded;
@override final  String? unit;
@override@JsonKey(name: 'assignee_id') final  String? assigneeId;
@override final  String? note;
@override@JsonKey(name: 'sort_order') final  int sortOrder;
@override@JsonKey(includeFromJson: false, includeToJson: false) final  int takenQty;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override@JsonKey() final  int version;
@override@JsonKey() final  bool deleted;
@override@JsonKey(name: 'schema_version') final  int schemaVersion;

/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShoppingItemCopyWith<_ShoppingItem> get copyWith => __$ShoppingItemCopyWithImpl<_ShoppingItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShoppingItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShoppingItem&&(identical(other.id, id) || other.id == id)&&(identical(other.listId, listId) || other.listId == listId)&&(identical(other.productRef, productRef) || other.productRef == productRef)&&(identical(other.qtyNeeded, qtyNeeded) || other.qtyNeeded == qtyNeeded)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.note, note) || other.note == note)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.takenQty, takenQty) || other.takenQty == takenQty)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,listId,productRef,qtyNeeded,unit,assigneeId,note,sortOrder,takenQty,createdAt,updatedAt,version,deleted,schemaVersion);
}

@override
String toString() {
    return 'ShoppingItem(id: $id, listId: $listId, productRef: $productRef, qtyNeeded: $qtyNeeded, unit: $unit, assigneeId: $assigneeId, note: $note, sortOrder: $sortOrder, takenQty: $takenQty, createdAt: $createdAt, updatedAt: $updatedAt, version: $version, deleted: $deleted, schemaVersion: $schemaVersion)';
}


}

/// @nodoc
abstract mixin class _$ShoppingItemCopyWith<$Res> implements $ShoppingItemCopyWith<$Res> {
  factory _$ShoppingItemCopyWith(_ShoppingItem value, $Res Function(_ShoppingItem) _then) = __$ShoppingItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'list_id') String listId,@JsonKey(name: 'product_ref') String productRef,@JsonKey(name: 'qty_needed') int qtyNeeded, String? unit,@JsonKey(name: 'assignee_id') String? assigneeId, String? note,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(includeFromJson: false, includeToJson: false) int takenQty,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version, bool deleted,@JsonKey(name: 'schema_version') int schemaVersion
});




}
/// @nodoc
class __$ShoppingItemCopyWithImpl<$Res>
    implements _$ShoppingItemCopyWith<$Res> {
  __$ShoppingItemCopyWithImpl(this._self, this._then);

  final _ShoppingItem _self;
  final $Res Function(_ShoppingItem) _then;

/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? listId = null,Object? productRef = null,Object? qtyNeeded = null,Object? unit = freezed,Object? assigneeId = freezed,Object? note = freezed,Object? sortOrder = null,Object? takenQty = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,Object? deleted = null,Object? schemaVersion = null,}) {
  return _then(_ShoppingItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,listId: null == listId ? _self.listId : listId // ignore: cast_nullable_to_non_nullable
as String,productRef: null == productRef ? _self.productRef : productRef // ignore: cast_nullable_to_non_nullable
as String,qtyNeeded: null == qtyNeeded ? _self.qtyNeeded : qtyNeeded // ignore: cast_nullable_to_non_nullable
as int,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,takenQty: null == takenQty ? _self.takenQty : takenQty // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ExportBundle {

 String get format;@JsonKey(name: 'schema_version') int get schemaVersion;@JsonKey(name: 'exported_at') DateTime get exportedAt;@JsonKey(name: 'export_kind') ExportKind get exportKind; GroupManifest? get manifest;/// Saved owner profile of a personal backup (ADR-048): the identity that
/// is adopted when the backup is restored on a new device. Absent in older
/// personal backups and in group exports.
 AuthorProfile? get profile; List<AuthorProfile> get authors; List<Product> get products; List<CodeAlias> get aliases; List<Verdict> get verdicts;/// Group shopping lists and their lines (ADR-040). Personal lists are
/// never exported; `takenQty` is local-only and never serialized.
@JsonKey(name: 'shopping_lists') List<ShoppingList> get shoppingLists;@JsonKey(name: 'shopping_items') List<ShoppingItem> get shoppingItems;
/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportBundleCopyWith<ExportBundle> get copyWith => _$ExportBundleCopyWithImpl<ExportBundle>(this as ExportBundle, _$identity);

  /// Serializes this ExportBundle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExportBundle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportBundle&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.exportedAt, _this.exportedAt) || other.exportedAt == _this.exportedAt)&&(identical(other.exportKind, _this.exportKind) || other.exportKind == _this.exportKind)&&(identical(other.manifest, _this.manifest) || other.manifest == _this.manifest)&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&const DeepCollectionEquality().equals(other.authors, _this.authors)&&const DeepCollectionEquality().equals(other.products, _this.products)&&const DeepCollectionEquality().equals(other.aliases, _this.aliases)&&const DeepCollectionEquality().equals(other.verdicts, _this.verdicts)&&const DeepCollectionEquality().equals(other.shoppingLists, _this.shoppingLists)&&const DeepCollectionEquality().equals(other.shoppingItems, _this.shoppingItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExportBundle;
  return Object.hash(runtimeType,_this.format,_this.schemaVersion,_this.exportedAt,_this.exportKind,_this.manifest,_this.profile,const DeepCollectionEquality().hash(_this.authors),const DeepCollectionEquality().hash(_this.products),const DeepCollectionEquality().hash(_this.aliases),const DeepCollectionEquality().hash(_this.verdicts),const DeepCollectionEquality().hash(_this.shoppingLists),const DeepCollectionEquality().hash(_this.shoppingItems));
}

@override
String toString() {
  final _this = this as ExportBundle;
  return 'ExportBundle(format: ${_this.format}, schemaVersion: ${_this.schemaVersion}, exportedAt: ${_this.exportedAt}, exportKind: ${_this.exportKind}, manifest: ${_this.manifest}, profile: ${_this.profile}, authors: ${_this.authors}, products: ${_this.products}, aliases: ${_this.aliases}, verdicts: ${_this.verdicts}, shoppingLists: ${_this.shoppingLists}, shoppingItems: ${_this.shoppingItems})';
}


}

/// @nodoc
abstract mixin class $ExportBundleCopyWith<$Res>  {
  factory $ExportBundleCopyWith(ExportBundle value, $Res Function(ExportBundle) _then) = _$ExportBundleCopyWithImpl;
@useResult
$Res call({
 String format,@JsonKey(name: 'schema_version') int schemaVersion,@JsonKey(name: 'exported_at') DateTime exportedAt,@JsonKey(name: 'export_kind') ExportKind exportKind, GroupManifest? manifest, AuthorProfile? profile, List<AuthorProfile> authors, List<Product> products, List<CodeAlias> aliases, List<Verdict> verdicts,@JsonKey(name: 'shopping_lists') List<ShoppingList> shoppingLists,@JsonKey(name: 'shopping_items') List<ShoppingItem> shoppingItems
});


$GroupManifestCopyWith<$Res>? get manifest;$AuthorProfileCopyWith<$Res>? get profile;

}
/// @nodoc
class _$ExportBundleCopyWithImpl<$Res>
    implements $ExportBundleCopyWith<$Res> {
  _$ExportBundleCopyWithImpl(this._self, this._then);

  final ExportBundle _self;
  final $Res Function(ExportBundle) _then;

/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? format = null,Object? schemaVersion = null,Object? exportedAt = null,Object? exportKind = null,Object? manifest = freezed,Object? profile = freezed,Object? authors = null,Object? products = null,Object? aliases = null,Object? verdicts = null,Object? shoppingLists = null,Object? shoppingItems = null,}) {
  return _then(ExportBundle(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as DateTime,exportKind: null == exportKind ? _self.exportKind : exportKind // ignore: cast_nullable_to_non_nullable
as ExportKind,manifest: freezed == manifest ? _self.manifest : manifest // ignore: cast_nullable_to_non_nullable
as GroupManifest?,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as AuthorProfile?,authors: null == authors ? _self.authors : authors // ignore: cast_nullable_to_non_nullable
as List<AuthorProfile>,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,aliases: null == aliases ? _self.aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<CodeAlias>,verdicts: null == verdicts ? _self.verdicts : verdicts // ignore: cast_nullable_to_non_nullable
as List<Verdict>,shoppingLists: null == shoppingLists ? _self.shoppingLists : shoppingLists // ignore: cast_nullable_to_non_nullable
as List<ShoppingList>,shoppingItems: null == shoppingItems ? _self.shoppingItems : shoppingItems // ignore: cast_nullable_to_non_nullable
as List<ShoppingItem>,
  ));
}
/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupManifestCopyWith<$Res>? get manifest {
    if (_self.manifest == null) {
    return null;
  }

  return $GroupManifestCopyWith<$Res>(_self.manifest!, (value) {
    return _then(_self.copyWith(manifest: value));
  });
}/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $AuthorProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [ExportBundle].
extension ExportBundlePatterns on ExportBundle {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportBundle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportBundle() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportBundle value)  $default,){
final _that = this;
switch (_that) {
case _ExportBundle():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportBundle value)?  $default,){
final _that = this;
switch (_that) {
case _ExportBundle() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String format, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(name: 'exported_at')  DateTime exportedAt, @JsonKey(name: 'export_kind')  ExportKind exportKind,  GroupManifest? manifest,  AuthorProfile? profile,  List<AuthorProfile> authors,  List<Product> products,  List<CodeAlias> aliases,  List<Verdict> verdicts, @JsonKey(name: 'shopping_lists')  List<ShoppingList> shoppingLists, @JsonKey(name: 'shopping_items')  List<ShoppingItem> shoppingItems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportBundle() when $default != null:
return $default(_that.format,_that.schemaVersion,_that.exportedAt,_that.exportKind,_that.manifest,_that.profile,_that.authors,_that.products,_that.aliases,_that.verdicts,_that.shoppingLists,_that.shoppingItems);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String format, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(name: 'exported_at')  DateTime exportedAt, @JsonKey(name: 'export_kind')  ExportKind exportKind,  GroupManifest? manifest,  AuthorProfile? profile,  List<AuthorProfile> authors,  List<Product> products,  List<CodeAlias> aliases,  List<Verdict> verdicts, @JsonKey(name: 'shopping_lists')  List<ShoppingList> shoppingLists, @JsonKey(name: 'shopping_items')  List<ShoppingItem> shoppingItems)  $default,) {final _that = this;
switch (_that) {
case _ExportBundle():
return $default(_that.format,_that.schemaVersion,_that.exportedAt,_that.exportKind,_that.manifest,_that.profile,_that.authors,_that.products,_that.aliases,_that.verdicts,_that.shoppingLists,_that.shoppingItems);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String format, @JsonKey(name: 'schema_version')  int schemaVersion, @JsonKey(name: 'exported_at')  DateTime exportedAt, @JsonKey(name: 'export_kind')  ExportKind exportKind,  GroupManifest? manifest,  AuthorProfile? profile,  List<AuthorProfile> authors,  List<Product> products,  List<CodeAlias> aliases,  List<Verdict> verdicts, @JsonKey(name: 'shopping_lists')  List<ShoppingList> shoppingLists, @JsonKey(name: 'shopping_items')  List<ShoppingItem> shoppingItems)?  $default,) {final _that = this;
switch (_that) {
case _ExportBundle() when $default != null:
return $default(_that.format,_that.schemaVersion,_that.exportedAt,_that.exportKind,_that.manifest,_that.profile,_that.authors,_that.products,_that.aliases,_that.verdicts,_that.shoppingLists,_that.shoppingItems);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExportBundle implements ExportBundle {
  const _ExportBundle({this.format = kExportFormat, @JsonKey(name: 'schema_version') this.schemaVersion = kSchemaVersion, @JsonKey(name: 'exported_at') required this.exportedAt, @JsonKey(name: 'export_kind') required this.exportKind, this.manifest, this.profile,  List<AuthorProfile> authors = const <AuthorProfile>[],  List<Product> products = const <Product>[],  List<CodeAlias> aliases = const <CodeAlias>[],  List<Verdict> verdicts = const <Verdict>[], @JsonKey(name: 'shopping_lists')  List<ShoppingList> shoppingLists = const <ShoppingList>[], @JsonKey(name: 'shopping_items')  List<ShoppingItem> shoppingItems = const <ShoppingItem>[]}): _authors = authors,_products = products,_aliases = aliases,_verdicts = verdicts,_shoppingLists = shoppingLists,_shoppingItems = shoppingItems;
  factory _ExportBundle.fromJson(Map<String, dynamic> json) => _$ExportBundleFromJson(json);

@override@JsonKey() final  String format;
@override@JsonKey(name: 'schema_version') final  int schemaVersion;
@override@JsonKey(name: 'exported_at') final  DateTime exportedAt;
@override@JsonKey(name: 'export_kind') final  ExportKind exportKind;
@override final  GroupManifest? manifest;
/// Saved owner profile of a personal backup (ADR-048): the identity that
/// is adopted when the backup is restored on a new device. Absent in older
/// personal backups and in group exports.
@override final  AuthorProfile? profile;
 final  List<AuthorProfile> _authors;
@override@JsonKey() List<AuthorProfile> get authors {
  if (_authors is EqualUnmodifiableListView) return _authors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_authors);
}

 final  List<Product> _products;
@override@JsonKey() List<Product> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

 final  List<CodeAlias> _aliases;
@override@JsonKey() List<CodeAlias> get aliases {
  if (_aliases is EqualUnmodifiableListView) return _aliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aliases);
}

 final  List<Verdict> _verdicts;
@override@JsonKey() List<Verdict> get verdicts {
  if (_verdicts is EqualUnmodifiableListView) return _verdicts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_verdicts);
}

/// Group shopping lists and their lines (ADR-040). Personal lists are
/// never exported; `takenQty` is local-only and never serialized.
 final  List<ShoppingList> _shoppingLists;
/// Group shopping lists and their lines (ADR-040). Personal lists are
/// never exported; `takenQty` is local-only and never serialized.
@override@JsonKey(name: 'shopping_lists') List<ShoppingList> get shoppingLists {
  if (_shoppingLists is EqualUnmodifiableListView) return _shoppingLists;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shoppingLists);
}

 final  List<ShoppingItem> _shoppingItems;
@override@JsonKey(name: 'shopping_items') List<ShoppingItem> get shoppingItems {
  if (_shoppingItems is EqualUnmodifiableListView) return _shoppingItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shoppingItems);
}


/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportBundleCopyWith<_ExportBundle> get copyWith => __$ExportBundleCopyWithImpl<_ExportBundle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExportBundleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportBundle&&(identical(other.format, format) || other.format == format)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.exportedAt, exportedAt) || other.exportedAt == exportedAt)&&(identical(other.exportKind, exportKind) || other.exportKind == exportKind)&&(identical(other.manifest, manifest) || other.manifest == manifest)&&(identical(other.profile, profile) || other.profile == profile)&&const DeepCollectionEquality().equals(other.authors, _authors)&&const DeepCollectionEquality().equals(other.products, _products)&&const DeepCollectionEquality().equals(other.aliases, _aliases)&&const DeepCollectionEquality().equals(other.verdicts, _verdicts)&&const DeepCollectionEquality().equals(other.shoppingLists, _shoppingLists)&&const DeepCollectionEquality().equals(other.shoppingItems, _shoppingItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,format,schemaVersion,exportedAt,exportKind,manifest,profile,const DeepCollectionEquality().hash(_authors),const DeepCollectionEquality().hash(_products),const DeepCollectionEquality().hash(_aliases),const DeepCollectionEquality().hash(_verdicts),const DeepCollectionEquality().hash(_shoppingLists),const DeepCollectionEquality().hash(_shoppingItems));
}

@override
String toString() {
    return 'ExportBundle(format: $format, schemaVersion: $schemaVersion, exportedAt: $exportedAt, exportKind: $exportKind, manifest: $manifest, profile: $profile, authors: $authors, products: $products, aliases: $aliases, verdicts: $verdicts, shoppingLists: $shoppingLists, shoppingItems: $shoppingItems)';
}


}

/// @nodoc
abstract mixin class _$ExportBundleCopyWith<$Res> implements $ExportBundleCopyWith<$Res> {
  factory _$ExportBundleCopyWith(_ExportBundle value, $Res Function(_ExportBundle) _then) = __$ExportBundleCopyWithImpl;
@override @useResult
$Res call({
 String format,@JsonKey(name: 'schema_version') int schemaVersion,@JsonKey(name: 'exported_at') DateTime exportedAt,@JsonKey(name: 'export_kind') ExportKind exportKind, GroupManifest? manifest, AuthorProfile? profile, List<AuthorProfile> authors, List<Product> products, List<CodeAlias> aliases, List<Verdict> verdicts,@JsonKey(name: 'shopping_lists') List<ShoppingList> shoppingLists,@JsonKey(name: 'shopping_items') List<ShoppingItem> shoppingItems
});


@override $GroupManifestCopyWith<$Res>? get manifest;@override $AuthorProfileCopyWith<$Res>? get profile;

}
/// @nodoc
class __$ExportBundleCopyWithImpl<$Res>
    implements _$ExportBundleCopyWith<$Res> {
  __$ExportBundleCopyWithImpl(this._self, this._then);

  final _ExportBundle _self;
  final $Res Function(_ExportBundle) _then;

/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? format = null,Object? schemaVersion = null,Object? exportedAt = null,Object? exportKind = null,Object? manifest = freezed,Object? profile = freezed,Object? authors = null,Object? products = null,Object? aliases = null,Object? verdicts = null,Object? shoppingLists = null,Object? shoppingItems = null,}) {
  return _then(_ExportBundle(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,exportedAt: null == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as DateTime,exportKind: null == exportKind ? _self.exportKind : exportKind // ignore: cast_nullable_to_non_nullable
as ExportKind,manifest: freezed == manifest ? _self.manifest : manifest // ignore: cast_nullable_to_non_nullable
as GroupManifest?,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as AuthorProfile?,authors: null == authors ? _self._authors : authors // ignore: cast_nullable_to_non_nullable
as List<AuthorProfile>,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<Product>,aliases: null == aliases ? _self._aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<CodeAlias>,verdicts: null == verdicts ? _self._verdicts : verdicts // ignore: cast_nullable_to_non_nullable
as List<Verdict>,shoppingLists: null == shoppingLists ? _self._shoppingLists : shoppingLists // ignore: cast_nullable_to_non_nullable
as List<ShoppingList>,shoppingItems: null == shoppingItems ? _self._shoppingItems : shoppingItems // ignore: cast_nullable_to_non_nullable
as List<ShoppingItem>,
  ));
}

/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupManifestCopyWith<$Res>? get manifest {
    if (_self.manifest == null) {
    return null;
  }

  return $GroupManifestCopyWith<$Res>(_self.manifest!, (value) {
    return _then(_self.copyWith(manifest: value));
  });
}/// Create a copy of ExportBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $AuthorProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}

// dart format on
