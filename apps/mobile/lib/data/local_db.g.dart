// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_db.dart';

// ignore_for_file: type=lint
class $LocalSettingsTable extends LocalSettings
    with TableInfo<$LocalSettingsTable, LocalSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'local_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSetting> instance, {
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
  LocalSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSetting(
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
  $LocalSettingsTable createAlias(String alias) {
    return $LocalSettingsTable(attachedDatabase, alias);
  }
}

class LocalSetting extends DataClass implements Insertable<LocalSetting> {
  final String key;
  final String value;
  const LocalSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  LocalSettingsCompanion toCompanion(bool nullToAbsent) {
    return LocalSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory LocalSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSetting(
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

  LocalSetting copyWith({String? key, String? value}) =>
      LocalSetting(key: key ?? this.key, value: value ?? this.value);
  LocalSetting copyWithCompanion(LocalSettingsCompanion data) {
    return LocalSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSetting(')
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
      (other is LocalSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class LocalSettingsCompanion extends UpdateCompanion<LocalSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const LocalSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<LocalSetting> custom({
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

  LocalSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return LocalSettingsCompanion(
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
    return (StringBuffer('LocalSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CatchDraftsTable extends CatchDrafts
    with TableInfo<$CatchDraftsTable, CatchDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatchDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _speciesIdMeta = const VerificationMeta(
    'speciesId',
  );
  @override
  late final GeneratedColumn<String> speciesId = GeneratedColumn<String>(
    'species_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _spotIdMeta = const VerificationMeta('spotId');
  @override
  late final GeneratedColumn<String> spotId = GeneratedColumn<String>(
    'spot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _caughtAtMeta = const VerificationMeta(
    'caughtAt',
  );
  @override
  late final GeneratedColumn<DateTime> caughtAt = GeneratedColumn<DateTime>(
    'caught_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lengthCmMeta = const VerificationMeta(
    'lengthCm',
  );
  @override
  late final GeneratedColumn<double> lengthCm = GeneratedColumn<double>(
    'length_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baitMeta = const VerificationMeta('bait');
  @override
  late final GeneratedColumn<String> bait = GeneratedColumn<String>(
    'bait',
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
  static const VerificationMeta _releasedMeta = const VerificationMeta(
    'released',
  );
  @override
  late final GeneratedColumn<bool> released = GeneratedColumn<bool>(
    'released',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("released" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _hasPhotoMeta = const VerificationMeta(
    'hasPhoto',
  );
  @override
  late final GeneratedColumn<bool> hasPhoto = GeneratedColumn<bool>(
    'has_photo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_photo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    speciesId,
    spotId,
    caughtAt,
    weightKg,
    lengthCm,
    bait,
    note,
    released,
    isPrivate,
    hasPhoto,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catch_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatchDraft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('species_id')) {
      context.handle(
        _speciesIdMeta,
        speciesId.isAcceptableOrUnknown(data['species_id']!, _speciesIdMeta),
      );
    }
    if (data.containsKey('spot_id')) {
      context.handle(
        _spotIdMeta,
        spotId.isAcceptableOrUnknown(data['spot_id']!, _spotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spotIdMeta);
    }
    if (data.containsKey('caught_at')) {
      context.handle(
        _caughtAtMeta,
        caughtAt.isAcceptableOrUnknown(data['caught_at']!, _caughtAtMeta),
      );
    } else if (isInserting) {
      context.missing(_caughtAtMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('length_cm')) {
      context.handle(
        _lengthCmMeta,
        lengthCm.isAcceptableOrUnknown(data['length_cm']!, _lengthCmMeta),
      );
    }
    if (data.containsKey('bait')) {
      context.handle(
        _baitMeta,
        bait.isAcceptableOrUnknown(data['bait']!, _baitMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('released')) {
      context.handle(
        _releasedMeta,
        released.isAcceptableOrUnknown(data['released']!, _releasedMeta),
      );
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
      );
    }
    if (data.containsKey('has_photo')) {
      context.handle(
        _hasPhotoMeta,
        hasPhoto.isAcceptableOrUnknown(data['has_photo']!, _hasPhotoMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CatchDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatchDraft(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      speciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species_id'],
      ),
      spotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spot_id'],
      )!,
      caughtAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}caught_at'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      lengthCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}length_cm'],
      ),
      bait: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bait'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      released: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}released'],
      )!,
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      hasPhoto: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_photo'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CatchDraftsTable createAlias(String alias) {
    return $CatchDraftsTable(attachedDatabase, alias);
  }
}

class CatchDraft extends DataClass implements Insertable<CatchDraft> {
  final int id;

  /// Null when the angler does not know the species.
  final String? speciesId;
  final String spotId;
  final DateTime caughtAt;
  final double? weightKg;
  final double? lengthCm;
  final String? bait;
  final String? note;
  final bool released;
  final bool isPrivate;
  final bool hasPhoto;
  final DateTime createdAt;
  const CatchDraft({
    required this.id,
    this.speciesId,
    required this.spotId,
    required this.caughtAt,
    this.weightKg,
    this.lengthCm,
    this.bait,
    this.note,
    required this.released,
    required this.isPrivate,
    required this.hasPhoto,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || speciesId != null) {
      map['species_id'] = Variable<String>(speciesId);
    }
    map['spot_id'] = Variable<String>(spotId);
    map['caught_at'] = Variable<DateTime>(caughtAt);
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || lengthCm != null) {
      map['length_cm'] = Variable<double>(lengthCm);
    }
    if (!nullToAbsent || bait != null) {
      map['bait'] = Variable<String>(bait);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['released'] = Variable<bool>(released);
    map['is_private'] = Variable<bool>(isPrivate);
    map['has_photo'] = Variable<bool>(hasPhoto);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CatchDraftsCompanion toCompanion(bool nullToAbsent) {
    return CatchDraftsCompanion(
      id: Value(id),
      speciesId: speciesId == null && nullToAbsent
          ? const Value.absent()
          : Value(speciesId),
      spotId: Value(spotId),
      caughtAt: Value(caughtAt),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      lengthCm: lengthCm == null && nullToAbsent
          ? const Value.absent()
          : Value(lengthCm),
      bait: bait == null && nullToAbsent ? const Value.absent() : Value(bait),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      released: Value(released),
      isPrivate: Value(isPrivate),
      hasPhoto: Value(hasPhoto),
      createdAt: Value(createdAt),
    );
  }

  factory CatchDraft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatchDraft(
      id: serializer.fromJson<int>(json['id']),
      speciesId: serializer.fromJson<String?>(json['speciesId']),
      spotId: serializer.fromJson<String>(json['spotId']),
      caughtAt: serializer.fromJson<DateTime>(json['caughtAt']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      lengthCm: serializer.fromJson<double?>(json['lengthCm']),
      bait: serializer.fromJson<String?>(json['bait']),
      note: serializer.fromJson<String?>(json['note']),
      released: serializer.fromJson<bool>(json['released']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      hasPhoto: serializer.fromJson<bool>(json['hasPhoto']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'speciesId': serializer.toJson<String?>(speciesId),
      'spotId': serializer.toJson<String>(spotId),
      'caughtAt': serializer.toJson<DateTime>(caughtAt),
      'weightKg': serializer.toJson<double?>(weightKg),
      'lengthCm': serializer.toJson<double?>(lengthCm),
      'bait': serializer.toJson<String?>(bait),
      'note': serializer.toJson<String?>(note),
      'released': serializer.toJson<bool>(released),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'hasPhoto': serializer.toJson<bool>(hasPhoto),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CatchDraft copyWith({
    int? id,
    Value<String?> speciesId = const Value.absent(),
    String? spotId,
    DateTime? caughtAt,
    Value<double?> weightKg = const Value.absent(),
    Value<double?> lengthCm = const Value.absent(),
    Value<String?> bait = const Value.absent(),
    Value<String?> note = const Value.absent(),
    bool? released,
    bool? isPrivate,
    bool? hasPhoto,
    DateTime? createdAt,
  }) => CatchDraft(
    id: id ?? this.id,
    speciesId: speciesId.present ? speciesId.value : this.speciesId,
    spotId: spotId ?? this.spotId,
    caughtAt: caughtAt ?? this.caughtAt,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    lengthCm: lengthCm.present ? lengthCm.value : this.lengthCm,
    bait: bait.present ? bait.value : this.bait,
    note: note.present ? note.value : this.note,
    released: released ?? this.released,
    isPrivate: isPrivate ?? this.isPrivate,
    hasPhoto: hasPhoto ?? this.hasPhoto,
    createdAt: createdAt ?? this.createdAt,
  );
  CatchDraft copyWithCompanion(CatchDraftsCompanion data) {
    return CatchDraft(
      id: data.id.present ? data.id.value : this.id,
      speciesId: data.speciesId.present ? data.speciesId.value : this.speciesId,
      spotId: data.spotId.present ? data.spotId.value : this.spotId,
      caughtAt: data.caughtAt.present ? data.caughtAt.value : this.caughtAt,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      lengthCm: data.lengthCm.present ? data.lengthCm.value : this.lengthCm,
      bait: data.bait.present ? data.bait.value : this.bait,
      note: data.note.present ? data.note.value : this.note,
      released: data.released.present ? data.released.value : this.released,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      hasPhoto: data.hasPhoto.present ? data.hasPhoto.value : this.hasPhoto,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatchDraft(')
          ..write('id: $id, ')
          ..write('speciesId: $speciesId, ')
          ..write('spotId: $spotId, ')
          ..write('caughtAt: $caughtAt, ')
          ..write('weightKg: $weightKg, ')
          ..write('lengthCm: $lengthCm, ')
          ..write('bait: $bait, ')
          ..write('note: $note, ')
          ..write('released: $released, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('hasPhoto: $hasPhoto, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    speciesId,
    spotId,
    caughtAt,
    weightKg,
    lengthCm,
    bait,
    note,
    released,
    isPrivate,
    hasPhoto,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatchDraft &&
          other.id == this.id &&
          other.speciesId == this.speciesId &&
          other.spotId == this.spotId &&
          other.caughtAt == this.caughtAt &&
          other.weightKg == this.weightKg &&
          other.lengthCm == this.lengthCm &&
          other.bait == this.bait &&
          other.note == this.note &&
          other.released == this.released &&
          other.isPrivate == this.isPrivate &&
          other.hasPhoto == this.hasPhoto &&
          other.createdAt == this.createdAt);
}

class CatchDraftsCompanion extends UpdateCompanion<CatchDraft> {
  final Value<int> id;
  final Value<String?> speciesId;
  final Value<String> spotId;
  final Value<DateTime> caughtAt;
  final Value<double?> weightKg;
  final Value<double?> lengthCm;
  final Value<String?> bait;
  final Value<String?> note;
  final Value<bool> released;
  final Value<bool> isPrivate;
  final Value<bool> hasPhoto;
  final Value<DateTime> createdAt;
  const CatchDraftsCompanion({
    this.id = const Value.absent(),
    this.speciesId = const Value.absent(),
    this.spotId = const Value.absent(),
    this.caughtAt = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.lengthCm = const Value.absent(),
    this.bait = const Value.absent(),
    this.note = const Value.absent(),
    this.released = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.hasPhoto = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CatchDraftsCompanion.insert({
    this.id = const Value.absent(),
    this.speciesId = const Value.absent(),
    required String spotId,
    required DateTime caughtAt,
    this.weightKg = const Value.absent(),
    this.lengthCm = const Value.absent(),
    this.bait = const Value.absent(),
    this.note = const Value.absent(),
    this.released = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.hasPhoto = const Value.absent(),
    required DateTime createdAt,
  }) : spotId = Value(spotId),
       caughtAt = Value(caughtAt),
       createdAt = Value(createdAt);
  static Insertable<CatchDraft> custom({
    Expression<int>? id,
    Expression<String>? speciesId,
    Expression<String>? spotId,
    Expression<DateTime>? caughtAt,
    Expression<double>? weightKg,
    Expression<double>? lengthCm,
    Expression<String>? bait,
    Expression<String>? note,
    Expression<bool>? released,
    Expression<bool>? isPrivate,
    Expression<bool>? hasPhoto,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (speciesId != null) 'species_id': speciesId,
      if (spotId != null) 'spot_id': spotId,
      if (caughtAt != null) 'caught_at': caughtAt,
      if (weightKg != null) 'weight_kg': weightKg,
      if (lengthCm != null) 'length_cm': lengthCm,
      if (bait != null) 'bait': bait,
      if (note != null) 'note': note,
      if (released != null) 'released': released,
      if (isPrivate != null) 'is_private': isPrivate,
      if (hasPhoto != null) 'has_photo': hasPhoto,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CatchDraftsCompanion copyWith({
    Value<int>? id,
    Value<String?>? speciesId,
    Value<String>? spotId,
    Value<DateTime>? caughtAt,
    Value<double?>? weightKg,
    Value<double?>? lengthCm,
    Value<String?>? bait,
    Value<String?>? note,
    Value<bool>? released,
    Value<bool>? isPrivate,
    Value<bool>? hasPhoto,
    Value<DateTime>? createdAt,
  }) {
    return CatchDraftsCompanion(
      id: id ?? this.id,
      speciesId: speciesId ?? this.speciesId,
      spotId: spotId ?? this.spotId,
      caughtAt: caughtAt ?? this.caughtAt,
      weightKg: weightKg ?? this.weightKg,
      lengthCm: lengthCm ?? this.lengthCm,
      bait: bait ?? this.bait,
      note: note ?? this.note,
      released: released ?? this.released,
      isPrivate: isPrivate ?? this.isPrivate,
      hasPhoto: hasPhoto ?? this.hasPhoto,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (speciesId.present) {
      map['species_id'] = Variable<String>(speciesId.value);
    }
    if (spotId.present) {
      map['spot_id'] = Variable<String>(spotId.value);
    }
    if (caughtAt.present) {
      map['caught_at'] = Variable<DateTime>(caughtAt.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (lengthCm.present) {
      map['length_cm'] = Variable<double>(lengthCm.value);
    }
    if (bait.present) {
      map['bait'] = Variable<String>(bait.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (released.present) {
      map['released'] = Variable<bool>(released.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (hasPhoto.present) {
      map['has_photo'] = Variable<bool>(hasPhoto.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatchDraftsCompanion(')
          ..write('id: $id, ')
          ..write('speciesId: $speciesId, ')
          ..write('spotId: $spotId, ')
          ..write('caughtAt: $caughtAt, ')
          ..write('weightKg: $weightKg, ')
          ..write('lengthCm: $lengthCm, ')
          ..write('bait: $bait, ')
          ..write('note: $note, ')
          ..write('released: $released, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('hasPhoto: $hasPhoto, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDb extends GeneratedDatabase {
  _$LocalDb(QueryExecutor e) : super(e);
  $LocalDbManager get managers => $LocalDbManager(this);
  late final $LocalSettingsTable localSettings = $LocalSettingsTable(this);
  late final $CatchDraftsTable catchDrafts = $CatchDraftsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localSettings,
    catchDrafts,
  ];
}

typedef $$LocalSettingsTableCreateCompanionBuilder =
    LocalSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$LocalSettingsTableUpdateCompanionBuilder =
    LocalSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$LocalSettingsTableFilterComposer
    extends Composer<_$LocalDb, $LocalSettingsTable> {
  $$LocalSettingsTableFilterComposer({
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

class $$LocalSettingsTableOrderingComposer
    extends Composer<_$LocalDb, $LocalSettingsTable> {
  $$LocalSettingsTableOrderingComposer({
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

class $$LocalSettingsTableAnnotationComposer
    extends Composer<_$LocalDb, $LocalSettingsTable> {
  $$LocalSettingsTableAnnotationComposer({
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

class $$LocalSettingsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $LocalSettingsTable,
          LocalSetting,
          $$LocalSettingsTableFilterComposer,
          $$LocalSettingsTableOrderingComposer,
          $$LocalSettingsTableAnnotationComposer,
          $$LocalSettingsTableCreateCompanionBuilder,
          $$LocalSettingsTableUpdateCompanionBuilder,
          (
            LocalSetting,
            BaseReferences<_$LocalDb, $LocalSettingsTable, LocalSetting>,
          ),
          LocalSetting,
          PrefetchHooks Function()
        > {
  $$LocalSettingsTableTableManager(_$LocalDb db, $LocalSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LocalSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => LocalSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSettingsTable, LocalSetting>(table),
                  BaseReferences<_$LocalDb, $LocalSettingsTable, LocalSetting>(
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

typedef $$LocalSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $LocalSettingsTable,
      LocalSetting,
      $$LocalSettingsTableFilterComposer,
      $$LocalSettingsTableOrderingComposer,
      $$LocalSettingsTableAnnotationComposer,
      $$LocalSettingsTableCreateCompanionBuilder,
      $$LocalSettingsTableUpdateCompanionBuilder,
      (
        LocalSetting,
        BaseReferences<_$LocalDb, $LocalSettingsTable, LocalSetting>,
      ),
      LocalSetting,
      PrefetchHooks Function()
    >;
typedef $$CatchDraftsTableCreateCompanionBuilder =
    CatchDraftsCompanion Function({
      Value<int> id,
      Value<String?> speciesId,
      required String spotId,
      required DateTime caughtAt,
      Value<double?> weightKg,
      Value<double?> lengthCm,
      Value<String?> bait,
      Value<String?> note,
      Value<bool> released,
      Value<bool> isPrivate,
      Value<bool> hasPhoto,
      required DateTime createdAt,
    });
typedef $$CatchDraftsTableUpdateCompanionBuilder =
    CatchDraftsCompanion Function({
      Value<int> id,
      Value<String?> speciesId,
      Value<String> spotId,
      Value<DateTime> caughtAt,
      Value<double?> weightKg,
      Value<double?> lengthCm,
      Value<String?> bait,
      Value<String?> note,
      Value<bool> released,
      Value<bool> isPrivate,
      Value<bool> hasPhoto,
      Value<DateTime> createdAt,
    });

class $$CatchDraftsTableFilterComposer
    extends Composer<_$LocalDb, $CatchDraftsTable> {
  $$CatchDraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get speciesId => $composableBuilder(
    column: $table.speciesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spotId => $composableBuilder(
    column: $table.spotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get caughtAt => $composableBuilder(
    column: $table.caughtAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lengthCm => $composableBuilder(
    column: $table.lengthCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bait => $composableBuilder(
    column: $table.bait,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get released => $composableBuilder(
    column: $table.released,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPhoto => $composableBuilder(
    column: $table.hasPhoto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CatchDraftsTableOrderingComposer
    extends Composer<_$LocalDb, $CatchDraftsTable> {
  $$CatchDraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get speciesId => $composableBuilder(
    column: $table.speciesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spotId => $composableBuilder(
    column: $table.spotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get caughtAt => $composableBuilder(
    column: $table.caughtAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lengthCm => $composableBuilder(
    column: $table.lengthCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bait => $composableBuilder(
    column: $table.bait,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get released => $composableBuilder(
    column: $table.released,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPhoto => $composableBuilder(
    column: $table.hasPhoto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CatchDraftsTableAnnotationComposer
    extends Composer<_$LocalDb, $CatchDraftsTable> {
  $$CatchDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get speciesId =>
      $composableBuilder(column: $table.speciesId, builder: (column) => column);

  GeneratedColumn<String> get spotId =>
      $composableBuilder(column: $table.spotId, builder: (column) => column);

  GeneratedColumn<DateTime> get caughtAt =>
      $composableBuilder(column: $table.caughtAt, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get lengthCm =>
      $composableBuilder(column: $table.lengthCm, builder: (column) => column);

  GeneratedColumn<String> get bait =>
      $composableBuilder(column: $table.bait, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get released =>
      $composableBuilder(column: $table.released, builder: (column) => column);

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<bool> get hasPhoto =>
      $composableBuilder(column: $table.hasPhoto, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CatchDraftsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $CatchDraftsTable,
          CatchDraft,
          $$CatchDraftsTableFilterComposer,
          $$CatchDraftsTableOrderingComposer,
          $$CatchDraftsTableAnnotationComposer,
          $$CatchDraftsTableCreateCompanionBuilder,
          $$CatchDraftsTableUpdateCompanionBuilder,
          (
            CatchDraft,
            BaseReferences<_$LocalDb, $CatchDraftsTable, CatchDraft>,
          ),
          CatchDraft,
          PrefetchHooks Function()
        > {
  $$CatchDraftsTableTableManager(_$LocalDb db, $CatchDraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatchDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatchDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatchDraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> speciesId = const Value.absent(),
                Value<String> spotId = const Value.absent(),
                Value<DateTime> caughtAt = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> lengthCm = const Value.absent(),
                Value<String?> bait = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> released = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<bool> hasPhoto = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CatchDraftsCompanion(
                id: id,
                speciesId: speciesId,
                spotId: spotId,
                caughtAt: caughtAt,
                weightKg: weightKg,
                lengthCm: lengthCm,
                bait: bait,
                note: note,
                released: released,
                isPrivate: isPrivate,
                hasPhoto: hasPhoto,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> speciesId = const Value.absent(),
                required String spotId,
                required DateTime caughtAt,
                Value<double?> weightKg = const Value.absent(),
                Value<double?> lengthCm = const Value.absent(),
                Value<String?> bait = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> released = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<bool> hasPhoto = const Value.absent(),
                required DateTime createdAt,
              }) => CatchDraftsCompanion.insert(
                id: id,
                speciesId: speciesId,
                spotId: spotId,
                caughtAt: caughtAt,
                weightKg: weightKg,
                lengthCm: lengthCm,
                bait: bait,
                note: note,
                released: released,
                isPrivate: isPrivate,
                hasPhoto: hasPhoto,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatchDraftsTable, CatchDraft>(table),
                  BaseReferences<_$LocalDb, $CatchDraftsTable, CatchDraft>(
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

typedef $$CatchDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $CatchDraftsTable,
      CatchDraft,
      $$CatchDraftsTableFilterComposer,
      $$CatchDraftsTableOrderingComposer,
      $$CatchDraftsTableAnnotationComposer,
      $$CatchDraftsTableCreateCompanionBuilder,
      $$CatchDraftsTableUpdateCompanionBuilder,
      (CatchDraft, BaseReferences<_$LocalDb, $CatchDraftsTable, CatchDraft>),
      CatchDraft,
      PrefetchHooks Function()
    >;

class $LocalDbManager {
  final _$LocalDb _db;
  $LocalDbManager(this._db);
  $$LocalSettingsTableTableManager get localSettings =>
      $$LocalSettingsTableTableManager(_db, _db.localSettings);
  $$CatchDraftsTableTableManager get catchDrafts =>
      $$CatchDraftsTableTableManager(_db, _db.catchDrafts);
}
