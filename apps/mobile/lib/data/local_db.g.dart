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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _clientUuidMeta = const VerificationMeta(
    'clientUuid',
  );
  @override
  late final GeneratedColumn<String> clientUuid = GeneratedColumn<String>(
    'client_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  static const VerificationMeta _pendingDeleteMeta = const VerificationMeta(
    'pendingDelete',
  );
  @override
  late final GeneratedColumn<bool> pendingDelete = GeneratedColumn<bool>(
    'pending_delete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_delete" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _speciesNameMeta = const VerificationMeta(
    'speciesName',
  );
  @override
  late final GeneratedColumn<String> speciesName = GeneratedColumn<String>(
    'species_name',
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
  static const VerificationMeta _photoClientUuidMeta = const VerificationMeta(
    'photoClientUuid',
  );
  @override
  late final GeneratedColumn<String> photoClientUuid = GeneratedColumn<String>(
    'photo_client_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoUploadedMeta = const VerificationMeta(
    'photoUploaded',
  );
  @override
  late final GeneratedColumn<bool> photoUploaded = GeneratedColumn<bool>(
    'photo_uploaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("photo_uploaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hookSizeMeta = const VerificationMeta(
    'hookSize',
  );
  @override
  late final GeneratedColumn<String> hookSize = GeneratedColumn<String>(
    'hook_size',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _techniqueMeta = const VerificationMeta(
    'technique',
  );
  @override
  late final GeneratedColumn<String> technique = GeneratedColumn<String>(
    'technique',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _depthMMeta = const VerificationMeta('depthM');
  @override
  late final GeneratedColumn<double> depthM = GeneratedColumn<double>(
    'depth_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waterTempCMeta = const VerificationMeta(
    'waterTempC',
  );
  @override
  late final GeneratedColumn<double> waterTempC = GeneratedColumn<double>(
    'water_temp_c',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tideStateMeta = const VerificationMeta(
    'tideState',
  );
  @override
  late final GeneratedColumn<String> tideState = GeneratedColumn<String>(
    'tide_state',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weatherCodeMeta = const VerificationMeta(
    'weatherCode',
  );
  @override
  late final GeneratedColumn<int> weatherCode = GeneratedColumn<int>(
    'weather_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _airTempCMeta = const VerificationMeta(
    'airTempC',
  );
  @override
  late final GeneratedColumn<double> airTempC = GeneratedColumn<double>(
    'air_temp_c',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _windKmhMeta = const VerificationMeta(
    'windKmh',
  );
  @override
  late final GeneratedColumn<double> windKmh = GeneratedColumn<double>(
    'wind_kmh',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _windDirDegMeta = const VerificationMeta(
    'windDirDeg',
  );
  @override
  late final GeneratedColumn<double> windDirDeg = GeneratedColumn<double>(
    'wind_dir_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waveMMeta = const VerificationMeta('waveM');
  @override
  late final GeneratedColumn<double> waveM = GeneratedColumn<double>(
    'wave_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waterTypeMeta = const VerificationMeta(
    'waterType',
  );
  @override
  late final GeneratedColumn<String> waterType = GeneratedColumn<String>(
    'water_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaLatMeta = const VerificationMeta(
    'areaLat',
  );
  @override
  late final GeneratedColumn<double> areaLat = GeneratedColumn<double>(
    'area_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaLngMeta = const VerificationMeta(
    'areaLng',
  );
  @override
  late final GeneratedColumn<double> areaLng = GeneratedColumn<double>(
    'area_lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    clientUuid,
    ownerId,
    serverId,
    serverVersion,
    syncState,
    pendingDelete,
    speciesName,
    photoPath,
    photoClientUuid,
    photoUploaded,
    hookSize,
    technique,
    depthM,
    waterTempC,
    tideState,
    weatherCode,
    airTempC,
    windKmh,
    windDirDeg,
    waveM,
    waterType,
    areaLat,
    areaLng,
    trackId,
    tripId,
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
    if (data.containsKey('client_uuid')) {
      context.handle(
        _clientUuidMeta,
        clientUuid.isAcceptableOrUnknown(data['client_uuid']!, _clientUuidMeta),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    if (data.containsKey('pending_delete')) {
      context.handle(
        _pendingDeleteMeta,
        pendingDelete.isAcceptableOrUnknown(
          data['pending_delete']!,
          _pendingDeleteMeta,
        ),
      );
    }
    if (data.containsKey('species_name')) {
      context.handle(
        _speciesNameMeta,
        speciesName.isAcceptableOrUnknown(
          data['species_name']!,
          _speciesNameMeta,
        ),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('photo_client_uuid')) {
      context.handle(
        _photoClientUuidMeta,
        photoClientUuid.isAcceptableOrUnknown(
          data['photo_client_uuid']!,
          _photoClientUuidMeta,
        ),
      );
    }
    if (data.containsKey('photo_uploaded')) {
      context.handle(
        _photoUploadedMeta,
        photoUploaded.isAcceptableOrUnknown(
          data['photo_uploaded']!,
          _photoUploadedMeta,
        ),
      );
    }
    if (data.containsKey('hook_size')) {
      context.handle(
        _hookSizeMeta,
        hookSize.isAcceptableOrUnknown(data['hook_size']!, _hookSizeMeta),
      );
    }
    if (data.containsKey('technique')) {
      context.handle(
        _techniqueMeta,
        technique.isAcceptableOrUnknown(data['technique']!, _techniqueMeta),
      );
    }
    if (data.containsKey('depth_m')) {
      context.handle(
        _depthMMeta,
        depthM.isAcceptableOrUnknown(data['depth_m']!, _depthMMeta),
      );
    }
    if (data.containsKey('water_temp_c')) {
      context.handle(
        _waterTempCMeta,
        waterTempC.isAcceptableOrUnknown(
          data['water_temp_c']!,
          _waterTempCMeta,
        ),
      );
    }
    if (data.containsKey('tide_state')) {
      context.handle(
        _tideStateMeta,
        tideState.isAcceptableOrUnknown(data['tide_state']!, _tideStateMeta),
      );
    }
    if (data.containsKey('weather_code')) {
      context.handle(
        _weatherCodeMeta,
        weatherCode.isAcceptableOrUnknown(
          data['weather_code']!,
          _weatherCodeMeta,
        ),
      );
    }
    if (data.containsKey('air_temp_c')) {
      context.handle(
        _airTempCMeta,
        airTempC.isAcceptableOrUnknown(data['air_temp_c']!, _airTempCMeta),
      );
    }
    if (data.containsKey('wind_kmh')) {
      context.handle(
        _windKmhMeta,
        windKmh.isAcceptableOrUnknown(data['wind_kmh']!, _windKmhMeta),
      );
    }
    if (data.containsKey('wind_dir_deg')) {
      context.handle(
        _windDirDegMeta,
        windDirDeg.isAcceptableOrUnknown(
          data['wind_dir_deg']!,
          _windDirDegMeta,
        ),
      );
    }
    if (data.containsKey('wave_m')) {
      context.handle(
        _waveMMeta,
        waveM.isAcceptableOrUnknown(data['wave_m']!, _waveMMeta),
      );
    }
    if (data.containsKey('water_type')) {
      context.handle(
        _waterTypeMeta,
        waterType.isAcceptableOrUnknown(data['water_type']!, _waterTypeMeta),
      );
    }
    if (data.containsKey('area_lat')) {
      context.handle(
        _areaLatMeta,
        areaLat.isAcceptableOrUnknown(data['area_lat']!, _areaLatMeta),
      );
    }
    if (data.containsKey('area_lng')) {
      context.handle(
        _areaLngMeta,
        areaLng.isAcceptableOrUnknown(data['area_lng']!, _areaLngMeta),
      );
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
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
      ),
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
      clientUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_uuid'],
      ),
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      ),
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
      pendingDelete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_delete'],
      )!,
      speciesName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species_name'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      photoClientUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_client_uuid'],
      ),
      photoUploaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}photo_uploaded'],
      )!,
      hookSize: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hook_size'],
      ),
      technique: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}technique'],
      ),
      depthM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}depth_m'],
      ),
      waterTempC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}water_temp_c'],
      ),
      tideState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tide_state'],
      ),
      weatherCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weather_code'],
      ),
      airTempC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}air_temp_c'],
      ),
      windKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}wind_kmh'],
      ),
      windDirDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}wind_dir_deg'],
      ),
      waveM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}wave_m'],
      ),
      waterType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}water_type'],
      ),
      areaLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}area_lat'],
      ),
      areaLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}area_lng'],
      ),
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      ),
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      ),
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

  /// Sample spot id for guests; the server id of a private spot when signed
  /// in; null when no spot was chosen.
  final String? spotId;
  final DateTime caughtAt;
  final double? weightKg;
  final double? lengthCm;
  final String? bait;
  final String? note;
  final bool released;
  final bool isPrivate;
  final bool hasPhoto;
  final DateTime createdAt;
  final String? clientUuid;
  final String? ownerId;
  final String? serverId;
  final int? serverVersion;

  /// local (guest), pending, synced or failed.
  final String syncState;
  final bool pendingDelete;

  /// Localised name from the server, for species outside the bundled set.
  final String? speciesName;
  final String? photoPath;
  final String? photoClientUuid;
  final bool photoUploaded;
  final String? hookSize;

  /// trolling, jigging, bottom, popping, casting, liveBait, handline,
  /// spinning, fly, other.
  final String? technique;
  final double? depthM;
  final double? waterTempC;

  /// rising, falling, high or low.
  final String? tideState;
  final int? weatherCode;
  final double? airTempC;
  final double? windKmh;
  final double? windDirDeg;
  final double? waveM;
  final String? waterType;
  final double? areaLat;
  final double? areaLng;

  /// The recorded trip on this phone that this catch belongs to.
  final int? trackId;

  /// The same trip's id on the server, once known.
  final String? tripId;
  const CatchDraft({
    required this.id,
    this.speciesId,
    this.spotId,
    required this.caughtAt,
    this.weightKg,
    this.lengthCm,
    this.bait,
    this.note,
    required this.released,
    required this.isPrivate,
    required this.hasPhoto,
    required this.createdAt,
    this.clientUuid,
    this.ownerId,
    this.serverId,
    this.serverVersion,
    required this.syncState,
    required this.pendingDelete,
    this.speciesName,
    this.photoPath,
    this.photoClientUuid,
    required this.photoUploaded,
    this.hookSize,
    this.technique,
    this.depthM,
    this.waterTempC,
    this.tideState,
    this.weatherCode,
    this.airTempC,
    this.windKmh,
    this.windDirDeg,
    this.waveM,
    this.waterType,
    this.areaLat,
    this.areaLng,
    this.trackId,
    this.tripId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || speciesId != null) {
      map['species_id'] = Variable<String>(speciesId);
    }
    if (!nullToAbsent || spotId != null) {
      map['spot_id'] = Variable<String>(spotId);
    }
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
    if (!nullToAbsent || clientUuid != null) {
      map['client_uuid'] = Variable<String>(clientUuid);
    }
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<int>(serverVersion);
    }
    map['sync_state'] = Variable<String>(syncState);
    map['pending_delete'] = Variable<bool>(pendingDelete);
    if (!nullToAbsent || speciesName != null) {
      map['species_name'] = Variable<String>(speciesName);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || photoClientUuid != null) {
      map['photo_client_uuid'] = Variable<String>(photoClientUuid);
    }
    map['photo_uploaded'] = Variable<bool>(photoUploaded);
    if (!nullToAbsent || hookSize != null) {
      map['hook_size'] = Variable<String>(hookSize);
    }
    if (!nullToAbsent || technique != null) {
      map['technique'] = Variable<String>(technique);
    }
    if (!nullToAbsent || depthM != null) {
      map['depth_m'] = Variable<double>(depthM);
    }
    if (!nullToAbsent || waterTempC != null) {
      map['water_temp_c'] = Variable<double>(waterTempC);
    }
    if (!nullToAbsent || tideState != null) {
      map['tide_state'] = Variable<String>(tideState);
    }
    if (!nullToAbsent || weatherCode != null) {
      map['weather_code'] = Variable<int>(weatherCode);
    }
    if (!nullToAbsent || airTempC != null) {
      map['air_temp_c'] = Variable<double>(airTempC);
    }
    if (!nullToAbsent || windKmh != null) {
      map['wind_kmh'] = Variable<double>(windKmh);
    }
    if (!nullToAbsent || windDirDeg != null) {
      map['wind_dir_deg'] = Variable<double>(windDirDeg);
    }
    if (!nullToAbsent || waveM != null) {
      map['wave_m'] = Variable<double>(waveM);
    }
    if (!nullToAbsent || waterType != null) {
      map['water_type'] = Variable<String>(waterType);
    }
    if (!nullToAbsent || areaLat != null) {
      map['area_lat'] = Variable<double>(areaLat);
    }
    if (!nullToAbsent || areaLng != null) {
      map['area_lng'] = Variable<double>(areaLng);
    }
    if (!nullToAbsent || trackId != null) {
      map['track_id'] = Variable<int>(trackId);
    }
    if (!nullToAbsent || tripId != null) {
      map['trip_id'] = Variable<String>(tripId);
    }
    return map;
  }

  CatchDraftsCompanion toCompanion(bool nullToAbsent) {
    return CatchDraftsCompanion(
      id: Value(id),
      speciesId: speciesId == null && nullToAbsent
          ? const Value.absent()
          : Value(speciesId),
      spotId: spotId == null && nullToAbsent
          ? const Value.absent()
          : Value(spotId),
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
      clientUuid: clientUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(clientUuid),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      syncState: Value(syncState),
      pendingDelete: Value(pendingDelete),
      speciesName: speciesName == null && nullToAbsent
          ? const Value.absent()
          : Value(speciesName),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      photoClientUuid: photoClientUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(photoClientUuid),
      photoUploaded: Value(photoUploaded),
      hookSize: hookSize == null && nullToAbsent
          ? const Value.absent()
          : Value(hookSize),
      technique: technique == null && nullToAbsent
          ? const Value.absent()
          : Value(technique),
      depthM: depthM == null && nullToAbsent
          ? const Value.absent()
          : Value(depthM),
      waterTempC: waterTempC == null && nullToAbsent
          ? const Value.absent()
          : Value(waterTempC),
      tideState: tideState == null && nullToAbsent
          ? const Value.absent()
          : Value(tideState),
      weatherCode: weatherCode == null && nullToAbsent
          ? const Value.absent()
          : Value(weatherCode),
      airTempC: airTempC == null && nullToAbsent
          ? const Value.absent()
          : Value(airTempC),
      windKmh: windKmh == null && nullToAbsent
          ? const Value.absent()
          : Value(windKmh),
      windDirDeg: windDirDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(windDirDeg),
      waveM: waveM == null && nullToAbsent
          ? const Value.absent()
          : Value(waveM),
      waterType: waterType == null && nullToAbsent
          ? const Value.absent()
          : Value(waterType),
      areaLat: areaLat == null && nullToAbsent
          ? const Value.absent()
          : Value(areaLat),
      areaLng: areaLng == null && nullToAbsent
          ? const Value.absent()
          : Value(areaLng),
      trackId: trackId == null && nullToAbsent
          ? const Value.absent()
          : Value(trackId),
      tripId: tripId == null && nullToAbsent
          ? const Value.absent()
          : Value(tripId),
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
      spotId: serializer.fromJson<String?>(json['spotId']),
      caughtAt: serializer.fromJson<DateTime>(json['caughtAt']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      lengthCm: serializer.fromJson<double?>(json['lengthCm']),
      bait: serializer.fromJson<String?>(json['bait']),
      note: serializer.fromJson<String?>(json['note']),
      released: serializer.fromJson<bool>(json['released']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      hasPhoto: serializer.fromJson<bool>(json['hasPhoto']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      clientUuid: serializer.fromJson<String?>(json['clientUuid']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      serverVersion: serializer.fromJson<int?>(json['serverVersion']),
      syncState: serializer.fromJson<String>(json['syncState']),
      pendingDelete: serializer.fromJson<bool>(json['pendingDelete']),
      speciesName: serializer.fromJson<String?>(json['speciesName']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      photoClientUuid: serializer.fromJson<String?>(json['photoClientUuid']),
      photoUploaded: serializer.fromJson<bool>(json['photoUploaded']),
      hookSize: serializer.fromJson<String?>(json['hookSize']),
      technique: serializer.fromJson<String?>(json['technique']),
      depthM: serializer.fromJson<double?>(json['depthM']),
      waterTempC: serializer.fromJson<double?>(json['waterTempC']),
      tideState: serializer.fromJson<String?>(json['tideState']),
      weatherCode: serializer.fromJson<int?>(json['weatherCode']),
      airTempC: serializer.fromJson<double?>(json['airTempC']),
      windKmh: serializer.fromJson<double?>(json['windKmh']),
      windDirDeg: serializer.fromJson<double?>(json['windDirDeg']),
      waveM: serializer.fromJson<double?>(json['waveM']),
      waterType: serializer.fromJson<String?>(json['waterType']),
      areaLat: serializer.fromJson<double?>(json['areaLat']),
      areaLng: serializer.fromJson<double?>(json['areaLng']),
      trackId: serializer.fromJson<int?>(json['trackId']),
      tripId: serializer.fromJson<String?>(json['tripId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'speciesId': serializer.toJson<String?>(speciesId),
      'spotId': serializer.toJson<String?>(spotId),
      'caughtAt': serializer.toJson<DateTime>(caughtAt),
      'weightKg': serializer.toJson<double?>(weightKg),
      'lengthCm': serializer.toJson<double?>(lengthCm),
      'bait': serializer.toJson<String?>(bait),
      'note': serializer.toJson<String?>(note),
      'released': serializer.toJson<bool>(released),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'hasPhoto': serializer.toJson<bool>(hasPhoto),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'clientUuid': serializer.toJson<String?>(clientUuid),
      'ownerId': serializer.toJson<String?>(ownerId),
      'serverId': serializer.toJson<String?>(serverId),
      'serverVersion': serializer.toJson<int?>(serverVersion),
      'syncState': serializer.toJson<String>(syncState),
      'pendingDelete': serializer.toJson<bool>(pendingDelete),
      'speciesName': serializer.toJson<String?>(speciesName),
      'photoPath': serializer.toJson<String?>(photoPath),
      'photoClientUuid': serializer.toJson<String?>(photoClientUuid),
      'photoUploaded': serializer.toJson<bool>(photoUploaded),
      'hookSize': serializer.toJson<String?>(hookSize),
      'technique': serializer.toJson<String?>(technique),
      'depthM': serializer.toJson<double?>(depthM),
      'waterTempC': serializer.toJson<double?>(waterTempC),
      'tideState': serializer.toJson<String?>(tideState),
      'weatherCode': serializer.toJson<int?>(weatherCode),
      'airTempC': serializer.toJson<double?>(airTempC),
      'windKmh': serializer.toJson<double?>(windKmh),
      'windDirDeg': serializer.toJson<double?>(windDirDeg),
      'waveM': serializer.toJson<double?>(waveM),
      'waterType': serializer.toJson<String?>(waterType),
      'areaLat': serializer.toJson<double?>(areaLat),
      'areaLng': serializer.toJson<double?>(areaLng),
      'trackId': serializer.toJson<int?>(trackId),
      'tripId': serializer.toJson<String?>(tripId),
    };
  }

  CatchDraft copyWith({
    int? id,
    Value<String?> speciesId = const Value.absent(),
    Value<String?> spotId = const Value.absent(),
    DateTime? caughtAt,
    Value<double?> weightKg = const Value.absent(),
    Value<double?> lengthCm = const Value.absent(),
    Value<String?> bait = const Value.absent(),
    Value<String?> note = const Value.absent(),
    bool? released,
    bool? isPrivate,
    bool? hasPhoto,
    DateTime? createdAt,
    Value<String?> clientUuid = const Value.absent(),
    Value<String?> ownerId = const Value.absent(),
    Value<String?> serverId = const Value.absent(),
    Value<int?> serverVersion = const Value.absent(),
    String? syncState,
    bool? pendingDelete,
    Value<String?> speciesName = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    Value<String?> photoClientUuid = const Value.absent(),
    bool? photoUploaded,
    Value<String?> hookSize = const Value.absent(),
    Value<String?> technique = const Value.absent(),
    Value<double?> depthM = const Value.absent(),
    Value<double?> waterTempC = const Value.absent(),
    Value<String?> tideState = const Value.absent(),
    Value<int?> weatherCode = const Value.absent(),
    Value<double?> airTempC = const Value.absent(),
    Value<double?> windKmh = const Value.absent(),
    Value<double?> windDirDeg = const Value.absent(),
    Value<double?> waveM = const Value.absent(),
    Value<String?> waterType = const Value.absent(),
    Value<double?> areaLat = const Value.absent(),
    Value<double?> areaLng = const Value.absent(),
    Value<int?> trackId = const Value.absent(),
    Value<String?> tripId = const Value.absent(),
  }) => CatchDraft(
    id: id ?? this.id,
    speciesId: speciesId.present ? speciesId.value : this.speciesId,
    spotId: spotId.present ? spotId.value : this.spotId,
    caughtAt: caughtAt ?? this.caughtAt,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    lengthCm: lengthCm.present ? lengthCm.value : this.lengthCm,
    bait: bait.present ? bait.value : this.bait,
    note: note.present ? note.value : this.note,
    released: released ?? this.released,
    isPrivate: isPrivate ?? this.isPrivate,
    hasPhoto: hasPhoto ?? this.hasPhoto,
    createdAt: createdAt ?? this.createdAt,
    clientUuid: clientUuid.present ? clientUuid.value : this.clientUuid,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    serverId: serverId.present ? serverId.value : this.serverId,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    syncState: syncState ?? this.syncState,
    pendingDelete: pendingDelete ?? this.pendingDelete,
    speciesName: speciesName.present ? speciesName.value : this.speciesName,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    photoClientUuid: photoClientUuid.present
        ? photoClientUuid.value
        : this.photoClientUuid,
    photoUploaded: photoUploaded ?? this.photoUploaded,
    hookSize: hookSize.present ? hookSize.value : this.hookSize,
    technique: technique.present ? technique.value : this.technique,
    depthM: depthM.present ? depthM.value : this.depthM,
    waterTempC: waterTempC.present ? waterTempC.value : this.waterTempC,
    tideState: tideState.present ? tideState.value : this.tideState,
    weatherCode: weatherCode.present ? weatherCode.value : this.weatherCode,
    airTempC: airTempC.present ? airTempC.value : this.airTempC,
    windKmh: windKmh.present ? windKmh.value : this.windKmh,
    windDirDeg: windDirDeg.present ? windDirDeg.value : this.windDirDeg,
    waveM: waveM.present ? waveM.value : this.waveM,
    waterType: waterType.present ? waterType.value : this.waterType,
    areaLat: areaLat.present ? areaLat.value : this.areaLat,
    areaLng: areaLng.present ? areaLng.value : this.areaLng,
    trackId: trackId.present ? trackId.value : this.trackId,
    tripId: tripId.present ? tripId.value : this.tripId,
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
      clientUuid: data.clientUuid.present
          ? data.clientUuid.value
          : this.clientUuid,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      pendingDelete: data.pendingDelete.present
          ? data.pendingDelete.value
          : this.pendingDelete,
      speciesName: data.speciesName.present
          ? data.speciesName.value
          : this.speciesName,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      photoClientUuid: data.photoClientUuid.present
          ? data.photoClientUuid.value
          : this.photoClientUuid,
      photoUploaded: data.photoUploaded.present
          ? data.photoUploaded.value
          : this.photoUploaded,
      hookSize: data.hookSize.present ? data.hookSize.value : this.hookSize,
      technique: data.technique.present ? data.technique.value : this.technique,
      depthM: data.depthM.present ? data.depthM.value : this.depthM,
      waterTempC: data.waterTempC.present
          ? data.waterTempC.value
          : this.waterTempC,
      tideState: data.tideState.present ? data.tideState.value : this.tideState,
      weatherCode: data.weatherCode.present
          ? data.weatherCode.value
          : this.weatherCode,
      airTempC: data.airTempC.present ? data.airTempC.value : this.airTempC,
      windKmh: data.windKmh.present ? data.windKmh.value : this.windKmh,
      windDirDeg: data.windDirDeg.present
          ? data.windDirDeg.value
          : this.windDirDeg,
      waveM: data.waveM.present ? data.waveM.value : this.waveM,
      waterType: data.waterType.present ? data.waterType.value : this.waterType,
      areaLat: data.areaLat.present ? data.areaLat.value : this.areaLat,
      areaLng: data.areaLng.present ? data.areaLng.value : this.areaLng,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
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
          ..write('createdAt: $createdAt, ')
          ..write('clientUuid: $clientUuid, ')
          ..write('ownerId: $ownerId, ')
          ..write('serverId: $serverId, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncState: $syncState, ')
          ..write('pendingDelete: $pendingDelete, ')
          ..write('speciesName: $speciesName, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoClientUuid: $photoClientUuid, ')
          ..write('photoUploaded: $photoUploaded, ')
          ..write('hookSize: $hookSize, ')
          ..write('technique: $technique, ')
          ..write('depthM: $depthM, ')
          ..write('waterTempC: $waterTempC, ')
          ..write('tideState: $tideState, ')
          ..write('weatherCode: $weatherCode, ')
          ..write('airTempC: $airTempC, ')
          ..write('windKmh: $windKmh, ')
          ..write('windDirDeg: $windDirDeg, ')
          ..write('waveM: $waveM, ')
          ..write('waterType: $waterType, ')
          ..write('areaLat: $areaLat, ')
          ..write('areaLng: $areaLng, ')
          ..write('trackId: $trackId, ')
          ..write('tripId: $tripId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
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
    clientUuid,
    ownerId,
    serverId,
    serverVersion,
    syncState,
    pendingDelete,
    speciesName,
    photoPath,
    photoClientUuid,
    photoUploaded,
    hookSize,
    technique,
    depthM,
    waterTempC,
    tideState,
    weatherCode,
    airTempC,
    windKmh,
    windDirDeg,
    waveM,
    waterType,
    areaLat,
    areaLng,
    trackId,
    tripId,
  ]);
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
          other.createdAt == this.createdAt &&
          other.clientUuid == this.clientUuid &&
          other.ownerId == this.ownerId &&
          other.serverId == this.serverId &&
          other.serverVersion == this.serverVersion &&
          other.syncState == this.syncState &&
          other.pendingDelete == this.pendingDelete &&
          other.speciesName == this.speciesName &&
          other.photoPath == this.photoPath &&
          other.photoClientUuid == this.photoClientUuid &&
          other.photoUploaded == this.photoUploaded &&
          other.hookSize == this.hookSize &&
          other.technique == this.technique &&
          other.depthM == this.depthM &&
          other.waterTempC == this.waterTempC &&
          other.tideState == this.tideState &&
          other.weatherCode == this.weatherCode &&
          other.airTempC == this.airTempC &&
          other.windKmh == this.windKmh &&
          other.windDirDeg == this.windDirDeg &&
          other.waveM == this.waveM &&
          other.waterType == this.waterType &&
          other.areaLat == this.areaLat &&
          other.areaLng == this.areaLng &&
          other.trackId == this.trackId &&
          other.tripId == this.tripId);
}

class CatchDraftsCompanion extends UpdateCompanion<CatchDraft> {
  final Value<int> id;
  final Value<String?> speciesId;
  final Value<String?> spotId;
  final Value<DateTime> caughtAt;
  final Value<double?> weightKg;
  final Value<double?> lengthCm;
  final Value<String?> bait;
  final Value<String?> note;
  final Value<bool> released;
  final Value<bool> isPrivate;
  final Value<bool> hasPhoto;
  final Value<DateTime> createdAt;
  final Value<String?> clientUuid;
  final Value<String?> ownerId;
  final Value<String?> serverId;
  final Value<int?> serverVersion;
  final Value<String> syncState;
  final Value<bool> pendingDelete;
  final Value<String?> speciesName;
  final Value<String?> photoPath;
  final Value<String?> photoClientUuid;
  final Value<bool> photoUploaded;
  final Value<String?> hookSize;
  final Value<String?> technique;
  final Value<double?> depthM;
  final Value<double?> waterTempC;
  final Value<String?> tideState;
  final Value<int?> weatherCode;
  final Value<double?> airTempC;
  final Value<double?> windKmh;
  final Value<double?> windDirDeg;
  final Value<double?> waveM;
  final Value<String?> waterType;
  final Value<double?> areaLat;
  final Value<double?> areaLng;
  final Value<int?> trackId;
  final Value<String?> tripId;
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
    this.clientUuid = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncState = const Value.absent(),
    this.pendingDelete = const Value.absent(),
    this.speciesName = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoClientUuid = const Value.absent(),
    this.photoUploaded = const Value.absent(),
    this.hookSize = const Value.absent(),
    this.technique = const Value.absent(),
    this.depthM = const Value.absent(),
    this.waterTempC = const Value.absent(),
    this.tideState = const Value.absent(),
    this.weatherCode = const Value.absent(),
    this.airTempC = const Value.absent(),
    this.windKmh = const Value.absent(),
    this.windDirDeg = const Value.absent(),
    this.waveM = const Value.absent(),
    this.waterType = const Value.absent(),
    this.areaLat = const Value.absent(),
    this.areaLng = const Value.absent(),
    this.trackId = const Value.absent(),
    this.tripId = const Value.absent(),
  });
  CatchDraftsCompanion.insert({
    this.id = const Value.absent(),
    this.speciesId = const Value.absent(),
    this.spotId = const Value.absent(),
    required DateTime caughtAt,
    this.weightKg = const Value.absent(),
    this.lengthCm = const Value.absent(),
    this.bait = const Value.absent(),
    this.note = const Value.absent(),
    this.released = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.hasPhoto = const Value.absent(),
    required DateTime createdAt,
    this.clientUuid = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncState = const Value.absent(),
    this.pendingDelete = const Value.absent(),
    this.speciesName = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoClientUuid = const Value.absent(),
    this.photoUploaded = const Value.absent(),
    this.hookSize = const Value.absent(),
    this.technique = const Value.absent(),
    this.depthM = const Value.absent(),
    this.waterTempC = const Value.absent(),
    this.tideState = const Value.absent(),
    this.weatherCode = const Value.absent(),
    this.airTempC = const Value.absent(),
    this.windKmh = const Value.absent(),
    this.windDirDeg = const Value.absent(),
    this.waveM = const Value.absent(),
    this.waterType = const Value.absent(),
    this.areaLat = const Value.absent(),
    this.areaLng = const Value.absent(),
    this.trackId = const Value.absent(),
    this.tripId = const Value.absent(),
  }) : caughtAt = Value(caughtAt),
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
    Expression<String>? clientUuid,
    Expression<String>? ownerId,
    Expression<String>? serverId,
    Expression<int>? serverVersion,
    Expression<String>? syncState,
    Expression<bool>? pendingDelete,
    Expression<String>? speciesName,
    Expression<String>? photoPath,
    Expression<String>? photoClientUuid,
    Expression<bool>? photoUploaded,
    Expression<String>? hookSize,
    Expression<String>? technique,
    Expression<double>? depthM,
    Expression<double>? waterTempC,
    Expression<String>? tideState,
    Expression<int>? weatherCode,
    Expression<double>? airTempC,
    Expression<double>? windKmh,
    Expression<double>? windDirDeg,
    Expression<double>? waveM,
    Expression<String>? waterType,
    Expression<double>? areaLat,
    Expression<double>? areaLng,
    Expression<int>? trackId,
    Expression<String>? tripId,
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
      if (clientUuid != null) 'client_uuid': clientUuid,
      if (ownerId != null) 'owner_id': ownerId,
      if (serverId != null) 'server_id': serverId,
      if (serverVersion != null) 'server_version': serverVersion,
      if (syncState != null) 'sync_state': syncState,
      if (pendingDelete != null) 'pending_delete': pendingDelete,
      if (speciesName != null) 'species_name': speciesName,
      if (photoPath != null) 'photo_path': photoPath,
      if (photoClientUuid != null) 'photo_client_uuid': photoClientUuid,
      if (photoUploaded != null) 'photo_uploaded': photoUploaded,
      if (hookSize != null) 'hook_size': hookSize,
      if (technique != null) 'technique': technique,
      if (depthM != null) 'depth_m': depthM,
      if (waterTempC != null) 'water_temp_c': waterTempC,
      if (tideState != null) 'tide_state': tideState,
      if (weatherCode != null) 'weather_code': weatherCode,
      if (airTempC != null) 'air_temp_c': airTempC,
      if (windKmh != null) 'wind_kmh': windKmh,
      if (windDirDeg != null) 'wind_dir_deg': windDirDeg,
      if (waveM != null) 'wave_m': waveM,
      if (waterType != null) 'water_type': waterType,
      if (areaLat != null) 'area_lat': areaLat,
      if (areaLng != null) 'area_lng': areaLng,
      if (trackId != null) 'track_id': trackId,
      if (tripId != null) 'trip_id': tripId,
    });
  }

  CatchDraftsCompanion copyWith({
    Value<int>? id,
    Value<String?>? speciesId,
    Value<String?>? spotId,
    Value<DateTime>? caughtAt,
    Value<double?>? weightKg,
    Value<double?>? lengthCm,
    Value<String?>? bait,
    Value<String?>? note,
    Value<bool>? released,
    Value<bool>? isPrivate,
    Value<bool>? hasPhoto,
    Value<DateTime>? createdAt,
    Value<String?>? clientUuid,
    Value<String?>? ownerId,
    Value<String?>? serverId,
    Value<int?>? serverVersion,
    Value<String>? syncState,
    Value<bool>? pendingDelete,
    Value<String?>? speciesName,
    Value<String?>? photoPath,
    Value<String?>? photoClientUuid,
    Value<bool>? photoUploaded,
    Value<String?>? hookSize,
    Value<String?>? technique,
    Value<double?>? depthM,
    Value<double?>? waterTempC,
    Value<String?>? tideState,
    Value<int?>? weatherCode,
    Value<double?>? airTempC,
    Value<double?>? windKmh,
    Value<double?>? windDirDeg,
    Value<double?>? waveM,
    Value<String?>? waterType,
    Value<double?>? areaLat,
    Value<double?>? areaLng,
    Value<int?>? trackId,
    Value<String?>? tripId,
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
      clientUuid: clientUuid ?? this.clientUuid,
      ownerId: ownerId ?? this.ownerId,
      serverId: serverId ?? this.serverId,
      serverVersion: serverVersion ?? this.serverVersion,
      syncState: syncState ?? this.syncState,
      pendingDelete: pendingDelete ?? this.pendingDelete,
      speciesName: speciesName ?? this.speciesName,
      photoPath: photoPath ?? this.photoPath,
      photoClientUuid: photoClientUuid ?? this.photoClientUuid,
      photoUploaded: photoUploaded ?? this.photoUploaded,
      hookSize: hookSize ?? this.hookSize,
      technique: technique ?? this.technique,
      depthM: depthM ?? this.depthM,
      waterTempC: waterTempC ?? this.waterTempC,
      tideState: tideState ?? this.tideState,
      weatherCode: weatherCode ?? this.weatherCode,
      airTempC: airTempC ?? this.airTempC,
      windKmh: windKmh ?? this.windKmh,
      windDirDeg: windDirDeg ?? this.windDirDeg,
      waveM: waveM ?? this.waveM,
      waterType: waterType ?? this.waterType,
      areaLat: areaLat ?? this.areaLat,
      areaLng: areaLng ?? this.areaLng,
      trackId: trackId ?? this.trackId,
      tripId: tripId ?? this.tripId,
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
    if (clientUuid.present) {
      map['client_uuid'] = Variable<String>(clientUuid.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (pendingDelete.present) {
      map['pending_delete'] = Variable<bool>(pendingDelete.value);
    }
    if (speciesName.present) {
      map['species_name'] = Variable<String>(speciesName.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (photoClientUuid.present) {
      map['photo_client_uuid'] = Variable<String>(photoClientUuid.value);
    }
    if (photoUploaded.present) {
      map['photo_uploaded'] = Variable<bool>(photoUploaded.value);
    }
    if (hookSize.present) {
      map['hook_size'] = Variable<String>(hookSize.value);
    }
    if (technique.present) {
      map['technique'] = Variable<String>(technique.value);
    }
    if (depthM.present) {
      map['depth_m'] = Variable<double>(depthM.value);
    }
    if (waterTempC.present) {
      map['water_temp_c'] = Variable<double>(waterTempC.value);
    }
    if (tideState.present) {
      map['tide_state'] = Variable<String>(tideState.value);
    }
    if (weatherCode.present) {
      map['weather_code'] = Variable<int>(weatherCode.value);
    }
    if (airTempC.present) {
      map['air_temp_c'] = Variable<double>(airTempC.value);
    }
    if (windKmh.present) {
      map['wind_kmh'] = Variable<double>(windKmh.value);
    }
    if (windDirDeg.present) {
      map['wind_dir_deg'] = Variable<double>(windDirDeg.value);
    }
    if (waveM.present) {
      map['wave_m'] = Variable<double>(waveM.value);
    }
    if (waterType.present) {
      map['water_type'] = Variable<String>(waterType.value);
    }
    if (areaLat.present) {
      map['area_lat'] = Variable<double>(areaLat.value);
    }
    if (areaLng.present) {
      map['area_lng'] = Variable<double>(areaLng.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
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
          ..write('createdAt: $createdAt, ')
          ..write('clientUuid: $clientUuid, ')
          ..write('ownerId: $ownerId, ')
          ..write('serverId: $serverId, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncState: $syncState, ')
          ..write('pendingDelete: $pendingDelete, ')
          ..write('speciesName: $speciesName, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoClientUuid: $photoClientUuid, ')
          ..write('photoUploaded: $photoUploaded, ')
          ..write('hookSize: $hookSize, ')
          ..write('technique: $technique, ')
          ..write('depthM: $depthM, ')
          ..write('waterTempC: $waterTempC, ')
          ..write('tideState: $tideState, ')
          ..write('weatherCode: $weatherCode, ')
          ..write('airTempC: $airTempC, ')
          ..write('windKmh: $windKmh, ')
          ..write('windDirDeg: $windDirDeg, ')
          ..write('waveM: $waveM, ')
          ..write('waterType: $waterType, ')
          ..write('areaLat: $areaLat, ')
          ..write('areaLng: $areaLng, ')
          ..write('trackId: $trackId, ')
          ..write('tripId: $tripId')
          ..write(')'))
        .toString();
  }
}

class $MySpotsTable extends MySpots with TableInfo<$MySpotsTable, MySpot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MySpotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _waterTypeMeta = const VerificationMeta(
    'waterType',
  );
  @override
  late final GeneratedColumn<String> waterType = GeneratedColumn<String>(
    'water_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    label,
    waterType,
    lat,
    lng,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'my_spots';
  @override
  VerificationContext validateIntegrity(
    Insertable<MySpot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('water_type')) {
      context.handle(
        _waterTypeMeta,
        waterType.isAcceptableOrUnknown(data['water_type']!, _waterTypeMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MySpot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MySpot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      waterType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}water_type'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
    );
  }

  @override
  $MySpotsTable createAlias(String alias) {
    return $MySpotsTable(attachedDatabase, alias);
  }
}

class MySpot extends DataClass implements Insertable<MySpot> {
  final String id;
  final String ownerId;
  final String label;
  final String? waterType;
  final double lat;
  final double lng;
  const MySpot({
    required this.id,
    required this.ownerId,
    required this.label,
    this.waterType,
    required this.lat,
    required this.lng,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || waterType != null) {
      map['water_type'] = Variable<String>(waterType);
    }
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    return map;
  }

  MySpotsCompanion toCompanion(bool nullToAbsent) {
    return MySpotsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      label: Value(label),
      waterType: waterType == null && nullToAbsent
          ? const Value.absent()
          : Value(waterType),
      lat: Value(lat),
      lng: Value(lng),
    );
  }

  factory MySpot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MySpot(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      label: serializer.fromJson<String>(json['label']),
      waterType: serializer.fromJson<String?>(json['waterType']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String>(ownerId),
      'label': serializer.toJson<String>(label),
      'waterType': serializer.toJson<String?>(waterType),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
    };
  }

  MySpot copyWith({
    String? id,
    String? ownerId,
    String? label,
    Value<String?> waterType = const Value.absent(),
    double? lat,
    double? lng,
  }) => MySpot(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    label: label ?? this.label,
    waterType: waterType.present ? waterType.value : this.waterType,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
  );
  MySpot copyWithCompanion(MySpotsCompanion data) {
    return MySpot(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      label: data.label.present ? data.label.value : this.label,
      waterType: data.waterType.present ? data.waterType.value : this.waterType,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MySpot(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('label: $label, ')
          ..write('waterType: $waterType, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ownerId, label, waterType, lat, lng);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MySpot &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.label == this.label &&
          other.waterType == this.waterType &&
          other.lat == this.lat &&
          other.lng == this.lng);
}

class MySpotsCompanion extends UpdateCompanion<MySpot> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> label;
  final Value<String?> waterType;
  final Value<double> lat;
  final Value<double> lng;
  final Value<int> rowid;
  const MySpotsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.label = const Value.absent(),
    this.waterType = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MySpotsCompanion.insert({
    required String id,
    required String ownerId,
    required String label,
    this.waterType = const Value.absent(),
    required double lat,
    required double lng,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       label = Value(label),
       lat = Value(lat),
       lng = Value(lng);
  static Insertable<MySpot> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? label,
    Expression<String>? waterType,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (label != null) 'label': label,
      if (waterType != null) 'water_type': waterType,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MySpotsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? label,
    Value<String?>? waterType,
    Value<double>? lat,
    Value<double>? lng,
    Value<int>? rowid,
  }) {
    return MySpotsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      label: label ?? this.label,
      waterType: waterType ?? this.waterType,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (waterType.present) {
      map['water_type'] = Variable<String>(waterType.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MySpotsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('label: $label, ')
          ..write('waterType: $waterType, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CatalogueSpeciesTable extends CatalogueSpecies
    with TableInfo<$CatalogueSpeciesTable, CatalogueEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogueSpeciesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commonNameMeta = const VerificationMeta(
    'commonName',
  );
  @override
  late final GeneratedColumn<String> commonName = GeneratedColumn<String>(
    'common_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _malayalamNameMeta = const VerificationMeta(
    'malayalamName',
  );
  @override
  late final GeneratedColumn<String> malayalamName = GeneratedColumn<String>(
    'malayalam_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scientificNameMeta = const VerificationMeta(
    'scientificName',
  );
  @override
  late final GeneratedColumn<String> scientificName = GeneratedColumn<String>(
    'scientific_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _habitatMeta = const VerificationMeta(
    'habitat',
  );
  @override
  late final GeneratedColumn<String> habitat = GeneratedColumn<String>(
    'habitat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    slug,
    locale,
    commonName,
    malayalamName,
    scientificName,
    habitat,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalogue_species';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogueEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('common_name')) {
      context.handle(
        _commonNameMeta,
        commonName.isAcceptableOrUnknown(data['common_name']!, _commonNameMeta),
      );
    } else if (isInserting) {
      context.missing(_commonNameMeta);
    }
    if (data.containsKey('malayalam_name')) {
      context.handle(
        _malayalamNameMeta,
        malayalamName.isAcceptableOrUnknown(
          data['malayalam_name']!,
          _malayalamNameMeta,
        ),
      );
    }
    if (data.containsKey('scientific_name')) {
      context.handle(
        _scientificNameMeta,
        scientificName.isAcceptableOrUnknown(
          data['scientific_name']!,
          _scientificNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scientificNameMeta);
    }
    if (data.containsKey('habitat')) {
      context.handle(
        _habitatMeta,
        habitat.isAcceptableOrUnknown(data['habitat']!, _habitatMeta),
      );
    } else if (isInserting) {
      context.missing(_habitatMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slug, locale};
  @override
  CatalogueEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogueEntry(
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      commonName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}common_name'],
      )!,
      malayalamName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}malayalam_name'],
      ),
      scientificName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scientific_name'],
      )!,
      habitat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habitat'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $CatalogueSpeciesTable createAlias(String alias) {
    return $CatalogueSpeciesTable(attachedDatabase, alias);
  }
}

class CatalogueEntry extends DataClass implements Insertable<CatalogueEntry> {
  final String slug;
  final String locale;
  final String commonName;
  final String? malayalamName;
  final String scientificName;
  final String habitat;
  final int sortOrder;
  const CatalogueEntry({
    required this.slug,
    required this.locale,
    required this.commonName,
    this.malayalamName,
    required this.scientificName,
    required this.habitat,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slug'] = Variable<String>(slug);
    map['locale'] = Variable<String>(locale);
    map['common_name'] = Variable<String>(commonName);
    if (!nullToAbsent || malayalamName != null) {
      map['malayalam_name'] = Variable<String>(malayalamName);
    }
    map['scientific_name'] = Variable<String>(scientificName);
    map['habitat'] = Variable<String>(habitat);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  CatalogueSpeciesCompanion toCompanion(bool nullToAbsent) {
    return CatalogueSpeciesCompanion(
      slug: Value(slug),
      locale: Value(locale),
      commonName: Value(commonName),
      malayalamName: malayalamName == null && nullToAbsent
          ? const Value.absent()
          : Value(malayalamName),
      scientificName: Value(scientificName),
      habitat: Value(habitat),
      sortOrder: Value(sortOrder),
    );
  }

  factory CatalogueEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogueEntry(
      slug: serializer.fromJson<String>(json['slug']),
      locale: serializer.fromJson<String>(json['locale']),
      commonName: serializer.fromJson<String>(json['commonName']),
      malayalamName: serializer.fromJson<String?>(json['malayalamName']),
      scientificName: serializer.fromJson<String>(json['scientificName']),
      habitat: serializer.fromJson<String>(json['habitat']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slug': serializer.toJson<String>(slug),
      'locale': serializer.toJson<String>(locale),
      'commonName': serializer.toJson<String>(commonName),
      'malayalamName': serializer.toJson<String?>(malayalamName),
      'scientificName': serializer.toJson<String>(scientificName),
      'habitat': serializer.toJson<String>(habitat),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  CatalogueEntry copyWith({
    String? slug,
    String? locale,
    String? commonName,
    Value<String?> malayalamName = const Value.absent(),
    String? scientificName,
    String? habitat,
    int? sortOrder,
  }) => CatalogueEntry(
    slug: slug ?? this.slug,
    locale: locale ?? this.locale,
    commonName: commonName ?? this.commonName,
    malayalamName: malayalamName.present
        ? malayalamName.value
        : this.malayalamName,
    scientificName: scientificName ?? this.scientificName,
    habitat: habitat ?? this.habitat,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  CatalogueEntry copyWithCompanion(CatalogueSpeciesCompanion data) {
    return CatalogueEntry(
      slug: data.slug.present ? data.slug.value : this.slug,
      locale: data.locale.present ? data.locale.value : this.locale,
      commonName: data.commonName.present
          ? data.commonName.value
          : this.commonName,
      malayalamName: data.malayalamName.present
          ? data.malayalamName.value
          : this.malayalamName,
      scientificName: data.scientificName.present
          ? data.scientificName.value
          : this.scientificName,
      habitat: data.habitat.present ? data.habitat.value : this.habitat,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogueEntry(')
          ..write('slug: $slug, ')
          ..write('locale: $locale, ')
          ..write('commonName: $commonName, ')
          ..write('malayalamName: $malayalamName, ')
          ..write('scientificName: $scientificName, ')
          ..write('habitat: $habitat, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    slug,
    locale,
    commonName,
    malayalamName,
    scientificName,
    habitat,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogueEntry &&
          other.slug == this.slug &&
          other.locale == this.locale &&
          other.commonName == this.commonName &&
          other.malayalamName == this.malayalamName &&
          other.scientificName == this.scientificName &&
          other.habitat == this.habitat &&
          other.sortOrder == this.sortOrder);
}

class CatalogueSpeciesCompanion extends UpdateCompanion<CatalogueEntry> {
  final Value<String> slug;
  final Value<String> locale;
  final Value<String> commonName;
  final Value<String?> malayalamName;
  final Value<String> scientificName;
  final Value<String> habitat;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const CatalogueSpeciesCompanion({
    this.slug = const Value.absent(),
    this.locale = const Value.absent(),
    this.commonName = const Value.absent(),
    this.malayalamName = const Value.absent(),
    this.scientificName = const Value.absent(),
    this.habitat = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatalogueSpeciesCompanion.insert({
    required String slug,
    required String locale,
    required String commonName,
    this.malayalamName = const Value.absent(),
    required String scientificName,
    required String habitat,
    required int sortOrder,
    this.rowid = const Value.absent(),
  }) : slug = Value(slug),
       locale = Value(locale),
       commonName = Value(commonName),
       scientificName = Value(scientificName),
       habitat = Value(habitat),
       sortOrder = Value(sortOrder);
  static Insertable<CatalogueEntry> custom({
    Expression<String>? slug,
    Expression<String>? locale,
    Expression<String>? commonName,
    Expression<String>? malayalamName,
    Expression<String>? scientificName,
    Expression<String>? habitat,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (slug != null) 'slug': slug,
      if (locale != null) 'locale': locale,
      if (commonName != null) 'common_name': commonName,
      if (malayalamName != null) 'malayalam_name': malayalamName,
      if (scientificName != null) 'scientific_name': scientificName,
      if (habitat != null) 'habitat': habitat,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CatalogueSpeciesCompanion copyWith({
    Value<String>? slug,
    Value<String>? locale,
    Value<String>? commonName,
    Value<String?>? malayalamName,
    Value<String>? scientificName,
    Value<String>? habitat,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return CatalogueSpeciesCompanion(
      slug: slug ?? this.slug,
      locale: locale ?? this.locale,
      commonName: commonName ?? this.commonName,
      malayalamName: malayalamName ?? this.malayalamName,
      scientificName: scientificName ?? this.scientificName,
      habitat: habitat ?? this.habitat,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (commonName.present) {
      map['common_name'] = Variable<String>(commonName.value);
    }
    if (malayalamName.present) {
      map['malayalam_name'] = Variable<String>(malayalamName.value);
    }
    if (scientificName.present) {
      map['scientific_name'] = Variable<String>(scientificName.value);
    }
    if (habitat.present) {
      map['habitat'] = Variable<String>(habitat.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogueSpeciesCompanion(')
          ..write('slug: $slug, ')
          ..write('locale: $locale, ')
          ..write('commonName: $commonName, ')
          ..write('malayalamName: $malayalamName, ')
          ..write('scientificName: $scientificName, ')
          ..write('habitat: $habitat, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TracksTable extends Tracks with TableInfo<$TracksTable, Track> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TracksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceMMeta = const VerificationMeta(
    'distanceM',
  );
  @override
  late final GeneratedColumn<double> distanceM = GeneratedColumn<double>(
    'distance_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _clientUuidMeta = const VerificationMeta(
    'clientUuid',
  );
  @override
  late final GeneratedColumn<String> clientUuid = GeneratedColumn<String>(
    'client_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  static const VerificationMeta _pendingDeleteMeta = const VerificationMeta(
    'pendingDelete',
  );
  @override
  late final GeneratedColumn<bool> pendingDelete = GeneratedColumn<bool>(
    'pending_delete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending_delete" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    startedAt,
    endedAt,
    distanceM,
    clientUuid,
    ownerId,
    serverId,
    syncState,
    pendingDelete,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Track> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('distance_m')) {
      context.handle(
        _distanceMMeta,
        distanceM.isAcceptableOrUnknown(data['distance_m']!, _distanceMMeta),
      );
    }
    if (data.containsKey('client_uuid')) {
      context.handle(
        _clientUuidMeta,
        clientUuid.isAcceptableOrUnknown(data['client_uuid']!, _clientUuidMeta),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    if (data.containsKey('pending_delete')) {
      context.handle(
        _pendingDeleteMeta,
        pendingDelete.isAcceptableOrUnknown(
          data['pending_delete']!,
          _pendingDeleteMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Track map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Track(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      distanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_m'],
      )!,
      clientUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_uuid'],
      ),
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
      pendingDelete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending_delete'],
      )!,
    );
  }

  @override
  $TracksTable createAlias(String alias) {
    return $TracksTable(attachedDatabase, alias);
  }
}

class Track extends DataClass implements Insertable<Track> {
  final int id;
  final String name;
  final DateTime startedAt;
  final DateTime? endedAt;
  final double distanceM;
  final String? clientUuid;
  final String? ownerId;
  final String? serverId;

  /// local (never sent), pending, synced or failed.
  final String syncState;
  final bool pendingDelete;
  const Track({
    required this.id,
    required this.name,
    required this.startedAt,
    this.endedAt,
    required this.distanceM,
    this.clientUuid,
    this.ownerId,
    this.serverId,
    required this.syncState,
    required this.pendingDelete,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['distance_m'] = Variable<double>(distanceM);
    if (!nullToAbsent || clientUuid != null) {
      map['client_uuid'] = Variable<String>(clientUuid);
    }
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    map['sync_state'] = Variable<String>(syncState);
    map['pending_delete'] = Variable<bool>(pendingDelete);
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      id: Value(id),
      name: Value(name),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      distanceM: Value(distanceM),
      clientUuid: clientUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(clientUuid),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      syncState: Value(syncState),
      pendingDelete: Value(pendingDelete),
    );
  }

  factory Track.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Track(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      distanceM: serializer.fromJson<double>(json['distanceM']),
      clientUuid: serializer.fromJson<String?>(json['clientUuid']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      syncState: serializer.fromJson<String>(json['syncState']),
      pendingDelete: serializer.fromJson<bool>(json['pendingDelete']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'distanceM': serializer.toJson<double>(distanceM),
      'clientUuid': serializer.toJson<String?>(clientUuid),
      'ownerId': serializer.toJson<String?>(ownerId),
      'serverId': serializer.toJson<String?>(serverId),
      'syncState': serializer.toJson<String>(syncState),
      'pendingDelete': serializer.toJson<bool>(pendingDelete),
    };
  }

  Track copyWith({
    int? id,
    String? name,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    double? distanceM,
    Value<String?> clientUuid = const Value.absent(),
    Value<String?> ownerId = const Value.absent(),
    Value<String?> serverId = const Value.absent(),
    String? syncState,
    bool? pendingDelete,
  }) => Track(
    id: id ?? this.id,
    name: name ?? this.name,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    distanceM: distanceM ?? this.distanceM,
    clientUuid: clientUuid.present ? clientUuid.value : this.clientUuid,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    serverId: serverId.present ? serverId.value : this.serverId,
    syncState: syncState ?? this.syncState,
    pendingDelete: pendingDelete ?? this.pendingDelete,
  );
  Track copyWithCompanion(TracksCompanion data) {
    return Track(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      distanceM: data.distanceM.present ? data.distanceM.value : this.distanceM,
      clientUuid: data.clientUuid.present
          ? data.clientUuid.value
          : this.clientUuid,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      pendingDelete: data.pendingDelete.present
          ? data.pendingDelete.value
          : this.pendingDelete,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Track(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceM: $distanceM, ')
          ..write('clientUuid: $clientUuid, ')
          ..write('ownerId: $ownerId, ')
          ..write('serverId: $serverId, ')
          ..write('syncState: $syncState, ')
          ..write('pendingDelete: $pendingDelete')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    startedAt,
    endedAt,
    distanceM,
    clientUuid,
    ownerId,
    serverId,
    syncState,
    pendingDelete,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Track &&
          other.id == this.id &&
          other.name == this.name &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.distanceM == this.distanceM &&
          other.clientUuid == this.clientUuid &&
          other.ownerId == this.ownerId &&
          other.serverId == this.serverId &&
          other.syncState == this.syncState &&
          other.pendingDelete == this.pendingDelete);
}

class TracksCompanion extends UpdateCompanion<Track> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<double> distanceM;
  final Value<String?> clientUuid;
  final Value<String?> ownerId;
  final Value<String?> serverId;
  final Value<String> syncState;
  final Value<bool> pendingDelete;
  const TracksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.clientUuid = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.syncState = const Value.absent(),
    this.pendingDelete = const Value.absent(),
  });
  TracksCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.clientUuid = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.syncState = const Value.absent(),
    this.pendingDelete = const Value.absent(),
  }) : name = Value(name),
       startedAt = Value(startedAt);
  static Insertable<Track> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<double>? distanceM,
    Expression<String>? clientUuid,
    Expression<String>? ownerId,
    Expression<String>? serverId,
    Expression<String>? syncState,
    Expression<bool>? pendingDelete,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (distanceM != null) 'distance_m': distanceM,
      if (clientUuid != null) 'client_uuid': clientUuid,
      if (ownerId != null) 'owner_id': ownerId,
      if (serverId != null) 'server_id': serverId,
      if (syncState != null) 'sync_state': syncState,
      if (pendingDelete != null) 'pending_delete': pendingDelete,
    });
  }

  TracksCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<double>? distanceM,
    Value<String?>? clientUuid,
    Value<String?>? ownerId,
    Value<String?>? serverId,
    Value<String>? syncState,
    Value<bool>? pendingDelete,
  }) {
    return TracksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      distanceM: distanceM ?? this.distanceM,
      clientUuid: clientUuid ?? this.clientUuid,
      ownerId: ownerId ?? this.ownerId,
      serverId: serverId ?? this.serverId,
      syncState: syncState ?? this.syncState,
      pendingDelete: pendingDelete ?? this.pendingDelete,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (distanceM.present) {
      map['distance_m'] = Variable<double>(distanceM.value);
    }
    if (clientUuid.present) {
      map['client_uuid'] = Variable<String>(clientUuid.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (pendingDelete.present) {
      map['pending_delete'] = Variable<bool>(pendingDelete.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceM: $distanceM, ')
          ..write('clientUuid: $clientUuid, ')
          ..write('ownerId: $ownerId, ')
          ..write('serverId: $serverId, ')
          ..write('syncState: $syncState, ')
          ..write('pendingDelete: $pendingDelete')
          ..write(')'))
        .toString();
  }
}

class $TrackPointsTable extends TrackPoints
    with TableInfo<$TrackPointsTable, TrackPoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackPointsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id)',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speedMsMeta = const VerificationMeta(
    'speedMs',
  );
  @override
  late final GeneratedColumn<double> speedMs = GeneratedColumn<double>(
    'speed_ms',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courseDegMeta = const VerificationMeta(
    'courseDeg',
  );
  @override
  late final GeneratedColumn<double> courseDeg = GeneratedColumn<double>(
    'course_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    trackId,
    at,
    lat,
    lng,
    speedMs,
    courseDeg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackPoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('speed_ms')) {
      context.handle(
        _speedMsMeta,
        speedMs.isAcceptableOrUnknown(data['speed_ms']!, _speedMsMeta),
      );
    }
    if (data.containsKey('course_deg')) {
      context.handle(
        _courseDegMeta,
        courseDeg.isAcceptableOrUnknown(data['course_deg']!, _courseDegMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrackPoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackPoint(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
      speedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_ms'],
      ),
      courseDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}course_deg'],
      ),
    );
  }

  @override
  $TrackPointsTable createAlias(String alias) {
    return $TrackPointsTable(attachedDatabase, alias);
  }
}

class TrackPoint extends DataClass implements Insertable<TrackPoint> {
  final int id;
  final int trackId;
  final DateTime at;
  final double lat;
  final double lng;
  final double? speedMs;
  final double? courseDeg;
  const TrackPoint({
    required this.id,
    required this.trackId,
    required this.at,
    required this.lat,
    required this.lng,
    this.speedMs,
    this.courseDeg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['track_id'] = Variable<int>(trackId);
    map['at'] = Variable<DateTime>(at);
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    if (!nullToAbsent || speedMs != null) {
      map['speed_ms'] = Variable<double>(speedMs);
    }
    if (!nullToAbsent || courseDeg != null) {
      map['course_deg'] = Variable<double>(courseDeg);
    }
    return map;
  }

  TrackPointsCompanion toCompanion(bool nullToAbsent) {
    return TrackPointsCompanion(
      id: Value(id),
      trackId: Value(trackId),
      at: Value(at),
      lat: Value(lat),
      lng: Value(lng),
      speedMs: speedMs == null && nullToAbsent
          ? const Value.absent()
          : Value(speedMs),
      courseDeg: courseDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(courseDeg),
    );
  }

  factory TrackPoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackPoint(
      id: serializer.fromJson<int>(json['id']),
      trackId: serializer.fromJson<int>(json['trackId']),
      at: serializer.fromJson<DateTime>(json['at']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      speedMs: serializer.fromJson<double?>(json['speedMs']),
      courseDeg: serializer.fromJson<double?>(json['courseDeg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'trackId': serializer.toJson<int>(trackId),
      'at': serializer.toJson<DateTime>(at),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'speedMs': serializer.toJson<double?>(speedMs),
      'courseDeg': serializer.toJson<double?>(courseDeg),
    };
  }

  TrackPoint copyWith({
    int? id,
    int? trackId,
    DateTime? at,
    double? lat,
    double? lng,
    Value<double?> speedMs = const Value.absent(),
    Value<double?> courseDeg = const Value.absent(),
  }) => TrackPoint(
    id: id ?? this.id,
    trackId: trackId ?? this.trackId,
    at: at ?? this.at,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    speedMs: speedMs.present ? speedMs.value : this.speedMs,
    courseDeg: courseDeg.present ? courseDeg.value : this.courseDeg,
  );
  TrackPoint copyWithCompanion(TrackPointsCompanion data) {
    return TrackPoint(
      id: data.id.present ? data.id.value : this.id,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      at: data.at.present ? data.at.value : this.at,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      speedMs: data.speedMs.present ? data.speedMs.value : this.speedMs,
      courseDeg: data.courseDeg.present ? data.courseDeg.value : this.courseDeg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackPoint(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('at: $at, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('speedMs: $speedMs, ')
          ..write('courseDeg: $courseDeg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, trackId, at, lat, lng, speedMs, courseDeg);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackPoint &&
          other.id == this.id &&
          other.trackId == this.trackId &&
          other.at == this.at &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.speedMs == this.speedMs &&
          other.courseDeg == this.courseDeg);
}

class TrackPointsCompanion extends UpdateCompanion<TrackPoint> {
  final Value<int> id;
  final Value<int> trackId;
  final Value<DateTime> at;
  final Value<double> lat;
  final Value<double> lng;
  final Value<double?> speedMs;
  final Value<double?> courseDeg;
  const TrackPointsCompanion({
    this.id = const Value.absent(),
    this.trackId = const Value.absent(),
    this.at = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.speedMs = const Value.absent(),
    this.courseDeg = const Value.absent(),
  });
  TrackPointsCompanion.insert({
    this.id = const Value.absent(),
    required int trackId,
    required DateTime at,
    required double lat,
    required double lng,
    this.speedMs = const Value.absent(),
    this.courseDeg = const Value.absent(),
  }) : trackId = Value(trackId),
       at = Value(at),
       lat = Value(lat),
       lng = Value(lng);
  static Insertable<TrackPoint> custom({
    Expression<int>? id,
    Expression<int>? trackId,
    Expression<DateTime>? at,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<double>? speedMs,
    Expression<double>? courseDeg,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trackId != null) 'track_id': trackId,
      if (at != null) 'at': at,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (speedMs != null) 'speed_ms': speedMs,
      if (courseDeg != null) 'course_deg': courseDeg,
    });
  }

  TrackPointsCompanion copyWith({
    Value<int>? id,
    Value<int>? trackId,
    Value<DateTime>? at,
    Value<double>? lat,
    Value<double>? lng,
    Value<double?>? speedMs,
    Value<double?>? courseDeg,
  }) {
    return TrackPointsCompanion(
      id: id ?? this.id,
      trackId: trackId ?? this.trackId,
      at: at ?? this.at,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      speedMs: speedMs ?? this.speedMs,
      courseDeg: courseDeg ?? this.courseDeg,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (speedMs.present) {
      map['speed_ms'] = Variable<double>(speedMs.value);
    }
    if (courseDeg.present) {
      map['course_deg'] = Variable<double>(courseDeg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackPointsCompanion(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('at: $at, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('speedMs: $speedMs, ')
          ..write('courseDeg: $courseDeg')
          ..write(')'))
        .toString();
  }
}

class $WaypointsTable extends Waypoints
    with TableInfo<$WaypointsTable, Waypoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaypointsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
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
  List<GeneratedColumn> get $columns => [id, name, lat, lng, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'waypoints';
  @override
  VerificationContext validateIntegrity(
    Insertable<Waypoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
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
  Waypoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Waypoint(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WaypointsTable createAlias(String alias) {
    return $WaypointsTable(attachedDatabase, alias);
  }
}

class Waypoint extends DataClass implements Insertable<Waypoint> {
  final int id;
  final String name;
  final double lat;
  final double lng;
  final DateTime createdAt;
  const Waypoint({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WaypointsCompanion toCompanion(bool nullToAbsent) {
    return WaypointsCompanion(
      id: Value(id),
      name: Value(name),
      lat: Value(lat),
      lng: Value(lng),
      createdAt: Value(createdAt),
    );
  }

  factory Waypoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Waypoint(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Waypoint copyWith({
    int? id,
    String? name,
    double? lat,
    double? lng,
    DateTime? createdAt,
  }) => Waypoint(
    id: id ?? this.id,
    name: name ?? this.name,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    createdAt: createdAt ?? this.createdAt,
  );
  Waypoint copyWithCompanion(WaypointsCompanion data) {
    return Waypoint(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Waypoint(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, lat, lng, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Waypoint &&
          other.id == this.id &&
          other.name == this.name &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.createdAt == this.createdAt);
}

class WaypointsCompanion extends UpdateCompanion<Waypoint> {
  final Value<int> id;
  final Value<String> name;
  final Value<double> lat;
  final Value<double> lng;
  final Value<DateTime> createdAt;
  const WaypointsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  WaypointsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required double lat,
    required double lng,
    required DateTime createdAt,
  }) : name = Value(name),
       lat = Value(lat),
       lng = Value(lng),
       createdAt = Value(createdAt);
  static Insertable<Waypoint> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  WaypointsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<double>? lat,
    Value<double>? lng,
    Value<DateTime>? createdAt,
  }) {
    return WaypointsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaypointsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TripPhotosTable extends TripPhotos
    with TableInfo<$TripPhotosTable, TripPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripPhotosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id)',
    ),
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, trackId, path, takenAt, lat, lng];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trip_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripPhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TripPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripPhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
    );
  }

  @override
  $TripPhotosTable createAlias(String alias) {
    return $TripPhotosTable(attachedDatabase, alias);
  }
}

class TripPhoto extends DataClass implements Insertable<TripPhoto> {
  final int id;
  final int trackId;
  final String path;
  final DateTime takenAt;
  final double? lat;
  final double? lng;
  const TripPhoto({
    required this.id,
    required this.trackId,
    required this.path,
    required this.takenAt,
    this.lat,
    this.lng,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['track_id'] = Variable<int>(trackId);
    map['path'] = Variable<String>(path);
    map['taken_at'] = Variable<DateTime>(takenAt);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    return map;
  }

  TripPhotosCompanion toCompanion(bool nullToAbsent) {
    return TripPhotosCompanion(
      id: Value(id),
      trackId: Value(trackId),
      path: Value(path),
      takenAt: Value(takenAt),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
    );
  }

  factory TripPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripPhoto(
      id: serializer.fromJson<int>(json['id']),
      trackId: serializer.fromJson<int>(json['trackId']),
      path: serializer.fromJson<String>(json['path']),
      takenAt: serializer.fromJson<DateTime>(json['takenAt']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'trackId': serializer.toJson<int>(trackId),
      'path': serializer.toJson<String>(path),
      'takenAt': serializer.toJson<DateTime>(takenAt),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
    };
  }

  TripPhoto copyWith({
    int? id,
    int? trackId,
    String? path,
    DateTime? takenAt,
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
  }) => TripPhoto(
    id: id ?? this.id,
    trackId: trackId ?? this.trackId,
    path: path ?? this.path,
    takenAt: takenAt ?? this.takenAt,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
  );
  TripPhoto copyWithCompanion(TripPhotosCompanion data) {
    return TripPhoto(
      id: data.id.present ? data.id.value : this.id,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      path: data.path.present ? data.path.value : this.path,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripPhoto(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('path: $path, ')
          ..write('takenAt: $takenAt, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, trackId, path, takenAt, lat, lng);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripPhoto &&
          other.id == this.id &&
          other.trackId == this.trackId &&
          other.path == this.path &&
          other.takenAt == this.takenAt &&
          other.lat == this.lat &&
          other.lng == this.lng);
}

class TripPhotosCompanion extends UpdateCompanion<TripPhoto> {
  final Value<int> id;
  final Value<int> trackId;
  final Value<String> path;
  final Value<DateTime> takenAt;
  final Value<double?> lat;
  final Value<double?> lng;
  const TripPhotosCompanion({
    this.id = const Value.absent(),
    this.trackId = const Value.absent(),
    this.path = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
  });
  TripPhotosCompanion.insert({
    this.id = const Value.absent(),
    required int trackId,
    required String path,
    required DateTime takenAt,
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
  }) : trackId = Value(trackId),
       path = Value(path),
       takenAt = Value(takenAt);
  static Insertable<TripPhoto> custom({
    Expression<int>? id,
    Expression<int>? trackId,
    Expression<String>? path,
    Expression<DateTime>? takenAt,
    Expression<double>? lat,
    Expression<double>? lng,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trackId != null) 'track_id': trackId,
      if (path != null) 'path': path,
      if (takenAt != null) 'taken_at': takenAt,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
    });
  }

  TripPhotosCompanion copyWith({
    Value<int>? id,
    Value<int>? trackId,
    Value<String>? path,
    Value<DateTime>? takenAt,
    Value<double?>? lat,
    Value<double?>? lng,
  }) {
    return TripPhotosCompanion(
      id: id ?? this.id,
      trackId: trackId ?? this.trackId,
      path: path ?? this.path,
      takenAt: takenAt ?? this.takenAt,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripPhotosCompanion(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('path: $path, ')
          ..write('takenAt: $takenAt, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDb extends GeneratedDatabase {
  _$LocalDb(QueryExecutor e) : super(e);
  $LocalDbManager get managers => $LocalDbManager(this);
  late final $LocalSettingsTable localSettings = $LocalSettingsTable(this);
  late final $CatchDraftsTable catchDrafts = $CatchDraftsTable(this);
  late final $MySpotsTable mySpots = $MySpotsTable(this);
  late final $CatalogueSpeciesTable catalogueSpecies = $CatalogueSpeciesTable(
    this,
  );
  late final $TracksTable tracks = $TracksTable(this);
  late final $TrackPointsTable trackPoints = $TrackPointsTable(this);
  late final $WaypointsTable waypoints = $WaypointsTable(this);
  late final $TripPhotosTable tripPhotos = $TripPhotosTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localSettings,
    catchDrafts,
    mySpots,
    catalogueSpecies,
    tracks,
    trackPoints,
    waypoints,
    tripPhotos,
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
      Value<String?> spotId,
      required DateTime caughtAt,
      Value<double?> weightKg,
      Value<double?> lengthCm,
      Value<String?> bait,
      Value<String?> note,
      Value<bool> released,
      Value<bool> isPrivate,
      Value<bool> hasPhoto,
      required DateTime createdAt,
      Value<String?> clientUuid,
      Value<String?> ownerId,
      Value<String?> serverId,
      Value<int?> serverVersion,
      Value<String> syncState,
      Value<bool> pendingDelete,
      Value<String?> speciesName,
      Value<String?> photoPath,
      Value<String?> photoClientUuid,
      Value<bool> photoUploaded,
      Value<String?> hookSize,
      Value<String?> technique,
      Value<double?> depthM,
      Value<double?> waterTempC,
      Value<String?> tideState,
      Value<int?> weatherCode,
      Value<double?> airTempC,
      Value<double?> windKmh,
      Value<double?> windDirDeg,
      Value<double?> waveM,
      Value<String?> waterType,
      Value<double?> areaLat,
      Value<double?> areaLng,
      Value<int?> trackId,
      Value<String?> tripId,
    });
typedef $$CatchDraftsTableUpdateCompanionBuilder =
    CatchDraftsCompanion Function({
      Value<int> id,
      Value<String?> speciesId,
      Value<String?> spotId,
      Value<DateTime> caughtAt,
      Value<double?> weightKg,
      Value<double?> lengthCm,
      Value<String?> bait,
      Value<String?> note,
      Value<bool> released,
      Value<bool> isPrivate,
      Value<bool> hasPhoto,
      Value<DateTime> createdAt,
      Value<String?> clientUuid,
      Value<String?> ownerId,
      Value<String?> serverId,
      Value<int?> serverVersion,
      Value<String> syncState,
      Value<bool> pendingDelete,
      Value<String?> speciesName,
      Value<String?> photoPath,
      Value<String?> photoClientUuid,
      Value<bool> photoUploaded,
      Value<String?> hookSize,
      Value<String?> technique,
      Value<double?> depthM,
      Value<double?> waterTempC,
      Value<String?> tideState,
      Value<int?> weatherCode,
      Value<double?> airTempC,
      Value<double?> windKmh,
      Value<double?> windDirDeg,
      Value<double?> waveM,
      Value<String?> waterType,
      Value<double?> areaLat,
      Value<double?> areaLng,
      Value<int?> trackId,
      Value<String?> tripId,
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

  ColumnFilters<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingDelete => $composableBuilder(
    column: $table.pendingDelete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get speciesName => $composableBuilder(
    column: $table.speciesName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoClientUuid => $composableBuilder(
    column: $table.photoClientUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get photoUploaded => $composableBuilder(
    column: $table.photoUploaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hookSize => $composableBuilder(
    column: $table.hookSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get technique => $composableBuilder(
    column: $table.technique,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get depthM => $composableBuilder(
    column: $table.depthM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waterTempC => $composableBuilder(
    column: $table.waterTempC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tideState => $composableBuilder(
    column: $table.tideState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weatherCode => $composableBuilder(
    column: $table.weatherCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get airTempC => $composableBuilder(
    column: $table.airTempC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get windKmh => $composableBuilder(
    column: $table.windKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get windDirDeg => $composableBuilder(
    column: $table.windDirDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waveM => $composableBuilder(
    column: $table.waveM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get waterType => $composableBuilder(
    column: $table.waterType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get areaLat => $composableBuilder(
    column: $table.areaLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get areaLng => $composableBuilder(
    column: $table.areaLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tripId => $composableBuilder(
    column: $table.tripId,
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

  ColumnOrderings<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingDelete => $composableBuilder(
    column: $table.pendingDelete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get speciesName => $composableBuilder(
    column: $table.speciesName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoClientUuid => $composableBuilder(
    column: $table.photoClientUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get photoUploaded => $composableBuilder(
    column: $table.photoUploaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hookSize => $composableBuilder(
    column: $table.hookSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get technique => $composableBuilder(
    column: $table.technique,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get depthM => $composableBuilder(
    column: $table.depthM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waterTempC => $composableBuilder(
    column: $table.waterTempC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tideState => $composableBuilder(
    column: $table.tideState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weatherCode => $composableBuilder(
    column: $table.weatherCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get airTempC => $composableBuilder(
    column: $table.airTempC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get windKmh => $composableBuilder(
    column: $table.windKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get windDirDeg => $composableBuilder(
    column: $table.windDirDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waveM => $composableBuilder(
    column: $table.waveM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waterType => $composableBuilder(
    column: $table.waterType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get areaLat => $composableBuilder(
    column: $table.areaLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get areaLng => $composableBuilder(
    column: $table.areaLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tripId => $composableBuilder(
    column: $table.tripId,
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

  GeneratedColumn<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<bool> get pendingDelete => $composableBuilder(
    column: $table.pendingDelete,
    builder: (column) => column,
  );

  GeneratedColumn<String> get speciesName => $composableBuilder(
    column: $table.speciesName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get photoClientUuid => $composableBuilder(
    column: $table.photoClientUuid,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get photoUploaded => $composableBuilder(
    column: $table.photoUploaded,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hookSize =>
      $composableBuilder(column: $table.hookSize, builder: (column) => column);

  GeneratedColumn<String> get technique =>
      $composableBuilder(column: $table.technique, builder: (column) => column);

  GeneratedColumn<double> get depthM =>
      $composableBuilder(column: $table.depthM, builder: (column) => column);

  GeneratedColumn<double> get waterTempC => $composableBuilder(
    column: $table.waterTempC,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tideState =>
      $composableBuilder(column: $table.tideState, builder: (column) => column);

  GeneratedColumn<int> get weatherCode => $composableBuilder(
    column: $table.weatherCode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get airTempC =>
      $composableBuilder(column: $table.airTempC, builder: (column) => column);

  GeneratedColumn<double> get windKmh =>
      $composableBuilder(column: $table.windKmh, builder: (column) => column);

  GeneratedColumn<double> get windDirDeg => $composableBuilder(
    column: $table.windDirDeg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get waveM =>
      $composableBuilder(column: $table.waveM, builder: (column) => column);

  GeneratedColumn<String> get waterType =>
      $composableBuilder(column: $table.waterType, builder: (column) => column);

  GeneratedColumn<double> get areaLat =>
      $composableBuilder(column: $table.areaLat, builder: (column) => column);

  GeneratedColumn<double> get areaLng =>
      $composableBuilder(column: $table.areaLng, builder: (column) => column);

  GeneratedColumn<int> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);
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
                Value<String?> spotId = const Value.absent(),
                Value<DateTime> caughtAt = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> lengthCm = const Value.absent(),
                Value<String?> bait = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> released = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<bool> hasPhoto = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> clientUuid = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<bool> pendingDelete = const Value.absent(),
                Value<String?> speciesName = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoClientUuid = const Value.absent(),
                Value<bool> photoUploaded = const Value.absent(),
                Value<String?> hookSize = const Value.absent(),
                Value<String?> technique = const Value.absent(),
                Value<double?> depthM = const Value.absent(),
                Value<double?> waterTempC = const Value.absent(),
                Value<String?> tideState = const Value.absent(),
                Value<int?> weatherCode = const Value.absent(),
                Value<double?> airTempC = const Value.absent(),
                Value<double?> windKmh = const Value.absent(),
                Value<double?> windDirDeg = const Value.absent(),
                Value<double?> waveM = const Value.absent(),
                Value<String?> waterType = const Value.absent(),
                Value<double?> areaLat = const Value.absent(),
                Value<double?> areaLng = const Value.absent(),
                Value<int?> trackId = const Value.absent(),
                Value<String?> tripId = const Value.absent(),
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
                clientUuid: clientUuid,
                ownerId: ownerId,
                serverId: serverId,
                serverVersion: serverVersion,
                syncState: syncState,
                pendingDelete: pendingDelete,
                speciesName: speciesName,
                photoPath: photoPath,
                photoClientUuid: photoClientUuid,
                photoUploaded: photoUploaded,
                hookSize: hookSize,
                technique: technique,
                depthM: depthM,
                waterTempC: waterTempC,
                tideState: tideState,
                weatherCode: weatherCode,
                airTempC: airTempC,
                windKmh: windKmh,
                windDirDeg: windDirDeg,
                waveM: waveM,
                waterType: waterType,
                areaLat: areaLat,
                areaLng: areaLng,
                trackId: trackId,
                tripId: tripId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> speciesId = const Value.absent(),
                Value<String?> spotId = const Value.absent(),
                required DateTime caughtAt,
                Value<double?> weightKg = const Value.absent(),
                Value<double?> lengthCm = const Value.absent(),
                Value<String?> bait = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> released = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<bool> hasPhoto = const Value.absent(),
                required DateTime createdAt,
                Value<String?> clientUuid = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<bool> pendingDelete = const Value.absent(),
                Value<String?> speciesName = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> photoClientUuid = const Value.absent(),
                Value<bool> photoUploaded = const Value.absent(),
                Value<String?> hookSize = const Value.absent(),
                Value<String?> technique = const Value.absent(),
                Value<double?> depthM = const Value.absent(),
                Value<double?> waterTempC = const Value.absent(),
                Value<String?> tideState = const Value.absent(),
                Value<int?> weatherCode = const Value.absent(),
                Value<double?> airTempC = const Value.absent(),
                Value<double?> windKmh = const Value.absent(),
                Value<double?> windDirDeg = const Value.absent(),
                Value<double?> waveM = const Value.absent(),
                Value<String?> waterType = const Value.absent(),
                Value<double?> areaLat = const Value.absent(),
                Value<double?> areaLng = const Value.absent(),
                Value<int?> trackId = const Value.absent(),
                Value<String?> tripId = const Value.absent(),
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
                clientUuid: clientUuid,
                ownerId: ownerId,
                serverId: serverId,
                serverVersion: serverVersion,
                syncState: syncState,
                pendingDelete: pendingDelete,
                speciesName: speciesName,
                photoPath: photoPath,
                photoClientUuid: photoClientUuid,
                photoUploaded: photoUploaded,
                hookSize: hookSize,
                technique: technique,
                depthM: depthM,
                waterTempC: waterTempC,
                tideState: tideState,
                weatherCode: weatherCode,
                airTempC: airTempC,
                windKmh: windKmh,
                windDirDeg: windDirDeg,
                waveM: waveM,
                waterType: waterType,
                areaLat: areaLat,
                areaLng: areaLng,
                trackId: trackId,
                tripId: tripId,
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
typedef $$MySpotsTableCreateCompanionBuilder = MySpotsCompanion Function({
  required String id,
  required String ownerId,
  required String label,
  Value<String?> waterType,
  required double lat,
  required double lng,
  Value<int> rowid,
});
typedef $$MySpotsTableUpdateCompanionBuilder = MySpotsCompanion Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> label,
  Value<String?> waterType,
  Value<double> lat,
  Value<double> lng,
  Value<int> rowid,
});

class $$MySpotsTableFilterComposer extends Composer<_$LocalDb, $MySpotsTable> {
  $$MySpotsTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get waterType => $composableBuilder(
    column: $table.waterType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MySpotsTableOrderingComposer
    extends Composer<_$LocalDb, $MySpotsTable> {
  $$MySpotsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waterType => $composableBuilder(
    column: $table.waterType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MySpotsTableAnnotationComposer
    extends Composer<_$LocalDb, $MySpotsTable> {
  $$MySpotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get waterType =>
      $composableBuilder(column: $table.waterType, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);
}

class $$MySpotsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $MySpotsTable,
          MySpot,
          $$MySpotsTableFilterComposer,
          $$MySpotsTableOrderingComposer,
          $$MySpotsTableAnnotationComposer,
          $$MySpotsTableCreateCompanionBuilder,
          $$MySpotsTableUpdateCompanionBuilder,
          (MySpot, BaseReferences<_$LocalDb, $MySpotsTable, MySpot>),
          MySpot,
          PrefetchHooks Function()
        > {
  $$MySpotsTableTableManager(_$LocalDb db, $MySpotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MySpotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MySpotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MySpotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> waterType = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MySpotsCompanion(
                id: id,
                ownerId: ownerId,
                label: label,
                waterType: waterType,
                lat: lat,
                lng: lng,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String label,
                Value<String?> waterType = const Value.absent(),
                required double lat,
                required double lng,
                Value<int> rowid = const Value.absent(),
              }) => MySpotsCompanion.insert(
                id: id,
                ownerId: ownerId,
                label: label,
                waterType: waterType,
                lat: lat,
                lng: lng,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MySpotsTable, MySpot>(table),
                  BaseReferences<_$LocalDb, $MySpotsTable, MySpot>(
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

typedef $$MySpotsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $MySpotsTable,
      MySpot,
      $$MySpotsTableFilterComposer,
      $$MySpotsTableOrderingComposer,
      $$MySpotsTableAnnotationComposer,
      $$MySpotsTableCreateCompanionBuilder,
      $$MySpotsTableUpdateCompanionBuilder,
      (MySpot, BaseReferences<_$LocalDb, $MySpotsTable, MySpot>),
      MySpot,
      PrefetchHooks Function()
    >;
typedef $$CatalogueSpeciesTableCreateCompanionBuilder =
    CatalogueSpeciesCompanion Function({
      required String slug,
      required String locale,
      required String commonName,
      Value<String?> malayalamName,
      required String scientificName,
      required String habitat,
      required int sortOrder,
      Value<int> rowid,
    });
typedef $$CatalogueSpeciesTableUpdateCompanionBuilder =
    CatalogueSpeciesCompanion Function({
      Value<String> slug,
      Value<String> locale,
      Value<String> commonName,
      Value<String?> malayalamName,
      Value<String> scientificName,
      Value<String> habitat,
      Value<int> sortOrder,
      Value<int> rowid,
    });

class $$CatalogueSpeciesTableFilterComposer
    extends Composer<_$LocalDb, $CatalogueSpeciesTable> {
  $$CatalogueSpeciesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commonName => $composableBuilder(
    column: $table.commonName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get malayalamName => $composableBuilder(
    column: $table.malayalamName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scientificName => $composableBuilder(
    column: $table.scientificName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get habitat => $composableBuilder(
    column: $table.habitat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CatalogueSpeciesTableOrderingComposer
    extends Composer<_$LocalDb, $CatalogueSpeciesTable> {
  $$CatalogueSpeciesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commonName => $composableBuilder(
    column: $table.commonName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get malayalamName => $composableBuilder(
    column: $table.malayalamName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scientificName => $composableBuilder(
    column: $table.scientificName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get habitat => $composableBuilder(
    column: $table.habitat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CatalogueSpeciesTableAnnotationComposer
    extends Composer<_$LocalDb, $CatalogueSpeciesTable> {
  $$CatalogueSpeciesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);

  GeneratedColumn<String> get commonName => $composableBuilder(
    column: $table.commonName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get malayalamName => $composableBuilder(
    column: $table.malayalamName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scientificName => $composableBuilder(
    column: $table.scientificName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get habitat =>
      $composableBuilder(column: $table.habitat, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$CatalogueSpeciesTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $CatalogueSpeciesTable,
          CatalogueEntry,
          $$CatalogueSpeciesTableFilterComposer,
          $$CatalogueSpeciesTableOrderingComposer,
          $$CatalogueSpeciesTableAnnotationComposer,
          $$CatalogueSpeciesTableCreateCompanionBuilder,
          $$CatalogueSpeciesTableUpdateCompanionBuilder,
          (
            CatalogueEntry,
            BaseReferences<_$LocalDb, $CatalogueSpeciesTable, CatalogueEntry>,
          ),
          CatalogueEntry,
          PrefetchHooks Function()
        > {
  $$CatalogueSpeciesTableTableManager(
    _$LocalDb db,
    $CatalogueSpeciesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogueSpeciesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogueSpeciesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogueSpeciesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> slug = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<String> commonName = const Value.absent(),
                Value<String?> malayalamName = const Value.absent(),
                Value<String> scientificName = const Value.absent(),
                Value<String> habitat = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogueSpeciesCompanion(
                slug: slug,
                locale: locale,
                commonName: commonName,
                malayalamName: malayalamName,
                scientificName: scientificName,
                habitat: habitat,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String slug,
                required String locale,
                required String commonName,
                Value<String?> malayalamName = const Value.absent(),
                required String scientificName,
                required String habitat,
                required int sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => CatalogueSpeciesCompanion.insert(
                slug: slug,
                locale: locale,
                commonName: commonName,
                malayalamName: malayalamName,
                scientificName: scientificName,
                habitat: habitat,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatalogueSpeciesTable, CatalogueEntry>(table),
                  BaseReferences<
                    _$LocalDb,
                    $CatalogueSpeciesTable,
                    CatalogueEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CatalogueSpeciesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $CatalogueSpeciesTable,
      CatalogueEntry,
      $$CatalogueSpeciesTableFilterComposer,
      $$CatalogueSpeciesTableOrderingComposer,
      $$CatalogueSpeciesTableAnnotationComposer,
      $$CatalogueSpeciesTableCreateCompanionBuilder,
      $$CatalogueSpeciesTableUpdateCompanionBuilder,
      (
        CatalogueEntry,
        BaseReferences<_$LocalDb, $CatalogueSpeciesTable, CatalogueEntry>,
      ),
      CatalogueEntry,
      PrefetchHooks Function()
    >;
typedef $$TracksTableCreateCompanionBuilder = TracksCompanion Function({
  Value<int> id,
  required String name,
  required DateTime startedAt,
  Value<DateTime?> endedAt,
  Value<double> distanceM,
  Value<String?> clientUuid,
  Value<String?> ownerId,
  Value<String?> serverId,
  Value<String> syncState,
  Value<bool> pendingDelete,
});
typedef $$TracksTableUpdateCompanionBuilder = TracksCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<DateTime> startedAt,
  Value<DateTime?> endedAt,
  Value<double> distanceM,
  Value<String?> clientUuid,
  Value<String?> ownerId,
  Value<String?> serverId,
  Value<String> syncState,
  Value<bool> pendingDelete,
});

final class $$TracksTableReferences
    extends BaseReferences<_$LocalDb, $TracksTable, Track> {
  $$TracksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TrackPointsTable, List<TrackPoint>>
  _trackPointsRefsTable(_$LocalDb db) => MultiTypedResultKey.fromTable(
    db.trackPoints,
    aliasName: 'tracks__id__track_points__track_id',
  );

  $$TrackPointsTableProcessedTableManager get trackPointsRefs {
    final manager = $$TrackPointsTableTableManager(
      $_db,
      $_db.trackPoints,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trackPointsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TripPhotosTable, List<TripPhoto>>
  _tripPhotosRefsTable(_$LocalDb db) => MultiTypedResultKey.fromTable(
    db.tripPhotos,
    aliasName: 'tracks__id__trip_photos__track_id',
  );

  $$TripPhotosTableProcessedTableManager get tripPhotosRefs {
    final manager = $$TripPhotosTableTableManager(
      $_db,
      $_db.tripPhotos,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tripPhotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TracksTableFilterComposer extends Composer<_$LocalDb, $TracksTable> {
  $$TracksTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendingDelete => $composableBuilder(
    column: $table.pendingDelete,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> trackPointsRefs(
    Expression<bool> Function($$TrackPointsTableFilterComposer f) f,
  ) {
    final $$TrackPointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackPoints,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackPointsTableFilterComposer(
            $db: $db,
            $table: $db.trackPoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tripPhotosRefs(
    Expression<bool> Function($$TripPhotosTableFilterComposer f) f,
  ) {
    final $$TripPhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tripPhotos,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripPhotosTableFilterComposer(
            $db: $db,
            $table: $db.tripPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TracksTableOrderingComposer extends Composer<_$LocalDb, $TracksTable> {
  $$TracksTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendingDelete => $composableBuilder(
    column: $table.pendingDelete,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TracksTableAnnotationComposer
    extends Composer<_$LocalDb, $TracksTable> {
  $$TracksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<double> get distanceM =>
      $composableBuilder(column: $table.distanceM, builder: (column) => column);

  GeneratedColumn<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<bool> get pendingDelete => $composableBuilder(
    column: $table.pendingDelete,
    builder: (column) => column,
  );

  Expression<T> trackPointsRefs<T extends Object>(
    Expression<T> Function($$TrackPointsTableAnnotationComposer a) f,
  ) {
    final $$TrackPointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trackPoints,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrackPointsTableAnnotationComposer(
            $db: $db,
            $table: $db.trackPoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tripPhotosRefs<T extends Object>(
    Expression<T> Function($$TripPhotosTableAnnotationComposer a) f,
  ) {
    final $$TripPhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tripPhotos,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripPhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.tripPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TracksTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $TracksTable,
          Track,
          $$TracksTableFilterComposer,
          $$TracksTableOrderingComposer,
          $$TracksTableAnnotationComposer,
          $$TracksTableCreateCompanionBuilder,
          $$TracksTableUpdateCompanionBuilder,
          (Track, $$TracksTableReferences),
          Track,
          PrefetchHooks Function({bool trackPointsRefs, bool tripPhotosRefs})
        > {
  $$TracksTableTableManager(_$LocalDb db, $TracksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<double> distanceM = const Value.absent(),
                Value<String?> clientUuid = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<bool> pendingDelete = const Value.absent(),
              }) => TracksCompanion(
                id: id,
                name: name,
                startedAt: startedAt,
                endedAt: endedAt,
                distanceM: distanceM,
                clientUuid: clientUuid,
                ownerId: ownerId,
                serverId: serverId,
                syncState: syncState,
                pendingDelete: pendingDelete,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                Value<double> distanceM = const Value.absent(),
                Value<String?> clientUuid = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<bool> pendingDelete = const Value.absent(),
              }) => TracksCompanion.insert(
                id: id,
                name: name,
                startedAt: startedAt,
                endedAt: endedAt,
                distanceM: distanceM,
                clientUuid: clientUuid,
                ownerId: ownerId,
                serverId: serverId,
                syncState: syncState,
                pendingDelete: pendingDelete,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TracksTable, Track>(table),
                  $$TracksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({trackPointsRefs = false, tripPhotosRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (trackPointsRefs) db.trackPoints,
                    if (tripPhotosRefs) db.tripPhotos,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (trackPointsRefs)
                        await $_getPrefetchedDataByColumns<
                          Track,
                          $TracksTable,
                          TrackPoint,
                          $TrackPointsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._trackPointsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).trackPointsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                      if (tripPhotosRefs)
                        await $_getPrefetchedDataByColumns<
                          Track,
                          $TracksTable,
                          TripPhoto,
                          $TripPhotosTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._tripPhotosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).tripPhotosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TracksTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $TracksTable,
      Track,
      $$TracksTableFilterComposer,
      $$TracksTableOrderingComposer,
      $$TracksTableAnnotationComposer,
      $$TracksTableCreateCompanionBuilder,
      $$TracksTableUpdateCompanionBuilder,
      (Track, $$TracksTableReferences),
      Track,
      PrefetchHooks Function({bool trackPointsRefs, bool tripPhotosRefs})
    >;
typedef $$TrackPointsTableCreateCompanionBuilder =
    TrackPointsCompanion Function({
      Value<int> id,
      required int trackId,
      required DateTime at,
      required double lat,
      required double lng,
      Value<double?> speedMs,
      Value<double?> courseDeg,
    });
typedef $$TrackPointsTableUpdateCompanionBuilder =
    TrackPointsCompanion Function({
      Value<int> id,
      Value<int> trackId,
      Value<DateTime> at,
      Value<double> lat,
      Value<double> lng,
      Value<double?> speedMs,
      Value<double?> courseDeg,
    });

final class $$TrackPointsTableReferences
    extends BaseReferences<_$LocalDb, $TrackPointsTable, TrackPoint> {
  $$TrackPointsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TracksTable _trackIdTable(_$LocalDb db) =>
      db.tracks.createAlias('track_points__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<int>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrackPointsTableFilterComposer
    extends Composer<_$LocalDb, $TrackPointsTable> {
  $$TrackPointsTableFilterComposer({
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

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedMs => $composableBuilder(
    column: $table.speedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get courseDeg => $composableBuilder(
    column: $table.courseDeg,
    builder: (column) => ColumnFilters(column),
  );

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackPointsTableOrderingComposer
    extends Composer<_$LocalDb, $TrackPointsTable> {
  $$TrackPointsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedMs => $composableBuilder(
    column: $table.speedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get courseDeg => $composableBuilder(
    column: $table.courseDeg,
    builder: (column) => ColumnOrderings(column),
  );

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackPointsTableAnnotationComposer
    extends Composer<_$LocalDb, $TrackPointsTable> {
  $$TrackPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<double> get speedMs =>
      $composableBuilder(column: $table.speedMs, builder: (column) => column);

  GeneratedColumn<double> get courseDeg =>
      $composableBuilder(column: $table.courseDeg, builder: (column) => column);

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrackPointsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $TrackPointsTable,
          TrackPoint,
          $$TrackPointsTableFilterComposer,
          $$TrackPointsTableOrderingComposer,
          $$TrackPointsTableAnnotationComposer,
          $$TrackPointsTableCreateCompanionBuilder,
          $$TrackPointsTableUpdateCompanionBuilder,
          (TrackPoint, $$TrackPointsTableReferences),
          TrackPoint,
          PrefetchHooks Function({bool trackId})
        > {
  $$TrackPointsTableTableManager(_$LocalDb db, $TrackPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> trackId = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<double?> speedMs = const Value.absent(),
                Value<double?> courseDeg = const Value.absent(),
              }) => TrackPointsCompanion(
                id: id,
                trackId: trackId,
                at: at,
                lat: lat,
                lng: lng,
                speedMs: speedMs,
                courseDeg: courseDeg,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int trackId,
                required DateTime at,
                required double lat,
                required double lng,
                Value<double?> speedMs = const Value.absent(),
                Value<double?> courseDeg = const Value.absent(),
              }) => TrackPointsCompanion.insert(
                id: id,
                trackId: trackId,
                at: at,
                lat: lat,
                lng: lng,
                speedMs: speedMs,
                courseDeg: courseDeg,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackPointsTable, TrackPoint>(table),
                  $$TrackPointsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false}) {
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
                    if (trackId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.trackId,
                        referencedTable: $$TrackPointsTableReferences
                            ._trackIdTable(db),
                        referencedColumn: $$TrackPointsTableReferences
                            ._trackIdTable(db)
                            .id,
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

typedef $$TrackPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $TrackPointsTable,
      TrackPoint,
      $$TrackPointsTableFilterComposer,
      $$TrackPointsTableOrderingComposer,
      $$TrackPointsTableAnnotationComposer,
      $$TrackPointsTableCreateCompanionBuilder,
      $$TrackPointsTableUpdateCompanionBuilder,
      (TrackPoint, $$TrackPointsTableReferences),
      TrackPoint,
      PrefetchHooks Function({bool trackId})
    >;
typedef $$WaypointsTableCreateCompanionBuilder = WaypointsCompanion Function({
  Value<int> id,
  required String name,
  required double lat,
  required double lng,
  required DateTime createdAt,
});
typedef $$WaypointsTableUpdateCompanionBuilder = WaypointsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<double> lat,
  Value<double> lng,
  Value<DateTime> createdAt,
});

class $$WaypointsTableFilterComposer
    extends Composer<_$LocalDb, $WaypointsTable> {
  $$WaypointsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaypointsTableOrderingComposer
    extends Composer<_$LocalDb, $WaypointsTable> {
  $$WaypointsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaypointsTableAnnotationComposer
    extends Composer<_$LocalDb, $WaypointsTable> {
  $$WaypointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WaypointsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $WaypointsTable,
          Waypoint,
          $$WaypointsTableFilterComposer,
          $$WaypointsTableOrderingComposer,
          $$WaypointsTableAnnotationComposer,
          $$WaypointsTableCreateCompanionBuilder,
          $$WaypointsTableUpdateCompanionBuilder,
          (Waypoint, BaseReferences<_$LocalDb, $WaypointsTable, Waypoint>),
          Waypoint,
          PrefetchHooks Function()
        > {
  $$WaypointsTableTableManager(_$LocalDb db, $WaypointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaypointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaypointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaypointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => WaypointsCompanion(
                id: id,
                name: name,
                lat: lat,
                lng: lng,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required double lat,
                required double lng,
                required DateTime createdAt,
              }) => WaypointsCompanion.insert(
                id: id,
                name: name,
                lat: lat,
                lng: lng,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WaypointsTable, Waypoint>(table),
                  BaseReferences<_$LocalDb, $WaypointsTable, Waypoint>(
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

typedef $$WaypointsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $WaypointsTable,
      Waypoint,
      $$WaypointsTableFilterComposer,
      $$WaypointsTableOrderingComposer,
      $$WaypointsTableAnnotationComposer,
      $$WaypointsTableCreateCompanionBuilder,
      $$WaypointsTableUpdateCompanionBuilder,
      (Waypoint, BaseReferences<_$LocalDb, $WaypointsTable, Waypoint>),
      Waypoint,
      PrefetchHooks Function()
    >;
typedef $$TripPhotosTableCreateCompanionBuilder = TripPhotosCompanion Function({
  Value<int> id,
  required int trackId,
  required String path,
  required DateTime takenAt,
  Value<double?> lat,
  Value<double?> lng,
});
typedef $$TripPhotosTableUpdateCompanionBuilder = TripPhotosCompanion Function({
  Value<int> id,
  Value<int> trackId,
  Value<String> path,
  Value<DateTime> takenAt,
  Value<double?> lat,
  Value<double?> lng,
});

final class $$TripPhotosTableReferences
    extends BaseReferences<_$LocalDb, $TripPhotosTable, TripPhoto> {
  $$TripPhotosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TracksTable _trackIdTable(_$LocalDb db) =>
      db.tracks.createAlias('trip_photos__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<int>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TripPhotosTableFilterComposer
    extends Composer<_$LocalDb, $TripPhotosTable> {
  $$TripPhotosTableFilterComposer({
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

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TripPhotosTableOrderingComposer
    extends Composer<_$LocalDb, $TripPhotosTable> {
  $$TripPhotosTableOrderingComposer({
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

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TripPhotosTableAnnotationComposer
    extends Composer<_$LocalDb, $TripPhotosTable> {
  $$TripPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TripPhotosTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $TripPhotosTable,
          TripPhoto,
          $$TripPhotosTableFilterComposer,
          $$TripPhotosTableOrderingComposer,
          $$TripPhotosTableAnnotationComposer,
          $$TripPhotosTableCreateCompanionBuilder,
          $$TripPhotosTableUpdateCompanionBuilder,
          (TripPhoto, $$TripPhotosTableReferences),
          TripPhoto,
          PrefetchHooks Function({bool trackId})
        > {
  $$TripPhotosTableTableManager(_$LocalDb db, $TripPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> trackId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<DateTime> takenAt = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
              }) => TripPhotosCompanion(
                id: id,
                trackId: trackId,
                path: path,
                takenAt: takenAt,
                lat: lat,
                lng: lng,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int trackId,
                required String path,
                required DateTime takenAt,
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
              }) => TripPhotosCompanion.insert(
                id: id,
                trackId: trackId,
                path: path,
                takenAt: takenAt,
                lat: lat,
                lng: lng,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripPhotosTable, TripPhoto>(table),
                  $$TripPhotosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false}) {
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
                    if (trackId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.trackId,
                        referencedTable: $$TripPhotosTableReferences
                            ._trackIdTable(db),
                        referencedColumn: $$TripPhotosTableReferences
                            ._trackIdTable(db)
                            .id,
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

typedef $$TripPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $TripPhotosTable,
      TripPhoto,
      $$TripPhotosTableFilterComposer,
      $$TripPhotosTableOrderingComposer,
      $$TripPhotosTableAnnotationComposer,
      $$TripPhotosTableCreateCompanionBuilder,
      $$TripPhotosTableUpdateCompanionBuilder,
      (TripPhoto, $$TripPhotosTableReferences),
      TripPhoto,
      PrefetchHooks Function({bool trackId})
    >;

class $LocalDbManager {
  final _$LocalDb _db;
  $LocalDbManager(this._db);
  $$LocalSettingsTableTableManager get localSettings =>
      $$LocalSettingsTableTableManager(_db, _db.localSettings);
  $$CatchDraftsTableTableManager get catchDrafts =>
      $$CatchDraftsTableTableManager(_db, _db.catchDrafts);
  $$MySpotsTableTableManager get mySpots =>
      $$MySpotsTableTableManager(_db, _db.mySpots);
  $$CatalogueSpeciesTableTableManager get catalogueSpecies =>
      $$CatalogueSpeciesTableTableManager(_db, _db.catalogueSpecies);
  $$TracksTableTableManager get tracks =>
      $$TracksTableTableManager(_db, _db.tracks);
  $$TrackPointsTableTableManager get trackPoints =>
      $$TrackPointsTableTableManager(_db, _db.trackPoints);
  $$WaypointsTableTableManager get waypoints =>
      $$WaypointsTableTableManager(_db, _db.waypoints);
  $$TripPhotosTableTableManager get tripPhotos =>
      $$TripPhotosTableTableManager(_db, _db.tripPhotos);
}
