// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProductsTable extends Products
    with TableInfo<$ProductsTable, ProductRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<String> localId = GeneratedColumn<String>(
    'local_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gtinMeta = const VerificationMeta('gtin');
  @override
  late final GeneratedColumn<String> gtin = GeneratedColumn<String>(
    'gtin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoHashMeta = const VerificationMeta(
    'photoHash',
  );
  @override
  late final GeneratedColumn<String> photoHash = GeneratedColumn<String>(
    'photo_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ingredientsMeta = const VerificationMeta(
    'ingredients',
  );
  @override
  late final GeneratedColumn<String> ingredients = GeneratedColumn<String>(
    'ingredients',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _allergensMeta = const VerificationMeta(
    'allergens',
  );
  @override
  late final GeneratedColumn<String> allergens = GeneratedColumn<String>(
    'allergens',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<String> quantity = GeneratedColumn<String>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoriesMeta = const VerificationMeta(
    'categories',
  );
  @override
  late final GeneratedColumn<String> categories = GeneratedColumn<String>(
    'categories',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manufacturerMeta = const VerificationMeta(
    'manufacturer',
  );
  @override
  late final GeneratedColumn<String> manufacturer = GeneratedColumn<String>(
    'manufacturer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProductSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProductSource>($ProductsTable.$convertersource);
  static const VerificationMeta _userEditedMeta = const VerificationMeta(
    'userEdited',
  );
  @override
  late final GeneratedColumn<bool> userEdited = GeneratedColumn<bool>(
    'user_edited',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("user_edited" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ref,
    localId,
    gtin,
    name,
    brand,
    photoPath,
    photoHash,
    imageUrl,
    ingredients,
    allergens,
    quantity,
    categories,
    manufacturer,
    origin,
    source,
    userEdited,
    schemaVersion,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    } else if (isInserting) {
      context.missing(_refMeta);
    }
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    if (data.containsKey('gtin')) {
      context.handle(
        _gtinMeta,
        gtin.isAcceptableOrUnknown(data['gtin']!, _gtinMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('photo_hash')) {
      context.handle(
        _photoHashMeta,
        photoHash.isAcceptableOrUnknown(data['photo_hash']!, _photoHashMeta),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('ingredients')) {
      context.handle(
        _ingredientsMeta,
        ingredients.isAcceptableOrUnknown(
          data['ingredients']!,
          _ingredientsMeta,
        ),
      );
    }
    if (data.containsKey('allergens')) {
      context.handle(
        _allergensMeta,
        allergens.isAcceptableOrUnknown(data['allergens']!, _allergensMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('categories')) {
      context.handle(
        _categoriesMeta,
        categories.isAcceptableOrUnknown(data['categories']!, _categoriesMeta),
      );
    }
    if (data.containsKey('manufacturer')) {
      context.handle(
        _manufacturerMeta,
        manufacturer.isAcceptableOrUnknown(
          data['manufacturer']!,
          _manufacturerMeta,
        ),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('user_edited')) {
      context.handle(
        _userEditedMeta,
        userEdited.isAcceptableOrUnknown(data['user_edited']!, _userEditedMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ref};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {gtin},
  ];
  @override
  ProductRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductRow(
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      )!,
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_id'],
      )!,
      gtin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gtin'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      photoHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_hash'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      ingredients: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ingredients'],
      ),
      allergens: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allergens'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity'],
      ),
      categories: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categories'],
      ),
      manufacturer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manufacturer'],
      ),
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      source: $ProductsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      userEdited: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}user_edited'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProductSource, String, String> $convertersource =
      const EnumNameConverter<ProductSource>(ProductSource.values);
}

class ProductRow extends DataClass implements Insertable<ProductRow> {
  final String ref;
  final String localId;
  final String? gtin;
  final String name;
  final String? brand;
  final String? photoPath;
  final String? photoHash;
  final String? imageUrl;
  final String? ingredients;
  final String? allergens;
  final String? quantity;
  final String? categories;
  final String? manufacturer;
  final String? origin;
  final ProductSource source;

  /// Set once the user edited the product by hand (ADR-041).
  final bool userEdited;
  final int schemaVersion;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const ProductRow({
    required this.ref,
    required this.localId,
    this.gtin,
    required this.name,
    this.brand,
    this.photoPath,
    this.photoHash,
    this.imageUrl,
    this.ingredients,
    this.allergens,
    this.quantity,
    this.categories,
    this.manufacturer,
    this.origin,
    required this.source,
    required this.userEdited,
    required this.schemaVersion,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ref'] = Variable<String>(ref);
    map['local_id'] = Variable<String>(localId);
    if (!nullToAbsent || gtin != null) {
      map['gtin'] = Variable<String>(gtin);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || photoHash != null) {
      map['photo_hash'] = Variable<String>(photoHash);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || ingredients != null) {
      map['ingredients'] = Variable<String>(ingredients);
    }
    if (!nullToAbsent || allergens != null) {
      map['allergens'] = Variable<String>(allergens);
    }
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<String>(quantity);
    }
    if (!nullToAbsent || categories != null) {
      map['categories'] = Variable<String>(categories);
    }
    if (!nullToAbsent || manufacturer != null) {
      map['manufacturer'] = Variable<String>(manufacturer);
    }
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    {
      map['source'] = Variable<String>(
        $ProductsTable.$convertersource.toSql(source),
      );
    }
    map['user_edited'] = Variable<bool>(userEdited);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      ref: Value(ref),
      localId: Value(localId),
      gtin: gtin == null && nullToAbsent ? const Value.absent() : Value(gtin),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      photoHash: photoHash == null && nullToAbsent
          ? const Value.absent()
          : Value(photoHash),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      ingredients: ingredients == null && nullToAbsent
          ? const Value.absent()
          : Value(ingredients),
      allergens: allergens == null && nullToAbsent
          ? const Value.absent()
          : Value(allergens),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      categories: categories == null && nullToAbsent
          ? const Value.absent()
          : Value(categories),
      manufacturer: manufacturer == null && nullToAbsent
          ? const Value.absent()
          : Value(manufacturer),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      source: Value(source),
      userEdited: Value(userEdited),
      schemaVersion: Value(schemaVersion),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory ProductRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductRow(
      ref: serializer.fromJson<String>(json['ref']),
      localId: serializer.fromJson<String>(json['localId']),
      gtin: serializer.fromJson<String?>(json['gtin']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      photoHash: serializer.fromJson<String?>(json['photoHash']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      ingredients: serializer.fromJson<String?>(json['ingredients']),
      allergens: serializer.fromJson<String?>(json['allergens']),
      quantity: serializer.fromJson<String?>(json['quantity']),
      categories: serializer.fromJson<String?>(json['categories']),
      manufacturer: serializer.fromJson<String?>(json['manufacturer']),
      origin: serializer.fromJson<String?>(json['origin']),
      source: $ProductsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      userEdited: serializer.fromJson<bool>(json['userEdited']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ref': serializer.toJson<String>(ref),
      'localId': serializer.toJson<String>(localId),
      'gtin': serializer.toJson<String?>(gtin),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'photoPath': serializer.toJson<String?>(photoPath),
      'photoHash': serializer.toJson<String?>(photoHash),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'ingredients': serializer.toJson<String?>(ingredients),
      'allergens': serializer.toJson<String?>(allergens),
      'quantity': serializer.toJson<String?>(quantity),
      'categories': serializer.toJson<String?>(categories),
      'manufacturer': serializer.toJson<String?>(manufacturer),
      'origin': serializer.toJson<String?>(origin),
      'source': serializer.toJson<String>(
        $ProductsTable.$convertersource.toJson(source),
      ),
      'userEdited': serializer.toJson<bool>(userEdited),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ProductRow copyWith({
    String? ref,
    String? localId,
    Value<String?> gtin = const Value.absent(),
    String? name,
    Value<String?> brand = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    Value<String?> photoHash = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> ingredients = const Value.absent(),
    Value<String?> allergens = const Value.absent(),
    Value<String?> quantity = const Value.absent(),
    Value<String?> categories = const Value.absent(),
    Value<String?> manufacturer = const Value.absent(),
    Value<String?> origin = const Value.absent(),
    ProductSource? source,
    bool? userEdited,
    int? schemaVersion,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => ProductRow(
    ref: ref ?? this.ref,
    localId: localId ?? this.localId,
    gtin: gtin.present ? gtin.value : this.gtin,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    photoHash: photoHash.present ? photoHash.value : this.photoHash,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    ingredients: ingredients.present ? ingredients.value : this.ingredients,
    allergens: allergens.present ? allergens.value : this.allergens,
    quantity: quantity.present ? quantity.value : this.quantity,
    categories: categories.present ? categories.value : this.categories,
    manufacturer: manufacturer.present ? manufacturer.value : this.manufacturer,
    origin: origin.present ? origin.value : this.origin,
    source: source ?? this.source,
    userEdited: userEdited ?? this.userEdited,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  ProductRow copyWithCompanion(ProductsCompanion data) {
    return ProductRow(
      ref: data.ref.present ? data.ref.value : this.ref,
      localId: data.localId.present ? data.localId.value : this.localId,
      gtin: data.gtin.present ? data.gtin.value : this.gtin,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      photoHash: data.photoHash.present ? data.photoHash.value : this.photoHash,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      ingredients: data.ingredients.present
          ? data.ingredients.value
          : this.ingredients,
      allergens: data.allergens.present ? data.allergens.value : this.allergens,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      categories: data.categories.present
          ? data.categories.value
          : this.categories,
      manufacturer: data.manufacturer.present
          ? data.manufacturer.value
          : this.manufacturer,
      origin: data.origin.present ? data.origin.value : this.origin,
      source: data.source.present ? data.source.value : this.source,
      userEdited: data.userEdited.present
          ? data.userEdited.value
          : this.userEdited,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductRow(')
          ..write('ref: $ref, ')
          ..write('localId: $localId, ')
          ..write('gtin: $gtin, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoHash: $photoHash, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('ingredients: $ingredients, ')
          ..write('allergens: $allergens, ')
          ..write('quantity: $quantity, ')
          ..write('categories: $categories, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('origin: $origin, ')
          ..write('source: $source, ')
          ..write('userEdited: $userEdited, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ref,
    localId,
    gtin,
    name,
    brand,
    photoPath,
    photoHash,
    imageUrl,
    ingredients,
    allergens,
    quantity,
    categories,
    manufacturer,
    origin,
    source,
    userEdited,
    schemaVersion,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductRow &&
          other.ref == this.ref &&
          other.localId == this.localId &&
          other.gtin == this.gtin &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.photoPath == this.photoPath &&
          other.photoHash == this.photoHash &&
          other.imageUrl == this.imageUrl &&
          other.ingredients == this.ingredients &&
          other.allergens == this.allergens &&
          other.quantity == this.quantity &&
          other.categories == this.categories &&
          other.manufacturer == this.manufacturer &&
          other.origin == this.origin &&
          other.source == this.source &&
          other.userEdited == this.userEdited &&
          other.schemaVersion == this.schemaVersion &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProductsCompanion extends UpdateCompanion<ProductRow> {
  final Value<String> ref;
  final Value<String> localId;
  final Value<String?> gtin;
  final Value<String> name;
  final Value<String?> brand;
  final Value<String?> photoPath;
  final Value<String?> photoHash;
  final Value<String?> imageUrl;
  final Value<String?> ingredients;
  final Value<String?> allergens;
  final Value<String?> quantity;
  final Value<String?> categories;
  final Value<String?> manufacturer;
  final Value<String?> origin;
  final Value<ProductSource> source;
  final Value<bool> userEdited;
  final Value<int> schemaVersion;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const ProductsCompanion({
    this.ref = const Value.absent(),
    this.localId = const Value.absent(),
    this.gtin = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoHash = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.ingredients = const Value.absent(),
    this.allergens = const Value.absent(),
    this.quantity = const Value.absent(),
    this.categories = const Value.absent(),
    this.manufacturer = const Value.absent(),
    this.origin = const Value.absent(),
    this.source = const Value.absent(),
    this.userEdited = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String ref,
    required String localId,
    this.gtin = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoHash = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.ingredients = const Value.absent(),
    this.allergens = const Value.absent(),
    this.quantity = const Value.absent(),
    this.categories = const Value.absent(),
    this.manufacturer = const Value.absent(),
    this.origin = const Value.absent(),
    required ProductSource source,
    this.userEdited = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ref = Value(ref),
       localId = Value(localId),
       name = Value(name),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<ProductRow> custom({
    Expression<String>? ref,
    Expression<String>? localId,
    Expression<String>? gtin,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? photoPath,
    Expression<String>? photoHash,
    Expression<String>? imageUrl,
    Expression<String>? ingredients,
    Expression<String>? allergens,
    Expression<String>? quantity,
    Expression<String>? categories,
    Expression<String>? manufacturer,
    Expression<String>? origin,
    Expression<String>? source,
    Expression<bool>? userEdited,
    Expression<int>? schemaVersion,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ref != null) 'ref': ref,
      if (localId != null) 'local_id': localId,
      if (gtin != null) 'gtin': gtin,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (photoPath != null) 'photo_path': photoPath,
      if (photoHash != null) 'photo_hash': photoHash,
      if (imageUrl != null) 'image_url': imageUrl,
      if (ingredients != null) 'ingredients': ingredients,
      if (allergens != null) 'allergens': allergens,
      if (quantity != null) 'quantity': quantity,
      if (categories != null) 'categories': categories,
      if (manufacturer != null) 'manufacturer': manufacturer,
      if (origin != null) 'origin': origin,
      if (source != null) 'source': source,
      if (userEdited != null) 'user_edited': userEdited,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? ref,
    Value<String>? localId,
    Value<String?>? gtin,
    Value<String>? name,
    Value<String?>? brand,
    Value<String?>? photoPath,
    Value<String?>? photoHash,
    Value<String?>? imageUrl,
    Value<String?>? ingredients,
    Value<String?>? allergens,
    Value<String?>? quantity,
    Value<String?>? categories,
    Value<String?>? manufacturer,
    Value<String?>? origin,
    Value<ProductSource>? source,
    Value<bool>? userEdited,
    Value<int>? schemaVersion,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      ref: ref ?? this.ref,
      localId: localId ?? this.localId,
      gtin: gtin ?? this.gtin,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      photoPath: photoPath ?? this.photoPath,
      photoHash: photoHash ?? this.photoHash,
      imageUrl: imageUrl ?? this.imageUrl,
      ingredients: ingredients ?? this.ingredients,
      allergens: allergens ?? this.allergens,
      quantity: quantity ?? this.quantity,
      categories: categories ?? this.categories,
      manufacturer: manufacturer ?? this.manufacturer,
      origin: origin ?? this.origin,
      source: source ?? this.source,
      userEdited: userEdited ?? this.userEdited,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (localId.present) {
      map['local_id'] = Variable<String>(localId.value);
    }
    if (gtin.present) {
      map['gtin'] = Variable<String>(gtin.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (photoHash.present) {
      map['photo_hash'] = Variable<String>(photoHash.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (ingredients.present) {
      map['ingredients'] = Variable<String>(ingredients.value);
    }
    if (allergens.present) {
      map['allergens'] = Variable<String>(allergens.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<String>(quantity.value);
    }
    if (categories.present) {
      map['categories'] = Variable<String>(categories.value);
    }
    if (manufacturer.present) {
      map['manufacturer'] = Variable<String>(manufacturer.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $ProductsTable.$convertersource.toSql(source.value),
      );
    }
    if (userEdited.present) {
      map['user_edited'] = Variable<bool>(userEdited.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('ref: $ref, ')
          ..write('localId: $localId, ')
          ..write('gtin: $gtin, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoHash: $photoHash, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('ingredients: $ingredients, ')
          ..write('allergens: $allergens, ')
          ..write('quantity: $quantity, ')
          ..write('categories: $categories, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('origin: $origin, ')
          ..write('source: $source, ')
          ..write('userEdited: $userEdited, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductOriginsTable extends ProductOrigins
    with TableInfo<$ProductOriginsTable, ProductOriginRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductOriginsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productRefMeta = const VerificationMeta(
    'productRef',
  );
  @override
  late final GeneratedColumn<String> productRef = GeneratedColumn<String>(
    'product_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (ref) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Space, String> space =
      GeneratedColumn<String>(
        'space',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Space>($ProductOriginsTable.$converterspace);
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [productRef, space, groupId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_origins';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductOriginRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('product_ref')) {
      context.handle(
        _productRefMeta,
        productRef.isAcceptableOrUnknown(data['product_ref']!, _productRefMeta),
      );
    } else if (isInserting) {
      context.missing(_productRefMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productRef, space, groupId};
  @override
  ProductOriginRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductOriginRow(
      productRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_ref'],
      )!,
      space: $ProductOriginsTable.$converterspace.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}space'],
        )!,
      ),
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
    );
  }

  @override
  $ProductOriginsTable createAlias(String alias) {
    return $ProductOriginsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Space, String, String> $converterspace =
      const EnumNameConverter<Space>(Space.values);
}

class ProductOriginRow extends DataClass
    implements Insertable<ProductOriginRow> {
  final String productRef;
  final Space space;
  final String groupId;
  const ProductOriginRow({
    required this.productRef,
    required this.space,
    required this.groupId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['product_ref'] = Variable<String>(productRef);
    {
      map['space'] = Variable<String>(
        $ProductOriginsTable.$converterspace.toSql(space),
      );
    }
    map['group_id'] = Variable<String>(groupId);
    return map;
  }

  ProductOriginsCompanion toCompanion(bool nullToAbsent) {
    return ProductOriginsCompanion(
      productRef: Value(productRef),
      space: Value(space),
      groupId: Value(groupId),
    );
  }

  factory ProductOriginRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductOriginRow(
      productRef: serializer.fromJson<String>(json['productRef']),
      space: $ProductOriginsTable.$converterspace.fromJson(
        serializer.fromJson<String>(json['space']),
      ),
      groupId: serializer.fromJson<String>(json['groupId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productRef': serializer.toJson<String>(productRef),
      'space': serializer.toJson<String>(
        $ProductOriginsTable.$converterspace.toJson(space),
      ),
      'groupId': serializer.toJson<String>(groupId),
    };
  }

  ProductOriginRow copyWith({
    String? productRef,
    Space? space,
    String? groupId,
  }) => ProductOriginRow(
    productRef: productRef ?? this.productRef,
    space: space ?? this.space,
    groupId: groupId ?? this.groupId,
  );
  ProductOriginRow copyWithCompanion(ProductOriginsCompanion data) {
    return ProductOriginRow(
      productRef: data.productRef.present
          ? data.productRef.value
          : this.productRef,
      space: data.space.present ? data.space.value : this.space,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductOriginRow(')
          ..write('productRef: $productRef, ')
          ..write('space: $space, ')
          ..write('groupId: $groupId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(productRef, space, groupId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductOriginRow &&
          other.productRef == this.productRef &&
          other.space == this.space &&
          other.groupId == this.groupId);
}

class ProductOriginsCompanion extends UpdateCompanion<ProductOriginRow> {
  final Value<String> productRef;
  final Value<Space> space;
  final Value<String> groupId;
  final Value<int> rowid;
  const ProductOriginsCompanion({
    this.productRef = const Value.absent(),
    this.space = const Value.absent(),
    this.groupId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductOriginsCompanion.insert({
    required String productRef,
    required Space space,
    this.groupId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : productRef = Value(productRef),
       space = Value(space);
  static Insertable<ProductOriginRow> custom({
    Expression<String>? productRef,
    Expression<String>? space,
    Expression<String>? groupId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productRef != null) 'product_ref': productRef,
      if (space != null) 'space': space,
      if (groupId != null) 'group_id': groupId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductOriginsCompanion copyWith({
    Value<String>? productRef,
    Value<Space>? space,
    Value<String>? groupId,
    Value<int>? rowid,
  }) {
    return ProductOriginsCompanion(
      productRef: productRef ?? this.productRef,
      space: space ?? this.space,
      groupId: groupId ?? this.groupId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productRef.present) {
      map['product_ref'] = Variable<String>(productRef.value);
    }
    if (space.present) {
      map['space'] = Variable<String>(
        $ProductOriginsTable.$converterspace.toSql(space.value),
      );
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductOriginsCompanion(')
          ..write('productRef: $productRef, ')
          ..write('space: $space, ')
          ..write('groupId: $groupId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VerdictsTable extends Verdicts
    with TableInfo<$VerdictsTable, VerdictRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VerdictsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productRefMeta = const VerificationMeta(
    'productRef',
  );
  @override
  late final GeneratedColumn<String> productRef = GeneratedColumn<String>(
    'product_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (ref) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Space, String> space =
      GeneratedColumn<String>(
        'space',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Space>($VerdictsTable.$converterspace);
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<VerdictValue, String> value =
      GeneratedColumn<String>(
        'value',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<VerdictValue>($VerdictsTable.$convertervalue);
  static const VerificationMeta _starsMeta = const VerificationMeta('stars');
  @override
  late final GeneratedColumn<int> stars = GeneratedColumn<int>(
    'stars',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    authorId,
    productRef,
    space,
    groupId,
    value,
    stars,
    note,
    updatedAt,
    version,
    deleted,
    schemaVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'verdicts';
  @override
  VerificationContext validateIntegrity(
    Insertable<VerdictRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('product_ref')) {
      context.handle(
        _productRefMeta,
        productRef.isAcceptableOrUnknown(data['product_ref']!, _productRefMeta),
      );
    } else if (isInserting) {
      context.missing(_productRefMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('stars')) {
      context.handle(
        _starsMeta,
        stars.isAcceptableOrUnknown(data['stars']!, _starsMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    authorId,
    productRef,
    space,
    groupId,
  };
  @override
  VerdictRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VerdictRow(
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      productRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_ref'],
      )!,
      space: $VerdictsTable.$converterspace.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}space'],
        )!,
      ),
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      value: $VerdictsTable.$convertervalue.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}value'],
        )!,
      ),
      stars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
    );
  }

  @override
  $VerdictsTable createAlias(String alias) {
    return $VerdictsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Space, String, String> $converterspace =
      const EnumNameConverter<Space>(Space.values);
  static JsonTypeConverter2<VerdictValue, String, String> $convertervalue =
      const EnumNameConverter<VerdictValue>(VerdictValue.values);
}

class VerdictRow extends DataClass implements Insertable<VerdictRow> {
  final String authorId;
  final String productRef;
  final Space space;

  /// Group id for group-space verdicts; '' for personal verdicts (ADR-031).
  final String groupId;
  final VerdictValue value;
  final int? stars;
  final String? note;
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final int schemaVersion;
  const VerdictRow({
    required this.authorId,
    required this.productRef,
    required this.space,
    required this.groupId,
    required this.value,
    this.stars,
    this.note,
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.schemaVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['author_id'] = Variable<String>(authorId);
    map['product_ref'] = Variable<String>(productRef);
    {
      map['space'] = Variable<String>(
        $VerdictsTable.$converterspace.toSql(space),
      );
    }
    map['group_id'] = Variable<String>(groupId);
    {
      map['value'] = Variable<String>(
        $VerdictsTable.$convertervalue.toSql(value),
      );
    }
    if (!nullToAbsent || stars != null) {
      map['stars'] = Variable<int>(stars);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['schema_version'] = Variable<int>(schemaVersion);
    return map;
  }

  VerdictsCompanion toCompanion(bool nullToAbsent) {
    return VerdictsCompanion(
      authorId: Value(authorId),
      productRef: Value(productRef),
      space: Value(space),
      groupId: Value(groupId),
      value: Value(value),
      stars: stars == null && nullToAbsent
          ? const Value.absent()
          : Value(stars),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      schemaVersion: Value(schemaVersion),
    );
  }

  factory VerdictRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VerdictRow(
      authorId: serializer.fromJson<String>(json['authorId']),
      productRef: serializer.fromJson<String>(json['productRef']),
      space: $VerdictsTable.$converterspace.fromJson(
        serializer.fromJson<String>(json['space']),
      ),
      groupId: serializer.fromJson<String>(json['groupId']),
      value: $VerdictsTable.$convertervalue.fromJson(
        serializer.fromJson<String>(json['value']),
      ),
      stars: serializer.fromJson<int?>(json['stars']),
      note: serializer.fromJson<String?>(json['note']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'authorId': serializer.toJson<String>(authorId),
      'productRef': serializer.toJson<String>(productRef),
      'space': serializer.toJson<String>(
        $VerdictsTable.$converterspace.toJson(space),
      ),
      'groupId': serializer.toJson<String>(groupId),
      'value': serializer.toJson<String>(
        $VerdictsTable.$convertervalue.toJson(value),
      ),
      'stars': serializer.toJson<int?>(stars),
      'note': serializer.toJson<String?>(note),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
    };
  }

  VerdictRow copyWith({
    String? authorId,
    String? productRef,
    Space? space,
    String? groupId,
    VerdictValue? value,
    Value<int?> stars = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    int? schemaVersion,
  }) => VerdictRow(
    authorId: authorId ?? this.authorId,
    productRef: productRef ?? this.productRef,
    space: space ?? this.space,
    groupId: groupId ?? this.groupId,
    value: value ?? this.value,
    stars: stars.present ? stars.value : this.stars,
    note: note.present ? note.value : this.note,
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    schemaVersion: schemaVersion ?? this.schemaVersion,
  );
  VerdictRow copyWithCompanion(VerdictsCompanion data) {
    return VerdictRow(
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      productRef: data.productRef.present
          ? data.productRef.value
          : this.productRef,
      space: data.space.present ? data.space.value : this.space,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      value: data.value.present ? data.value.value : this.value,
      stars: data.stars.present ? data.stars.value : this.stars,
      note: data.note.present ? data.note.value : this.note,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VerdictRow(')
          ..write('authorId: $authorId, ')
          ..write('productRef: $productRef, ')
          ..write('space: $space, ')
          ..write('groupId: $groupId, ')
          ..write('value: $value, ')
          ..write('stars: $stars, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('schemaVersion: $schemaVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    authorId,
    productRef,
    space,
    groupId,
    value,
    stars,
    note,
    updatedAt,
    version,
    deleted,
    schemaVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VerdictRow &&
          other.authorId == this.authorId &&
          other.productRef == this.productRef &&
          other.space == this.space &&
          other.groupId == this.groupId &&
          other.value == this.value &&
          other.stars == this.stars &&
          other.note == this.note &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.schemaVersion == this.schemaVersion);
}

class VerdictsCompanion extends UpdateCompanion<VerdictRow> {
  final Value<String> authorId;
  final Value<String> productRef;
  final Value<Space> space;
  final Value<String> groupId;
  final Value<VerdictValue> value;
  final Value<int?> stars;
  final Value<String?> note;
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<int> schemaVersion;
  final Value<int> rowid;
  const VerdictsCompanion({
    this.authorId = const Value.absent(),
    this.productRef = const Value.absent(),
    this.space = const Value.absent(),
    this.groupId = const Value.absent(),
    this.value = const Value.absent(),
    this.stars = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VerdictsCompanion.insert({
    required String authorId,
    required String productRef,
    required Space space,
    this.groupId = const Value.absent(),
    required VerdictValue value,
    this.stars = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime updatedAt,
    required int version,
    this.deleted = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : authorId = Value(authorId),
       productRef = Value(productRef),
       space = Value(space),
       value = Value(value),
       updatedAt = Value(updatedAt),
       version = Value(version);
  static Insertable<VerdictRow> custom({
    Expression<String>? authorId,
    Expression<String>? productRef,
    Expression<String>? space,
    Expression<String>? groupId,
    Expression<String>? value,
    Expression<int>? stars,
    Expression<String>? note,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<int>? schemaVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (authorId != null) 'author_id': authorId,
      if (productRef != null) 'product_ref': productRef,
      if (space != null) 'space': space,
      if (groupId != null) 'group_id': groupId,
      if (value != null) 'value': value,
      if (stars != null) 'stars': stars,
      if (note != null) 'note': note,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VerdictsCompanion copyWith({
    Value<String>? authorId,
    Value<String>? productRef,
    Value<Space>? space,
    Value<String>? groupId,
    Value<VerdictValue>? value,
    Value<int?>? stars,
    Value<String?>? note,
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<int>? schemaVersion,
    Value<int>? rowid,
  }) {
    return VerdictsCompanion(
      authorId: authorId ?? this.authorId,
      productRef: productRef ?? this.productRef,
      space: space ?? this.space,
      groupId: groupId ?? this.groupId,
      value: value ?? this.value,
      stars: stars ?? this.stars,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (productRef.present) {
      map['product_ref'] = Variable<String>(productRef.value);
    }
    if (space.present) {
      map['space'] = Variable<String>(
        $VerdictsTable.$converterspace.toSql(space.value),
      );
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(
        $VerdictsTable.$convertervalue.toSql(value.value),
      );
    }
    if (stars.present) {
      map['stars'] = Variable<int>(stars.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VerdictsCompanion(')
          ..write('authorId: $authorId, ')
          ..write('productRef: $productRef, ')
          ..write('space: $space, ')
          ..write('groupId: $groupId, ')
          ..write('value: $value, ')
          ..write('stars: $stars, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductCodesTable extends ProductCodes
    with TableInfo<$ProductCodesTable, CodeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductCodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productRefMeta = const VerificationMeta(
    'productRef',
  );
  @override
  late final GeneratedColumn<String> productRef = GeneratedColumn<String>(
    'product_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (ref) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<CodeKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CodeKind>($ProductCodesTable.$converterkind);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    productRef,
    kind,
    createdAt,
    schemaVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_codes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CodeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('product_ref')) {
      context.handle(
        _productRefMeta,
        productRef.isAcceptableOrUnknown(data['product_ref']!, _productRefMeta),
      );
    } else if (isInserting) {
      context.missing(_productRefMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  CodeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CodeRow(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      productRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_ref'],
      )!,
      kind: $ProductCodesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
    );
  }

  @override
  $ProductCodesTable createAlias(String alias) {
    return $ProductCodesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CodeKind, String, String> $converterkind =
      const EnumNameConverter<CodeKind>(CodeKind.values);
}

class CodeRow extends DataClass implements Insertable<CodeRow> {
  final String code;
  final String productRef;
  final CodeKind kind;
  final DateTime createdAt;
  final int schemaVersion;
  const CodeRow({
    required this.code,
    required this.productRef,
    required this.kind,
    required this.createdAt,
    required this.schemaVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['product_ref'] = Variable<String>(productRef);
    {
      map['kind'] = Variable<String>(
        $ProductCodesTable.$converterkind.toSql(kind),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['schema_version'] = Variable<int>(schemaVersion);
    return map;
  }

  ProductCodesCompanion toCompanion(bool nullToAbsent) {
    return ProductCodesCompanion(
      code: Value(code),
      productRef: Value(productRef),
      kind: Value(kind),
      createdAt: Value(createdAt),
      schemaVersion: Value(schemaVersion),
    );
  }

  factory CodeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CodeRow(
      code: serializer.fromJson<String>(json['code']),
      productRef: serializer.fromJson<String>(json['productRef']),
      kind: $ProductCodesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'productRef': serializer.toJson<String>(productRef),
      'kind': serializer.toJson<String>(
        $ProductCodesTable.$converterkind.toJson(kind),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
    };
  }

  CodeRow copyWith({
    String? code,
    String? productRef,
    CodeKind? kind,
    DateTime? createdAt,
    int? schemaVersion,
  }) => CodeRow(
    code: code ?? this.code,
    productRef: productRef ?? this.productRef,
    kind: kind ?? this.kind,
    createdAt: createdAt ?? this.createdAt,
    schemaVersion: schemaVersion ?? this.schemaVersion,
  );
  CodeRow copyWithCompanion(ProductCodesCompanion data) {
    return CodeRow(
      code: data.code.present ? data.code.value : this.code,
      productRef: data.productRef.present
          ? data.productRef.value
          : this.productRef,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CodeRow(')
          ..write('code: $code, ')
          ..write('productRef: $productRef, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('schemaVersion: $schemaVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(code, productRef, kind, createdAt, schemaVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CodeRow &&
          other.code == this.code &&
          other.productRef == this.productRef &&
          other.kind == this.kind &&
          other.createdAt == this.createdAt &&
          other.schemaVersion == this.schemaVersion);
}

class ProductCodesCompanion extends UpdateCompanion<CodeRow> {
  final Value<String> code;
  final Value<String> productRef;
  final Value<CodeKind> kind;
  final Value<DateTime> createdAt;
  final Value<int> schemaVersion;
  final Value<int> rowid;
  const ProductCodesCompanion({
    this.code = const Value.absent(),
    this.productRef = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductCodesCompanion.insert({
    required String code,
    required String productRef,
    required CodeKind kind,
    required DateTime createdAt,
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       productRef = Value(productRef),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<CodeRow> custom({
    Expression<String>? code,
    Expression<String>? productRef,
    Expression<String>? kind,
    Expression<DateTime>? createdAt,
    Expression<int>? schemaVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (productRef != null) 'product_ref': productRef,
      if (kind != null) 'kind': kind,
      if (createdAt != null) 'created_at': createdAt,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductCodesCompanion copyWith({
    Value<String>? code,
    Value<String>? productRef,
    Value<CodeKind>? kind,
    Value<DateTime>? createdAt,
    Value<int>? schemaVersion,
    Value<int>? rowid,
  }) {
    return ProductCodesCompanion(
      code: code ?? this.code,
      productRef: productRef ?? this.productRef,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (productRef.present) {
      map['product_ref'] = Variable<String>(productRef.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ProductCodesTable.$converterkind.toSql(kind.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductCodesCompanion(')
          ..write('code: $code, ')
          ..write('productRef: $productRef, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TryItemsTable extends TryItems with TableInfo<$TryItemsTable, TryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productRefMeta = const VerificationMeta(
    'productRef',
  );
  @override
  late final GeneratedColumn<String> productRef = GeneratedColumn<String>(
    'product_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (ref) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TryStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TryStatus>($TryItemsTable.$converterstatus);
  @override
  List<GeneratedColumn> get $columns => [productRef, addedAt, status];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'try_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<TryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('product_ref')) {
      context.handle(
        _productRefMeta,
        productRef.isAcceptableOrUnknown(data['product_ref']!, _productRefMeta),
      );
    } else if (isInserting) {
      context.missing(_productRefMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productRef};
  @override
  TryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TryRow(
      productRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_ref'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      status: $TryItemsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
    );
  }

  @override
  $TryItemsTable createAlias(String alias) {
    return $TryItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TryStatus, String, String> $converterstatus =
      const EnumNameConverter<TryStatus>(TryStatus.values);
}

class TryRow extends DataClass implements Insertable<TryRow> {
  final String productRef;
  final DateTime addedAt;
  final TryStatus status;
  const TryRow({
    required this.productRef,
    required this.addedAt,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['product_ref'] = Variable<String>(productRef);
    map['added_at'] = Variable<DateTime>(addedAt);
    {
      map['status'] = Variable<String>(
        $TryItemsTable.$converterstatus.toSql(status),
      );
    }
    return map;
  }

  TryItemsCompanion toCompanion(bool nullToAbsent) {
    return TryItemsCompanion(
      productRef: Value(productRef),
      addedAt: Value(addedAt),
      status: Value(status),
    );
  }

  factory TryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TryRow(
      productRef: serializer.fromJson<String>(json['productRef']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      status: $TryItemsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productRef': serializer.toJson<String>(productRef),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'status': serializer.toJson<String>(
        $TryItemsTable.$converterstatus.toJson(status),
      ),
    };
  }

  TryRow copyWith({String? productRef, DateTime? addedAt, TryStatus? status}) =>
      TryRow(
        productRef: productRef ?? this.productRef,
        addedAt: addedAt ?? this.addedAt,
        status: status ?? this.status,
      );
  TryRow copyWithCompanion(TryItemsCompanion data) {
    return TryRow(
      productRef: data.productRef.present
          ? data.productRef.value
          : this.productRef,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TryRow(')
          ..write('productRef: $productRef, ')
          ..write('addedAt: $addedAt, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(productRef, addedAt, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TryRow &&
          other.productRef == this.productRef &&
          other.addedAt == this.addedAt &&
          other.status == this.status);
}

class TryItemsCompanion extends UpdateCompanion<TryRow> {
  final Value<String> productRef;
  final Value<DateTime> addedAt;
  final Value<TryStatus> status;
  final Value<int> rowid;
  const TryItemsCompanion({
    this.productRef = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TryItemsCompanion.insert({
    required String productRef,
    required DateTime addedAt,
    required TryStatus status,
    this.rowid = const Value.absent(),
  }) : productRef = Value(productRef),
       addedAt = Value(addedAt),
       status = Value(status);
  static Insertable<TryRow> custom({
    Expression<String>? productRef,
    Expression<DateTime>? addedAt,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productRef != null) 'product_ref': productRef,
      if (addedAt != null) 'added_at': addedAt,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TryItemsCompanion copyWith({
    Value<String>? productRef,
    Value<DateTime>? addedAt,
    Value<TryStatus>? status,
    Value<int>? rowid,
  }) {
    return TryItemsCompanion(
      productRef: productRef ?? this.productRef,
      addedAt: addedAt ?? this.addedAt,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productRef.present) {
      map['product_ref'] = Variable<String>(productRef.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $TryItemsTable.$converterstatus.toSql(status.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TryItemsCompanion(')
          ..write('productRef: $productRef, ')
          ..write('addedAt: $addedAt, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KnownAuthorsTable extends KnownAuthors
    with TableInfo<$KnownAuthorsTable, AuthorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KnownAuthorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('🙂'),
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, emoji, avatar, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'known_authors';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuthorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuthorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuthorRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $KnownAuthorsTable createAlias(String alias) {
    return $KnownAuthorsTable(attachedDatabase, alias);
  }
}

class AuthorRow extends DataClass implements Insertable<AuthorRow> {
  final String id;
  final String name;
  final String emoji;

  /// Optional custom avatar (small JPEG data URI), shared via exports.
  final String? avatar;
  final DateTime updatedAt;
  const AuthorRow({
    required this.id,
    required this.name,
    required this.emoji,
    this.avatar,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['emoji'] = Variable<String>(emoji);
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<String>(avatar);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  KnownAuthorsCompanion toCompanion(bool nullToAbsent) {
    return KnownAuthorsCompanion(
      id: Value(id),
      name: Value(name),
      emoji: Value(emoji),
      avatar: avatar == null && nullToAbsent
          ? const Value.absent()
          : Value(avatar),
      updatedAt: Value(updatedAt),
    );
  }

  factory AuthorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuthorRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      emoji: serializer.fromJson<String>(json['emoji']),
      avatar: serializer.fromJson<String?>(json['avatar']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'emoji': serializer.toJson<String>(emoji),
      'avatar': serializer.toJson<String?>(avatar),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AuthorRow copyWith({
    String? id,
    String? name,
    String? emoji,
    Value<String?> avatar = const Value.absent(),
    DateTime? updatedAt,
  }) => AuthorRow(
    id: id ?? this.id,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    avatar: avatar.present ? avatar.value : this.avatar,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AuthorRow copyWithCompanion(KnownAuthorsCompanion data) {
    return AuthorRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuthorRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('avatar: $avatar, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, emoji, avatar, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuthorRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.emoji == this.emoji &&
          other.avatar == this.avatar &&
          other.updatedAt == this.updatedAt);
}

class KnownAuthorsCompanion extends UpdateCompanion<AuthorRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> emoji;
  final Value<String?> avatar;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const KnownAuthorsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.emoji = const Value.absent(),
    this.avatar = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KnownAuthorsCompanion.insert({
    required String id,
    required String name,
    this.emoji = const Value.absent(),
    this.avatar = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<AuthorRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? emoji,
    Expression<String>? avatar,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (emoji != null) 'emoji': emoji,
      if (avatar != null) 'avatar': avatar,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KnownAuthorsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? emoji,
    Value<String?>? avatar,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return KnownAuthorsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      avatar: avatar ?? this.avatar,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KnownAuthorsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('avatar: $avatar, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GroupFreshnessTable extends GroupFreshness
    with TableInfo<$GroupFreshnessTable, GroupFreshnessRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GroupFreshnessTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReceivedAtMeta = const VerificationMeta(
    'lastReceivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReceivedAt =
      GeneratedColumn<DateTime>(
        'last_received_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [groupId, authorId, lastReceivedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'group_freshness';
  @override
  VerificationContext validateIntegrity(
    Insertable<GroupFreshnessRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('last_received_at')) {
      context.handle(
        _lastReceivedAtMeta,
        lastReceivedAt.isAcceptableOrUnknown(
          data['last_received_at']!,
          _lastReceivedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastReceivedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {groupId, authorId};
  @override
  GroupFreshnessRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GroupFreshnessRow(
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      lastReceivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_received_at'],
      )!,
    );
  }

  @override
  $GroupFreshnessTable createAlias(String alias) {
    return $GroupFreshnessTable(attachedDatabase, alias);
  }
}

class GroupFreshnessRow extends DataClass
    implements Insertable<GroupFreshnessRow> {
  final String groupId;
  final String authorId;
  final DateTime lastReceivedAt;
  const GroupFreshnessRow({
    required this.groupId,
    required this.authorId,
    required this.lastReceivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['group_id'] = Variable<String>(groupId);
    map['author_id'] = Variable<String>(authorId);
    map['last_received_at'] = Variable<DateTime>(lastReceivedAt);
    return map;
  }

  GroupFreshnessCompanion toCompanion(bool nullToAbsent) {
    return GroupFreshnessCompanion(
      groupId: Value(groupId),
      authorId: Value(authorId),
      lastReceivedAt: Value(lastReceivedAt),
    );
  }

  factory GroupFreshnessRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GroupFreshnessRow(
      groupId: serializer.fromJson<String>(json['groupId']),
      authorId: serializer.fromJson<String>(json['authorId']),
      lastReceivedAt: serializer.fromJson<DateTime>(json['lastReceivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'groupId': serializer.toJson<String>(groupId),
      'authorId': serializer.toJson<String>(authorId),
      'lastReceivedAt': serializer.toJson<DateTime>(lastReceivedAt),
    };
  }

  GroupFreshnessRow copyWith({
    String? groupId,
    String? authorId,
    DateTime? lastReceivedAt,
  }) => GroupFreshnessRow(
    groupId: groupId ?? this.groupId,
    authorId: authorId ?? this.authorId,
    lastReceivedAt: lastReceivedAt ?? this.lastReceivedAt,
  );
  GroupFreshnessRow copyWithCompanion(GroupFreshnessCompanion data) {
    return GroupFreshnessRow(
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      lastReceivedAt: data.lastReceivedAt.present
          ? data.lastReceivedAt.value
          : this.lastReceivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GroupFreshnessRow(')
          ..write('groupId: $groupId, ')
          ..write('authorId: $authorId, ')
          ..write('lastReceivedAt: $lastReceivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(groupId, authorId, lastReceivedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GroupFreshnessRow &&
          other.groupId == this.groupId &&
          other.authorId == this.authorId &&
          other.lastReceivedAt == this.lastReceivedAt);
}

class GroupFreshnessCompanion extends UpdateCompanion<GroupFreshnessRow> {
  final Value<String> groupId;
  final Value<String> authorId;
  final Value<DateTime> lastReceivedAt;
  final Value<int> rowid;
  const GroupFreshnessCompanion({
    this.groupId = const Value.absent(),
    this.authorId = const Value.absent(),
    this.lastReceivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GroupFreshnessCompanion.insert({
    required String groupId,
    required String authorId,
    required DateTime lastReceivedAt,
    this.rowid = const Value.absent(),
  }) : groupId = Value(groupId),
       authorId = Value(authorId),
       lastReceivedAt = Value(lastReceivedAt);
  static Insertable<GroupFreshnessRow> custom({
    Expression<String>? groupId,
    Expression<String>? authorId,
    Expression<DateTime>? lastReceivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (groupId != null) 'group_id': groupId,
      if (authorId != null) 'author_id': authorId,
      if (lastReceivedAt != null) 'last_received_at': lastReceivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GroupFreshnessCompanion copyWith({
    Value<String>? groupId,
    Value<String>? authorId,
    Value<DateTime>? lastReceivedAt,
    Value<int>? rowid,
  }) {
    return GroupFreshnessCompanion(
      groupId: groupId ?? this.groupId,
      authorId: authorId ?? this.authorId,
      lastReceivedAt: lastReceivedAt ?? this.lastReceivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (lastReceivedAt.present) {
      map['last_received_at'] = Variable<DateTime>(lastReceivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroupFreshnessCompanion(')
          ..write('groupId: $groupId, ')
          ..write('authorId: $authorId, ')
          ..write('lastReceivedAt: $lastReceivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShoppingListsTable extends ShoppingLists
    with TableInfo<$ShoppingListsTable, ShoppingListRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Space, String> space =
      GeneratedColumn<String>(
        'space',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Space>($ShoppingListsTable.$converterspace);
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    space,
    groupId,
    createdAt,
    updatedAt,
    version,
    deleted,
    schemaVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingListRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShoppingListRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingListRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      space: $ShoppingListsTable.$converterspace.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}space'],
        )!,
      ),
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
    );
  }

  @override
  $ShoppingListsTable createAlias(String alias) {
    return $ShoppingListsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Space, String, String> $converterspace =
      const EnumNameConverter<Space>(Space.values);
}

class ShoppingListRow extends DataClass implements Insertable<ShoppingListRow> {
  final String id;
  final String name;
  final Space space;
  final String groupId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final int schemaVersion;
  const ShoppingListRow({
    required this.id,
    required this.name,
    required this.space,
    required this.groupId,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.schemaVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['space'] = Variable<String>(
        $ShoppingListsTable.$converterspace.toSql(space),
      );
    }
    map['group_id'] = Variable<String>(groupId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['schema_version'] = Variable<int>(schemaVersion);
    return map;
  }

  ShoppingListsCompanion toCompanion(bool nullToAbsent) {
    return ShoppingListsCompanion(
      id: Value(id),
      name: Value(name),
      space: Value(space),
      groupId: Value(groupId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      schemaVersion: Value(schemaVersion),
    );
  }

  factory ShoppingListRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingListRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      space: $ShoppingListsTable.$converterspace.fromJson(
        serializer.fromJson<String>(json['space']),
      ),
      groupId: serializer.fromJson<String>(json['groupId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'space': serializer.toJson<String>(
        $ShoppingListsTable.$converterspace.toJson(space),
      ),
      'groupId': serializer.toJson<String>(groupId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
    };
  }

  ShoppingListRow copyWith({
    String? id,
    String? name,
    Space? space,
    String? groupId,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    int? schemaVersion,
  }) => ShoppingListRow(
    id: id ?? this.id,
    name: name ?? this.name,
    space: space ?? this.space,
    groupId: groupId ?? this.groupId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    schemaVersion: schemaVersion ?? this.schemaVersion,
  );
  ShoppingListRow copyWithCompanion(ShoppingListsCompanion data) {
    return ShoppingListRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      space: data.space.present ? data.space.value : this.space,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('space: $space, ')
          ..write('groupId: $groupId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('schemaVersion: $schemaVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    space,
    groupId,
    createdAt,
    updatedAt,
    version,
    deleted,
    schemaVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingListRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.space == this.space &&
          other.groupId == this.groupId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.schemaVersion == this.schemaVersion);
}

class ShoppingListsCompanion extends UpdateCompanion<ShoppingListRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<Space> space;
  final Value<String> groupId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<int> schemaVersion;
  final Value<int> rowid;
  const ShoppingListsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.space = const Value.absent(),
    this.groupId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShoppingListsCompanion.insert({
    required String id,
    required String name,
    required Space space,
    this.groupId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       space = Value(space),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ShoppingListRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? space,
    Expression<String>? groupId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<int>? schemaVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (space != null) 'space': space,
      if (groupId != null) 'group_id': groupId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShoppingListsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<Space>? space,
    Value<String>? groupId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<int>? schemaVersion,
    Value<int>? rowid,
  }) {
    return ShoppingListsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      space: space ?? this.space,
      groupId: groupId ?? this.groupId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (space.present) {
      map['space'] = Variable<String>(
        $ShoppingListsTable.$converterspace.toSql(space.value),
      );
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('space: $space, ')
          ..write('groupId: $groupId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShoppingListItemsTable extends ShoppingListItems
    with TableInfo<$ShoppingListItemsTable, ShoppingItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingListItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<String> listId = GeneratedColumn<String>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shopping_lists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _productRefMeta = const VerificationMeta(
    'productRef',
  );
  @override
  late final GeneratedColumn<String> productRef = GeneratedColumn<String>(
    'product_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (ref) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _qtyNeededMeta = const VerificationMeta(
    'qtyNeeded',
  );
  @override
  late final GeneratedColumn<int> qtyNeeded = GeneratedColumn<int>(
    'qty_needed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assigneeIdMeta = const VerificationMeta(
    'assigneeId',
  );
  @override
  late final GeneratedColumn<String> assigneeId = GeneratedColumn<String>(
    'assignee_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _takenQtyMeta = const VerificationMeta(
    'takenQty',
  );
  @override
  late final GeneratedColumn<int> takenQty = GeneratedColumn<int>(
    'taken_qty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    listId,
    productRef,
    qtyNeeded,
    unit,
    assigneeId,
    note,
    sortOrder,
    takenQty,
    createdAt,
    updatedAt,
    version,
    deleted,
    schemaVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_list_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
    if (data.containsKey('product_ref')) {
      context.handle(
        _productRefMeta,
        productRef.isAcceptableOrUnknown(data['product_ref']!, _productRefMeta),
      );
    } else if (isInserting) {
      context.missing(_productRefMeta);
    }
    if (data.containsKey('qty_needed')) {
      context.handle(
        _qtyNeededMeta,
        qtyNeeded.isAcceptableOrUnknown(data['qty_needed']!, _qtyNeededMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('assignee_id')) {
      context.handle(
        _assigneeIdMeta,
        assigneeId.isAcceptableOrUnknown(data['assignee_id']!, _assigneeIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('taken_qty')) {
      context.handle(
        _takenQtyMeta,
        takenQty.isAcceptableOrUnknown(data['taken_qty']!, _takenQtyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {listId, productRef},
  ];
  @override
  ShoppingItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      )!,
      productRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_ref'],
      )!,
      qtyNeeded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qty_needed'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      assigneeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      takenQty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}taken_qty'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
    );
  }

  @override
  $ShoppingListItemsTable createAlias(String alias) {
    return $ShoppingListItemsTable(attachedDatabase, alias);
  }
}

class ShoppingItemRow extends DataClass implements Insertable<ShoppingItemRow> {
  final String id;
  final String listId;
  final String productRef;
  final int qtyNeeded;
  final String? unit;
  final String? assigneeId;
  final String? note;
  final int sortOrder;
  final int takenQty;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int version;
  final bool deleted;
  final int schemaVersion;
  const ShoppingItemRow({
    required this.id,
    required this.listId,
    required this.productRef,
    required this.qtyNeeded,
    this.unit,
    this.assigneeId,
    this.note,
    required this.sortOrder,
    required this.takenQty,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
    required this.deleted,
    required this.schemaVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['list_id'] = Variable<String>(listId);
    map['product_ref'] = Variable<String>(productRef);
    map['qty_needed'] = Variable<int>(qtyNeeded);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || assigneeId != null) {
      map['assignee_id'] = Variable<String>(assigneeId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['taken_qty'] = Variable<int>(takenQty);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['version'] = Variable<int>(version);
    map['deleted'] = Variable<bool>(deleted);
    map['schema_version'] = Variable<int>(schemaVersion);
    return map;
  }

  ShoppingListItemsCompanion toCompanion(bool nullToAbsent) {
    return ShoppingListItemsCompanion(
      id: Value(id),
      listId: Value(listId),
      productRef: Value(productRef),
      qtyNeeded: Value(qtyNeeded),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      assigneeId: assigneeId == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneeId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      sortOrder: Value(sortOrder),
      takenQty: Value(takenQty),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      version: Value(version),
      deleted: Value(deleted),
      schemaVersion: Value(schemaVersion),
    );
  }

  factory ShoppingItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingItemRow(
      id: serializer.fromJson<String>(json['id']),
      listId: serializer.fromJson<String>(json['listId']),
      productRef: serializer.fromJson<String>(json['productRef']),
      qtyNeeded: serializer.fromJson<int>(json['qtyNeeded']),
      unit: serializer.fromJson<String?>(json['unit']),
      assigneeId: serializer.fromJson<String?>(json['assigneeId']),
      note: serializer.fromJson<String?>(json['note']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      takenQty: serializer.fromJson<int>(json['takenQty']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      version: serializer.fromJson<int>(json['version']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'listId': serializer.toJson<String>(listId),
      'productRef': serializer.toJson<String>(productRef),
      'qtyNeeded': serializer.toJson<int>(qtyNeeded),
      'unit': serializer.toJson<String?>(unit),
      'assigneeId': serializer.toJson<String?>(assigneeId),
      'note': serializer.toJson<String?>(note),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'takenQty': serializer.toJson<int>(takenQty),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'version': serializer.toJson<int>(version),
      'deleted': serializer.toJson<bool>(deleted),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
    };
  }

  ShoppingItemRow copyWith({
    String? id,
    String? listId,
    String? productRef,
    int? qtyNeeded,
    Value<String?> unit = const Value.absent(),
    Value<String?> assigneeId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? sortOrder,
    int? takenQty,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? version,
    bool? deleted,
    int? schemaVersion,
  }) => ShoppingItemRow(
    id: id ?? this.id,
    listId: listId ?? this.listId,
    productRef: productRef ?? this.productRef,
    qtyNeeded: qtyNeeded ?? this.qtyNeeded,
    unit: unit.present ? unit.value : this.unit,
    assigneeId: assigneeId.present ? assigneeId.value : this.assigneeId,
    note: note.present ? note.value : this.note,
    sortOrder: sortOrder ?? this.sortOrder,
    takenQty: takenQty ?? this.takenQty,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    version: version ?? this.version,
    deleted: deleted ?? this.deleted,
    schemaVersion: schemaVersion ?? this.schemaVersion,
  );
  ShoppingItemRow copyWithCompanion(ShoppingListItemsCompanion data) {
    return ShoppingItemRow(
      id: data.id.present ? data.id.value : this.id,
      listId: data.listId.present ? data.listId.value : this.listId,
      productRef: data.productRef.present
          ? data.productRef.value
          : this.productRef,
      qtyNeeded: data.qtyNeeded.present ? data.qtyNeeded.value : this.qtyNeeded,
      unit: data.unit.present ? data.unit.value : this.unit,
      assigneeId: data.assigneeId.present
          ? data.assigneeId.value
          : this.assigneeId,
      note: data.note.present ? data.note.value : this.note,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      takenQty: data.takenQty.present ? data.takenQty.value : this.takenQty,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      version: data.version.present ? data.version.value : this.version,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingItemRow(')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('productRef: $productRef, ')
          ..write('qtyNeeded: $qtyNeeded, ')
          ..write('unit: $unit, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('note: $note, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('takenQty: $takenQty, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('schemaVersion: $schemaVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    listId,
    productRef,
    qtyNeeded,
    unit,
    assigneeId,
    note,
    sortOrder,
    takenQty,
    createdAt,
    updatedAt,
    version,
    deleted,
    schemaVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingItemRow &&
          other.id == this.id &&
          other.listId == this.listId &&
          other.productRef == this.productRef &&
          other.qtyNeeded == this.qtyNeeded &&
          other.unit == this.unit &&
          other.assigneeId == this.assigneeId &&
          other.note == this.note &&
          other.sortOrder == this.sortOrder &&
          other.takenQty == this.takenQty &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.version == this.version &&
          other.deleted == this.deleted &&
          other.schemaVersion == this.schemaVersion);
}

class ShoppingListItemsCompanion extends UpdateCompanion<ShoppingItemRow> {
  final Value<String> id;
  final Value<String> listId;
  final Value<String> productRef;
  final Value<int> qtyNeeded;
  final Value<String?> unit;
  final Value<String?> assigneeId;
  final Value<String?> note;
  final Value<int> sortOrder;
  final Value<int> takenQty;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> version;
  final Value<bool> deleted;
  final Value<int> schemaVersion;
  final Value<int> rowid;
  const ShoppingListItemsCompanion({
    this.id = const Value.absent(),
    this.listId = const Value.absent(),
    this.productRef = const Value.absent(),
    this.qtyNeeded = const Value.absent(),
    this.unit = const Value.absent(),
    this.assigneeId = const Value.absent(),
    this.note = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.takenQty = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShoppingListItemsCompanion.insert({
    required String id,
    required String listId,
    required String productRef,
    this.qtyNeeded = const Value.absent(),
    this.unit = const Value.absent(),
    this.assigneeId = const Value.absent(),
    this.note = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.takenQty = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.version = const Value.absent(),
    this.deleted = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       listId = Value(listId),
       productRef = Value(productRef),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ShoppingItemRow> custom({
    Expression<String>? id,
    Expression<String>? listId,
    Expression<String>? productRef,
    Expression<int>? qtyNeeded,
    Expression<String>? unit,
    Expression<String>? assigneeId,
    Expression<String>? note,
    Expression<int>? sortOrder,
    Expression<int>? takenQty,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? version,
    Expression<bool>? deleted,
    Expression<int>? schemaVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (listId != null) 'list_id': listId,
      if (productRef != null) 'product_ref': productRef,
      if (qtyNeeded != null) 'qty_needed': qtyNeeded,
      if (unit != null) 'unit': unit,
      if (assigneeId != null) 'assignee_id': assigneeId,
      if (note != null) 'note': note,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (takenQty != null) 'taken_qty': takenQty,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (version != null) 'version': version,
      if (deleted != null) 'deleted': deleted,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShoppingListItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? listId,
    Value<String>? productRef,
    Value<int>? qtyNeeded,
    Value<String?>? unit,
    Value<String?>? assigneeId,
    Value<String?>? note,
    Value<int>? sortOrder,
    Value<int>? takenQty,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? version,
    Value<bool>? deleted,
    Value<int>? schemaVersion,
    Value<int>? rowid,
  }) {
    return ShoppingListItemsCompanion(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      productRef: productRef ?? this.productRef,
      qtyNeeded: qtyNeeded ?? this.qtyNeeded,
      unit: unit ?? this.unit,
      assigneeId: assigneeId ?? this.assigneeId,
      note: note ?? this.note,
      sortOrder: sortOrder ?? this.sortOrder,
      takenQty: takenQty ?? this.takenQty,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      deleted: deleted ?? this.deleted,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<String>(listId.value);
    }
    if (productRef.present) {
      map['product_ref'] = Variable<String>(productRef.value);
    }
    if (qtyNeeded.present) {
      map['qty_needed'] = Variable<int>(qtyNeeded.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (assigneeId.present) {
      map['assignee_id'] = Variable<String>(assigneeId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (takenQty.present) {
      map['taken_qty'] = Variable<int>(takenQty.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListItemsCompanion(')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('productRef: $productRef, ')
          ..write('qtyNeeded: $qtyNeeded, ')
          ..write('unit: $unit, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('note: $note, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('takenQty: $takenQty, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('version: $version, ')
          ..write('deleted: $deleted, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $ProductOriginsTable productOrigins = $ProductOriginsTable(this);
  late final $VerdictsTable verdicts = $VerdictsTable(this);
  late final $ProductCodesTable productCodes = $ProductCodesTable(this);
  late final $TryItemsTable tryItems = $TryItemsTable(this);
  late final $KnownAuthorsTable knownAuthors = $KnownAuthorsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $GroupFreshnessTable groupFreshness = $GroupFreshnessTable(this);
  late final $ShoppingListsTable shoppingLists = $ShoppingListsTable(this);
  late final $ShoppingListItemsTable shoppingListItems =
      $ShoppingListItemsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    products,
    productOrigins,
    verdicts,
    productCodes,
    tryItems,
    knownAuthors,
    settings,
    groupFreshness,
    shoppingLists,
    shoppingListItems,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('product_origins', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('verdicts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('product_codes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('try_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shopping_lists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('shopping_list_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({
  required String ref,
  required String localId,
  Value<String?> gtin,
  required String name,
  Value<String?> brand,
  Value<String?> photoPath,
  Value<String?> photoHash,
  Value<String?> imageUrl,
  Value<String?> ingredients,
  Value<String?> allergens,
  Value<String?> quantity,
  Value<String?> categories,
  Value<String?> manufacturer,
  Value<String?> origin,
  required ProductSource source,
  Value<bool> userEdited,
  Value<int> schemaVersion,
  required DateTime createdAt,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({
  Value<String> ref,
  Value<String> localId,
  Value<String?> gtin,
  Value<String> name,
  Value<String?> brand,
  Value<String?> photoPath,
  Value<String?> photoHash,
  Value<String?> imageUrl,
  Value<String?> ingredients,
  Value<String?> allergens,
  Value<String?> quantity,
  Value<String?> categories,
  Value<String?> manufacturer,
  Value<String?> origin,
  Value<ProductSource> source,
  Value<bool> userEdited,
  Value<int> schemaVersion,
  Value<DateTime> createdAt,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});

final class $$ProductsTableReferences
    extends BaseReferences<_$AppDatabase, $ProductsTable, ProductRow> {
  $$ProductsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProductOriginsTable, List<ProductOriginRow>>
  _productOriginsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productOrigins,
    aliasName: 'products__ref__product_origins__product_ref',
  );

  $$ProductOriginsTableProcessedTableManager get productOriginsRefs {
    final manager = $$ProductOriginsTableTableManager(
      $_db,
      $_db.productOrigins,
    ).filter((f) => f.productRef.ref.sqlEquals($_itemColumn<String>('ref')!));

    final cache = $_typedResult.readTableOrNull(_productOriginsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VerdictsTable, List<VerdictRow>>
  _verdictsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.verdicts,
    aliasName: 'products__ref__verdicts__product_ref',
  );

  $$VerdictsTableProcessedTableManager get verdictsRefs {
    final manager = $$VerdictsTableTableManager(
      $_db,
      $_db.verdicts,
    ).filter((f) => f.productRef.ref.sqlEquals($_itemColumn<String>('ref')!));

    final cache = $_typedResult.readTableOrNull(_verdictsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProductCodesTable, List<CodeRow>>
  _productCodesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productCodes,
    aliasName: 'products__ref__product_codes__product_ref',
  );

  $$ProductCodesTableProcessedTableManager get productCodesRefs {
    final manager = $$ProductCodesTableTableManager(
      $_db,
      $_db.productCodes,
    ).filter((f) => f.productRef.ref.sqlEquals($_itemColumn<String>('ref')!));

    final cache = $_typedResult.readTableOrNull(_productCodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TryItemsTable, List<TryRow>> _tryItemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tryItems,
    aliasName: 'products__ref__try_items__product_ref',
  );

  $$TryItemsTableProcessedTableManager get tryItemsRefs {
    final manager = $$TryItemsTableTableManager(
      $_db,
      $_db.tryItems,
    ).filter((f) => f.productRef.ref.sqlEquals($_itemColumn<String>('ref')!));

    final cache = $_typedResult.readTableOrNull(_tryItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ShoppingListItemsTable, List<ShoppingItemRow>>
  _shoppingListItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shoppingListItems,
        aliasName: 'products__ref__shopping_list_items__product_ref',
      );

  $$ShoppingListItemsTableProcessedTableManager get shoppingListItemsRefs {
    final manager = $$ShoppingListItemsTableTableManager(
      $_db,
      $_db.shoppingListItems,
    ).filter((f) => f.productRef.ref.sqlEquals($_itemColumn<String>('ref')!));

    final cache = $_typedResult.readTableOrNull(
      _shoppingListItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gtin => $composableBuilder(
    column: $table.gtin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoHash => $composableBuilder(
    column: $table.photoHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ingredients => $composableBuilder(
    column: $table.ingredients,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allergens => $composableBuilder(
    column: $table.allergens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProductSource, ProductSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get userEdited => $composableBuilder(
    column: $table.userEdited,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> productOriginsRefs(
    Expression<bool> Function($$ProductOriginsTableFilterComposer f) f,
  ) {
    final $$ProductOriginsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ref,
      referencedTable: $db.productOrigins,
      getReferencedColumn: (t) => t.productRef,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductOriginsTableFilterComposer(
            $db: $db,
            $table: $db.productOrigins,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> verdictsRefs(
    Expression<bool> Function($$VerdictsTableFilterComposer f) f,
  ) {
    final $$VerdictsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ref,
      referencedTable: $db.verdicts,
      getReferencedColumn: (t) => t.productRef,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VerdictsTableFilterComposer(
            $db: $db,
            $table: $db.verdicts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productCodesRefs(
    Expression<bool> Function($$ProductCodesTableFilterComposer f) f,
  ) {
    final $$ProductCodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ref,
      referencedTable: $db.productCodes,
      getReferencedColumn: (t) => t.productRef,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductCodesTableFilterComposer(
            $db: $db,
            $table: $db.productCodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tryItemsRefs(
    Expression<bool> Function($$TryItemsTableFilterComposer f) f,
  ) {
    final $$TryItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ref,
      referencedTable: $db.tryItems,
      getReferencedColumn: (t) => t.productRef,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TryItemsTableFilterComposer(
            $db: $db,
            $table: $db.tryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> shoppingListItemsRefs(
    Expression<bool> Function($$ShoppingListItemsTableFilterComposer f) f,
  ) {
    final $$ShoppingListItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ref,
      referencedTable: $db.shoppingListItems,
      getReferencedColumn: (t) => t.productRef,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListItemsTableFilterComposer(
            $db: $db,
            $table: $db.shoppingListItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gtin => $composableBuilder(
    column: $table.gtin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoHash => $composableBuilder(
    column: $table.photoHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ingredients => $composableBuilder(
    column: $table.ingredients,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allergens => $composableBuilder(
    column: $table.allergens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get userEdited => $composableBuilder(
    column: $table.userEdited,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<String> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<String> get gtin =>
      $composableBuilder(column: $table.gtin, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get photoHash =>
      $composableBuilder(column: $table.photoHash, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get ingredients => $composableBuilder(
    column: $table.ingredients,
    builder: (column) => column,
  );

  GeneratedColumn<String> get allergens =>
      $composableBuilder(column: $table.allergens, builder: (column) => column);

  GeneratedColumn<String> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProductSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get userEdited => $composableBuilder(
    column: $table.userEdited,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> productOriginsRefs<T extends Object>(
    Expression<T> Function($$ProductOriginsTableAnnotationComposer a) f,
  ) {
    final $$ProductOriginsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ref,
      referencedTable: $db.productOrigins,
      getReferencedColumn: (t) => t.productRef,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductOriginsTableAnnotationComposer(
            $db: $db,
            $table: $db.productOrigins,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> verdictsRefs<T extends Object>(
    Expression<T> Function($$VerdictsTableAnnotationComposer a) f,
  ) {
    final $$VerdictsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ref,
      referencedTable: $db.verdicts,
      getReferencedColumn: (t) => t.productRef,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VerdictsTableAnnotationComposer(
            $db: $db,
            $table: $db.verdicts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productCodesRefs<T extends Object>(
    Expression<T> Function($$ProductCodesTableAnnotationComposer a) f,
  ) {
    final $$ProductCodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ref,
      referencedTable: $db.productCodes,
      getReferencedColumn: (t) => t.productRef,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductCodesTableAnnotationComposer(
            $db: $db,
            $table: $db.productCodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tryItemsRefs<T extends Object>(
    Expression<T> Function($$TryItemsTableAnnotationComposer a) f,
  ) {
    final $$TryItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ref,
      referencedTable: $db.tryItems,
      getReferencedColumn: (t) => t.productRef,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TryItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.tryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> shoppingListItemsRefs<T extends Object>(
    Expression<T> Function($$ShoppingListItemsTableAnnotationComposer a) f,
  ) {
    final $$ShoppingListItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.ref,
          referencedTable: $db.shoppingListItems,
          getReferencedColumn: (t) => t.productRef,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShoppingListItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.shoppingListItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          ProductRow,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (ProductRow, $$ProductsTableReferences),
          ProductRow,
          PrefetchHooks Function({
            bool productOriginsRefs,
            bool verdictsRefs,
            bool productCodesRefs,
            bool tryItemsRefs,
            bool shoppingListItemsRefs,
          })
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ref = const Value.absent(),
                Value<String> localId = const Value.absent(),
                Value<String?> gtin = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoHash = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> ingredients = const Value.absent(),
                Value<String?> allergens = const Value.absent(),
                Value<String?> quantity = const Value.absent(),
                Value<String?> categories = const Value.absent(),
                Value<String?> manufacturer = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<ProductSource> source = const Value.absent(),
                Value<bool> userEdited = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                ref: ref,
                localId: localId,
                gtin: gtin,
                name: name,
                brand: brand,
                photoPath: photoPath,
                photoHash: photoHash,
                imageUrl: imageUrl,
                ingredients: ingredients,
                allergens: allergens,
                quantity: quantity,
                categories: categories,
                manufacturer: manufacturer,
                origin: origin,
                source: source,
                userEdited: userEdited,
                schemaVersion: schemaVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ref,
                required String localId,
                Value<String?> gtin = const Value.absent(),
                required String name,
                Value<String?> brand = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoHash = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> ingredients = const Value.absent(),
                Value<String?> allergens = const Value.absent(),
                Value<String?> quantity = const Value.absent(),
                Value<String?> categories = const Value.absent(),
                Value<String?> manufacturer = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                required ProductSource source,
                Value<bool> userEdited = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                ref: ref,
                localId: localId,
                gtin: gtin,
                name: name,
                brand: brand,
                photoPath: photoPath,
                photoHash: photoHash,
                imageUrl: imageUrl,
                ingredients: ingredients,
                allergens: allergens,
                quantity: quantity,
                categories: categories,
                manufacturer: manufacturer,
                origin: origin,
                source: source,
                userEdited: userEdited,
                schemaVersion: schemaVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductsTable, ProductRow>(table),
                  $$ProductsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                productOriginsRefs = false,
                verdictsRefs = false,
                productCodesRefs = false,
                tryItemsRefs = false,
                shoppingListItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (productOriginsRefs) db.productOrigins,
                    if (verdictsRefs) db.verdicts,
                    if (productCodesRefs) db.productCodes,
                    if (tryItemsRefs) db.tryItems,
                    if (shoppingListItemsRefs) db.shoppingListItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (productOriginsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductRow,
                          $ProductsTable,
                          ProductOriginRow,
                          $ProductOriginsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._productOriginsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productOriginsRefs,
                          currentColumn: 'ref',
                          referencedColumn: 'product_ref',
                          typedResults: items,
                        ),
                      if (verdictsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductRow,
                          $ProductsTable,
                          VerdictRow,
                          $VerdictsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._verdictsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).verdictsRefs,
                          currentColumn: 'ref',
                          referencedColumn: 'product_ref',
                          typedResults: items,
                        ),
                      if (productCodesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductRow,
                          $ProductsTable,
                          CodeRow,
                          $ProductCodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._productCodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productCodesRefs,
                          currentColumn: 'ref',
                          referencedColumn: 'product_ref',
                          typedResults: items,
                        ),
                      if (tryItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductRow,
                          $ProductsTable,
                          TryRow,
                          $TryItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._tryItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).tryItemsRefs,
                          currentColumn: 'ref',
                          referencedColumn: 'product_ref',
                          typedResults: items,
                        ),
                      if (shoppingListItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductRow,
                          $ProductsTable,
                          ShoppingItemRow,
                          $ShoppingListItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._shoppingListItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).shoppingListItemsRefs,
                          currentColumn: 'ref',
                          referencedColumn: 'product_ref',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      ProductRow,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (ProductRow, $$ProductsTableReferences),
      ProductRow,
      PrefetchHooks Function({
        bool productOriginsRefs,
        bool verdictsRefs,
        bool productCodesRefs,
        bool tryItemsRefs,
        bool shoppingListItemsRefs,
      })
    >;
typedef $$ProductOriginsTableCreateCompanionBuilder =
    ProductOriginsCompanion Function({
      required String productRef,
      required Space space,
      Value<String> groupId,
      Value<int> rowid,
    });
typedef $$ProductOriginsTableUpdateCompanionBuilder =
    ProductOriginsCompanion Function({
      Value<String> productRef,
      Value<Space> space,
      Value<String> groupId,
      Value<int> rowid,
    });

final class $$ProductOriginsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ProductOriginsTable, ProductOriginRow> {
  $$ProductOriginsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productRefTable(_$AppDatabase db) =>
      db.products.createAlias('product_origins__product_ref__products__ref');

  $$ProductsTableProcessedTableManager get productRef {
    final $_column = $_itemColumn<String>('product_ref')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.ref.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productRefTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductOriginsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductOriginsTable> {
  $$ProductOriginsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Space, Space, String> get space =>
      $composableBuilder(
        column: $table.space,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productRef {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductOriginsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductOriginsTable> {
  $$ProductOriginsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get space => $composableBuilder(
    column: $table.space,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productRef {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductOriginsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductOriginsTable> {
  $$ProductOriginsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Space, String> get space =>
      $composableBuilder(column: $table.space, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productRef {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductOriginsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductOriginsTable,
          ProductOriginRow,
          $$ProductOriginsTableFilterComposer,
          $$ProductOriginsTableOrderingComposer,
          $$ProductOriginsTableAnnotationComposer,
          $$ProductOriginsTableCreateCompanionBuilder,
          $$ProductOriginsTableUpdateCompanionBuilder,
          (ProductOriginRow, $$ProductOriginsTableReferences),
          ProductOriginRow,
          PrefetchHooks Function({bool productRef})
        > {
  $$ProductOriginsTableTableManager(
    _$AppDatabase db,
    $ProductOriginsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductOriginsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductOriginsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductOriginsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> productRef = const Value.absent(),
                Value<Space> space = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductOriginsCompanion(
                productRef: productRef,
                space: space,
                groupId: groupId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String productRef,
                required Space space,
                Value<String> groupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductOriginsCompanion.insert(
                productRef: productRef,
                space: space,
                groupId: groupId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductOriginsTable, ProductOriginRow>(table),
                  $$ProductOriginsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productRef = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productRef) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productRef,
                        referencedTable: $$ProductOriginsTableReferences
                            ._productRefTable(db),
                        referencedColumn: $$ProductOriginsTableReferences
                            ._productRefTable(db)
                            .ref,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProductOriginsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductOriginsTable,
      ProductOriginRow,
      $$ProductOriginsTableFilterComposer,
      $$ProductOriginsTableOrderingComposer,
      $$ProductOriginsTableAnnotationComposer,
      $$ProductOriginsTableCreateCompanionBuilder,
      $$ProductOriginsTableUpdateCompanionBuilder,
      (ProductOriginRow, $$ProductOriginsTableReferences),
      ProductOriginRow,
      PrefetchHooks Function({bool productRef})
    >;
typedef $$VerdictsTableCreateCompanionBuilder = VerdictsCompanion Function({
  required String authorId,
  required String productRef,
  required Space space,
  Value<String> groupId,
  required VerdictValue value,
  Value<int?> stars,
  Value<String?> note,
  required DateTime updatedAt,
  required int version,
  Value<bool> deleted,
  Value<int> schemaVersion,
  Value<int> rowid,
});
typedef $$VerdictsTableUpdateCompanionBuilder = VerdictsCompanion Function({
  Value<String> authorId,
  Value<String> productRef,
  Value<Space> space,
  Value<String> groupId,
  Value<VerdictValue> value,
  Value<int?> stars,
  Value<String?> note,
  Value<DateTime> updatedAt,
  Value<int> version,
  Value<bool> deleted,
  Value<int> schemaVersion,
  Value<int> rowid,
});

final class $$VerdictsTableReferences
    extends BaseReferences<_$AppDatabase, $VerdictsTable, VerdictRow> {
  $$VerdictsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProductsTable _productRefTable(_$AppDatabase db) =>
      db.products.createAlias('verdicts__product_ref__products__ref');

  $$ProductsTableProcessedTableManager get productRef {
    final $_column = $_itemColumn<String>('product_ref')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.ref.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productRefTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VerdictsTableFilterComposer
    extends Composer<_$AppDatabase, $VerdictsTable> {
  $$VerdictsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Space, Space, String> get space =>
      $composableBuilder(
        column: $table.space,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<VerdictValue, VerdictValue, String>
  get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productRef {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VerdictsTableOrderingComposer
    extends Composer<_$AppDatabase, $VerdictsTable> {
  $$VerdictsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get space => $composableBuilder(
    column: $table.space,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productRef {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VerdictsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VerdictsTable> {
  $$VerdictsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Space, String> get space =>
      $composableBuilder(column: $table.space, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<VerdictValue, String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get stars =>
      $composableBuilder(column: $table.stars, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  $$ProductsTableAnnotationComposer get productRef {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VerdictsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VerdictsTable,
          VerdictRow,
          $$VerdictsTableFilterComposer,
          $$VerdictsTableOrderingComposer,
          $$VerdictsTableAnnotationComposer,
          $$VerdictsTableCreateCompanionBuilder,
          $$VerdictsTableUpdateCompanionBuilder,
          (VerdictRow, $$VerdictsTableReferences),
          VerdictRow,
          PrefetchHooks Function({bool productRef})
        > {
  $$VerdictsTableTableManager(_$AppDatabase db, $VerdictsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VerdictsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VerdictsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VerdictsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> authorId = const Value.absent(),
                Value<String> productRef = const Value.absent(),
                Value<Space> space = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<VerdictValue> value = const Value.absent(),
                Value<int?> stars = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VerdictsCompanion(
                authorId: authorId,
                productRef: productRef,
                space: space,
                groupId: groupId,
                value: value,
                stars: stars,
                note: note,
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String authorId,
                required String productRef,
                required Space space,
                Value<String> groupId = const Value.absent(),
                required VerdictValue value,
                Value<int?> stars = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime updatedAt,
                required int version,
                Value<bool> deleted = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VerdictsCompanion.insert(
                authorId: authorId,
                productRef: productRef,
                space: space,
                groupId: groupId,
                value: value,
                stars: stars,
                note: note,
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VerdictsTable, VerdictRow>(table),
                  $$VerdictsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productRef = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productRef) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productRef,
                        referencedTable: $$VerdictsTableReferences
                            ._productRefTable(db),
                        referencedColumn: $$VerdictsTableReferences
                            ._productRefTable(db)
                            .ref,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$VerdictsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VerdictsTable,
      VerdictRow,
      $$VerdictsTableFilterComposer,
      $$VerdictsTableOrderingComposer,
      $$VerdictsTableAnnotationComposer,
      $$VerdictsTableCreateCompanionBuilder,
      $$VerdictsTableUpdateCompanionBuilder,
      (VerdictRow, $$VerdictsTableReferences),
      VerdictRow,
      PrefetchHooks Function({bool productRef})
    >;
typedef $$ProductCodesTableCreateCompanionBuilder =
    ProductCodesCompanion Function({
      required String code,
      required String productRef,
      required CodeKind kind,
      required DateTime createdAt,
      Value<int> schemaVersion,
      Value<int> rowid,
    });
typedef $$ProductCodesTableUpdateCompanionBuilder =
    ProductCodesCompanion Function({
      Value<String> code,
      Value<String> productRef,
      Value<CodeKind> kind,
      Value<DateTime> createdAt,
      Value<int> schemaVersion,
      Value<int> rowid,
    });

final class $$ProductCodesTableReferences
    extends BaseReferences<_$AppDatabase, $ProductCodesTable, CodeRow> {
  $$ProductCodesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProductsTable _productRefTable(_$AppDatabase db) =>
      db.products.createAlias('product_codes__product_ref__products__ref');

  $$ProductsTableProcessedTableManager get productRef {
    final $_column = $_itemColumn<String>('product_ref')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.ref.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productRefTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductCodesTableFilterComposer
    extends Composer<_$AppDatabase, $ProductCodesTable> {
  $$ProductCodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CodeKind, CodeKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productRef {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductCodesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductCodesTable> {
  $$ProductCodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productRef {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductCodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductCodesTable> {
  $$ProductCodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CodeKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  $$ProductsTableAnnotationComposer get productRef {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductCodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductCodesTable,
          CodeRow,
          $$ProductCodesTableFilterComposer,
          $$ProductCodesTableOrderingComposer,
          $$ProductCodesTableAnnotationComposer,
          $$ProductCodesTableCreateCompanionBuilder,
          $$ProductCodesTableUpdateCompanionBuilder,
          (CodeRow, $$ProductCodesTableReferences),
          CodeRow,
          PrefetchHooks Function({bool productRef})
        > {
  $$ProductCodesTableTableManager(_$AppDatabase db, $ProductCodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductCodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductCodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductCodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<String> productRef = const Value.absent(),
                Value<CodeKind> kind = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductCodesCompanion(
                code: code,
                productRef: productRef,
                kind: kind,
                createdAt: createdAt,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required String productRef,
                required CodeKind kind,
                required DateTime createdAt,
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductCodesCompanion.insert(
                code: code,
                productRef: productRef,
                kind: kind,
                createdAt: createdAt,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductCodesTable, CodeRow>(table),
                  $$ProductCodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productRef = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productRef) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productRef,
                        referencedTable: $$ProductCodesTableReferences
                            ._productRefTable(db),
                        referencedColumn: $$ProductCodesTableReferences
                            ._productRefTable(db)
                            .ref,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProductCodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductCodesTable,
      CodeRow,
      $$ProductCodesTableFilterComposer,
      $$ProductCodesTableOrderingComposer,
      $$ProductCodesTableAnnotationComposer,
      $$ProductCodesTableCreateCompanionBuilder,
      $$ProductCodesTableUpdateCompanionBuilder,
      (CodeRow, $$ProductCodesTableReferences),
      CodeRow,
      PrefetchHooks Function({bool productRef})
    >;
typedef $$TryItemsTableCreateCompanionBuilder = TryItemsCompanion Function({
  required String productRef,
  required DateTime addedAt,
  required TryStatus status,
  Value<int> rowid,
});
typedef $$TryItemsTableUpdateCompanionBuilder = TryItemsCompanion Function({
  Value<String> productRef,
  Value<DateTime> addedAt,
  Value<TryStatus> status,
  Value<int> rowid,
});

final class $$TryItemsTableReferences
    extends BaseReferences<_$AppDatabase, $TryItemsTable, TryRow> {
  $$TryItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProductsTable _productRefTable(_$AppDatabase db) =>
      db.products.createAlias('try_items__product_ref__products__ref');

  $$ProductsTableProcessedTableManager get productRef {
    final $_column = $_itemColumn<String>('product_ref')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.ref.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productRefTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TryItemsTableFilterComposer
    extends Composer<_$AppDatabase, $TryItemsTable> {
  $$TryItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TryStatus, TryStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ProductsTableFilterComposer get productRef {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TryItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $TryItemsTable> {
  $$TryItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productRef {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TryItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TryItemsTable> {
  $$TryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TryStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productRef {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TryItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TryItemsTable,
          TryRow,
          $$TryItemsTableFilterComposer,
          $$TryItemsTableOrderingComposer,
          $$TryItemsTableAnnotationComposer,
          $$TryItemsTableCreateCompanionBuilder,
          $$TryItemsTableUpdateCompanionBuilder,
          (TryRow, $$TryItemsTableReferences),
          TryRow,
          PrefetchHooks Function({bool productRef})
        > {
  $$TryItemsTableTableManager(_$AppDatabase db, $TryItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TryItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> productRef = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<TryStatus> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TryItemsCompanion(
                productRef: productRef,
                addedAt: addedAt,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String productRef,
                required DateTime addedAt,
                required TryStatus status,
                Value<int> rowid = const Value.absent(),
              }) => TryItemsCompanion.insert(
                productRef: productRef,
                addedAt: addedAt,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TryItemsTable, TryRow>(table),
                  $$TryItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productRef = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productRef) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productRef,
                        referencedTable: $$TryItemsTableReferences
                            ._productRefTable(db),
                        referencedColumn: $$TryItemsTableReferences
                            ._productRefTable(db)
                            .ref,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TryItemsTable,
      TryRow,
      $$TryItemsTableFilterComposer,
      $$TryItemsTableOrderingComposer,
      $$TryItemsTableAnnotationComposer,
      $$TryItemsTableCreateCompanionBuilder,
      $$TryItemsTableUpdateCompanionBuilder,
      (TryRow, $$TryItemsTableReferences),
      TryRow,
      PrefetchHooks Function({bool productRef})
    >;
typedef $$KnownAuthorsTableCreateCompanionBuilder =
    KnownAuthorsCompanion Function({
      required String id,
      required String name,
      Value<String> emoji,
      Value<String?> avatar,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$KnownAuthorsTableUpdateCompanionBuilder =
    KnownAuthorsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> emoji,
      Value<String?> avatar,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$KnownAuthorsTableFilterComposer
    extends Composer<_$AppDatabase, $KnownAuthorsTable> {
  $$KnownAuthorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KnownAuthorsTableOrderingComposer
    extends Composer<_$AppDatabase, $KnownAuthorsTable> {
  $$KnownAuthorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KnownAuthorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KnownAuthorsTable> {
  $$KnownAuthorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$KnownAuthorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KnownAuthorsTable,
          AuthorRow,
          $$KnownAuthorsTableFilterComposer,
          $$KnownAuthorsTableOrderingComposer,
          $$KnownAuthorsTableAnnotationComposer,
          $$KnownAuthorsTableCreateCompanionBuilder,
          $$KnownAuthorsTableUpdateCompanionBuilder,
          (
            AuthorRow,
            BaseReferences<_$AppDatabase, $KnownAuthorsTable, AuthorRow>,
          ),
          AuthorRow,
          PrefetchHooks Function()
        > {
  $$KnownAuthorsTableTableManager(_$AppDatabase db, $KnownAuthorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KnownAuthorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KnownAuthorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KnownAuthorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KnownAuthorsCompanion(
                id: id,
                name: name,
                emoji: emoji,
                avatar: avatar,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> emoji = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => KnownAuthorsCompanion.insert(
                id: id,
                name: name,
                emoji: emoji,
                avatar: avatar,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KnownAuthorsTable, AuthorRow>(table),
                  BaseReferences<_$AppDatabase, $KnownAuthorsTable, AuthorRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KnownAuthorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KnownAuthorsTable,
      AuthorRow,
      $$KnownAuthorsTableFilterComposer,
      $$KnownAuthorsTableOrderingComposer,
      $$KnownAuthorsTableAnnotationComposer,
      $$KnownAuthorsTableCreateCompanionBuilder,
      $$KnownAuthorsTableUpdateCompanionBuilder,
      (AuthorRow, BaseReferences<_$AppDatabase, $KnownAuthorsTable, AuthorRow>),
      AuthorRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$GroupFreshnessTableCreateCompanionBuilder =
    GroupFreshnessCompanion Function({
      required String groupId,
      required String authorId,
      required DateTime lastReceivedAt,
      Value<int> rowid,
    });
typedef $$GroupFreshnessTableUpdateCompanionBuilder =
    GroupFreshnessCompanion Function({
      Value<String> groupId,
      Value<String> authorId,
      Value<DateTime> lastReceivedAt,
      Value<int> rowid,
    });

class $$GroupFreshnessTableFilterComposer
    extends Composer<_$AppDatabase, $GroupFreshnessTable> {
  $$GroupFreshnessTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReceivedAt => $composableBuilder(
    column: $table.lastReceivedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GroupFreshnessTableOrderingComposer
    extends Composer<_$AppDatabase, $GroupFreshnessTable> {
  $$GroupFreshnessTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReceivedAt => $composableBuilder(
    column: $table.lastReceivedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GroupFreshnessTableAnnotationComposer
    extends Composer<_$AppDatabase, $GroupFreshnessTable> {
  $$GroupFreshnessTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReceivedAt => $composableBuilder(
    column: $table.lastReceivedAt,
    builder: (column) => column,
  );
}

class $$GroupFreshnessTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GroupFreshnessTable,
          GroupFreshnessRow,
          $$GroupFreshnessTableFilterComposer,
          $$GroupFreshnessTableOrderingComposer,
          $$GroupFreshnessTableAnnotationComposer,
          $$GroupFreshnessTableCreateCompanionBuilder,
          $$GroupFreshnessTableUpdateCompanionBuilder,
          (
            GroupFreshnessRow,
            BaseReferences<
              _$AppDatabase,
              $GroupFreshnessTable,
              GroupFreshnessRow
            >,
          ),
          GroupFreshnessRow,
          PrefetchHooks Function()
        > {
  $$GroupFreshnessTableTableManager(
    _$AppDatabase db,
    $GroupFreshnessTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GroupFreshnessTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GroupFreshnessTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GroupFreshnessTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> groupId = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<DateTime> lastReceivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GroupFreshnessCompanion(
                groupId: groupId,
                authorId: authorId,
                lastReceivedAt: lastReceivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String groupId,
                required String authorId,
                required DateTime lastReceivedAt,
                Value<int> rowid = const Value.absent(),
              }) => GroupFreshnessCompanion.insert(
                groupId: groupId,
                authorId: authorId,
                lastReceivedAt: lastReceivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GroupFreshnessTable, GroupFreshnessRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GroupFreshnessTable,
                    GroupFreshnessRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GroupFreshnessTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GroupFreshnessTable,
      GroupFreshnessRow,
      $$GroupFreshnessTableFilterComposer,
      $$GroupFreshnessTableOrderingComposer,
      $$GroupFreshnessTableAnnotationComposer,
      $$GroupFreshnessTableCreateCompanionBuilder,
      $$GroupFreshnessTableUpdateCompanionBuilder,
      (
        GroupFreshnessRow,
        BaseReferences<_$AppDatabase, $GroupFreshnessTable, GroupFreshnessRow>,
      ),
      GroupFreshnessRow,
      PrefetchHooks Function()
    >;
typedef $$ShoppingListsTableCreateCompanionBuilder =
    ShoppingListsCompanion Function({
      required String id,
      required String name,
      required Space space,
      Value<String> groupId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> version,
      Value<bool> deleted,
      Value<int> schemaVersion,
      Value<int> rowid,
    });
typedef $$ShoppingListsTableUpdateCompanionBuilder =
    ShoppingListsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<Space> space,
      Value<String> groupId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> version,
      Value<bool> deleted,
      Value<int> schemaVersion,
      Value<int> rowid,
    });

final class $$ShoppingListsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ShoppingListsTable, ShoppingListRow> {
  $$ShoppingListsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ShoppingListItemsTable, List<ShoppingItemRow>>
  _shoppingListItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shoppingListItems,
        aliasName: 'shopping_lists__id__shopping_list_items__list_id',
      );

  $$ShoppingListItemsTableProcessedTableManager get shoppingListItemsRefs {
    final manager = $$ShoppingListItemsTableTableManager(
      $_db,
      $_db.shoppingListItems,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _shoppingListItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ShoppingListsTableFilterComposer
    extends Composer<_$AppDatabase, $ShoppingListsTable> {
  $$ShoppingListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Space, Space, String> get space =>
      $composableBuilder(
        column: $table.space,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> shoppingListItemsRefs(
    Expression<bool> Function($$ShoppingListItemsTableFilterComposer f) f,
  ) {
    final $$ShoppingListItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shoppingListItems,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListItemsTableFilterComposer(
            $db: $db,
            $table: $db.shoppingListItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShoppingListsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShoppingListsTable> {
  $$ShoppingListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get space => $composableBuilder(
    column: $table.space,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShoppingListsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShoppingListsTable> {
  $$ShoppingListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Space, String> get space =>
      $composableBuilder(column: $table.space, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  Expression<T> shoppingListItemsRefs<T extends Object>(
    Expression<T> Function($$ShoppingListItemsTableAnnotationComposer a) f,
  ) {
    final $$ShoppingListItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shoppingListItems,
          getReferencedColumn: (t) => t.listId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShoppingListItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.shoppingListItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ShoppingListsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShoppingListsTable,
          ShoppingListRow,
          $$ShoppingListsTableFilterComposer,
          $$ShoppingListsTableOrderingComposer,
          $$ShoppingListsTableAnnotationComposer,
          $$ShoppingListsTableCreateCompanionBuilder,
          $$ShoppingListsTableUpdateCompanionBuilder,
          (ShoppingListRow, $$ShoppingListsTableReferences),
          ShoppingListRow,
          PrefetchHooks Function({bool shoppingListItemsRefs})
        > {
  $$ShoppingListsTableTableManager(_$AppDatabase db, $ShoppingListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShoppingListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShoppingListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShoppingListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Space> space = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShoppingListsCompanion(
                id: id,
                name: name,
                space: space,
                groupId: groupId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required Space space,
                Value<String> groupId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShoppingListsCompanion.insert(
                id: id,
                name: name,
                space: space,
                groupId: groupId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShoppingListsTable, ShoppingListRow>(table),
                  $$ShoppingListsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shoppingListItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (shoppingListItemsRefs) db.shoppingListItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shoppingListItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      ShoppingListRow,
                      $ShoppingListsTable,
                      ShoppingItemRow,
                      $ShoppingListItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ShoppingListsTableReferences
                          ._shoppingListItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ShoppingListsTableReferences(
                            db,
                            table,
                            p0,
                          ).shoppingListItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'list_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ShoppingListsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShoppingListsTable,
      ShoppingListRow,
      $$ShoppingListsTableFilterComposer,
      $$ShoppingListsTableOrderingComposer,
      $$ShoppingListsTableAnnotationComposer,
      $$ShoppingListsTableCreateCompanionBuilder,
      $$ShoppingListsTableUpdateCompanionBuilder,
      (ShoppingListRow, $$ShoppingListsTableReferences),
      ShoppingListRow,
      PrefetchHooks Function({bool shoppingListItemsRefs})
    >;
typedef $$ShoppingListItemsTableCreateCompanionBuilder =
    ShoppingListItemsCompanion Function({
      required String id,
      required String listId,
      required String productRef,
      Value<int> qtyNeeded,
      Value<String?> unit,
      Value<String?> assigneeId,
      Value<String?> note,
      Value<int> sortOrder,
      Value<int> takenQty,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> version,
      Value<bool> deleted,
      Value<int> schemaVersion,
      Value<int> rowid,
    });
typedef $$ShoppingListItemsTableUpdateCompanionBuilder =
    ShoppingListItemsCompanion Function({
      Value<String> id,
      Value<String> listId,
      Value<String> productRef,
      Value<int> qtyNeeded,
      Value<String?> unit,
      Value<String?> assigneeId,
      Value<String?> note,
      Value<int> sortOrder,
      Value<int> takenQty,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> version,
      Value<bool> deleted,
      Value<int> schemaVersion,
      Value<int> rowid,
    });

final class $$ShoppingListItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ShoppingListItemsTable,
          ShoppingItemRow
        > {
  $$ShoppingListItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ShoppingListsTable _listIdTable(_$AppDatabase db) => db.shoppingLists
      .createAlias('shopping_list_items__list_id__shopping_lists__id');

  $$ShoppingListsTableProcessedTableManager get listId {
    final $_column = $_itemColumn<String>('list_id')!;

    final manager = $$ShoppingListsTableTableManager(
      $_db,
      $_db.shoppingLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductsTable _productRefTable(_$AppDatabase db) => db.products
      .createAlias('shopping_list_items__product_ref__products__ref');

  $$ProductsTableProcessedTableManager get productRef {
    final $_column = $_itemColumn<String>('product_ref')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.ref.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productRefTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ShoppingListItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ShoppingListItemsTable> {
  $$ShoppingListItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qtyNeeded => $composableBuilder(
    column: $table.qtyNeeded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get takenQty => $composableBuilder(
    column: $table.takenQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$ShoppingListsTableFilterComposer get listId {
    final $$ShoppingListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.shoppingLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListsTableFilterComposer(
            $db: $db,
            $table: $db.shoppingLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableFilterComposer get productRef {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingListItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShoppingListItemsTable> {
  $$ShoppingListItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qtyNeeded => $composableBuilder(
    column: $table.qtyNeeded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get takenQty => $composableBuilder(
    column: $table.takenQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShoppingListsTableOrderingComposer get listId {
    final $$ShoppingListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.shoppingLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListsTableOrderingComposer(
            $db: $db,
            $table: $db.shoppingLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableOrderingComposer get productRef {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingListItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShoppingListItemsTable> {
  $$ShoppingListItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get qtyNeeded =>
      $composableBuilder(column: $table.qtyNeeded, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get takenQty =>
      $composableBuilder(column: $table.takenQty, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  $$ShoppingListsTableAnnotationComposer get listId {
    final $$ShoppingListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.shoppingLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShoppingListsTableAnnotationComposer(
            $db: $db,
            $table: $db.shoppingLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableAnnotationComposer get productRef {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productRef,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.ref,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShoppingListItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShoppingListItemsTable,
          ShoppingItemRow,
          $$ShoppingListItemsTableFilterComposer,
          $$ShoppingListItemsTableOrderingComposer,
          $$ShoppingListItemsTableAnnotationComposer,
          $$ShoppingListItemsTableCreateCompanionBuilder,
          $$ShoppingListItemsTableUpdateCompanionBuilder,
          (ShoppingItemRow, $$ShoppingListItemsTableReferences),
          ShoppingItemRow,
          PrefetchHooks Function({bool listId, bool productRef})
        > {
  $$ShoppingListItemsTableTableManager(
    _$AppDatabase db,
    $ShoppingListItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShoppingListItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShoppingListItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShoppingListItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> listId = const Value.absent(),
                Value<String> productRef = const Value.absent(),
                Value<int> qtyNeeded = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> assigneeId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> takenQty = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShoppingListItemsCompanion(
                id: id,
                listId: listId,
                productRef: productRef,
                qtyNeeded: qtyNeeded,
                unit: unit,
                assigneeId: assigneeId,
                note: note,
                sortOrder: sortOrder,
                takenQty: takenQty,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String listId,
                required String productRef,
                Value<int> qtyNeeded = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> assigneeId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> takenQty = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> version = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShoppingListItemsCompanion.insert(
                id: id,
                listId: listId,
                productRef: productRef,
                qtyNeeded: qtyNeeded,
                unit: unit,
                assigneeId: assigneeId,
                note: note,
                sortOrder: sortOrder,
                takenQty: takenQty,
                createdAt: createdAt,
                updatedAt: updatedAt,
                version: version,
                deleted: deleted,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShoppingListItemsTable, ShoppingItemRow>(table),
                  $$ShoppingListItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listId = false, productRef = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (listId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.listId,
                        referencedTable: $$ShoppingListItemsTableReferences
                            ._listIdTable(db),
                        referencedColumn: $$ShoppingListItemsTableReferences
                            ._listIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (productRef) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productRef,
                        referencedTable: $$ShoppingListItemsTableReferences
                            ._productRefTable(db),
                        referencedColumn: $$ShoppingListItemsTableReferences
                            ._productRefTable(db)
                            .ref,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ShoppingListItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShoppingListItemsTable,
      ShoppingItemRow,
      $$ShoppingListItemsTableFilterComposer,
      $$ShoppingListItemsTableOrderingComposer,
      $$ShoppingListItemsTableAnnotationComposer,
      $$ShoppingListItemsTableCreateCompanionBuilder,
      $$ShoppingListItemsTableUpdateCompanionBuilder,
      (ShoppingItemRow, $$ShoppingListItemsTableReferences),
      ShoppingItemRow,
      PrefetchHooks Function({bool listId, bool productRef})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$ProductOriginsTableTableManager get productOrigins =>
      $$ProductOriginsTableTableManager(_db, _db.productOrigins);
  $$VerdictsTableTableManager get verdicts =>
      $$VerdictsTableTableManager(_db, _db.verdicts);
  $$ProductCodesTableTableManager get productCodes =>
      $$ProductCodesTableTableManager(_db, _db.productCodes);
  $$TryItemsTableTableManager get tryItems =>
      $$TryItemsTableTableManager(_db, _db.tryItems);
  $$KnownAuthorsTableTableManager get knownAuthors =>
      $$KnownAuthorsTableTableManager(_db, _db.knownAuthors);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$GroupFreshnessTableTableManager get groupFreshness =>
      $$GroupFreshnessTableTableManager(_db, _db.groupFreshness);
  $$ShoppingListsTableTableManager get shoppingLists =>
      $$ShoppingListsTableTableManager(_db, _db.shoppingLists);
  $$ShoppingListItemsTableTableManager get shoppingListItems =>
      $$ShoppingListItemsTableTableManager(_db, _db.shoppingListItems);
}
