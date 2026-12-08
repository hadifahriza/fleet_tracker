// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PositionSamplesTable extends PositionSamples
    with TableInfo<$PositionSamplesTable, PositionSample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PositionSamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _headingDegMeta = const VerificationMeta(
    'headingDeg',
  );
  @override
  late final GeneratedColumn<double> headingDeg = GeneratedColumn<double>(
    'heading_deg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speedKmhMeta = const VerificationMeta(
    'speedKmh',
  );
  @override
  late final GeneratedColumn<double> speedKmh = GeneratedColumn<double>(
    'speed_kmh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batteryPercentMeta = const VerificationMeta(
    'batteryPercent',
  );
  @override
  late final GeneratedColumn<int> batteryPercent = GeneratedColumn<int>(
    'battery_percent',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    vehicleId,
    latitude,
    longitude,
    headingDeg,
    speedKmh,
    batteryPercent,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'position_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<PositionSample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('heading_deg')) {
      context.handle(
        _headingDegMeta,
        headingDeg.isAcceptableOrUnknown(data['heading_deg']!, _headingDegMeta),
      );
    } else if (isInserting) {
      context.missing(_headingDegMeta);
    }
    if (data.containsKey('speed_kmh')) {
      context.handle(
        _speedKmhMeta,
        speedKmh.isAcceptableOrUnknown(data['speed_kmh']!, _speedKmhMeta),
      );
    } else if (isInserting) {
      context.missing(_speedKmhMeta);
    }
    if (data.containsKey('battery_percent')) {
      context.handle(
        _batteryPercentMeta,
        batteryPercent.isAcceptableOrUnknown(
          data['battery_percent']!,
          _batteryPercentMeta,
        ),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {vehicleId, recordedAt};
  @override
  PositionSample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PositionSample(
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      headingDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}heading_deg'],
      )!,
      speedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_kmh'],
      )!,
      batteryPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}battery_percent'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $PositionSamplesTable createAlias(String alias) {
    return $PositionSamplesTable(attachedDatabase, alias);
  }
}

class PositionSample extends DataClass implements Insertable<PositionSample> {
  final String vehicleId;
  final double latitude;
  final double longitude;
  final double headingDeg;
  final double speedKmh;
  final int? batteryPercent;
  final DateTime recordedAt;
  const PositionSample({
    required this.vehicleId,
    required this.latitude,
    required this.longitude,
    required this.headingDeg,
    required this.speedKmh,
    this.batteryPercent,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['heading_deg'] = Variable<double>(headingDeg);
    map['speed_kmh'] = Variable<double>(speedKmh);
    if (!nullToAbsent || batteryPercent != null) {
      map['battery_percent'] = Variable<int>(batteryPercent);
    }
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  PositionSamplesCompanion toCompanion(bool nullToAbsent) {
    return PositionSamplesCompanion(
      vehicleId: Value(vehicleId),
      latitude: Value(latitude),
      longitude: Value(longitude),
      headingDeg: Value(headingDeg),
      speedKmh: Value(speedKmh),
      batteryPercent: batteryPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(batteryPercent),
      recordedAt: Value(recordedAt),
    );
  }

  factory PositionSample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PositionSample(
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      headingDeg: serializer.fromJson<double>(json['headingDeg']),
      speedKmh: serializer.fromJson<double>(json['speedKmh']),
      batteryPercent: serializer.fromJson<int?>(json['batteryPercent']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'vehicleId': serializer.toJson<String>(vehicleId),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'headingDeg': serializer.toJson<double>(headingDeg),
      'speedKmh': serializer.toJson<double>(speedKmh),
      'batteryPercent': serializer.toJson<int?>(batteryPercent),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  PositionSample copyWith({
    String? vehicleId,
    double? latitude,
    double? longitude,
    double? headingDeg,
    double? speedKmh,
    Value<int?> batteryPercent = const Value.absent(),
    DateTime? recordedAt,
  }) => PositionSample(
    vehicleId: vehicleId ?? this.vehicleId,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    headingDeg: headingDeg ?? this.headingDeg,
    speedKmh: speedKmh ?? this.speedKmh,
    batteryPercent: batteryPercent.present
        ? batteryPercent.value
        : this.batteryPercent,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  PositionSample copyWithCompanion(PositionSamplesCompanion data) {
    return PositionSample(
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      headingDeg: data.headingDeg.present
          ? data.headingDeg.value
          : this.headingDeg,
      speedKmh: data.speedKmh.present ? data.speedKmh.value : this.speedKmh,
      batteryPercent: data.batteryPercent.present
          ? data.batteryPercent.value
          : this.batteryPercent,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PositionSample(')
          ..write('vehicleId: $vehicleId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('headingDeg: $headingDeg, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('batteryPercent: $batteryPercent, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    vehicleId,
    latitude,
    longitude,
    headingDeg,
    speedKmh,
    batteryPercent,
    recordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PositionSample &&
          other.vehicleId == this.vehicleId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.headingDeg == this.headingDeg &&
          other.speedKmh == this.speedKmh &&
          other.batteryPercent == this.batteryPercent &&
          other.recordedAt == this.recordedAt);
}

class PositionSamplesCompanion extends UpdateCompanion<PositionSample> {
  final Value<String> vehicleId;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> headingDeg;
  final Value<double> speedKmh;
  final Value<int?> batteryPercent;
  final Value<DateTime> recordedAt;
  final Value<int> rowid;
  const PositionSamplesCompanion({
    this.vehicleId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.headingDeg = const Value.absent(),
    this.speedKmh = const Value.absent(),
    this.batteryPercent = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PositionSamplesCompanion.insert({
    required String vehicleId,
    required double latitude,
    required double longitude,
    required double headingDeg,
    required double speedKmh,
    this.batteryPercent = const Value.absent(),
    required DateTime recordedAt,
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       latitude = Value(latitude),
       longitude = Value(longitude),
       headingDeg = Value(headingDeg),
       speedKmh = Value(speedKmh),
       recordedAt = Value(recordedAt);
  static Insertable<PositionSample> custom({
    Expression<String>? vehicleId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? headingDeg,
    Expression<double>? speedKmh,
    Expression<int>? batteryPercent,
    Expression<DateTime>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (headingDeg != null) 'heading_deg': headingDeg,
      if (speedKmh != null) 'speed_kmh': speedKmh,
      if (batteryPercent != null) 'battery_percent': batteryPercent,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PositionSamplesCompanion copyWith({
    Value<String>? vehicleId,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double>? headingDeg,
    Value<double>? speedKmh,
    Value<int?>? batteryPercent,
    Value<DateTime>? recordedAt,
    Value<int>? rowid,
  }) {
    return PositionSamplesCompanion(
      vehicleId: vehicleId ?? this.vehicleId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      headingDeg: headingDeg ?? this.headingDeg,
      speedKmh: speedKmh ?? this.speedKmh,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (headingDeg.present) {
      map['heading_deg'] = Variable<double>(headingDeg.value);
    }
    if (speedKmh.present) {
      map['speed_kmh'] = Variable<double>(speedKmh.value);
    }
    if (batteryPercent.present) {
      map['battery_percent'] = Variable<int>(batteryPercent.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PositionSamplesCompanion(')
          ..write('vehicleId: $vehicleId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('headingDeg: $headingDeg, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('batteryPercent: $batteryPercent, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingEntriesTable extends SettingEntries
    with TableInfo<$SettingEntriesTable, SettingEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'setting_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingEntry> instance, {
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
  SettingEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingEntry(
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
  $SettingEntriesTable createAlias(String alias) {
    return $SettingEntriesTable(attachedDatabase, alias);
  }
}

class SettingEntry extends DataClass implements Insertable<SettingEntry> {
  final String key;
  final String value;
  const SettingEntry({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingEntriesCompanion toCompanion(bool nullToAbsent) {
    return SettingEntriesCompanion(key: Value(key), value: Value(value));
  }

  factory SettingEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingEntry(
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

  SettingEntry copyWith({String? key, String? value}) =>
      SettingEntry(key: key ?? this.key, value: value ?? this.value);
  SettingEntry copyWithCompanion(SettingEntriesCompanion data) {
    return SettingEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingEntry(')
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
      (other is SettingEntry &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingEntriesCompanion extends UpdateCompanion<SettingEntry> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingEntriesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingEntriesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingEntry> custom({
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

  SettingEntriesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingEntriesCompanion(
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
    return (StringBuffer('SettingEntriesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GeofencesTable extends Geofences
    with TableInfo<$GeofencesTable, GeofenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GeofencesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _shapeMeta = const VerificationMeta('shape');
  @override
  late final GeneratedColumn<String> shape = GeneratedColumn<String>(
    'shape',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _centerLatitudeMeta = const VerificationMeta(
    'centerLatitude',
  );
  @override
  late final GeneratedColumn<double> centerLatitude = GeneratedColumn<double>(
    'center_latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _centerLongitudeMeta = const VerificationMeta(
    'centerLongitude',
  );
  @override
  late final GeneratedColumn<double> centerLongitude = GeneratedColumn<double>(
    'center_longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _radiusMetersMeta = const VerificationMeta(
    'radiusMeters',
  );
  @override
  late final GeneratedColumn<double> radiusMeters = GeneratedColumn<double>(
    'radius_meters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verticesJsonMeta = const VerificationMeta(
    'verticesJson',
  );
  @override
  late final GeneratedColumn<String> verticesJson = GeneratedColumn<String>(
    'vertices_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    shape,
    centerLatitude,
    centerLongitude,
    radiusMeters,
    verticesJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'geofences';
  @override
  VerificationContext validateIntegrity(
    Insertable<GeofenceRow> instance, {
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
    if (data.containsKey('shape')) {
      context.handle(
        _shapeMeta,
        shape.isAcceptableOrUnknown(data['shape']!, _shapeMeta),
      );
    } else if (isInserting) {
      context.missing(_shapeMeta);
    }
    if (data.containsKey('center_latitude')) {
      context.handle(
        _centerLatitudeMeta,
        centerLatitude.isAcceptableOrUnknown(
          data['center_latitude']!,
          _centerLatitudeMeta,
        ),
      );
    }
    if (data.containsKey('center_longitude')) {
      context.handle(
        _centerLongitudeMeta,
        centerLongitude.isAcceptableOrUnknown(
          data['center_longitude']!,
          _centerLongitudeMeta,
        ),
      );
    }
    if (data.containsKey('radius_meters')) {
      context.handle(
        _radiusMetersMeta,
        radiusMeters.isAcceptableOrUnknown(
          data['radius_meters']!,
          _radiusMetersMeta,
        ),
      );
    }
    if (data.containsKey('vertices_json')) {
      context.handle(
        _verticesJsonMeta,
        verticesJson.isAcceptableOrUnknown(
          data['vertices_json']!,
          _verticesJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GeofenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GeofenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      shape: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shape'],
      )!,
      centerLatitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}center_latitude'],
      ),
      centerLongitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}center_longitude'],
      ),
      radiusMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}radius_meters'],
      ),
      verticesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vertices_json'],
      ),
    );
  }

  @override
  $GeofencesTable createAlias(String alias) {
    return $GeofencesTable(attachedDatabase, alias);
  }
}

class GeofenceRow extends DataClass implements Insertable<GeofenceRow> {
  final String id;
  final String name;

  /// `circle` or `polygon`.
  final String shape;
  final double? centerLatitude;
  final double? centerLongitude;
  final double? radiusMeters;

  /// `[[lat, lng], ...]`. JSON instead of a child table: vertices are always
  /// read and written together with their zone.
  final String? verticesJson;
  const GeofenceRow({
    required this.id,
    required this.name,
    required this.shape,
    this.centerLatitude,
    this.centerLongitude,
    this.radiusMeters,
    this.verticesJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['shape'] = Variable<String>(shape);
    if (!nullToAbsent || centerLatitude != null) {
      map['center_latitude'] = Variable<double>(centerLatitude);
    }
    if (!nullToAbsent || centerLongitude != null) {
      map['center_longitude'] = Variable<double>(centerLongitude);
    }
    if (!nullToAbsent || radiusMeters != null) {
      map['radius_meters'] = Variable<double>(radiusMeters);
    }
    if (!nullToAbsent || verticesJson != null) {
      map['vertices_json'] = Variable<String>(verticesJson);
    }
    return map;
  }

  GeofencesCompanion toCompanion(bool nullToAbsent) {
    return GeofencesCompanion(
      id: Value(id),
      name: Value(name),
      shape: Value(shape),
      centerLatitude: centerLatitude == null && nullToAbsent
          ? const Value.absent()
          : Value(centerLatitude),
      centerLongitude: centerLongitude == null && nullToAbsent
          ? const Value.absent()
          : Value(centerLongitude),
      radiusMeters: radiusMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(radiusMeters),
      verticesJson: verticesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(verticesJson),
    );
  }

  factory GeofenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GeofenceRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      shape: serializer.fromJson<String>(json['shape']),
      centerLatitude: serializer.fromJson<double?>(json['centerLatitude']),
      centerLongitude: serializer.fromJson<double?>(json['centerLongitude']),
      radiusMeters: serializer.fromJson<double?>(json['radiusMeters']),
      verticesJson: serializer.fromJson<String?>(json['verticesJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'shape': serializer.toJson<String>(shape),
      'centerLatitude': serializer.toJson<double?>(centerLatitude),
      'centerLongitude': serializer.toJson<double?>(centerLongitude),
      'radiusMeters': serializer.toJson<double?>(radiusMeters),
      'verticesJson': serializer.toJson<String?>(verticesJson),
    };
  }

  GeofenceRow copyWith({
    String? id,
    String? name,
    String? shape,
    Value<double?> centerLatitude = const Value.absent(),
    Value<double?> centerLongitude = const Value.absent(),
    Value<double?> radiusMeters = const Value.absent(),
    Value<String?> verticesJson = const Value.absent(),
  }) => GeofenceRow(
    id: id ?? this.id,
    name: name ?? this.name,
    shape: shape ?? this.shape,
    centerLatitude: centerLatitude.present
        ? centerLatitude.value
        : this.centerLatitude,
    centerLongitude: centerLongitude.present
        ? centerLongitude.value
        : this.centerLongitude,
    radiusMeters: radiusMeters.present ? radiusMeters.value : this.radiusMeters,
    verticesJson: verticesJson.present ? verticesJson.value : this.verticesJson,
  );
  GeofenceRow copyWithCompanion(GeofencesCompanion data) {
    return GeofenceRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      shape: data.shape.present ? data.shape.value : this.shape,
      centerLatitude: data.centerLatitude.present
          ? data.centerLatitude.value
          : this.centerLatitude,
      centerLongitude: data.centerLongitude.present
          ? data.centerLongitude.value
          : this.centerLongitude,
      radiusMeters: data.radiusMeters.present
          ? data.radiusMeters.value
          : this.radiusMeters,
      verticesJson: data.verticesJson.present
          ? data.verticesJson.value
          : this.verticesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GeofenceRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shape: $shape, ')
          ..write('centerLatitude: $centerLatitude, ')
          ..write('centerLongitude: $centerLongitude, ')
          ..write('radiusMeters: $radiusMeters, ')
          ..write('verticesJson: $verticesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    shape,
    centerLatitude,
    centerLongitude,
    radiusMeters,
    verticesJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeofenceRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.shape == this.shape &&
          other.centerLatitude == this.centerLatitude &&
          other.centerLongitude == this.centerLongitude &&
          other.radiusMeters == this.radiusMeters &&
          other.verticesJson == this.verticesJson);
}

class GeofencesCompanion extends UpdateCompanion<GeofenceRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> shape;
  final Value<double?> centerLatitude;
  final Value<double?> centerLongitude;
  final Value<double?> radiusMeters;
  final Value<String?> verticesJson;
  final Value<int> rowid;
  const GeofencesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.shape = const Value.absent(),
    this.centerLatitude = const Value.absent(),
    this.centerLongitude = const Value.absent(),
    this.radiusMeters = const Value.absent(),
    this.verticesJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GeofencesCompanion.insert({
    required String id,
    required String name,
    required String shape,
    this.centerLatitude = const Value.absent(),
    this.centerLongitude = const Value.absent(),
    this.radiusMeters = const Value.absent(),
    this.verticesJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       shape = Value(shape);
  static Insertable<GeofenceRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? shape,
    Expression<double>? centerLatitude,
    Expression<double>? centerLongitude,
    Expression<double>? radiusMeters,
    Expression<String>? verticesJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (shape != null) 'shape': shape,
      if (centerLatitude != null) 'center_latitude': centerLatitude,
      if (centerLongitude != null) 'center_longitude': centerLongitude,
      if (radiusMeters != null) 'radius_meters': radiusMeters,
      if (verticesJson != null) 'vertices_json': verticesJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GeofencesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? shape,
    Value<double?>? centerLatitude,
    Value<double?>? centerLongitude,
    Value<double?>? radiusMeters,
    Value<String?>? verticesJson,
    Value<int>? rowid,
  }) {
    return GeofencesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      shape: shape ?? this.shape,
      centerLatitude: centerLatitude ?? this.centerLatitude,
      centerLongitude: centerLongitude ?? this.centerLongitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      verticesJson: verticesJson ?? this.verticesJson,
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
    if (shape.present) {
      map['shape'] = Variable<String>(shape.value);
    }
    if (centerLatitude.present) {
      map['center_latitude'] = Variable<double>(centerLatitude.value);
    }
    if (centerLongitude.present) {
      map['center_longitude'] = Variable<double>(centerLongitude.value);
    }
    if (radiusMeters.present) {
      map['radius_meters'] = Variable<double>(radiusMeters.value);
    }
    if (verticesJson.present) {
      map['vertices_json'] = Variable<String>(verticesJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GeofencesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shape: $shape, ')
          ..write('centerLatitude: $centerLatitude, ')
          ..write('centerLongitude: $centerLongitude, ')
          ..write('radiusMeters: $radiusMeters, ')
          ..write('verticesJson: $verticesJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GeofenceEventsTable extends GeofenceEvents
    with TableInfo<$GeofenceEventsTable, GeofenceEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GeofenceEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _geofenceIdMeta = const VerificationMeta(
    'geofenceId',
  );
  @override
  late final GeneratedColumn<String> geofenceId = GeneratedColumn<String>(
    'geofence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transitionMeta = const VerificationMeta(
    'transition',
  );
  @override
  late final GeneratedColumn<String> transition = GeneratedColumn<String>(
    'transition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    geofenceId,
    vehicleId,
    transition,
    recordedAt,
    latitude,
    longitude,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'geofence_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<GeofenceEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('geofence_id')) {
      context.handle(
        _geofenceIdMeta,
        geofenceId.isAcceptableOrUnknown(data['geofence_id']!, _geofenceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_geofenceIdMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('transition')) {
      context.handle(
        _transitionMeta,
        transition.isAcceptableOrUnknown(data['transition']!, _transitionMeta),
      );
    } else if (isInserting) {
      context.missing(_transitionMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {geofenceId, vehicleId, recordedAt};
  @override
  GeofenceEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GeofenceEventRow(
      geofenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geofence_id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      transition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transition'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
    );
  }

  @override
  $GeofenceEventsTable createAlias(String alias) {
    return $GeofenceEventsTable(attachedDatabase, alias);
  }
}

class GeofenceEventRow extends DataClass
    implements Insertable<GeofenceEventRow> {
  final String geofenceId;
  final String vehicleId;

  /// `enter` or `exit`.
  final String transition;
  final DateTime recordedAt;
  final double latitude;
  final double longitude;
  const GeofenceEventRow({
    required this.geofenceId,
    required this.vehicleId,
    required this.transition,
    required this.recordedAt,
    required this.latitude,
    required this.longitude,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['geofence_id'] = Variable<String>(geofenceId);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['transition'] = Variable<String>(transition);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    return map;
  }

  GeofenceEventsCompanion toCompanion(bool nullToAbsent) {
    return GeofenceEventsCompanion(
      geofenceId: Value(geofenceId),
      vehicleId: Value(vehicleId),
      transition: Value(transition),
      recordedAt: Value(recordedAt),
      latitude: Value(latitude),
      longitude: Value(longitude),
    );
  }

  factory GeofenceEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GeofenceEventRow(
      geofenceId: serializer.fromJson<String>(json['geofenceId']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      transition: serializer.fromJson<String>(json['transition']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'geofenceId': serializer.toJson<String>(geofenceId),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'transition': serializer.toJson<String>(transition),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
    };
  }

  GeofenceEventRow copyWith({
    String? geofenceId,
    String? vehicleId,
    String? transition,
    DateTime? recordedAt,
    double? latitude,
    double? longitude,
  }) => GeofenceEventRow(
    geofenceId: geofenceId ?? this.geofenceId,
    vehicleId: vehicleId ?? this.vehicleId,
    transition: transition ?? this.transition,
    recordedAt: recordedAt ?? this.recordedAt,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
  );
  GeofenceEventRow copyWithCompanion(GeofenceEventsCompanion data) {
    return GeofenceEventRow(
      geofenceId: data.geofenceId.present
          ? data.geofenceId.value
          : this.geofenceId,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      transition: data.transition.present
          ? data.transition.value
          : this.transition,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GeofenceEventRow(')
          ..write('geofenceId: $geofenceId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('transition: $transition, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    geofenceId,
    vehicleId,
    transition,
    recordedAt,
    latitude,
    longitude,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeofenceEventRow &&
          other.geofenceId == this.geofenceId &&
          other.vehicleId == this.vehicleId &&
          other.transition == this.transition &&
          other.recordedAt == this.recordedAt &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude);
}

class GeofenceEventsCompanion extends UpdateCompanion<GeofenceEventRow> {
  final Value<String> geofenceId;
  final Value<String> vehicleId;
  final Value<String> transition;
  final Value<DateTime> recordedAt;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<int> rowid;
  const GeofenceEventsCompanion({
    this.geofenceId = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.transition = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GeofenceEventsCompanion.insert({
    required String geofenceId,
    required String vehicleId,
    required String transition,
    required DateTime recordedAt,
    required double latitude,
    required double longitude,
    this.rowid = const Value.absent(),
  }) : geofenceId = Value(geofenceId),
       vehicleId = Value(vehicleId),
       transition = Value(transition),
       recordedAt = Value(recordedAt),
       latitude = Value(latitude),
       longitude = Value(longitude);
  static Insertable<GeofenceEventRow> custom({
    Expression<String>? geofenceId,
    Expression<String>? vehicleId,
    Expression<String>? transition,
    Expression<DateTime>? recordedAt,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (geofenceId != null) 'geofence_id': geofenceId,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (transition != null) 'transition': transition,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GeofenceEventsCompanion copyWith({
    Value<String>? geofenceId,
    Value<String>? vehicleId,
    Value<String>? transition,
    Value<DateTime>? recordedAt,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<int>? rowid,
  }) {
    return GeofenceEventsCompanion(
      geofenceId: geofenceId ?? this.geofenceId,
      vehicleId: vehicleId ?? this.vehicleId,
      transition: transition ?? this.transition,
      recordedAt: recordedAt ?? this.recordedAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (geofenceId.present) {
      map['geofence_id'] = Variable<String>(geofenceId.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (transition.present) {
      map['transition'] = Variable<String>(transition.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GeofenceEventsCompanion(')
          ..write('geofenceId: $geofenceId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('transition: $transition, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QueuedPositionsTable extends QueuedPositions
    with TableInfo<$QueuedPositionsTable, QueuedPositionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QueuedPositionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _headingDegMeta = const VerificationMeta(
    'headingDeg',
  );
  @override
  late final GeneratedColumn<double> headingDeg = GeneratedColumn<double>(
    'heading_deg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speedKmhMeta = const VerificationMeta(
    'speedKmh',
  );
  @override
  late final GeneratedColumn<double> speedKmh = GeneratedColumn<double>(
    'speed_kmh',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batteryPercentMeta = const VerificationMeta(
    'batteryPercent',
  );
  @override
  late final GeneratedColumn<int> batteryPercent = GeneratedColumn<int>(
    'battery_percent',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    latitude,
    longitude,
    headingDeg,
    speedKmh,
    batteryPercent,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queued_positions';
  @override
  VerificationContext validateIntegrity(
    Insertable<QueuedPositionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('heading_deg')) {
      context.handle(
        _headingDegMeta,
        headingDeg.isAcceptableOrUnknown(data['heading_deg']!, _headingDegMeta),
      );
    } else if (isInserting) {
      context.missing(_headingDegMeta);
    }
    if (data.containsKey('speed_kmh')) {
      context.handle(
        _speedKmhMeta,
        speedKmh.isAcceptableOrUnknown(data['speed_kmh']!, _speedKmhMeta),
      );
    } else if (isInserting) {
      context.missing(_speedKmhMeta);
    }
    if (data.containsKey('battery_percent')) {
      context.handle(
        _batteryPercentMeta,
        batteryPercent.isAcceptableOrUnknown(
          data['battery_percent']!,
          _batteryPercentMeta,
        ),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {vehicleId, recordedAt},
  ];
  @override
  QueuedPositionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueuedPositionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      headingDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}heading_deg'],
      )!,
      speedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_kmh'],
      )!,
      batteryPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}battery_percent'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $QueuedPositionsTable createAlias(String alias) {
    return $QueuedPositionsTable(attachedDatabase, alias);
  }
}

class QueuedPositionRow extends DataClass
    implements Insertable<QueuedPositionRow> {
  /// Insertion order, so the oldest samples are sent first.
  final int id;
  final String vehicleId;
  final double latitude;
  final double longitude;
  final double headingDeg;
  final double speedKmh;
  final int? batteryPercent;
  final DateTime recordedAt;
  const QueuedPositionRow({
    required this.id,
    required this.vehicleId,
    required this.latitude,
    required this.longitude,
    required this.headingDeg,
    required this.speedKmh,
    this.batteryPercent,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['heading_deg'] = Variable<double>(headingDeg);
    map['speed_kmh'] = Variable<double>(speedKmh);
    if (!nullToAbsent || batteryPercent != null) {
      map['battery_percent'] = Variable<int>(batteryPercent);
    }
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  QueuedPositionsCompanion toCompanion(bool nullToAbsent) {
    return QueuedPositionsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      latitude: Value(latitude),
      longitude: Value(longitude),
      headingDeg: Value(headingDeg),
      speedKmh: Value(speedKmh),
      batteryPercent: batteryPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(batteryPercent),
      recordedAt: Value(recordedAt),
    );
  }

  factory QueuedPositionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueuedPositionRow(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      headingDeg: serializer.fromJson<double>(json['headingDeg']),
      speedKmh: serializer.fromJson<double>(json['speedKmh']),
      batteryPercent: serializer.fromJson<int?>(json['batteryPercent']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'headingDeg': serializer.toJson<double>(headingDeg),
      'speedKmh': serializer.toJson<double>(speedKmh),
      'batteryPercent': serializer.toJson<int?>(batteryPercent),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  QueuedPositionRow copyWith({
    int? id,
    String? vehicleId,
    double? latitude,
    double? longitude,
    double? headingDeg,
    double? speedKmh,
    Value<int?> batteryPercent = const Value.absent(),
    DateTime? recordedAt,
  }) => QueuedPositionRow(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    headingDeg: headingDeg ?? this.headingDeg,
    speedKmh: speedKmh ?? this.speedKmh,
    batteryPercent: batteryPercent.present
        ? batteryPercent.value
        : this.batteryPercent,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  QueuedPositionRow copyWithCompanion(QueuedPositionsCompanion data) {
    return QueuedPositionRow(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      headingDeg: data.headingDeg.present
          ? data.headingDeg.value
          : this.headingDeg,
      speedKmh: data.speedKmh.present ? data.speedKmh.value : this.speedKmh,
      batteryPercent: data.batteryPercent.present
          ? data.batteryPercent.value
          : this.batteryPercent,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueuedPositionRow(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('headingDeg: $headingDeg, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('batteryPercent: $batteryPercent, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    latitude,
    longitude,
    headingDeg,
    speedKmh,
    batteryPercent,
    recordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueuedPositionRow &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.headingDeg == this.headingDeg &&
          other.speedKmh == this.speedKmh &&
          other.batteryPercent == this.batteryPercent &&
          other.recordedAt == this.recordedAt);
}

class QueuedPositionsCompanion extends UpdateCompanion<QueuedPositionRow> {
  final Value<int> id;
  final Value<String> vehicleId;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> headingDeg;
  final Value<double> speedKmh;
  final Value<int?> batteryPercent;
  final Value<DateTime> recordedAt;
  const QueuedPositionsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.headingDeg = const Value.absent(),
    this.speedKmh = const Value.absent(),
    this.batteryPercent = const Value.absent(),
    this.recordedAt = const Value.absent(),
  });
  QueuedPositionsCompanion.insert({
    this.id = const Value.absent(),
    required String vehicleId,
    required double latitude,
    required double longitude,
    required double headingDeg,
    required double speedKmh,
    this.batteryPercent = const Value.absent(),
    required DateTime recordedAt,
  }) : vehicleId = Value(vehicleId),
       latitude = Value(latitude),
       longitude = Value(longitude),
       headingDeg = Value(headingDeg),
       speedKmh = Value(speedKmh),
       recordedAt = Value(recordedAt);
  static Insertable<QueuedPositionRow> custom({
    Expression<int>? id,
    Expression<String>? vehicleId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? headingDeg,
    Expression<double>? speedKmh,
    Expression<int>? batteryPercent,
    Expression<DateTime>? recordedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (headingDeg != null) 'heading_deg': headingDeg,
      if (speedKmh != null) 'speed_kmh': speedKmh,
      if (batteryPercent != null) 'battery_percent': batteryPercent,
      if (recordedAt != null) 'recorded_at': recordedAt,
    });
  }

  QueuedPositionsCompanion copyWith({
    Value<int>? id,
    Value<String>? vehicleId,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double>? headingDeg,
    Value<double>? speedKmh,
    Value<int?>? batteryPercent,
    Value<DateTime>? recordedAt,
  }) {
    return QueuedPositionsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      headingDeg: headingDeg ?? this.headingDeg,
      speedKmh: speedKmh ?? this.speedKmh,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (headingDeg.present) {
      map['heading_deg'] = Variable<double>(headingDeg.value);
    }
    if (speedKmh.present) {
      map['speed_kmh'] = Variable<double>(speedKmh.value);
    }
    if (batteryPercent.present) {
      map['battery_percent'] = Variable<int>(batteryPercent.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QueuedPositionsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('headingDeg: $headingDeg, ')
          ..write('speedKmh: $speedKmh, ')
          ..write('batteryPercent: $batteryPercent, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }
}

class $ItineraryStopsTable extends ItineraryStops
    with TableInfo<$ItineraryStopsTable, ItineraryStopRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItineraryStopsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isOwnMeta = const VerificationMeta('isOwn');
  @override
  late final GeneratedColumn<bool> isOwn = GeneratedColumn<bool>(
    'is_own',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_own" IN (0, 1))',
    ),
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
  static const VerificationMeta _arrivedAtMeta = const VerificationMeta(
    'arrivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> arrivedAt = GeneratedColumn<DateTime>(
    'arrived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    latitude,
    longitude,
    isOwn,
    sortOrder,
    arrivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itinerary_stops';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItineraryStopRow> instance, {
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
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('is_own')) {
      context.handle(
        _isOwnMeta,
        isOwn.isAcceptableOrUnknown(data['is_own']!, _isOwnMeta),
      );
    } else if (isInserting) {
      context.missing(_isOwnMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('arrived_at')) {
      context.handle(
        _arrivedAtMeta,
        arrivedAt.isAcceptableOrUnknown(data['arrived_at']!, _arrivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItineraryStopRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItineraryStopRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      isOwn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_own'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      arrivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}arrived_at'],
      ),
    );
  }

  @override
  $ItineraryStopsTable createAlias(String alias) {
    return $ItineraryStopsTable(attachedDatabase, alias);
  }
}

class ItineraryStopRow extends DataClass
    implements Insertable<ItineraryStopRow> {
  /// `a:<server id>` (assigned) or `o:<local id>` (the driver's own).
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final bool isOwn;

  /// Server order for assigned stops; creation order for own stops.
  final int sortOrder;
  final DateTime? arrivedAt;
  const ItineraryStopRow({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.isOwn,
    required this.sortOrder,
    this.arrivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['is_own'] = Variable<bool>(isOwn);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || arrivedAt != null) {
      map['arrived_at'] = Variable<DateTime>(arrivedAt);
    }
    return map;
  }

  ItineraryStopsCompanion toCompanion(bool nullToAbsent) {
    return ItineraryStopsCompanion(
      id: Value(id),
      name: Value(name),
      latitude: Value(latitude),
      longitude: Value(longitude),
      isOwn: Value(isOwn),
      sortOrder: Value(sortOrder),
      arrivedAt: arrivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(arrivedAt),
    );
  }

  factory ItineraryStopRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItineraryStopRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      isOwn: serializer.fromJson<bool>(json['isOwn']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      arrivedAt: serializer.fromJson<DateTime?>(json['arrivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'isOwn': serializer.toJson<bool>(isOwn),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'arrivedAt': serializer.toJson<DateTime?>(arrivedAt),
    };
  }

  ItineraryStopRow copyWith({
    String? id,
    String? name,
    double? latitude,
    double? longitude,
    bool? isOwn,
    int? sortOrder,
    Value<DateTime?> arrivedAt = const Value.absent(),
  }) => ItineraryStopRow(
    id: id ?? this.id,
    name: name ?? this.name,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    isOwn: isOwn ?? this.isOwn,
    sortOrder: sortOrder ?? this.sortOrder,
    arrivedAt: arrivedAt.present ? arrivedAt.value : this.arrivedAt,
  );
  ItineraryStopRow copyWithCompanion(ItineraryStopsCompanion data) {
    return ItineraryStopRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      isOwn: data.isOwn.present ? data.isOwn.value : this.isOwn,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      arrivedAt: data.arrivedAt.present ? data.arrivedAt.value : this.arrivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryStopRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('isOwn: $isOwn, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('arrivedAt: $arrivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, latitude, longitude, isOwn, sortOrder, arrivedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItineraryStopRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.isOwn == this.isOwn &&
          other.sortOrder == this.sortOrder &&
          other.arrivedAt == this.arrivedAt);
}

class ItineraryStopsCompanion extends UpdateCompanion<ItineraryStopRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<bool> isOwn;
  final Value<int> sortOrder;
  final Value<DateTime?> arrivedAt;
  final Value<int> rowid;
  const ItineraryStopsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.isOwn = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.arrivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItineraryStopsCompanion.insert({
    required String id,
    required String name,
    required double latitude,
    required double longitude,
    required bool isOwn,
    required int sortOrder,
    this.arrivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       latitude = Value(latitude),
       longitude = Value(longitude),
       isOwn = Value(isOwn),
       sortOrder = Value(sortOrder);
  static Insertable<ItineraryStopRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<bool>? isOwn,
    Expression<int>? sortOrder,
    Expression<DateTime>? arrivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (isOwn != null) 'is_own': isOwn,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (arrivedAt != null) 'arrived_at': arrivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItineraryStopsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<bool>? isOwn,
    Value<int>? sortOrder,
    Value<DateTime?>? arrivedAt,
    Value<int>? rowid,
  }) {
    return ItineraryStopsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isOwn: isOwn ?? this.isOwn,
      sortOrder: sortOrder ?? this.sortOrder,
      arrivedAt: arrivedAt ?? this.arrivedAt,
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
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (isOwn.present) {
      map['is_own'] = Variable<bool>(isOwn.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (arrivedAt.present) {
      map['arrived_at'] = Variable<DateTime>(arrivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryStopsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('isOwn: $isOwn, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('arrivedAt: $arrivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PositionSamplesTable positionSamples = $PositionSamplesTable(
    this,
  );
  late final $SettingEntriesTable settingEntries = $SettingEntriesTable(this);
  late final $GeofencesTable geofences = $GeofencesTable(this);
  late final $GeofenceEventsTable geofenceEvents = $GeofenceEventsTable(this);
  late final $QueuedPositionsTable queuedPositions = $QueuedPositionsTable(
    this,
  );
  late final $ItineraryStopsTable itineraryStops = $ItineraryStopsTable(this);
  late final Index positionSamplesRecordedAt = Index(
    'position_samples_recorded_at',
    'CREATE INDEX position_samples_recorded_at ON position_samples (recorded_at)',
  );
  late final Index geofenceEventsRecordedAt = Index(
    'geofence_events_recorded_at',
    'CREATE INDEX geofence_events_recorded_at ON geofence_events (recorded_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    positionSamples,
    settingEntries,
    geofences,
    geofenceEvents,
    queuedPositions,
    itineraryStops,
    positionSamplesRecordedAt,
    geofenceEventsRecordedAt,
  ];
}

typedef $$PositionSamplesTableCreateCompanionBuilder =
    PositionSamplesCompanion Function({
      required String vehicleId,
      required double latitude,
      required double longitude,
      required double headingDeg,
      required double speedKmh,
      Value<int?> batteryPercent,
      required DateTime recordedAt,
      Value<int> rowid,
    });
typedef $$PositionSamplesTableUpdateCompanionBuilder =
    PositionSamplesCompanion Function({
      Value<String> vehicleId,
      Value<double> latitude,
      Value<double> longitude,
      Value<double> headingDeg,
      Value<double> speedKmh,
      Value<int?> batteryPercent,
      Value<DateTime> recordedAt,
      Value<int> rowid,
    });

class $$PositionSamplesTableFilterComposer
    extends Composer<_$AppDatabase, $PositionSamplesTable> {
  $$PositionSamplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batteryPercent => $composableBuilder(
    column: $table.batteryPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PositionSamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $PositionSamplesTable> {
  $$PositionSamplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batteryPercent => $composableBuilder(
    column: $table.batteryPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PositionSamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PositionSamplesTable> {
  $$PositionSamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get speedKmh =>
      $composableBuilder(column: $table.speedKmh, builder: (column) => column);

  GeneratedColumn<int> get batteryPercent => $composableBuilder(
    column: $table.batteryPercent,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );
}

class $$PositionSamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PositionSamplesTable,
          PositionSample,
          $$PositionSamplesTableFilterComposer,
          $$PositionSamplesTableOrderingComposer,
          $$PositionSamplesTableAnnotationComposer,
          $$PositionSamplesTableCreateCompanionBuilder,
          $$PositionSamplesTableUpdateCompanionBuilder,
          (
            PositionSample,
            BaseReferences<
              _$AppDatabase,
              $PositionSamplesTable,
              PositionSample
            >,
          ),
          PositionSample,
          PrefetchHooks Function()
        > {
  $$PositionSamplesTableTableManager(
    _$AppDatabase db,
    $PositionSamplesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PositionSamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PositionSamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PositionSamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> vehicleId = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> headingDeg = const Value.absent(),
                Value<double> speedKmh = const Value.absent(),
                Value<int?> batteryPercent = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PositionSamplesCompanion(
                vehicleId: vehicleId,
                latitude: latitude,
                longitude: longitude,
                headingDeg: headingDeg,
                speedKmh: speedKmh,
                batteryPercent: batteryPercent,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String vehicleId,
                required double latitude,
                required double longitude,
                required double headingDeg,
                required double speedKmh,
                Value<int?> batteryPercent = const Value.absent(),
                required DateTime recordedAt,
                Value<int> rowid = const Value.absent(),
              }) => PositionSamplesCompanion.insert(
                vehicleId: vehicleId,
                latitude: latitude,
                longitude: longitude,
                headingDeg: headingDeg,
                speedKmh: speedKmh,
                batteryPercent: batteryPercent,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PositionSamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PositionSamplesTable,
      PositionSample,
      $$PositionSamplesTableFilterComposer,
      $$PositionSamplesTableOrderingComposer,
      $$PositionSamplesTableAnnotationComposer,
      $$PositionSamplesTableCreateCompanionBuilder,
      $$PositionSamplesTableUpdateCompanionBuilder,
      (
        PositionSample,
        BaseReferences<_$AppDatabase, $PositionSamplesTable, PositionSample>,
      ),
      PositionSample,
      PrefetchHooks Function()
    >;
typedef $$SettingEntriesTableCreateCompanionBuilder =
    SettingEntriesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingEntriesTableUpdateCompanionBuilder =
    SettingEntriesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SettingEntriesTable> {
  $$SettingEntriesTableFilterComposer({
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

class $$SettingEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingEntriesTable> {
  $$SettingEntriesTableOrderingComposer({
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

class $$SettingEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingEntriesTable> {
  $$SettingEntriesTableAnnotationComposer({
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

class $$SettingEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingEntriesTable,
          SettingEntry,
          $$SettingEntriesTableFilterComposer,
          $$SettingEntriesTableOrderingComposer,
          $$SettingEntriesTableAnnotationComposer,
          $$SettingEntriesTableCreateCompanionBuilder,
          $$SettingEntriesTableUpdateCompanionBuilder,
          (
            SettingEntry,
            BaseReferences<_$AppDatabase, $SettingEntriesTable, SettingEntry>,
          ),
          SettingEntry,
          PrefetchHooks Function()
        > {
  $$SettingEntriesTableTableManager(
    _$AppDatabase db,
    $SettingEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  SettingEntriesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingEntriesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingEntriesTable,
      SettingEntry,
      $$SettingEntriesTableFilterComposer,
      $$SettingEntriesTableOrderingComposer,
      $$SettingEntriesTableAnnotationComposer,
      $$SettingEntriesTableCreateCompanionBuilder,
      $$SettingEntriesTableUpdateCompanionBuilder,
      (
        SettingEntry,
        BaseReferences<_$AppDatabase, $SettingEntriesTable, SettingEntry>,
      ),
      SettingEntry,
      PrefetchHooks Function()
    >;
typedef $$GeofencesTableCreateCompanionBuilder =
    GeofencesCompanion Function({
      required String id,
      required String name,
      required String shape,
      Value<double?> centerLatitude,
      Value<double?> centerLongitude,
      Value<double?> radiusMeters,
      Value<String?> verticesJson,
      Value<int> rowid,
    });
typedef $$GeofencesTableUpdateCompanionBuilder =
    GeofencesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> shape,
      Value<double?> centerLatitude,
      Value<double?> centerLongitude,
      Value<double?> radiusMeters,
      Value<String?> verticesJson,
      Value<int> rowid,
    });

class $$GeofencesTableFilterComposer
    extends Composer<_$AppDatabase, $GeofencesTable> {
  $$GeofencesTableFilterComposer({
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

  ColumnFilters<String> get shape => $composableBuilder(
    column: $table.shape,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get centerLatitude => $composableBuilder(
    column: $table.centerLatitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get centerLongitude => $composableBuilder(
    column: $table.centerLongitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get radiusMeters => $composableBuilder(
    column: $table.radiusMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verticesJson => $composableBuilder(
    column: $table.verticesJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GeofencesTableOrderingComposer
    extends Composer<_$AppDatabase, $GeofencesTable> {
  $$GeofencesTableOrderingComposer({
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

  ColumnOrderings<String> get shape => $composableBuilder(
    column: $table.shape,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get centerLatitude => $composableBuilder(
    column: $table.centerLatitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get centerLongitude => $composableBuilder(
    column: $table.centerLongitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get radiusMeters => $composableBuilder(
    column: $table.radiusMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verticesJson => $composableBuilder(
    column: $table.verticesJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GeofencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GeofencesTable> {
  $$GeofencesTableAnnotationComposer({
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

  GeneratedColumn<String> get shape =>
      $composableBuilder(column: $table.shape, builder: (column) => column);

  GeneratedColumn<double> get centerLatitude => $composableBuilder(
    column: $table.centerLatitude,
    builder: (column) => column,
  );

  GeneratedColumn<double> get centerLongitude => $composableBuilder(
    column: $table.centerLongitude,
    builder: (column) => column,
  );

  GeneratedColumn<double> get radiusMeters => $composableBuilder(
    column: $table.radiusMeters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verticesJson => $composableBuilder(
    column: $table.verticesJson,
    builder: (column) => column,
  );
}

class $$GeofencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GeofencesTable,
          GeofenceRow,
          $$GeofencesTableFilterComposer,
          $$GeofencesTableOrderingComposer,
          $$GeofencesTableAnnotationComposer,
          $$GeofencesTableCreateCompanionBuilder,
          $$GeofencesTableUpdateCompanionBuilder,
          (
            GeofenceRow,
            BaseReferences<_$AppDatabase, $GeofencesTable, GeofenceRow>,
          ),
          GeofenceRow,
          PrefetchHooks Function()
        > {
  $$GeofencesTableTableManager(_$AppDatabase db, $GeofencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GeofencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GeofencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GeofencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> shape = const Value.absent(),
                Value<double?> centerLatitude = const Value.absent(),
                Value<double?> centerLongitude = const Value.absent(),
                Value<double?> radiusMeters = const Value.absent(),
                Value<String?> verticesJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GeofencesCompanion(
                id: id,
                name: name,
                shape: shape,
                centerLatitude: centerLatitude,
                centerLongitude: centerLongitude,
                radiusMeters: radiusMeters,
                verticesJson: verticesJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String shape,
                Value<double?> centerLatitude = const Value.absent(),
                Value<double?> centerLongitude = const Value.absent(),
                Value<double?> radiusMeters = const Value.absent(),
                Value<String?> verticesJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GeofencesCompanion.insert(
                id: id,
                name: name,
                shape: shape,
                centerLatitude: centerLatitude,
                centerLongitude: centerLongitude,
                radiusMeters: radiusMeters,
                verticesJson: verticesJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GeofencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GeofencesTable,
      GeofenceRow,
      $$GeofencesTableFilterComposer,
      $$GeofencesTableOrderingComposer,
      $$GeofencesTableAnnotationComposer,
      $$GeofencesTableCreateCompanionBuilder,
      $$GeofencesTableUpdateCompanionBuilder,
      (
        GeofenceRow,
        BaseReferences<_$AppDatabase, $GeofencesTable, GeofenceRow>,
      ),
      GeofenceRow,
      PrefetchHooks Function()
    >;
typedef $$GeofenceEventsTableCreateCompanionBuilder =
    GeofenceEventsCompanion Function({
      required String geofenceId,
      required String vehicleId,
      required String transition,
      required DateTime recordedAt,
      required double latitude,
      required double longitude,
      Value<int> rowid,
    });
typedef $$GeofenceEventsTableUpdateCompanionBuilder =
    GeofenceEventsCompanion Function({
      Value<String> geofenceId,
      Value<String> vehicleId,
      Value<String> transition,
      Value<DateTime> recordedAt,
      Value<double> latitude,
      Value<double> longitude,
      Value<int> rowid,
    });

class $$GeofenceEventsTableFilterComposer
    extends Composer<_$AppDatabase, $GeofenceEventsTable> {
  $$GeofenceEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get geofenceId => $composableBuilder(
    column: $table.geofenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transition => $composableBuilder(
    column: $table.transition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GeofenceEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $GeofenceEventsTable> {
  $$GeofenceEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get geofenceId => $composableBuilder(
    column: $table.geofenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transition => $composableBuilder(
    column: $table.transition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GeofenceEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GeofenceEventsTable> {
  $$GeofenceEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get geofenceId => $composableBuilder(
    column: $table.geofenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get transition => $composableBuilder(
    column: $table.transition,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);
}

class $$GeofenceEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GeofenceEventsTable,
          GeofenceEventRow,
          $$GeofenceEventsTableFilterComposer,
          $$GeofenceEventsTableOrderingComposer,
          $$GeofenceEventsTableAnnotationComposer,
          $$GeofenceEventsTableCreateCompanionBuilder,
          $$GeofenceEventsTableUpdateCompanionBuilder,
          (
            GeofenceEventRow,
            BaseReferences<
              _$AppDatabase,
              $GeofenceEventsTable,
              GeofenceEventRow
            >,
          ),
          GeofenceEventRow,
          PrefetchHooks Function()
        > {
  $$GeofenceEventsTableTableManager(
    _$AppDatabase db,
    $GeofenceEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GeofenceEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GeofenceEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GeofenceEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> geofenceId = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> transition = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GeofenceEventsCompanion(
                geofenceId: geofenceId,
                vehicleId: vehicleId,
                transition: transition,
                recordedAt: recordedAt,
                latitude: latitude,
                longitude: longitude,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String geofenceId,
                required String vehicleId,
                required String transition,
                required DateTime recordedAt,
                required double latitude,
                required double longitude,
                Value<int> rowid = const Value.absent(),
              }) => GeofenceEventsCompanion.insert(
                geofenceId: geofenceId,
                vehicleId: vehicleId,
                transition: transition,
                recordedAt: recordedAt,
                latitude: latitude,
                longitude: longitude,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GeofenceEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GeofenceEventsTable,
      GeofenceEventRow,
      $$GeofenceEventsTableFilterComposer,
      $$GeofenceEventsTableOrderingComposer,
      $$GeofenceEventsTableAnnotationComposer,
      $$GeofenceEventsTableCreateCompanionBuilder,
      $$GeofenceEventsTableUpdateCompanionBuilder,
      (
        GeofenceEventRow,
        BaseReferences<_$AppDatabase, $GeofenceEventsTable, GeofenceEventRow>,
      ),
      GeofenceEventRow,
      PrefetchHooks Function()
    >;
typedef $$QueuedPositionsTableCreateCompanionBuilder =
    QueuedPositionsCompanion Function({
      Value<int> id,
      required String vehicleId,
      required double latitude,
      required double longitude,
      required double headingDeg,
      required double speedKmh,
      Value<int?> batteryPercent,
      required DateTime recordedAt,
    });
typedef $$QueuedPositionsTableUpdateCompanionBuilder =
    QueuedPositionsCompanion Function({
      Value<int> id,
      Value<String> vehicleId,
      Value<double> latitude,
      Value<double> longitude,
      Value<double> headingDeg,
      Value<double> speedKmh,
      Value<int?> batteryPercent,
      Value<DateTime> recordedAt,
    });

class $$QueuedPositionsTableFilterComposer
    extends Composer<_$AppDatabase, $QueuedPositionsTable> {
  $$QueuedPositionsTableFilterComposer({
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

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batteryPercent => $composableBuilder(
    column: $table.batteryPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QueuedPositionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QueuedPositionsTable> {
  $$QueuedPositionsTableOrderingComposer({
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

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedKmh => $composableBuilder(
    column: $table.speedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batteryPercent => $composableBuilder(
    column: $table.batteryPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QueuedPositionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QueuedPositionsTable> {
  $$QueuedPositionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get headingDeg => $composableBuilder(
    column: $table.headingDeg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get speedKmh =>
      $composableBuilder(column: $table.speedKmh, builder: (column) => column);

  GeneratedColumn<int> get batteryPercent => $composableBuilder(
    column: $table.batteryPercent,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );
}

class $$QueuedPositionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QueuedPositionsTable,
          QueuedPositionRow,
          $$QueuedPositionsTableFilterComposer,
          $$QueuedPositionsTableOrderingComposer,
          $$QueuedPositionsTableAnnotationComposer,
          $$QueuedPositionsTableCreateCompanionBuilder,
          $$QueuedPositionsTableUpdateCompanionBuilder,
          (
            QueuedPositionRow,
            BaseReferences<
              _$AppDatabase,
              $QueuedPositionsTable,
              QueuedPositionRow
            >,
          ),
          QueuedPositionRow,
          PrefetchHooks Function()
        > {
  $$QueuedPositionsTableTableManager(
    _$AppDatabase db,
    $QueuedPositionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QueuedPositionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QueuedPositionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QueuedPositionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> headingDeg = const Value.absent(),
                Value<double> speedKmh = const Value.absent(),
                Value<int?> batteryPercent = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
              }) => QueuedPositionsCompanion(
                id: id,
                vehicleId: vehicleId,
                latitude: latitude,
                longitude: longitude,
                headingDeg: headingDeg,
                speedKmh: speedKmh,
                batteryPercent: batteryPercent,
                recordedAt: recordedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String vehicleId,
                required double latitude,
                required double longitude,
                required double headingDeg,
                required double speedKmh,
                Value<int?> batteryPercent = const Value.absent(),
                required DateTime recordedAt,
              }) => QueuedPositionsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                latitude: latitude,
                longitude: longitude,
                headingDeg: headingDeg,
                speedKmh: speedKmh,
                batteryPercent: batteryPercent,
                recordedAt: recordedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QueuedPositionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QueuedPositionsTable,
      QueuedPositionRow,
      $$QueuedPositionsTableFilterComposer,
      $$QueuedPositionsTableOrderingComposer,
      $$QueuedPositionsTableAnnotationComposer,
      $$QueuedPositionsTableCreateCompanionBuilder,
      $$QueuedPositionsTableUpdateCompanionBuilder,
      (
        QueuedPositionRow,
        BaseReferences<_$AppDatabase, $QueuedPositionsTable, QueuedPositionRow>,
      ),
      QueuedPositionRow,
      PrefetchHooks Function()
    >;
typedef $$ItineraryStopsTableCreateCompanionBuilder =
    ItineraryStopsCompanion Function({
      required String id,
      required String name,
      required double latitude,
      required double longitude,
      required bool isOwn,
      required int sortOrder,
      Value<DateTime?> arrivedAt,
      Value<int> rowid,
    });
typedef $$ItineraryStopsTableUpdateCompanionBuilder =
    ItineraryStopsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<double> latitude,
      Value<double> longitude,
      Value<bool> isOwn,
      Value<int> sortOrder,
      Value<DateTime?> arrivedAt,
      Value<int> rowid,
    });

class $$ItineraryStopsTableFilterComposer
    extends Composer<_$AppDatabase, $ItineraryStopsTable> {
  $$ItineraryStopsTableFilterComposer({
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

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOwn => $composableBuilder(
    column: $table.isOwn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get arrivedAt => $composableBuilder(
    column: $table.arrivedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItineraryStopsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItineraryStopsTable> {
  $$ItineraryStopsTableOrderingComposer({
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

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOwn => $composableBuilder(
    column: $table.isOwn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get arrivedAt => $composableBuilder(
    column: $table.arrivedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItineraryStopsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItineraryStopsTable> {
  $$ItineraryStopsTableAnnotationComposer({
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

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<bool> get isOwn =>
      $composableBuilder(column: $table.isOwn, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get arrivedAt =>
      $composableBuilder(column: $table.arrivedAt, builder: (column) => column);
}

class $$ItineraryStopsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItineraryStopsTable,
          ItineraryStopRow,
          $$ItineraryStopsTableFilterComposer,
          $$ItineraryStopsTableOrderingComposer,
          $$ItineraryStopsTableAnnotationComposer,
          $$ItineraryStopsTableCreateCompanionBuilder,
          $$ItineraryStopsTableUpdateCompanionBuilder,
          (
            ItineraryStopRow,
            BaseReferences<
              _$AppDatabase,
              $ItineraryStopsTable,
              ItineraryStopRow
            >,
          ),
          ItineraryStopRow,
          PrefetchHooks Function()
        > {
  $$ItineraryStopsTableTableManager(
    _$AppDatabase db,
    $ItineraryStopsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItineraryStopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItineraryStopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItineraryStopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<bool> isOwn = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime?> arrivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItineraryStopsCompanion(
                id: id,
                name: name,
                latitude: latitude,
                longitude: longitude,
                isOwn: isOwn,
                sortOrder: sortOrder,
                arrivedAt: arrivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required double latitude,
                required double longitude,
                required bool isOwn,
                required int sortOrder,
                Value<DateTime?> arrivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItineraryStopsCompanion.insert(
                id: id,
                name: name,
                latitude: latitude,
                longitude: longitude,
                isOwn: isOwn,
                sortOrder: sortOrder,
                arrivedAt: arrivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItineraryStopsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItineraryStopsTable,
      ItineraryStopRow,
      $$ItineraryStopsTableFilterComposer,
      $$ItineraryStopsTableOrderingComposer,
      $$ItineraryStopsTableAnnotationComposer,
      $$ItineraryStopsTableCreateCompanionBuilder,
      $$ItineraryStopsTableUpdateCompanionBuilder,
      (
        ItineraryStopRow,
        BaseReferences<_$AppDatabase, $ItineraryStopsTable, ItineraryStopRow>,
      ),
      ItineraryStopRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PositionSamplesTableTableManager get positionSamples =>
      $$PositionSamplesTableTableManager(_db, _db.positionSamples);
  $$SettingEntriesTableTableManager get settingEntries =>
      $$SettingEntriesTableTableManager(_db, _db.settingEntries);
  $$GeofencesTableTableManager get geofences =>
      $$GeofencesTableTableManager(_db, _db.geofences);
  $$GeofenceEventsTableTableManager get geofenceEvents =>
      $$GeofenceEventsTableTableManager(_db, _db.geofenceEvents);
  $$QueuedPositionsTableTableManager get queuedPositions =>
      $$QueuedPositionsTableTableManager(_db, _db.queuedPositions);
  $$ItineraryStopsTableTableManager get itineraryStops =>
      $$ItineraryStopsTableTableManager(_db, _db.itineraryStops);
}
