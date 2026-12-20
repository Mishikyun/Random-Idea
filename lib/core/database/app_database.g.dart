// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalUsersTable extends LocalUsers
    with TableInfo<$LocalUsersTable, LocalUserRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _batteryModeMeta = const VerificationMeta(
    'batteryMode',
  );
  @override
  late final GeneratedColumn<String> batteryMode = GeneratedColumn<String>(
    'battery_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('UTC'),
  );
  static const VerificationMeta _quietHoursStartMeta = const VerificationMeta(
    'quietHoursStart',
  );
  @override
  late final GeneratedColumn<String> quietHoursStart = GeneratedColumn<String>(
    'quiet_hours_start',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quietHoursEndMeta = const VerificationMeta(
    'quietHoursEnd',
  );
  @override
  late final GeneratedColumn<String> quietHoursEnd = GeneratedColumn<String>(
    'quiet_hours_end',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeDeviceIdMeta = const VerificationMeta(
    'activeDeviceId',
  );
  @override
  late final GeneratedColumn<String> activeDeviceId = GeneratedColumn<String>(
    'active_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeDeviceNameMeta = const VerificationMeta(
    'activeDeviceName',
  );
  @override
  late final GeneratedColumn<String> activeDeviceName = GeneratedColumn<String>(
    'active_device_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fcmTokenMeta = const VerificationMeta(
    'fcmToken',
  );
  @override
  late final GeneratedColumn<String> fcmToken = GeneratedColumn<String>(
    'fcm_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _platformMeta = const VerificationMeta(
    'platform',
  );
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _osMajorVersionMeta = const VerificationMeta(
    'osMajorVersion',
  );
  @override
  late final GeneratedColumn<int> osMajorVersion = GeneratedColumn<int>(
    'os_major_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    avatarUrl,
    batteryMode,
    timezone,
    quietHoursStart,
    quietHoursEnd,
    activeDeviceId,
    activeDeviceName,
    fcmToken,
    platform,
    osMajorVersion,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_users';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalUserRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('battery_mode')) {
      context.handle(
        _batteryModeMeta,
        batteryMode.isAcceptableOrUnknown(
          data['battery_mode']!,
          _batteryModeMeta,
        ),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    }
    if (data.containsKey('quiet_hours_start')) {
      context.handle(
        _quietHoursStartMeta,
        quietHoursStart.isAcceptableOrUnknown(
          data['quiet_hours_start']!,
          _quietHoursStartMeta,
        ),
      );
    }
    if (data.containsKey('quiet_hours_end')) {
      context.handle(
        _quietHoursEndMeta,
        quietHoursEnd.isAcceptableOrUnknown(
          data['quiet_hours_end']!,
          _quietHoursEndMeta,
        ),
      );
    }
    if (data.containsKey('active_device_id')) {
      context.handle(
        _activeDeviceIdMeta,
        activeDeviceId.isAcceptableOrUnknown(
          data['active_device_id']!,
          _activeDeviceIdMeta,
        ),
      );
    }
    if (data.containsKey('active_device_name')) {
      context.handle(
        _activeDeviceNameMeta,
        activeDeviceName.isAcceptableOrUnknown(
          data['active_device_name']!,
          _activeDeviceNameMeta,
        ),
      );
    }
    if (data.containsKey('fcm_token')) {
      context.handle(
        _fcmTokenMeta,
        fcmToken.isAcceptableOrUnknown(data['fcm_token']!, _fcmTokenMeta),
      );
    }
    if (data.containsKey('platform')) {
      context.handle(
        _platformMeta,
        platform.isAcceptableOrUnknown(data['platform']!, _platformMeta),
      );
    }
    if (data.containsKey('os_major_version')) {
      context.handle(
        _osMajorVersionMeta,
        osMajorVersion.isAcceptableOrUnknown(
          data['os_major_version']!,
          _osMajorVersionMeta,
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
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalUserRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalUserRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      displayName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}display_name'],
          )!,
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      batteryMode:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}battery_mode'],
          )!,
      timezone:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}timezone'],
          )!,
      quietHoursStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quiet_hours_start'],
      ),
      quietHoursEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quiet_hours_end'],
      ),
      activeDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_device_id'],
      ),
      activeDeviceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_device_name'],
      ),
      fcmToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fcm_token'],
      ),
      platform: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform'],
      ),
      osMajorVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}os_major_version'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $LocalUsersTable createAlias(String alias) {
    return $LocalUsersTable(attachedDatabase, alias);
  }
}

class LocalUserRow extends DataClass implements Insertable<LocalUserRow> {
  final String id;
  final String displayName;
  final String? avatarUrl;
  final String batteryMode;
  final String timezone;
  final String? quietHoursStart;
  final String? quietHoursEnd;
  final String? activeDeviceId;
  final String? activeDeviceName;
  final String? fcmToken;
  final String? platform;
  final int? osMajorVersion;
  final int createdAt;
  final int updatedAt;
  const LocalUserRow({
    required this.id,
    required this.displayName,
    this.avatarUrl,
    required this.batteryMode,
    required this.timezone,
    this.quietHoursStart,
    this.quietHoursEnd,
    this.activeDeviceId,
    this.activeDeviceName,
    this.fcmToken,
    this.platform,
    this.osMajorVersion,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    map['battery_mode'] = Variable<String>(batteryMode);
    map['timezone'] = Variable<String>(timezone);
    if (!nullToAbsent || quietHoursStart != null) {
      map['quiet_hours_start'] = Variable<String>(quietHoursStart);
    }
    if (!nullToAbsent || quietHoursEnd != null) {
      map['quiet_hours_end'] = Variable<String>(quietHoursEnd);
    }
    if (!nullToAbsent || activeDeviceId != null) {
      map['active_device_id'] = Variable<String>(activeDeviceId);
    }
    if (!nullToAbsent || activeDeviceName != null) {
      map['active_device_name'] = Variable<String>(activeDeviceName);
    }
    if (!nullToAbsent || fcmToken != null) {
      map['fcm_token'] = Variable<String>(fcmToken);
    }
    if (!nullToAbsent || platform != null) {
      map['platform'] = Variable<String>(platform);
    }
    if (!nullToAbsent || osMajorVersion != null) {
      map['os_major_version'] = Variable<int>(osMajorVersion);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LocalUsersCompanion toCompanion(bool nullToAbsent) {
    return LocalUsersCompanion(
      id: Value(id),
      displayName: Value(displayName),
      avatarUrl:
          avatarUrl == null && nullToAbsent
              ? const Value.absent()
              : Value(avatarUrl),
      batteryMode: Value(batteryMode),
      timezone: Value(timezone),
      quietHoursStart:
          quietHoursStart == null && nullToAbsent
              ? const Value.absent()
              : Value(quietHoursStart),
      quietHoursEnd:
          quietHoursEnd == null && nullToAbsent
              ? const Value.absent()
              : Value(quietHoursEnd),
      activeDeviceId:
          activeDeviceId == null && nullToAbsent
              ? const Value.absent()
              : Value(activeDeviceId),
      activeDeviceName:
          activeDeviceName == null && nullToAbsent
              ? const Value.absent()
              : Value(activeDeviceName),
      fcmToken:
          fcmToken == null && nullToAbsent
              ? const Value.absent()
              : Value(fcmToken),
      platform:
          platform == null && nullToAbsent
              ? const Value.absent()
              : Value(platform),
      osMajorVersion:
          osMajorVersion == null && nullToAbsent
              ? const Value.absent()
              : Value(osMajorVersion),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalUserRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalUserRow(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      batteryMode: serializer.fromJson<String>(json['batteryMode']),
      timezone: serializer.fromJson<String>(json['timezone']),
      quietHoursStart: serializer.fromJson<String?>(json['quietHoursStart']),
      quietHoursEnd: serializer.fromJson<String?>(json['quietHoursEnd']),
      activeDeviceId: serializer.fromJson<String?>(json['activeDeviceId']),
      activeDeviceName: serializer.fromJson<String?>(json['activeDeviceName']),
      fcmToken: serializer.fromJson<String?>(json['fcmToken']),
      platform: serializer.fromJson<String?>(json['platform']),
      osMajorVersion: serializer.fromJson<int?>(json['osMajorVersion']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'batteryMode': serializer.toJson<String>(batteryMode),
      'timezone': serializer.toJson<String>(timezone),
      'quietHoursStart': serializer.toJson<String?>(quietHoursStart),
      'quietHoursEnd': serializer.toJson<String?>(quietHoursEnd),
      'activeDeviceId': serializer.toJson<String?>(activeDeviceId),
      'activeDeviceName': serializer.toJson<String?>(activeDeviceName),
      'fcmToken': serializer.toJson<String?>(fcmToken),
      'platform': serializer.toJson<String?>(platform),
      'osMajorVersion': serializer.toJson<int?>(osMajorVersion),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LocalUserRow copyWith({
    String? id,
    String? displayName,
    Value<String?> avatarUrl = const Value.absent(),
    String? batteryMode,
    String? timezone,
    Value<String?> quietHoursStart = const Value.absent(),
    Value<String?> quietHoursEnd = const Value.absent(),
    Value<String?> activeDeviceId = const Value.absent(),
    Value<String?> activeDeviceName = const Value.absent(),
    Value<String?> fcmToken = const Value.absent(),
    Value<String?> platform = const Value.absent(),
    Value<int?> osMajorVersion = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => LocalUserRow(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    batteryMode: batteryMode ?? this.batteryMode,
    timezone: timezone ?? this.timezone,
    quietHoursStart:
        quietHoursStart.present ? quietHoursStart.value : this.quietHoursStart,
    quietHoursEnd:
        quietHoursEnd.present ? quietHoursEnd.value : this.quietHoursEnd,
    activeDeviceId:
        activeDeviceId.present ? activeDeviceId.value : this.activeDeviceId,
    activeDeviceName:
        activeDeviceName.present
            ? activeDeviceName.value
            : this.activeDeviceName,
    fcmToken: fcmToken.present ? fcmToken.value : this.fcmToken,
    platform: platform.present ? platform.value : this.platform,
    osMajorVersion:
        osMajorVersion.present ? osMajorVersion.value : this.osMajorVersion,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalUserRow copyWithCompanion(LocalUsersCompanion data) {
    return LocalUserRow(
      id: data.id.present ? data.id.value : this.id,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      batteryMode:
          data.batteryMode.present ? data.batteryMode.value : this.batteryMode,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      quietHoursStart:
          data.quietHoursStart.present
              ? data.quietHoursStart.value
              : this.quietHoursStart,
      quietHoursEnd:
          data.quietHoursEnd.present
              ? data.quietHoursEnd.value
              : this.quietHoursEnd,
      activeDeviceId:
          data.activeDeviceId.present
              ? data.activeDeviceId.value
              : this.activeDeviceId,
      activeDeviceName:
          data.activeDeviceName.present
              ? data.activeDeviceName.value
              : this.activeDeviceName,
      fcmToken: data.fcmToken.present ? data.fcmToken.value : this.fcmToken,
      platform: data.platform.present ? data.platform.value : this.platform,
      osMajorVersion:
          data.osMajorVersion.present
              ? data.osMajorVersion.value
              : this.osMajorVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalUserRow(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('batteryMode: $batteryMode, ')
          ..write('timezone: $timezone, ')
          ..write('quietHoursStart: $quietHoursStart, ')
          ..write('quietHoursEnd: $quietHoursEnd, ')
          ..write('activeDeviceId: $activeDeviceId, ')
          ..write('activeDeviceName: $activeDeviceName, ')
          ..write('fcmToken: $fcmToken, ')
          ..write('platform: $platform, ')
          ..write('osMajorVersion: $osMajorVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    avatarUrl,
    batteryMode,
    timezone,
    quietHoursStart,
    quietHoursEnd,
    activeDeviceId,
    activeDeviceName,
    fcmToken,
    platform,
    osMajorVersion,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalUserRow &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.avatarUrl == this.avatarUrl &&
          other.batteryMode == this.batteryMode &&
          other.timezone == this.timezone &&
          other.quietHoursStart == this.quietHoursStart &&
          other.quietHoursEnd == this.quietHoursEnd &&
          other.activeDeviceId == this.activeDeviceId &&
          other.activeDeviceName == this.activeDeviceName &&
          other.fcmToken == this.fcmToken &&
          other.platform == this.platform &&
          other.osMajorVersion == this.osMajorVersion &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalUsersCompanion extends UpdateCompanion<LocalUserRow> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String?> avatarUrl;
  final Value<String> batteryMode;
  final Value<String> timezone;
  final Value<String?> quietHoursStart;
  final Value<String?> quietHoursEnd;
  final Value<String?> activeDeviceId;
  final Value<String?> activeDeviceName;
  final Value<String?> fcmToken;
  final Value<String?> platform;
  final Value<int?> osMajorVersion;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LocalUsersCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.batteryMode = const Value.absent(),
    this.timezone = const Value.absent(),
    this.quietHoursStart = const Value.absent(),
    this.quietHoursEnd = const Value.absent(),
    this.activeDeviceId = const Value.absent(),
    this.activeDeviceName = const Value.absent(),
    this.fcmToken = const Value.absent(),
    this.platform = const Value.absent(),
    this.osMajorVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalUsersCompanion.insert({
    required String id,
    required String displayName,
    this.avatarUrl = const Value.absent(),
    this.batteryMode = const Value.absent(),
    this.timezone = const Value.absent(),
    this.quietHoursStart = const Value.absent(),
    this.quietHoursEnd = const Value.absent(),
    this.activeDeviceId = const Value.absent(),
    this.activeDeviceName = const Value.absent(),
    this.fcmToken = const Value.absent(),
    this.platform = const Value.absent(),
    this.osMajorVersion = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<LocalUserRow> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? avatarUrl,
    Expression<String>? batteryMode,
    Expression<String>? timezone,
    Expression<String>? quietHoursStart,
    Expression<String>? quietHoursEnd,
    Expression<String>? activeDeviceId,
    Expression<String>? activeDeviceName,
    Expression<String>? fcmToken,
    Expression<String>? platform,
    Expression<int>? osMajorVersion,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (batteryMode != null) 'battery_mode': batteryMode,
      if (timezone != null) 'timezone': timezone,
      if (quietHoursStart != null) 'quiet_hours_start': quietHoursStart,
      if (quietHoursEnd != null) 'quiet_hours_end': quietHoursEnd,
      if (activeDeviceId != null) 'active_device_id': activeDeviceId,
      if (activeDeviceName != null) 'active_device_name': activeDeviceName,
      if (fcmToken != null) 'fcm_token': fcmToken,
      if (platform != null) 'platform': platform,
      if (osMajorVersion != null) 'os_major_version': osMajorVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalUsersCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String?>? avatarUrl,
    Value<String>? batteryMode,
    Value<String>? timezone,
    Value<String?>? quietHoursStart,
    Value<String?>? quietHoursEnd,
    Value<String?>? activeDeviceId,
    Value<String?>? activeDeviceName,
    Value<String?>? fcmToken,
    Value<String?>? platform,
    Value<int?>? osMajorVersion,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalUsersCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      batteryMode: batteryMode ?? this.batteryMode,
      timezone: timezone ?? this.timezone,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
      activeDeviceId: activeDeviceId ?? this.activeDeviceId,
      activeDeviceName: activeDeviceName ?? this.activeDeviceName,
      fcmToken: fcmToken ?? this.fcmToken,
      platform: platform ?? this.platform,
      osMajorVersion: osMajorVersion ?? this.osMajorVersion,
      createdAt: createdAt ?? this.createdAt,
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
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (batteryMode.present) {
      map['battery_mode'] = Variable<String>(batteryMode.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (quietHoursStart.present) {
      map['quiet_hours_start'] = Variable<String>(quietHoursStart.value);
    }
    if (quietHoursEnd.present) {
      map['quiet_hours_end'] = Variable<String>(quietHoursEnd.value);
    }
    if (activeDeviceId.present) {
      map['active_device_id'] = Variable<String>(activeDeviceId.value);
    }
    if (activeDeviceName.present) {
      map['active_device_name'] = Variable<String>(activeDeviceName.value);
    }
    if (fcmToken.present) {
      map['fcm_token'] = Variable<String>(fcmToken.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (osMajorVersion.present) {
      map['os_major_version'] = Variable<int>(osMajorVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalUsersCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('batteryMode: $batteryMode, ')
          ..write('timezone: $timezone, ')
          ..write('quietHoursStart: $quietHoursStart, ')
          ..write('quietHoursEnd: $quietHoursEnd, ')
          ..write('activeDeviceId: $activeDeviceId, ')
          ..write('activeDeviceName: $activeDeviceName, ')
          ..write('fcmToken: $fcmToken, ')
          ..write('platform: $platform, ')
          ..write('osMajorVersion: $osMajorVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalGroupsTable extends LocalGroups
    with TableInfo<$LocalGroupsTable, LocalGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalGroupsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _inviteCodeMeta = const VerificationMeta(
    'inviteCode',
  );
  @override
  late final GeneratedColumn<String> inviteCode = GeneratedColumn<String>(
    'invite_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    inviteCode,
    createdBy,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalGroupRow> instance, {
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
    if (data.containsKey('invite_code')) {
      context.handle(
        _inviteCodeMeta,
        inviteCode.isAcceptableOrUnknown(data['invite_code']!, _inviteCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_inviteCodeMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalGroupRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      inviteCode:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}invite_code'],
          )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $LocalGroupsTable createAlias(String alias) {
    return $LocalGroupsTable(attachedDatabase, alias);
  }
}

class LocalGroupRow extends DataClass implements Insertable<LocalGroupRow> {
  final String id;
  final String name;
  final String inviteCode;
  final String? createdBy;
  final int createdAt;
  final int updatedAt;
  const LocalGroupRow({
    required this.id,
    required this.name,
    required this.inviteCode,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['invite_code'] = Variable<String>(inviteCode);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LocalGroupsCompanion toCompanion(bool nullToAbsent) {
    return LocalGroupsCompanion(
      id: Value(id),
      name: Value(name),
      inviteCode: Value(inviteCode),
      createdBy:
          createdBy == null && nullToAbsent
              ? const Value.absent()
              : Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalGroupRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      inviteCode: serializer.fromJson<String>(json['inviteCode']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'inviteCode': serializer.toJson<String>(inviteCode),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LocalGroupRow copyWith({
    String? id,
    String? name,
    String? inviteCode,
    Value<String?> createdBy = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => LocalGroupRow(
    id: id ?? this.id,
    name: name ?? this.name,
    inviteCode: inviteCode ?? this.inviteCode,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalGroupRow copyWithCompanion(LocalGroupsCompanion data) {
    return LocalGroupRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      inviteCode:
          data.inviteCode.present ? data.inviteCode.value : this.inviteCode,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('inviteCode: $inviteCode, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, inviteCode, createdBy, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalGroupRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.inviteCode == this.inviteCode &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalGroupsCompanion extends UpdateCompanion<LocalGroupRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> inviteCode;
  final Value<String?> createdBy;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LocalGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.inviteCode = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalGroupsCompanion.insert({
    required String id,
    required String name,
    required String inviteCode,
    this.createdBy = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       inviteCode = Value(inviteCode),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<LocalGroupRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? inviteCode,
    Expression<String>? createdBy,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (inviteCode != null) 'invite_code': inviteCode,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalGroupsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? inviteCode,
    Value<String?>? createdBy,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalGroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      inviteCode: inviteCode ?? this.inviteCode,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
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
    if (inviteCode.present) {
      map['invite_code'] = Variable<String>(inviteCode.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('inviteCode: $inviteCode, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalGroupMembersTable extends LocalGroupMembers
    with TableInfo<$LocalGroupMembersTable, LocalGroupMemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalGroupMembersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('member'),
  );
  static const VerificationMeta _joinedAtMeta = const VerificationMeta(
    'joinedAt',
  );
  @override
  late final GeneratedColumn<int> joinedAt = GeneratedColumn<int>(
    'joined_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [groupId, userId, role, joinedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_group_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalGroupMemberRow> instance, {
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
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('joined_at')) {
      context.handle(
        _joinedAtMeta,
        joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {groupId, userId};
  @override
  LocalGroupMemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalGroupMemberRow(
      groupId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}group_id'],
          )!,
      userId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}user_id'],
          )!,
      role:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}role'],
          )!,
      joinedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}joined_at'],
          )!,
    );
  }

  @override
  $LocalGroupMembersTable createAlias(String alias) {
    return $LocalGroupMembersTable(attachedDatabase, alias);
  }
}

class LocalGroupMemberRow extends DataClass
    implements Insertable<LocalGroupMemberRow> {
  final String groupId;
  final String userId;
  final String role;
  final int joinedAt;
  const LocalGroupMemberRow({
    required this.groupId,
    required this.userId,
    required this.role,
    required this.joinedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['group_id'] = Variable<String>(groupId);
    map['user_id'] = Variable<String>(userId);
    map['role'] = Variable<String>(role);
    map['joined_at'] = Variable<int>(joinedAt);
    return map;
  }

  LocalGroupMembersCompanion toCompanion(bool nullToAbsent) {
    return LocalGroupMembersCompanion(
      groupId: Value(groupId),
      userId: Value(userId),
      role: Value(role),
      joinedAt: Value(joinedAt),
    );
  }

  factory LocalGroupMemberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalGroupMemberRow(
      groupId: serializer.fromJson<String>(json['groupId']),
      userId: serializer.fromJson<String>(json['userId']),
      role: serializer.fromJson<String>(json['role']),
      joinedAt: serializer.fromJson<int>(json['joinedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'groupId': serializer.toJson<String>(groupId),
      'userId': serializer.toJson<String>(userId),
      'role': serializer.toJson<String>(role),
      'joinedAt': serializer.toJson<int>(joinedAt),
    };
  }

  LocalGroupMemberRow copyWith({
    String? groupId,
    String? userId,
    String? role,
    int? joinedAt,
  }) => LocalGroupMemberRow(
    groupId: groupId ?? this.groupId,
    userId: userId ?? this.userId,
    role: role ?? this.role,
    joinedAt: joinedAt ?? this.joinedAt,
  );
  LocalGroupMemberRow copyWithCompanion(LocalGroupMembersCompanion data) {
    return LocalGroupMemberRow(
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      userId: data.userId.present ? data.userId.value : this.userId,
      role: data.role.present ? data.role.value : this.role,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupMemberRow(')
          ..write('groupId: $groupId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('joinedAt: $joinedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(groupId, userId, role, joinedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalGroupMemberRow &&
          other.groupId == this.groupId &&
          other.userId == this.userId &&
          other.role == this.role &&
          other.joinedAt == this.joinedAt);
}

class LocalGroupMembersCompanion extends UpdateCompanion<LocalGroupMemberRow> {
  final Value<String> groupId;
  final Value<String> userId;
  final Value<String> role;
  final Value<int> joinedAt;
  final Value<int> rowid;
  const LocalGroupMembersCompanion({
    this.groupId = const Value.absent(),
    this.userId = const Value.absent(),
    this.role = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalGroupMembersCompanion.insert({
    required String groupId,
    required String userId,
    this.role = const Value.absent(),
    required int joinedAt,
    this.rowid = const Value.absent(),
  }) : groupId = Value(groupId),
       userId = Value(userId),
       joinedAt = Value(joinedAt);
  static Insertable<LocalGroupMemberRow> custom({
    Expression<String>? groupId,
    Expression<String>? userId,
    Expression<String>? role,
    Expression<int>? joinedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (groupId != null) 'group_id': groupId,
      if (userId != null) 'user_id': userId,
      if (role != null) 'role': role,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalGroupMembersCompanion copyWith({
    Value<String>? groupId,
    Value<String>? userId,
    Value<String>? role,
    Value<int>? joinedAt,
    Value<int>? rowid,
  }) {
    return LocalGroupMembersCompanion(
      groupId: groupId ?? this.groupId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      joinedAt: joinedAt ?? this.joinedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<int>(joinedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupMembersCompanion(')
          ..write('groupId: $groupId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMemberAlarmPermissionsTable extends LocalMemberAlarmPermissions
    with
        TableInfo<
          $LocalMemberAlarmPermissionsTable,
          LocalMemberAlarmPermissionRow
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMemberAlarmPermissionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _senderIdMeta = const VerificationMeta(
    'senderId',
  );
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
    'sender_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipientIdMeta = const VerificationMeta(
    'recipientId',
  );
  @override
  late final GeneratedColumn<String> recipientId = GeneratedColumn<String>(
    'recipient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allowDirectAlarmsMeta = const VerificationMeta(
    'allowDirectAlarms',
  );
  @override
  late final GeneratedColumn<bool> allowDirectAlarms = GeneratedColumn<bool>(
    'allow_direct_alarms',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_direct_alarms" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    groupId,
    senderId,
    recipientId,
    allowDirectAlarms,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_member_alarm_permissions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMemberAlarmPermissionRow> instance, {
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
    if (data.containsKey('sender_id')) {
      context.handle(
        _senderIdMeta,
        senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_senderIdMeta);
    }
    if (data.containsKey('recipient_id')) {
      context.handle(
        _recipientIdMeta,
        recipientId.isAcceptableOrUnknown(
          data['recipient_id']!,
          _recipientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientIdMeta);
    }
    if (data.containsKey('allow_direct_alarms')) {
      context.handle(
        _allowDirectAlarmsMeta,
        allowDirectAlarms.isAcceptableOrUnknown(
          data['allow_direct_alarms']!,
          _allowDirectAlarmsMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {groupId, senderId, recipientId};
  @override
  LocalMemberAlarmPermissionRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMemberAlarmPermissionRow(
      groupId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}group_id'],
          )!,
      senderId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}sender_id'],
          )!,
      recipientId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}recipient_id'],
          )!,
      allowDirectAlarms:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}allow_direct_alarms'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $LocalMemberAlarmPermissionsTable createAlias(String alias) {
    return $LocalMemberAlarmPermissionsTable(attachedDatabase, alias);
  }
}

class LocalMemberAlarmPermissionRow extends DataClass
    implements Insertable<LocalMemberAlarmPermissionRow> {
  final String groupId;
  final String senderId;
  final String recipientId;
  final bool allowDirectAlarms;
  final int updatedAt;
  const LocalMemberAlarmPermissionRow({
    required this.groupId,
    required this.senderId,
    required this.recipientId,
    required this.allowDirectAlarms,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['group_id'] = Variable<String>(groupId);
    map['sender_id'] = Variable<String>(senderId);
    map['recipient_id'] = Variable<String>(recipientId);
    map['allow_direct_alarms'] = Variable<bool>(allowDirectAlarms);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LocalMemberAlarmPermissionsCompanion toCompanion(bool nullToAbsent) {
    return LocalMemberAlarmPermissionsCompanion(
      groupId: Value(groupId),
      senderId: Value(senderId),
      recipientId: Value(recipientId),
      allowDirectAlarms: Value(allowDirectAlarms),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalMemberAlarmPermissionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMemberAlarmPermissionRow(
      groupId: serializer.fromJson<String>(json['groupId']),
      senderId: serializer.fromJson<String>(json['senderId']),
      recipientId: serializer.fromJson<String>(json['recipientId']),
      allowDirectAlarms: serializer.fromJson<bool>(json['allowDirectAlarms']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'groupId': serializer.toJson<String>(groupId),
      'senderId': serializer.toJson<String>(senderId),
      'recipientId': serializer.toJson<String>(recipientId),
      'allowDirectAlarms': serializer.toJson<bool>(allowDirectAlarms),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LocalMemberAlarmPermissionRow copyWith({
    String? groupId,
    String? senderId,
    String? recipientId,
    bool? allowDirectAlarms,
    int? updatedAt,
  }) => LocalMemberAlarmPermissionRow(
    groupId: groupId ?? this.groupId,
    senderId: senderId ?? this.senderId,
    recipientId: recipientId ?? this.recipientId,
    allowDirectAlarms: allowDirectAlarms ?? this.allowDirectAlarms,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalMemberAlarmPermissionRow copyWithCompanion(
    LocalMemberAlarmPermissionsCompanion data,
  ) {
    return LocalMemberAlarmPermissionRow(
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      recipientId:
          data.recipientId.present ? data.recipientId.value : this.recipientId,
      allowDirectAlarms:
          data.allowDirectAlarms.present
              ? data.allowDirectAlarms.value
              : this.allowDirectAlarms,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMemberAlarmPermissionRow(')
          ..write('groupId: $groupId, ')
          ..write('senderId: $senderId, ')
          ..write('recipientId: $recipientId, ')
          ..write('allowDirectAlarms: $allowDirectAlarms, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(groupId, senderId, recipientId, allowDirectAlarms, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMemberAlarmPermissionRow &&
          other.groupId == this.groupId &&
          other.senderId == this.senderId &&
          other.recipientId == this.recipientId &&
          other.allowDirectAlarms == this.allowDirectAlarms &&
          other.updatedAt == this.updatedAt);
}

class LocalMemberAlarmPermissionsCompanion
    extends UpdateCompanion<LocalMemberAlarmPermissionRow> {
  final Value<String> groupId;
  final Value<String> senderId;
  final Value<String> recipientId;
  final Value<bool> allowDirectAlarms;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LocalMemberAlarmPermissionsCompanion({
    this.groupId = const Value.absent(),
    this.senderId = const Value.absent(),
    this.recipientId = const Value.absent(),
    this.allowDirectAlarms = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMemberAlarmPermissionsCompanion.insert({
    required String groupId,
    required String senderId,
    required String recipientId,
    this.allowDirectAlarms = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : groupId = Value(groupId),
       senderId = Value(senderId),
       recipientId = Value(recipientId),
       updatedAt = Value(updatedAt);
  static Insertable<LocalMemberAlarmPermissionRow> custom({
    Expression<String>? groupId,
    Expression<String>? senderId,
    Expression<String>? recipientId,
    Expression<bool>? allowDirectAlarms,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (groupId != null) 'group_id': groupId,
      if (senderId != null) 'sender_id': senderId,
      if (recipientId != null) 'recipient_id': recipientId,
      if (allowDirectAlarms != null) 'allow_direct_alarms': allowDirectAlarms,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMemberAlarmPermissionsCompanion copyWith({
    Value<String>? groupId,
    Value<String>? senderId,
    Value<String>? recipientId,
    Value<bool>? allowDirectAlarms,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalMemberAlarmPermissionsCompanion(
      groupId: groupId ?? this.groupId,
      senderId: senderId ?? this.senderId,
      recipientId: recipientId ?? this.recipientId,
      allowDirectAlarms: allowDirectAlarms ?? this.allowDirectAlarms,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (recipientId.present) {
      map['recipient_id'] = Variable<String>(recipientId.value);
    }
    if (allowDirectAlarms.present) {
      map['allow_direct_alarms'] = Variable<bool>(allowDirectAlarms.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMemberAlarmPermissionsCompanion(')
          ..write('groupId: $groupId, ')
          ..write('senderId: $senderId, ')
          ..write('recipientId: $recipientId, ')
          ..write('allowDirectAlarms: $allowDirectAlarms, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDailiesTable extends LocalDailies
    with TableInfo<$LocalDailiesTable, LocalDailyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDailiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByDeletedMeta = const VerificationMeta(
    'createdByDeleted',
  );
  @override
  late final GeneratedColumn<bool> createdByDeleted = GeneratedColumn<bool>(
    'created_by_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("created_by_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<int> scheduledAt = GeneratedColumn<int>(
    'scheduled_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alarmTypeMeta = const VerificationMeta(
    'alarmType',
  );
  @override
  late final GeneratedColumn<String> alarmType = GeneratedColumn<String>(
    'alarm_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ping'),
  );
  static const VerificationMeta _voiceClipPathMeta = const VerificationMeta(
    'voiceClipPath',
  );
  @override
  late final GeneratedColumn<String> voiceClipPath = GeneratedColumn<String>(
    'voice_clip_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voiceClipDurationMsMeta =
      const VerificationMeta('voiceClipDurationMs');
  @override
  late final GeneratedColumn<int> voiceClipDurationMs = GeneratedColumn<int>(
    'voice_clip_duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteTextMeta = const VerificationMeta(
    'noteText',
  );
  @override
  late final GeneratedColumn<String> noteText = GeneratedColumn<String>(
    'note_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fallbackNoteTextMeta = const VerificationMeta(
    'fallbackNoteText',
  );
  @override
  late final GeneratedColumn<String> fallbackNoteText = GeneratedColumn<String>(
    'fallback_note_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isEssentialMeta = const VerificationMeta(
    'isEssential',
  );
  @override
  late final GeneratedColumn<bool> isEssential = GeneratedColumn<bool>(
    'is_essential',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_essential" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idempotencyKey,
    groupId,
    createdBy,
    createdByDeleted,
    title,
    scheduledAt,
    alarmType,
    voiceClipPath,
    voiceClipDurationMs,
    noteText,
    fallbackNoteText,
    isEssential,
    deletedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_dailies';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDailyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_by_deleted')) {
      context.handle(
        _createdByDeletedMeta,
        createdByDeleted.isAcceptableOrUnknown(
          data['created_by_deleted']!,
          _createdByDeletedMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledAtMeta);
    }
    if (data.containsKey('alarm_type')) {
      context.handle(
        _alarmTypeMeta,
        alarmType.isAcceptableOrUnknown(data['alarm_type']!, _alarmTypeMeta),
      );
    }
    if (data.containsKey('voice_clip_path')) {
      context.handle(
        _voiceClipPathMeta,
        voiceClipPath.isAcceptableOrUnknown(
          data['voice_clip_path']!,
          _voiceClipPathMeta,
        ),
      );
    }
    if (data.containsKey('voice_clip_duration_ms')) {
      context.handle(
        _voiceClipDurationMsMeta,
        voiceClipDurationMs.isAcceptableOrUnknown(
          data['voice_clip_duration_ms']!,
          _voiceClipDurationMsMeta,
        ),
      );
    }
    if (data.containsKey('note_text')) {
      context.handle(
        _noteTextMeta,
        noteText.isAcceptableOrUnknown(data['note_text']!, _noteTextMeta),
      );
    }
    if (data.containsKey('fallback_note_text')) {
      context.handle(
        _fallbackNoteTextMeta,
        fallbackNoteText.isAcceptableOrUnknown(
          data['fallback_note_text']!,
          _fallbackNoteTextMeta,
        ),
      );
    }
    if (data.containsKey('is_essential')) {
      context.handle(
        _isEssentialMeta,
        isEssential.isAcceptableOrUnknown(
          data['is_essential']!,
          _isEssentialMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalDailyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDailyRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      idempotencyKey:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}idempotency_key'],
          )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdByDeleted:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}created_by_deleted'],
          )!,
      title:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}title'],
          )!,
      scheduledAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}scheduled_at'],
          )!,
      alarmType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}alarm_type'],
          )!,
      voiceClipPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_clip_path'],
      ),
      voiceClipDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}voice_clip_duration_ms'],
      ),
      noteText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_text'],
      ),
      fallbackNoteText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fallback_note_text'],
      ),
      isEssential:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_essential'],
          )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $LocalDailiesTable createAlias(String alias) {
    return $LocalDailiesTable(attachedDatabase, alias);
  }
}

class LocalDailyRow extends DataClass implements Insertable<LocalDailyRow> {
  final String id;
  final String idempotencyKey;
  final String? groupId;
  final String? createdBy;
  final bool createdByDeleted;
  final String title;
  final int scheduledAt;
  final String alarmType;
  final String? voiceClipPath;
  final int? voiceClipDurationMs;
  final String? noteText;
  final String? fallbackNoteText;
  final bool isEssential;
  final int? deletedAt;
  final int createdAt;
  final int updatedAt;
  const LocalDailyRow({
    required this.id,
    required this.idempotencyKey,
    this.groupId,
    this.createdBy,
    required this.createdByDeleted,
    required this.title,
    required this.scheduledAt,
    required this.alarmType,
    this.voiceClipPath,
    this.voiceClipDurationMs,
    this.noteText,
    this.fallbackNoteText,
    required this.isEssential,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<String>(groupId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['created_by_deleted'] = Variable<bool>(createdByDeleted);
    map['title'] = Variable<String>(title);
    map['scheduled_at'] = Variable<int>(scheduledAt);
    map['alarm_type'] = Variable<String>(alarmType);
    if (!nullToAbsent || voiceClipPath != null) {
      map['voice_clip_path'] = Variable<String>(voiceClipPath);
    }
    if (!nullToAbsent || voiceClipDurationMs != null) {
      map['voice_clip_duration_ms'] = Variable<int>(voiceClipDurationMs);
    }
    if (!nullToAbsent || noteText != null) {
      map['note_text'] = Variable<String>(noteText);
    }
    if (!nullToAbsent || fallbackNoteText != null) {
      map['fallback_note_text'] = Variable<String>(fallbackNoteText);
    }
    map['is_essential'] = Variable<bool>(isEssential);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LocalDailiesCompanion toCompanion(bool nullToAbsent) {
    return LocalDailiesCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      groupId:
          groupId == null && nullToAbsent
              ? const Value.absent()
              : Value(groupId),
      createdBy:
          createdBy == null && nullToAbsent
              ? const Value.absent()
              : Value(createdBy),
      createdByDeleted: Value(createdByDeleted),
      title: Value(title),
      scheduledAt: Value(scheduledAt),
      alarmType: Value(alarmType),
      voiceClipPath:
          voiceClipPath == null && nullToAbsent
              ? const Value.absent()
              : Value(voiceClipPath),
      voiceClipDurationMs:
          voiceClipDurationMs == null && nullToAbsent
              ? const Value.absent()
              : Value(voiceClipDurationMs),
      noteText:
          noteText == null && nullToAbsent
              ? const Value.absent()
              : Value(noteText),
      fallbackNoteText:
          fallbackNoteText == null && nullToAbsent
              ? const Value.absent()
              : Value(fallbackNoteText),
      isEssential: Value(isEssential),
      deletedAt:
          deletedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalDailyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDailyRow(
      id: serializer.fromJson<String>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      groupId: serializer.fromJson<String?>(json['groupId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdByDeleted: serializer.fromJson<bool>(json['createdByDeleted']),
      title: serializer.fromJson<String>(json['title']),
      scheduledAt: serializer.fromJson<int>(json['scheduledAt']),
      alarmType: serializer.fromJson<String>(json['alarmType']),
      voiceClipPath: serializer.fromJson<String?>(json['voiceClipPath']),
      voiceClipDurationMs: serializer.fromJson<int?>(
        json['voiceClipDurationMs'],
      ),
      noteText: serializer.fromJson<String?>(json['noteText']),
      fallbackNoteText: serializer.fromJson<String?>(json['fallbackNoteText']),
      isEssential: serializer.fromJson<bool>(json['isEssential']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'groupId': serializer.toJson<String?>(groupId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdByDeleted': serializer.toJson<bool>(createdByDeleted),
      'title': serializer.toJson<String>(title),
      'scheduledAt': serializer.toJson<int>(scheduledAt),
      'alarmType': serializer.toJson<String>(alarmType),
      'voiceClipPath': serializer.toJson<String?>(voiceClipPath),
      'voiceClipDurationMs': serializer.toJson<int?>(voiceClipDurationMs),
      'noteText': serializer.toJson<String?>(noteText),
      'fallbackNoteText': serializer.toJson<String?>(fallbackNoteText),
      'isEssential': serializer.toJson<bool>(isEssential),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LocalDailyRow copyWith({
    String? id,
    String? idempotencyKey,
    Value<String?> groupId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    bool? createdByDeleted,
    String? title,
    int? scheduledAt,
    String? alarmType,
    Value<String?> voiceClipPath = const Value.absent(),
    Value<int?> voiceClipDurationMs = const Value.absent(),
    Value<String?> noteText = const Value.absent(),
    Value<String?> fallbackNoteText = const Value.absent(),
    bool? isEssential,
    Value<int?> deletedAt = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => LocalDailyRow(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    groupId: groupId.present ? groupId.value : this.groupId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdByDeleted: createdByDeleted ?? this.createdByDeleted,
    title: title ?? this.title,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    alarmType: alarmType ?? this.alarmType,
    voiceClipPath:
        voiceClipPath.present ? voiceClipPath.value : this.voiceClipPath,
    voiceClipDurationMs:
        voiceClipDurationMs.present
            ? voiceClipDurationMs.value
            : this.voiceClipDurationMs,
    noteText: noteText.present ? noteText.value : this.noteText,
    fallbackNoteText:
        fallbackNoteText.present
            ? fallbackNoteText.value
            : this.fallbackNoteText,
    isEssential: isEssential ?? this.isEssential,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalDailyRow copyWithCompanion(LocalDailiesCompanion data) {
    return LocalDailyRow(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey:
          data.idempotencyKey.present
              ? data.idempotencyKey.value
              : this.idempotencyKey,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdByDeleted:
          data.createdByDeleted.present
              ? data.createdByDeleted.value
              : this.createdByDeleted,
      title: data.title.present ? data.title.value : this.title,
      scheduledAt:
          data.scheduledAt.present ? data.scheduledAt.value : this.scheduledAt,
      alarmType: data.alarmType.present ? data.alarmType.value : this.alarmType,
      voiceClipPath:
          data.voiceClipPath.present
              ? data.voiceClipPath.value
              : this.voiceClipPath,
      voiceClipDurationMs:
          data.voiceClipDurationMs.present
              ? data.voiceClipDurationMs.value
              : this.voiceClipDurationMs,
      noteText: data.noteText.present ? data.noteText.value : this.noteText,
      fallbackNoteText:
          data.fallbackNoteText.present
              ? data.fallbackNoteText.value
              : this.fallbackNoteText,
      isEssential:
          data.isEssential.present ? data.isEssential.value : this.isEssential,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDailyRow(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('groupId: $groupId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByDeleted: $createdByDeleted, ')
          ..write('title: $title, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('alarmType: $alarmType, ')
          ..write('voiceClipPath: $voiceClipPath, ')
          ..write('voiceClipDurationMs: $voiceClipDurationMs, ')
          ..write('noteText: $noteText, ')
          ..write('fallbackNoteText: $fallbackNoteText, ')
          ..write('isEssential: $isEssential, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    idempotencyKey,
    groupId,
    createdBy,
    createdByDeleted,
    title,
    scheduledAt,
    alarmType,
    voiceClipPath,
    voiceClipDurationMs,
    noteText,
    fallbackNoteText,
    isEssential,
    deletedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDailyRow &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.groupId == this.groupId &&
          other.createdBy == this.createdBy &&
          other.createdByDeleted == this.createdByDeleted &&
          other.title == this.title &&
          other.scheduledAt == this.scheduledAt &&
          other.alarmType == this.alarmType &&
          other.voiceClipPath == this.voiceClipPath &&
          other.voiceClipDurationMs == this.voiceClipDurationMs &&
          other.noteText == this.noteText &&
          other.fallbackNoteText == this.fallbackNoteText &&
          other.isEssential == this.isEssential &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalDailiesCompanion extends UpdateCompanion<LocalDailyRow> {
  final Value<String> id;
  final Value<String> idempotencyKey;
  final Value<String?> groupId;
  final Value<String?> createdBy;
  final Value<bool> createdByDeleted;
  final Value<String> title;
  final Value<int> scheduledAt;
  final Value<String> alarmType;
  final Value<String?> voiceClipPath;
  final Value<int?> voiceClipDurationMs;
  final Value<String?> noteText;
  final Value<String?> fallbackNoteText;
  final Value<bool> isEssential;
  final Value<int?> deletedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LocalDailiesCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.groupId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByDeleted = const Value.absent(),
    this.title = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.alarmType = const Value.absent(),
    this.voiceClipPath = const Value.absent(),
    this.voiceClipDurationMs = const Value.absent(),
    this.noteText = const Value.absent(),
    this.fallbackNoteText = const Value.absent(),
    this.isEssential = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDailiesCompanion.insert({
    required String id,
    required String idempotencyKey,
    this.groupId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByDeleted = const Value.absent(),
    required String title,
    required int scheduledAt,
    this.alarmType = const Value.absent(),
    this.voiceClipPath = const Value.absent(),
    this.voiceClipDurationMs = const Value.absent(),
    this.noteText = const Value.absent(),
    this.fallbackNoteText = const Value.absent(),
    this.isEssential = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       idempotencyKey = Value(idempotencyKey),
       title = Value(title),
       scheduledAt = Value(scheduledAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<LocalDailyRow> custom({
    Expression<String>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? groupId,
    Expression<String>? createdBy,
    Expression<bool>? createdByDeleted,
    Expression<String>? title,
    Expression<int>? scheduledAt,
    Expression<String>? alarmType,
    Expression<String>? voiceClipPath,
    Expression<int>? voiceClipDurationMs,
    Expression<String>? noteText,
    Expression<String>? fallbackNoteText,
    Expression<bool>? isEssential,
    Expression<int>? deletedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (groupId != null) 'group_id': groupId,
      if (createdBy != null) 'created_by': createdBy,
      if (createdByDeleted != null) 'created_by_deleted': createdByDeleted,
      if (title != null) 'title': title,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (alarmType != null) 'alarm_type': alarmType,
      if (voiceClipPath != null) 'voice_clip_path': voiceClipPath,
      if (voiceClipDurationMs != null)
        'voice_clip_duration_ms': voiceClipDurationMs,
      if (noteText != null) 'note_text': noteText,
      if (fallbackNoteText != null) 'fallback_note_text': fallbackNoteText,
      if (isEssential != null) 'is_essential': isEssential,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDailiesCompanion copyWith({
    Value<String>? id,
    Value<String>? idempotencyKey,
    Value<String?>? groupId,
    Value<String?>? createdBy,
    Value<bool>? createdByDeleted,
    Value<String>? title,
    Value<int>? scheduledAt,
    Value<String>? alarmType,
    Value<String?>? voiceClipPath,
    Value<int?>? voiceClipDurationMs,
    Value<String?>? noteText,
    Value<String?>? fallbackNoteText,
    Value<bool>? isEssential,
    Value<int?>? deletedAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalDailiesCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      groupId: groupId ?? this.groupId,
      createdBy: createdBy ?? this.createdBy,
      createdByDeleted: createdByDeleted ?? this.createdByDeleted,
      title: title ?? this.title,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      alarmType: alarmType ?? this.alarmType,
      voiceClipPath: voiceClipPath ?? this.voiceClipPath,
      voiceClipDurationMs: voiceClipDurationMs ?? this.voiceClipDurationMs,
      noteText: noteText ?? this.noteText,
      fallbackNoteText: fallbackNoteText ?? this.fallbackNoteText,
      isEssential: isEssential ?? this.isEssential,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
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
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdByDeleted.present) {
      map['created_by_deleted'] = Variable<bool>(createdByDeleted.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<int>(scheduledAt.value);
    }
    if (alarmType.present) {
      map['alarm_type'] = Variable<String>(alarmType.value);
    }
    if (voiceClipPath.present) {
      map['voice_clip_path'] = Variable<String>(voiceClipPath.value);
    }
    if (voiceClipDurationMs.present) {
      map['voice_clip_duration_ms'] = Variable<int>(voiceClipDurationMs.value);
    }
    if (noteText.present) {
      map['note_text'] = Variable<String>(noteText.value);
    }
    if (fallbackNoteText.present) {
      map['fallback_note_text'] = Variable<String>(fallbackNoteText.value);
    }
    if (isEssential.present) {
      map['is_essential'] = Variable<bool>(isEssential.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDailiesCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('groupId: $groupId, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByDeleted: $createdByDeleted, ')
          ..write('title: $title, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('alarmType: $alarmType, ')
          ..write('voiceClipPath: $voiceClipPath, ')
          ..write('voiceClipDurationMs: $voiceClipDurationMs, ')
          ..write('noteText: $noteText, ')
          ..write('fallbackNoteText: $fallbackNoteText, ')
          ..write('isEssential: $isEssential, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDailyChecklistItemsTable extends LocalDailyChecklistItems
    with TableInfo<$LocalDailyChecklistItemsTable, LocalDailyChecklistItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDailyChecklistItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dailyIdMeta = const VerificationMeta(
    'dailyId',
  );
  @override
  late final GeneratedColumn<String> dailyId = GeneratedColumn<String>(
    'daily_id',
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
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idempotencyKey,
    dailyId,
    label,
    isCompleted,
    sortOrder,
    updatedBy,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_daily_checklist_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDailyChecklistItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('daily_id')) {
      context.handle(
        _dailyIdMeta,
        dailyId.isAcceptableOrUnknown(data['daily_id']!, _dailyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dailyIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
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
  LocalDailyChecklistItemRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDailyChecklistItemRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      idempotencyKey:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}idempotency_key'],
          )!,
      dailyId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}daily_id'],
          )!,
      label:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}label'],
          )!,
      isCompleted:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_completed'],
          )!,
      sortOrder:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}sort_order'],
          )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      ),
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $LocalDailyChecklistItemsTable createAlias(String alias) {
    return $LocalDailyChecklistItemsTable(attachedDatabase, alias);
  }
}

class LocalDailyChecklistItemRow extends DataClass
    implements Insertable<LocalDailyChecklistItemRow> {
  final String id;
  final String idempotencyKey;
  final String dailyId;
  final String label;
  final bool isCompleted;
  final int sortOrder;
  final String? updatedBy;
  final int updatedAt;
  const LocalDailyChecklistItemRow({
    required this.id,
    required this.idempotencyKey,
    required this.dailyId,
    required this.label,
    required this.isCompleted,
    required this.sortOrder,
    this.updatedBy,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['daily_id'] = Variable<String>(dailyId);
    map['label'] = Variable<String>(label);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || updatedBy != null) {
      map['updated_by'] = Variable<String>(updatedBy);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LocalDailyChecklistItemsCompanion toCompanion(bool nullToAbsent) {
    return LocalDailyChecklistItemsCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      dailyId: Value(dailyId),
      label: Value(label),
      isCompleted: Value(isCompleted),
      sortOrder: Value(sortOrder),
      updatedBy:
          updatedBy == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedBy),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalDailyChecklistItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDailyChecklistItemRow(
      id: serializer.fromJson<String>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      dailyId: serializer.fromJson<String>(json['dailyId']),
      label: serializer.fromJson<String>(json['label']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      updatedBy: serializer.fromJson<String?>(json['updatedBy']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'dailyId': serializer.toJson<String>(dailyId),
      'label': serializer.toJson<String>(label),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'updatedBy': serializer.toJson<String?>(updatedBy),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LocalDailyChecklistItemRow copyWith({
    String? id,
    String? idempotencyKey,
    String? dailyId,
    String? label,
    bool? isCompleted,
    int? sortOrder,
    Value<String?> updatedBy = const Value.absent(),
    int? updatedAt,
  }) => LocalDailyChecklistItemRow(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    dailyId: dailyId ?? this.dailyId,
    label: label ?? this.label,
    isCompleted: isCompleted ?? this.isCompleted,
    sortOrder: sortOrder ?? this.sortOrder,
    updatedBy: updatedBy.present ? updatedBy.value : this.updatedBy,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalDailyChecklistItemRow copyWithCompanion(
    LocalDailyChecklistItemsCompanion data,
  ) {
    return LocalDailyChecklistItemRow(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey:
          data.idempotencyKey.present
              ? data.idempotencyKey.value
              : this.idempotencyKey,
      dailyId: data.dailyId.present ? data.dailyId.value : this.dailyId,
      label: data.label.present ? data.label.value : this.label,
      isCompleted:
          data.isCompleted.present ? data.isCompleted.value : this.isCompleted,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDailyChecklistItemRow(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('dailyId: $dailyId, ')
          ..write('label: $label, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    idempotencyKey,
    dailyId,
    label,
    isCompleted,
    sortOrder,
    updatedBy,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDailyChecklistItemRow &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.dailyId == this.dailyId &&
          other.label == this.label &&
          other.isCompleted == this.isCompleted &&
          other.sortOrder == this.sortOrder &&
          other.updatedBy == this.updatedBy &&
          other.updatedAt == this.updatedAt);
}

class LocalDailyChecklistItemsCompanion
    extends UpdateCompanion<LocalDailyChecklistItemRow> {
  final Value<String> id;
  final Value<String> idempotencyKey;
  final Value<String> dailyId;
  final Value<String> label;
  final Value<bool> isCompleted;
  final Value<int> sortOrder;
  final Value<String?> updatedBy;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LocalDailyChecklistItemsCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.dailyId = const Value.absent(),
    this.label = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDailyChecklistItemsCompanion.insert({
    required String id,
    required String idempotencyKey,
    required String dailyId,
    required String label,
    this.isCompleted = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       idempotencyKey = Value(idempotencyKey),
       dailyId = Value(dailyId),
       label = Value(label),
       updatedAt = Value(updatedAt);
  static Insertable<LocalDailyChecklistItemRow> custom({
    Expression<String>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? dailyId,
    Expression<String>? label,
    Expression<bool>? isCompleted,
    Expression<int>? sortOrder,
    Expression<String>? updatedBy,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (dailyId != null) 'daily_id': dailyId,
      if (label != null) 'label': label,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDailyChecklistItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? idempotencyKey,
    Value<String>? dailyId,
    Value<String>? label,
    Value<bool>? isCompleted,
    Value<int>? sortOrder,
    Value<String?>? updatedBy,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalDailyChecklistItemsCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      dailyId: dailyId ?? this.dailyId,
      label: label ?? this.label,
      isCompleted: isCompleted ?? this.isCompleted,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedBy: updatedBy ?? this.updatedBy,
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
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (dailyId.present) {
      map['daily_id'] = Variable<String>(dailyId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDailyChecklistItemsCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('dailyId: $dailyId, ')
          ..write('label: $label, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDailyRecipientRowTableTable extends LocalDailyRecipientRowTable
    with TableInfo<$LocalDailyRecipientRowTableTable, LocalDailyRecipientRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDailyRecipientRowTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dailyIdMeta = const VerificationMeta(
    'dailyId',
  );
  @override
  late final GeneratedColumn<String> dailyId = GeneratedColumn<String>(
    'daily_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _downgradedByQuietHoursMeta =
      const VerificationMeta('downgradedByQuietHours');
  @override
  late final GeneratedColumn<bool> downgradedByQuietHours =
      GeneratedColumn<bool>(
        'downgraded_by_quiet_hours',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("downgraded_by_quiet_hours" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _snoozeCountMeta = const VerificationMeta(
    'snoozeCount',
  );
  @override
  late final GeneratedColumn<int> snoozeCount = GeneratedColumn<int>(
    'snooze_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _snoozedUntilMeta = const VerificationMeta(
    'snoozedUntil',
  );
  @override
  late final GeneratedColumn<int> snoozedUntil = GeneratedColumn<int>(
    'snoozed_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<int> syncedAt = GeneratedColumn<int>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _respondedAtMeta = const VerificationMeta(
    'respondedAt',
  );
  @override
  late final GeneratedColumn<int> respondedAt = GeneratedColumn<int>(
    'responded_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    dailyId,
    userId,
    syncStatus,
    downgradedByQuietHours,
    snoozeCount,
    snoozedUntil,
    syncedAt,
    respondedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_daily_recipients';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDailyRecipientRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('daily_id')) {
      context.handle(
        _dailyIdMeta,
        dailyId.isAcceptableOrUnknown(data['daily_id']!, _dailyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dailyIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('downgraded_by_quiet_hours')) {
      context.handle(
        _downgradedByQuietHoursMeta,
        downgradedByQuietHours.isAcceptableOrUnknown(
          data['downgraded_by_quiet_hours']!,
          _downgradedByQuietHoursMeta,
        ),
      );
    }
    if (data.containsKey('snooze_count')) {
      context.handle(
        _snoozeCountMeta,
        snoozeCount.isAcceptableOrUnknown(
          data['snooze_count']!,
          _snoozeCountMeta,
        ),
      );
    }
    if (data.containsKey('snoozed_until')) {
      context.handle(
        _snoozedUntilMeta,
        snoozedUntil.isAcceptableOrUnknown(
          data['snoozed_until']!,
          _snoozedUntilMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    if (data.containsKey('responded_at')) {
      context.handle(
        _respondedAtMeta,
        respondedAt.isAcceptableOrUnknown(
          data['responded_at']!,
          _respondedAtMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {dailyId, userId};
  @override
  LocalDailyRecipientRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDailyRecipientRow(
      dailyId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}daily_id'],
          )!,
      userId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}user_id'],
          )!,
      syncStatus:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}sync_status'],
          )!,
      downgradedByQuietHours:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}downgraded_by_quiet_hours'],
          )!,
      snoozeCount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}snooze_count'],
          )!,
      snoozedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snoozed_until'],
      ),
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_at'],
      ),
      respondedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}responded_at'],
      ),
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $LocalDailyRecipientRowTableTable createAlias(String alias) {
    return $LocalDailyRecipientRowTableTable(attachedDatabase, alias);
  }
}

class LocalDailyRecipientRow extends DataClass
    implements Insertable<LocalDailyRecipientRow> {
  final String dailyId;
  final String userId;
  final String syncStatus;
  final bool downgradedByQuietHours;
  final int snoozeCount;
  final int? snoozedUntil;
  final int? syncedAt;
  final int? respondedAt;
  final int updatedAt;
  const LocalDailyRecipientRow({
    required this.dailyId,
    required this.userId,
    required this.syncStatus,
    required this.downgradedByQuietHours,
    required this.snoozeCount,
    this.snoozedUntil,
    this.syncedAt,
    this.respondedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['daily_id'] = Variable<String>(dailyId);
    map['user_id'] = Variable<String>(userId);
    map['sync_status'] = Variable<String>(syncStatus);
    map['downgraded_by_quiet_hours'] = Variable<bool>(downgradedByQuietHours);
    map['snooze_count'] = Variable<int>(snoozeCount);
    if (!nullToAbsent || snoozedUntil != null) {
      map['snoozed_until'] = Variable<int>(snoozedUntil);
    }
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<int>(syncedAt);
    }
    if (!nullToAbsent || respondedAt != null) {
      map['responded_at'] = Variable<int>(respondedAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LocalDailyRecipientRowTableCompanion toCompanion(bool nullToAbsent) {
    return LocalDailyRecipientRowTableCompanion(
      dailyId: Value(dailyId),
      userId: Value(userId),
      syncStatus: Value(syncStatus),
      downgradedByQuietHours: Value(downgradedByQuietHours),
      snoozeCount: Value(snoozeCount),
      snoozedUntil:
          snoozedUntil == null && nullToAbsent
              ? const Value.absent()
              : Value(snoozedUntil),
      syncedAt:
          syncedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(syncedAt),
      respondedAt:
          respondedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(respondedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalDailyRecipientRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDailyRecipientRow(
      dailyId: serializer.fromJson<String>(json['dailyId']),
      userId: serializer.fromJson<String>(json['userId']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      downgradedByQuietHours: serializer.fromJson<bool>(
        json['downgradedByQuietHours'],
      ),
      snoozeCount: serializer.fromJson<int>(json['snoozeCount']),
      snoozedUntil: serializer.fromJson<int?>(json['snoozedUntil']),
      syncedAt: serializer.fromJson<int?>(json['syncedAt']),
      respondedAt: serializer.fromJson<int?>(json['respondedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dailyId': serializer.toJson<String>(dailyId),
      'userId': serializer.toJson<String>(userId),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'downgradedByQuietHours': serializer.toJson<bool>(downgradedByQuietHours),
      'snoozeCount': serializer.toJson<int>(snoozeCount),
      'snoozedUntil': serializer.toJson<int?>(snoozedUntil),
      'syncedAt': serializer.toJson<int?>(syncedAt),
      'respondedAt': serializer.toJson<int?>(respondedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LocalDailyRecipientRow copyWith({
    String? dailyId,
    String? userId,
    String? syncStatus,
    bool? downgradedByQuietHours,
    int? snoozeCount,
    Value<int?> snoozedUntil = const Value.absent(),
    Value<int?> syncedAt = const Value.absent(),
    Value<int?> respondedAt = const Value.absent(),
    int? updatedAt,
  }) => LocalDailyRecipientRow(
    dailyId: dailyId ?? this.dailyId,
    userId: userId ?? this.userId,
    syncStatus: syncStatus ?? this.syncStatus,
    downgradedByQuietHours:
        downgradedByQuietHours ?? this.downgradedByQuietHours,
    snoozeCount: snoozeCount ?? this.snoozeCount,
    snoozedUntil: snoozedUntil.present ? snoozedUntil.value : this.snoozedUntil,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
    respondedAt: respondedAt.present ? respondedAt.value : this.respondedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalDailyRecipientRow copyWithCompanion(
    LocalDailyRecipientRowTableCompanion data,
  ) {
    return LocalDailyRecipientRow(
      dailyId: data.dailyId.present ? data.dailyId.value : this.dailyId,
      userId: data.userId.present ? data.userId.value : this.userId,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      downgradedByQuietHours:
          data.downgradedByQuietHours.present
              ? data.downgradedByQuietHours.value
              : this.downgradedByQuietHours,
      snoozeCount:
          data.snoozeCount.present ? data.snoozeCount.value : this.snoozeCount,
      snoozedUntil:
          data.snoozedUntil.present
              ? data.snoozedUntil.value
              : this.snoozedUntil,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      respondedAt:
          data.respondedAt.present ? data.respondedAt.value : this.respondedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDailyRecipientRow(')
          ..write('dailyId: $dailyId, ')
          ..write('userId: $userId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('downgradedByQuietHours: $downgradedByQuietHours, ')
          ..write('snoozeCount: $snoozeCount, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('respondedAt: $respondedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    dailyId,
    userId,
    syncStatus,
    downgradedByQuietHours,
    snoozeCount,
    snoozedUntil,
    syncedAt,
    respondedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDailyRecipientRow &&
          other.dailyId == this.dailyId &&
          other.userId == this.userId &&
          other.syncStatus == this.syncStatus &&
          other.downgradedByQuietHours == this.downgradedByQuietHours &&
          other.snoozeCount == this.snoozeCount &&
          other.snoozedUntil == this.snoozedUntil &&
          other.syncedAt == this.syncedAt &&
          other.respondedAt == this.respondedAt &&
          other.updatedAt == this.updatedAt);
}

class LocalDailyRecipientRowTableCompanion
    extends UpdateCompanion<LocalDailyRecipientRow> {
  final Value<String> dailyId;
  final Value<String> userId;
  final Value<String> syncStatus;
  final Value<bool> downgradedByQuietHours;
  final Value<int> snoozeCount;
  final Value<int?> snoozedUntil;
  final Value<int?> syncedAt;
  final Value<int?> respondedAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LocalDailyRecipientRowTableCompanion({
    this.dailyId = const Value.absent(),
    this.userId = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.downgradedByQuietHours = const Value.absent(),
    this.snoozeCount = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.respondedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDailyRecipientRowTableCompanion.insert({
    required String dailyId,
    required String userId,
    this.syncStatus = const Value.absent(),
    this.downgradedByQuietHours = const Value.absent(),
    this.snoozeCount = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.respondedAt = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : dailyId = Value(dailyId),
       userId = Value(userId),
       updatedAt = Value(updatedAt);
  static Insertable<LocalDailyRecipientRow> custom({
    Expression<String>? dailyId,
    Expression<String>? userId,
    Expression<String>? syncStatus,
    Expression<bool>? downgradedByQuietHours,
    Expression<int>? snoozeCount,
    Expression<int>? snoozedUntil,
    Expression<int>? syncedAt,
    Expression<int>? respondedAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dailyId != null) 'daily_id': dailyId,
      if (userId != null) 'user_id': userId,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (downgradedByQuietHours != null)
        'downgraded_by_quiet_hours': downgradedByQuietHours,
      if (snoozeCount != null) 'snooze_count': snoozeCount,
      if (snoozedUntil != null) 'snoozed_until': snoozedUntil,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (respondedAt != null) 'responded_at': respondedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDailyRecipientRowTableCompanion copyWith({
    Value<String>? dailyId,
    Value<String>? userId,
    Value<String>? syncStatus,
    Value<bool>? downgradedByQuietHours,
    Value<int>? snoozeCount,
    Value<int?>? snoozedUntil,
    Value<int?>? syncedAt,
    Value<int?>? respondedAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalDailyRecipientRowTableCompanion(
      dailyId: dailyId ?? this.dailyId,
      userId: userId ?? this.userId,
      syncStatus: syncStatus ?? this.syncStatus,
      downgradedByQuietHours:
          downgradedByQuietHours ?? this.downgradedByQuietHours,
      snoozeCount: snoozeCount ?? this.snoozeCount,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      syncedAt: syncedAt ?? this.syncedAt,
      respondedAt: respondedAt ?? this.respondedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dailyId.present) {
      map['daily_id'] = Variable<String>(dailyId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (downgradedByQuietHours.present) {
      map['downgraded_by_quiet_hours'] = Variable<bool>(
        downgradedByQuietHours.value,
      );
    }
    if (snoozeCount.present) {
      map['snooze_count'] = Variable<int>(snoozeCount.value);
    }
    if (snoozedUntil.present) {
      map['snoozed_until'] = Variable<int>(snoozedUntil.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<int>(syncedAt.value);
    }
    if (respondedAt.present) {
      map['responded_at'] = Variable<int>(respondedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDailyRecipientRowTableCompanion(')
          ..write('dailyId: $dailyId, ')
          ..write('userId: $userId, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('downgradedByQuietHours: $downgradedByQuietHours, ')
          ..write('snoozeCount: $snoozeCount, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('respondedAt: $respondedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDailyQuickRepliesTable extends LocalDailyQuickReplies
    with TableInfo<$LocalDailyQuickRepliesTable, LocalDailyQuickReplyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDailyQuickRepliesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dailyIdMeta = const VerificationMeta(
    'dailyId',
  );
  @override
  late final GeneratedColumn<String> dailyId = GeneratedColumn<String>(
    'daily_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderIdMeta = const VerificationMeta(
    'senderId',
  );
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
    'sender_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idempotencyKey,
    dailyId,
    senderId,
    message,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_daily_quick_replies';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDailyQuickReplyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('daily_id')) {
      context.handle(
        _dailyIdMeta,
        dailyId.isAcceptableOrUnknown(data['daily_id']!, _dailyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dailyIdMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(
        _senderIdMeta,
        senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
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
  LocalDailyQuickReplyRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDailyQuickReplyRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      idempotencyKey:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}idempotency_key'],
          )!,
      dailyId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}daily_id'],
          )!,
      senderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_id'],
      ),
      message:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}message'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $LocalDailyQuickRepliesTable createAlias(String alias) {
    return $LocalDailyQuickRepliesTable(attachedDatabase, alias);
  }
}

class LocalDailyQuickReplyRow extends DataClass
    implements Insertable<LocalDailyQuickReplyRow> {
  final String id;
  final String idempotencyKey;
  final String dailyId;
  final String? senderId;
  final String message;
  final int createdAt;
  const LocalDailyQuickReplyRow({
    required this.id,
    required this.idempotencyKey,
    required this.dailyId,
    this.senderId,
    required this.message,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['daily_id'] = Variable<String>(dailyId);
    if (!nullToAbsent || senderId != null) {
      map['sender_id'] = Variable<String>(senderId);
    }
    map['message'] = Variable<String>(message);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  LocalDailyQuickRepliesCompanion toCompanion(bool nullToAbsent) {
    return LocalDailyQuickRepliesCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      dailyId: Value(dailyId),
      senderId:
          senderId == null && nullToAbsent
              ? const Value.absent()
              : Value(senderId),
      message: Value(message),
      createdAt: Value(createdAt),
    );
  }

  factory LocalDailyQuickReplyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDailyQuickReplyRow(
      id: serializer.fromJson<String>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      dailyId: serializer.fromJson<String>(json['dailyId']),
      senderId: serializer.fromJson<String?>(json['senderId']),
      message: serializer.fromJson<String>(json['message']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'dailyId': serializer.toJson<String>(dailyId),
      'senderId': serializer.toJson<String?>(senderId),
      'message': serializer.toJson<String>(message),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  LocalDailyQuickReplyRow copyWith({
    String? id,
    String? idempotencyKey,
    String? dailyId,
    Value<String?> senderId = const Value.absent(),
    String? message,
    int? createdAt,
  }) => LocalDailyQuickReplyRow(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    dailyId: dailyId ?? this.dailyId,
    senderId: senderId.present ? senderId.value : this.senderId,
    message: message ?? this.message,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalDailyQuickReplyRow copyWithCompanion(
    LocalDailyQuickRepliesCompanion data,
  ) {
    return LocalDailyQuickReplyRow(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey:
          data.idempotencyKey.present
              ? data.idempotencyKey.value
              : this.idempotencyKey,
      dailyId: data.dailyId.present ? data.dailyId.value : this.dailyId,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      message: data.message.present ? data.message.value : this.message,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDailyQuickReplyRow(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('dailyId: $dailyId, ')
          ..write('senderId: $senderId, ')
          ..write('message: $message, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, idempotencyKey, dailyId, senderId, message, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDailyQuickReplyRow &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.dailyId == this.dailyId &&
          other.senderId == this.senderId &&
          other.message == this.message &&
          other.createdAt == this.createdAt);
}

class LocalDailyQuickRepliesCompanion
    extends UpdateCompanion<LocalDailyQuickReplyRow> {
  final Value<String> id;
  final Value<String> idempotencyKey;
  final Value<String> dailyId;
  final Value<String?> senderId;
  final Value<String> message;
  final Value<int> createdAt;
  final Value<int> rowid;
  const LocalDailyQuickRepliesCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.dailyId = const Value.absent(),
    this.senderId = const Value.absent(),
    this.message = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalDailyQuickRepliesCompanion.insert({
    required String id,
    required String idempotencyKey,
    required String dailyId,
    this.senderId = const Value.absent(),
    required String message,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       idempotencyKey = Value(idempotencyKey),
       dailyId = Value(dailyId),
       message = Value(message),
       createdAt = Value(createdAt);
  static Insertable<LocalDailyQuickReplyRow> custom({
    Expression<String>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? dailyId,
    Expression<String>? senderId,
    Expression<String>? message,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (dailyId != null) 'daily_id': dailyId,
      if (senderId != null) 'sender_id': senderId,
      if (message != null) 'message': message,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalDailyQuickRepliesCompanion copyWith({
    Value<String>? id,
    Value<String>? idempotencyKey,
    Value<String>? dailyId,
    Value<String?>? senderId,
    Value<String>? message,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return LocalDailyQuickRepliesCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      dailyId: dailyId ?? this.dailyId,
      senderId: senderId ?? this.senderId,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (dailyId.present) {
      map['daily_id'] = Variable<String>(dailyId.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDailyQuickRepliesCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('dailyId: $dailyId, ')
          ..write('senderId: $senderId, ')
          ..write('message: $message, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueTable extends SyncQueue
    with TableInfo<$SyncQueueTable, SyncQueueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextRetryAtMeta = const VerificationMeta(
    'nextRetryAt',
  );
  @override
  late final GeneratedColumn<int> nextRetryAt = GeneratedColumn<int>(
    'next_retry_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idempotencyKey,
    entityType,
    entityId,
    operation,
    payload,
    createdAt,
    status,
    retryCount,
    nextRetryAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncQueueRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
        _nextRetryAtMeta,
        nextRetryAt.isAcceptableOrUnknown(
          data['next_retry_at']!,
          _nextRetryAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}id'],
          )!,
      idempotencyKey:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}idempotency_key'],
          )!,
      entityType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}entity_type'],
          )!,
      entityId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}entity_id'],
          )!,
      operation:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}operation'],
          )!,
      payload:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}payload'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}created_at'],
          )!,
      status:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}status'],
          )!,
      retryCount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}retry_count'],
          )!,
      nextRetryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_retry_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SyncQueueTable createAlias(String alias) {
    return $SyncQueueTable(attachedDatabase, alias);
  }
}

class SyncQueueRow extends DataClass implements Insertable<SyncQueueRow> {
  final String id;
  final String idempotencyKey;
  final String entityType;
  final String entityId;
  final String operation;
  final String payload;
  final int createdAt;
  final String status;
  final int retryCount;
  final int? nextRetryAt;
  final String? lastError;
  const SyncQueueRow({
    required this.id,
    required this.idempotencyKey,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.createdAt,
    required this.status,
    required this.retryCount,
    this.nextRetryAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<int>(createdAt);
    map['status'] = Variable<String>(status);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || nextRetryAt != null) {
      map['next_retry_at'] = Variable<int>(nextRetryAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SyncQueueCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payload: Value(payload),
      createdAt: Value(createdAt),
      status: Value(status),
      retryCount: Value(retryCount),
      nextRetryAt:
          nextRetryAt == null && nullToAbsent
              ? const Value.absent()
              : Value(nextRetryAt),
      lastError:
          lastError == null && nullToAbsent
              ? const Value.absent()
              : Value(lastError),
    );
  }

  factory SyncQueueRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueRow(
      id: serializer.fromJson<String>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      status: serializer.fromJson<String>(json['status']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      nextRetryAt: serializer.fromJson<int?>(json['nextRetryAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<int>(createdAt),
      'status': serializer.toJson<String>(status),
      'retryCount': serializer.toJson<int>(retryCount),
      'nextRetryAt': serializer.toJson<int?>(nextRetryAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SyncQueueRow copyWith({
    String? id,
    String? idempotencyKey,
    String? entityType,
    String? entityId,
    String? operation,
    String? payload,
    int? createdAt,
    String? status,
    int? retryCount,
    Value<int?> nextRetryAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => SyncQueueRow(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    operation: operation ?? this.operation,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
    status: status ?? this.status,
    retryCount: retryCount ?? this.retryCount,
    nextRetryAt: nextRetryAt.present ? nextRetryAt.value : this.nextRetryAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SyncQueueRow copyWithCompanion(SyncQueueCompanion data) {
    return SyncQueueRow(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey:
          data.idempotencyKey.present
              ? data.idempotencyKey.value
              : this.idempotencyKey,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      status: data.status.present ? data.status.value : this.status,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      nextRetryAt:
          data.nextRetryAt.present ? data.nextRetryAt.value : this.nextRetryAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueRow(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    idempotencyKey,
    entityType,
    entityId,
    operation,
    payload,
    createdAt,
    status,
    retryCount,
    nextRetryAt,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueRow &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.status == this.status &&
          other.retryCount == this.retryCount &&
          other.nextRetryAt == this.nextRetryAt &&
          other.lastError == this.lastError);
}

class SyncQueueCompanion extends UpdateCompanion<SyncQueueRow> {
  final Value<String> id;
  final Value<String> idempotencyKey;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<String> payload;
  final Value<int> createdAt;
  final Value<String> status;
  final Value<int> retryCount;
  final Value<int?> nextRetryAt;
  final Value<String?> lastError;
  final Value<int> rowid;
  const SyncQueueCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncQueueCompanion.insert({
    required String id,
    required String idempotencyKey,
    required String entityType,
    required String entityId,
    required String operation,
    required String payload,
    required int createdAt,
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       idempotencyKey = Value(idempotencyKey),
       entityType = Value(entityType),
       entityId = Value(entityId),
       operation = Value(operation),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<SyncQueueRow> custom({
    Expression<String>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payload,
    Expression<int>? createdAt,
    Expression<String>? status,
    Expression<int>? retryCount,
    Expression<int>? nextRetryAt,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (status != null) 'status': status,
      if (retryCount != null) 'retry_count': retryCount,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncQueueCompanion copyWith({
    Value<String>? id,
    Value<String>? idempotencyKey,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? operation,
    Value<String>? payload,
    Value<int>? createdAt,
    Value<String>? status,
    Value<int>? retryCount,
    Value<int?>? nextRetryAt,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return SyncQueueCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<int>(nextRetryAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalVoiceClipsTable extends LocalVoiceClips
    with TableInfo<$LocalVoiceClipsTable, LocalVoiceClipRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalVoiceClipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dailyIdMeta = const VerificationMeta(
    'dailyId',
  );
  @override
  late final GeneratedColumn<String> dailyId = GeneratedColumn<String>(
    'daily_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remotePathMeta = const VerificationMeta(
    'remotePath',
  );
  @override
  late final GeneratedColumn<String> remotePath = GeneratedColumn<String>(
    'remote_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localFilePathMeta = const VerificationMeta(
    'localFilePath',
  );
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
    'local_file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iosCafPathMeta = const VerificationMeta(
    'iosCafPath',
  );
  @override
  late final GeneratedColumn<String> iosCafPath = GeneratedColumn<String>(
    'ios_caf_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<int> downloadedAt = GeneratedColumn<int>(
    'downloaded_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    dailyId,
    groupId,
    remotePath,
    localFilePath,
    iosCafPath,
    sha256,
    sizeBytes,
    downloadedAt,
    expiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_voice_clips';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalVoiceClipRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('daily_id')) {
      context.handle(
        _dailyIdMeta,
        dailyId.isAcceptableOrUnknown(data['daily_id']!, _dailyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dailyIdMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('remote_path')) {
      context.handle(
        _remotePathMeta,
        remotePath.isAcceptableOrUnknown(data['remote_path']!, _remotePathMeta),
      );
    } else if (isInserting) {
      context.missing(_remotePathMeta);
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
        _localFilePathMeta,
        localFilePath.isAcceptableOrUnknown(
          data['local_file_path']!,
          _localFilePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localFilePathMeta);
    }
    if (data.containsKey('ios_caf_path')) {
      context.handle(
        _iosCafPathMeta,
        iosCafPath.isAcceptableOrUnknown(
          data['ios_caf_path']!,
          _iosCafPathMeta,
        ),
      );
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadedAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dailyId};
  @override
  LocalVoiceClipRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalVoiceClipRow(
      dailyId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}daily_id'],
          )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      ),
      remotePath:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}remote_path'],
          )!,
      localFilePath:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}local_file_path'],
          )!,
      iosCafPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ios_caf_path'],
      ),
      sha256:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}sha256'],
          )!,
      sizeBytes:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}size_bytes'],
          )!,
      downloadedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}downloaded_at'],
          )!,
      expiresAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}expires_at'],
          )!,
    );
  }

  @override
  $LocalVoiceClipsTable createAlias(String alias) {
    return $LocalVoiceClipsTable(attachedDatabase, alias);
  }
}

class LocalVoiceClipRow extends DataClass
    implements Insertable<LocalVoiceClipRow> {
  final String dailyId;
  final String? groupId;
  final String remotePath;
  final String localFilePath;
  final String? iosCafPath;
  final String sha256;
  final int sizeBytes;
  final int downloadedAt;
  final int expiresAt;
  const LocalVoiceClipRow({
    required this.dailyId,
    this.groupId,
    required this.remotePath,
    required this.localFilePath,
    this.iosCafPath,
    required this.sha256,
    required this.sizeBytes,
    required this.downloadedAt,
    required this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['daily_id'] = Variable<String>(dailyId);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<String>(groupId);
    }
    map['remote_path'] = Variable<String>(remotePath);
    map['local_file_path'] = Variable<String>(localFilePath);
    if (!nullToAbsent || iosCafPath != null) {
      map['ios_caf_path'] = Variable<String>(iosCafPath);
    }
    map['sha256'] = Variable<String>(sha256);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['downloaded_at'] = Variable<int>(downloadedAt);
    map['expires_at'] = Variable<int>(expiresAt);
    return map;
  }

  LocalVoiceClipsCompanion toCompanion(bool nullToAbsent) {
    return LocalVoiceClipsCompanion(
      dailyId: Value(dailyId),
      groupId:
          groupId == null && nullToAbsent
              ? const Value.absent()
              : Value(groupId),
      remotePath: Value(remotePath),
      localFilePath: Value(localFilePath),
      iosCafPath:
          iosCafPath == null && nullToAbsent
              ? const Value.absent()
              : Value(iosCafPath),
      sha256: Value(sha256),
      sizeBytes: Value(sizeBytes),
      downloadedAt: Value(downloadedAt),
      expiresAt: Value(expiresAt),
    );
  }

  factory LocalVoiceClipRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalVoiceClipRow(
      dailyId: serializer.fromJson<String>(json['dailyId']),
      groupId: serializer.fromJson<String?>(json['groupId']),
      remotePath: serializer.fromJson<String>(json['remotePath']),
      localFilePath: serializer.fromJson<String>(json['localFilePath']),
      iosCafPath: serializer.fromJson<String?>(json['iosCafPath']),
      sha256: serializer.fromJson<String>(json['sha256']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      downloadedAt: serializer.fromJson<int>(json['downloadedAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dailyId': serializer.toJson<String>(dailyId),
      'groupId': serializer.toJson<String?>(groupId),
      'remotePath': serializer.toJson<String>(remotePath),
      'localFilePath': serializer.toJson<String>(localFilePath),
      'iosCafPath': serializer.toJson<String?>(iosCafPath),
      'sha256': serializer.toJson<String>(sha256),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'downloadedAt': serializer.toJson<int>(downloadedAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
    };
  }

  LocalVoiceClipRow copyWith({
    String? dailyId,
    Value<String?> groupId = const Value.absent(),
    String? remotePath,
    String? localFilePath,
    Value<String?> iosCafPath = const Value.absent(),
    String? sha256,
    int? sizeBytes,
    int? downloadedAt,
    int? expiresAt,
  }) => LocalVoiceClipRow(
    dailyId: dailyId ?? this.dailyId,
    groupId: groupId.present ? groupId.value : this.groupId,
    remotePath: remotePath ?? this.remotePath,
    localFilePath: localFilePath ?? this.localFilePath,
    iosCafPath: iosCafPath.present ? iosCafPath.value : this.iosCafPath,
    sha256: sha256 ?? this.sha256,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    downloadedAt: downloadedAt ?? this.downloadedAt,
    expiresAt: expiresAt ?? this.expiresAt,
  );
  LocalVoiceClipRow copyWithCompanion(LocalVoiceClipsCompanion data) {
    return LocalVoiceClipRow(
      dailyId: data.dailyId.present ? data.dailyId.value : this.dailyId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      remotePath:
          data.remotePath.present ? data.remotePath.value : this.remotePath,
      localFilePath:
          data.localFilePath.present
              ? data.localFilePath.value
              : this.localFilePath,
      iosCafPath:
          data.iosCafPath.present ? data.iosCafPath.value : this.iosCafPath,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      downloadedAt:
          data.downloadedAt.present
              ? data.downloadedAt.value
              : this.downloadedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalVoiceClipRow(')
          ..write('dailyId: $dailyId, ')
          ..write('groupId: $groupId, ')
          ..write('remotePath: $remotePath, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('iosCafPath: $iosCafPath, ')
          ..write('sha256: $sha256, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    dailyId,
    groupId,
    remotePath,
    localFilePath,
    iosCafPath,
    sha256,
    sizeBytes,
    downloadedAt,
    expiresAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalVoiceClipRow &&
          other.dailyId == this.dailyId &&
          other.groupId == this.groupId &&
          other.remotePath == this.remotePath &&
          other.localFilePath == this.localFilePath &&
          other.iosCafPath == this.iosCafPath &&
          other.sha256 == this.sha256 &&
          other.sizeBytes == this.sizeBytes &&
          other.downloadedAt == this.downloadedAt &&
          other.expiresAt == this.expiresAt);
}

class LocalVoiceClipsCompanion extends UpdateCompanion<LocalVoiceClipRow> {
  final Value<String> dailyId;
  final Value<String?> groupId;
  final Value<String> remotePath;
  final Value<String> localFilePath;
  final Value<String?> iosCafPath;
  final Value<String> sha256;
  final Value<int> sizeBytes;
  final Value<int> downloadedAt;
  final Value<int> expiresAt;
  final Value<int> rowid;
  const LocalVoiceClipsCompanion({
    this.dailyId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.remotePath = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.iosCafPath = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalVoiceClipsCompanion.insert({
    required String dailyId,
    this.groupId = const Value.absent(),
    required String remotePath,
    required String localFilePath,
    this.iosCafPath = const Value.absent(),
    required String sha256,
    required int sizeBytes,
    required int downloadedAt,
    required int expiresAt,
    this.rowid = const Value.absent(),
  }) : dailyId = Value(dailyId),
       remotePath = Value(remotePath),
       localFilePath = Value(localFilePath),
       sha256 = Value(sha256),
       sizeBytes = Value(sizeBytes),
       downloadedAt = Value(downloadedAt),
       expiresAt = Value(expiresAt);
  static Insertable<LocalVoiceClipRow> custom({
    Expression<String>? dailyId,
    Expression<String>? groupId,
    Expression<String>? remotePath,
    Expression<String>? localFilePath,
    Expression<String>? iosCafPath,
    Expression<String>? sha256,
    Expression<int>? sizeBytes,
    Expression<int>? downloadedAt,
    Expression<int>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dailyId != null) 'daily_id': dailyId,
      if (groupId != null) 'group_id': groupId,
      if (remotePath != null) 'remote_path': remotePath,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (iosCafPath != null) 'ios_caf_path': iosCafPath,
      if (sha256 != null) 'sha256': sha256,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalVoiceClipsCompanion copyWith({
    Value<String>? dailyId,
    Value<String?>? groupId,
    Value<String>? remotePath,
    Value<String>? localFilePath,
    Value<String?>? iosCafPath,
    Value<String>? sha256,
    Value<int>? sizeBytes,
    Value<int>? downloadedAt,
    Value<int>? expiresAt,
    Value<int>? rowid,
  }) {
    return LocalVoiceClipsCompanion(
      dailyId: dailyId ?? this.dailyId,
      groupId: groupId ?? this.groupId,
      remotePath: remotePath ?? this.remotePath,
      localFilePath: localFilePath ?? this.localFilePath,
      iosCafPath: iosCafPath ?? this.iosCafPath,
      sha256: sha256 ?? this.sha256,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dailyId.present) {
      map['daily_id'] = Variable<String>(dailyId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (remotePath.present) {
      map['remote_path'] = Variable<String>(remotePath.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (iosCafPath.present) {
      map['ios_caf_path'] = Variable<String>(iosCafPath.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<int>(downloadedAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalVoiceClipsCompanion(')
          ..write('dailyId: $dailyId, ')
          ..write('groupId: $groupId, ')
          ..write('remotePath: $remotePath, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('iosCafPath: $iosCafPath, ')
          ..write('sha256: $sha256, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalScheduledAlarmsTable extends LocalScheduledAlarms
    with TableInfo<$LocalScheduledAlarmsTable, LocalScheduledAlarmRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalScheduledAlarmsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dailyIdMeta = const VerificationMeta(
    'dailyId',
  );
  @override
  late final GeneratedColumn<String> dailyId = GeneratedColumn<String>(
    'daily_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nativeAlarmIdMeta = const VerificationMeta(
    'nativeAlarmId',
  );
  @override
  late final GeneratedColumn<int> nativeAlarmId = GeneratedColumn<int>(
    'native_alarm_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<int> scheduledAt = GeneratedColumn<int>(
    'scheduled_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alarmEngineMeta = const VerificationMeta(
    'alarmEngine',
  );
  @override
  late final GeneratedColumn<String> alarmEngine = GeneratedColumn<String>(
    'alarm_engine',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snoozeCountMeta = const VerificationMeta(
    'snoozeCount',
  );
  @override
  late final GeneratedColumn<int> snoozeCount = GeneratedColumn<int>(
    'snooze_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    dailyId,
    groupId,
    nativeAlarmId,
    scheduledAt,
    alarmEngine,
    snoozeCount,
    status,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_scheduled_alarms';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalScheduledAlarmRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('daily_id')) {
      context.handle(
        _dailyIdMeta,
        dailyId.isAcceptableOrUnknown(data['daily_id']!, _dailyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dailyIdMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('native_alarm_id')) {
      context.handle(
        _nativeAlarmIdMeta,
        nativeAlarmId.isAcceptableOrUnknown(
          data['native_alarm_id']!,
          _nativeAlarmIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nativeAlarmIdMeta);
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledAtMeta);
    }
    if (data.containsKey('alarm_engine')) {
      context.handle(
        _alarmEngineMeta,
        alarmEngine.isAcceptableOrUnknown(
          data['alarm_engine']!,
          _alarmEngineMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_alarmEngineMeta);
    }
    if (data.containsKey('snooze_count')) {
      context.handle(
        _snoozeCountMeta,
        snoozeCount.isAcceptableOrUnknown(
          data['snooze_count']!,
          _snoozeCountMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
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
  Set<GeneratedColumn> get $primaryKey => {dailyId};
  @override
  LocalScheduledAlarmRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalScheduledAlarmRow(
      dailyId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}daily_id'],
          )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      ),
      nativeAlarmId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}native_alarm_id'],
          )!,
      scheduledAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}scheduled_at'],
          )!,
      alarmEngine:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}alarm_engine'],
          )!,
      snoozeCount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}snooze_count'],
          )!,
      status:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}status'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $LocalScheduledAlarmsTable createAlias(String alias) {
    return $LocalScheduledAlarmsTable(attachedDatabase, alias);
  }
}

class LocalScheduledAlarmRow extends DataClass
    implements Insertable<LocalScheduledAlarmRow> {
  final String dailyId;
  final String? groupId;
  final int nativeAlarmId;
  final int scheduledAt;
  final String alarmEngine;
  final int snoozeCount;
  final String status;
  final int updatedAt;
  const LocalScheduledAlarmRow({
    required this.dailyId,
    this.groupId,
    required this.nativeAlarmId,
    required this.scheduledAt,
    required this.alarmEngine,
    required this.snoozeCount,
    required this.status,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['daily_id'] = Variable<String>(dailyId);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<String>(groupId);
    }
    map['native_alarm_id'] = Variable<int>(nativeAlarmId);
    map['scheduled_at'] = Variable<int>(scheduledAt);
    map['alarm_engine'] = Variable<String>(alarmEngine);
    map['snooze_count'] = Variable<int>(snoozeCount);
    map['status'] = Variable<String>(status);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  LocalScheduledAlarmsCompanion toCompanion(bool nullToAbsent) {
    return LocalScheduledAlarmsCompanion(
      dailyId: Value(dailyId),
      groupId:
          groupId == null && nullToAbsent
              ? const Value.absent()
              : Value(groupId),
      nativeAlarmId: Value(nativeAlarmId),
      scheduledAt: Value(scheduledAt),
      alarmEngine: Value(alarmEngine),
      snoozeCount: Value(snoozeCount),
      status: Value(status),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalScheduledAlarmRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalScheduledAlarmRow(
      dailyId: serializer.fromJson<String>(json['dailyId']),
      groupId: serializer.fromJson<String?>(json['groupId']),
      nativeAlarmId: serializer.fromJson<int>(json['nativeAlarmId']),
      scheduledAt: serializer.fromJson<int>(json['scheduledAt']),
      alarmEngine: serializer.fromJson<String>(json['alarmEngine']),
      snoozeCount: serializer.fromJson<int>(json['snoozeCount']),
      status: serializer.fromJson<String>(json['status']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dailyId': serializer.toJson<String>(dailyId),
      'groupId': serializer.toJson<String?>(groupId),
      'nativeAlarmId': serializer.toJson<int>(nativeAlarmId),
      'scheduledAt': serializer.toJson<int>(scheduledAt),
      'alarmEngine': serializer.toJson<String>(alarmEngine),
      'snoozeCount': serializer.toJson<int>(snoozeCount),
      'status': serializer.toJson<String>(status),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  LocalScheduledAlarmRow copyWith({
    String? dailyId,
    Value<String?> groupId = const Value.absent(),
    int? nativeAlarmId,
    int? scheduledAt,
    String? alarmEngine,
    int? snoozeCount,
    String? status,
    int? updatedAt,
  }) => LocalScheduledAlarmRow(
    dailyId: dailyId ?? this.dailyId,
    groupId: groupId.present ? groupId.value : this.groupId,
    nativeAlarmId: nativeAlarmId ?? this.nativeAlarmId,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    alarmEngine: alarmEngine ?? this.alarmEngine,
    snoozeCount: snoozeCount ?? this.snoozeCount,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalScheduledAlarmRow copyWithCompanion(LocalScheduledAlarmsCompanion data) {
    return LocalScheduledAlarmRow(
      dailyId: data.dailyId.present ? data.dailyId.value : this.dailyId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      nativeAlarmId:
          data.nativeAlarmId.present
              ? data.nativeAlarmId.value
              : this.nativeAlarmId,
      scheduledAt:
          data.scheduledAt.present ? data.scheduledAt.value : this.scheduledAt,
      alarmEngine:
          data.alarmEngine.present ? data.alarmEngine.value : this.alarmEngine,
      snoozeCount:
          data.snoozeCount.present ? data.snoozeCount.value : this.snoozeCount,
      status: data.status.present ? data.status.value : this.status,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalScheduledAlarmRow(')
          ..write('dailyId: $dailyId, ')
          ..write('groupId: $groupId, ')
          ..write('nativeAlarmId: $nativeAlarmId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('alarmEngine: $alarmEngine, ')
          ..write('snoozeCount: $snoozeCount, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    dailyId,
    groupId,
    nativeAlarmId,
    scheduledAt,
    alarmEngine,
    snoozeCount,
    status,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalScheduledAlarmRow &&
          other.dailyId == this.dailyId &&
          other.groupId == this.groupId &&
          other.nativeAlarmId == this.nativeAlarmId &&
          other.scheduledAt == this.scheduledAt &&
          other.alarmEngine == this.alarmEngine &&
          other.snoozeCount == this.snoozeCount &&
          other.status == this.status &&
          other.updatedAt == this.updatedAt);
}

class LocalScheduledAlarmsCompanion
    extends UpdateCompanion<LocalScheduledAlarmRow> {
  final Value<String> dailyId;
  final Value<String?> groupId;
  final Value<int> nativeAlarmId;
  final Value<int> scheduledAt;
  final Value<String> alarmEngine;
  final Value<int> snoozeCount;
  final Value<String> status;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const LocalScheduledAlarmsCompanion({
    this.dailyId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.nativeAlarmId = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.alarmEngine = const Value.absent(),
    this.snoozeCount = const Value.absent(),
    this.status = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalScheduledAlarmsCompanion.insert({
    required String dailyId,
    this.groupId = const Value.absent(),
    required int nativeAlarmId,
    required int scheduledAt,
    required String alarmEngine,
    this.snoozeCount = const Value.absent(),
    required String status,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : dailyId = Value(dailyId),
       nativeAlarmId = Value(nativeAlarmId),
       scheduledAt = Value(scheduledAt),
       alarmEngine = Value(alarmEngine),
       status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<LocalScheduledAlarmRow> custom({
    Expression<String>? dailyId,
    Expression<String>? groupId,
    Expression<int>? nativeAlarmId,
    Expression<int>? scheduledAt,
    Expression<String>? alarmEngine,
    Expression<int>? snoozeCount,
    Expression<String>? status,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dailyId != null) 'daily_id': dailyId,
      if (groupId != null) 'group_id': groupId,
      if (nativeAlarmId != null) 'native_alarm_id': nativeAlarmId,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (alarmEngine != null) 'alarm_engine': alarmEngine,
      if (snoozeCount != null) 'snooze_count': snoozeCount,
      if (status != null) 'status': status,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalScheduledAlarmsCompanion copyWith({
    Value<String>? dailyId,
    Value<String?>? groupId,
    Value<int>? nativeAlarmId,
    Value<int>? scheduledAt,
    Value<String>? alarmEngine,
    Value<int>? snoozeCount,
    Value<String>? status,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalScheduledAlarmsCompanion(
      dailyId: dailyId ?? this.dailyId,
      groupId: groupId ?? this.groupId,
      nativeAlarmId: nativeAlarmId ?? this.nativeAlarmId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      alarmEngine: alarmEngine ?? this.alarmEngine,
      snoozeCount: snoozeCount ?? this.snoozeCount,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dailyId.present) {
      map['daily_id'] = Variable<String>(dailyId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (nativeAlarmId.present) {
      map['native_alarm_id'] = Variable<int>(nativeAlarmId.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<int>(scheduledAt.value);
    }
    if (alarmEngine.present) {
      map['alarm_engine'] = Variable<String>(alarmEngine.value);
    }
    if (snoozeCount.present) {
      map['snooze_count'] = Variable<int>(snoozeCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalScheduledAlarmsCompanion(')
          ..write('dailyId: $dailyId, ')
          ..write('groupId: $groupId, ')
          ..write('nativeAlarmId: $nativeAlarmId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('alarmEngine: $alarmEngine, ')
          ..write('snoozeCount: $snoozeCount, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalUsersTable localUsers = $LocalUsersTable(this);
  late final $LocalGroupsTable localGroups = $LocalGroupsTable(this);
  late final $LocalGroupMembersTable localGroupMembers =
      $LocalGroupMembersTable(this);
  late final $LocalMemberAlarmPermissionsTable localMemberAlarmPermissions =
      $LocalMemberAlarmPermissionsTable(this);
  late final $LocalDailiesTable localDailies = $LocalDailiesTable(this);
  late final $LocalDailyChecklistItemsTable localDailyChecklistItems =
      $LocalDailyChecklistItemsTable(this);
  late final $LocalDailyRecipientRowTableTable localDailyRecipientRowTable =
      $LocalDailyRecipientRowTableTable(this);
  late final $LocalDailyQuickRepliesTable localDailyQuickReplies =
      $LocalDailyQuickRepliesTable(this);
  late final $SyncQueueTable syncQueue = $SyncQueueTable(this);
  late final $LocalVoiceClipsTable localVoiceClips = $LocalVoiceClipsTable(
    this,
  );
  late final $LocalScheduledAlarmsTable localScheduledAlarms =
      $LocalScheduledAlarmsTable(this);
  late final DailiesDao dailiesDao = DailiesDao(this as AppDatabase);
  late final SyncQueueDao syncQueueDao = SyncQueueDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localUsers,
    localGroups,
    localGroupMembers,
    localMemberAlarmPermissions,
    localDailies,
    localDailyChecklistItems,
    localDailyRecipientRowTable,
    localDailyQuickReplies,
    syncQueue,
    localVoiceClips,
    localScheduledAlarms,
  ];
}

typedef $$LocalUsersTableCreateCompanionBuilder =
    LocalUsersCompanion Function({
      required String id,
      required String displayName,
      Value<String?> avatarUrl,
      Value<String> batteryMode,
      Value<String> timezone,
      Value<String?> quietHoursStart,
      Value<String?> quietHoursEnd,
      Value<String?> activeDeviceId,
      Value<String?> activeDeviceName,
      Value<String?> fcmToken,
      Value<String?> platform,
      Value<int?> osMajorVersion,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$LocalUsersTableUpdateCompanionBuilder =
    LocalUsersCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<String?> avatarUrl,
      Value<String> batteryMode,
      Value<String> timezone,
      Value<String?> quietHoursStart,
      Value<String?> quietHoursEnd,
      Value<String?> activeDeviceId,
      Value<String?> activeDeviceName,
      Value<String?> fcmToken,
      Value<String?> platform,
      Value<int?> osMajorVersion,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$LocalUsersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalUsersTable> {
  $$LocalUsersTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batteryMode => $composableBuilder(
    column: $table.batteryMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quietHoursStart => $composableBuilder(
    column: $table.quietHoursStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quietHoursEnd => $composableBuilder(
    column: $table.quietHoursEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeDeviceId => $composableBuilder(
    column: $table.activeDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeDeviceName => $composableBuilder(
    column: $table.activeDeviceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fcmToken => $composableBuilder(
    column: $table.fcmToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get osMajorVersion => $composableBuilder(
    column: $table.osMajorVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalUsersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalUsersTable> {
  $$LocalUsersTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batteryMode => $composableBuilder(
    column: $table.batteryMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quietHoursStart => $composableBuilder(
    column: $table.quietHoursStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quietHoursEnd => $composableBuilder(
    column: $table.quietHoursEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeDeviceId => $composableBuilder(
    column: $table.activeDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeDeviceName => $composableBuilder(
    column: $table.activeDeviceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fcmToken => $composableBuilder(
    column: $table.fcmToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get osMajorVersion => $composableBuilder(
    column: $table.osMajorVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalUsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalUsersTable> {
  $$LocalUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<String> get batteryMode => $composableBuilder(
    column: $table.batteryMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get quietHoursStart => $composableBuilder(
    column: $table.quietHoursStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quietHoursEnd => $composableBuilder(
    column: $table.quietHoursEnd,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeDeviceId => $composableBuilder(
    column: $table.activeDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeDeviceName => $composableBuilder(
    column: $table.activeDeviceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fcmToken =>
      $composableBuilder(column: $table.fcmToken, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<int> get osMajorVersion => $composableBuilder(
    column: $table.osMajorVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalUsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalUsersTable,
          LocalUserRow,
          $$LocalUsersTableFilterComposer,
          $$LocalUsersTableOrderingComposer,
          $$LocalUsersTableAnnotationComposer,
          $$LocalUsersTableCreateCompanionBuilder,
          $$LocalUsersTableUpdateCompanionBuilder,
          (
            LocalUserRow,
            BaseReferences<_$AppDatabase, $LocalUsersTable, LocalUserRow>,
          ),
          LocalUserRow,
          PrefetchHooks Function()
        > {
  $$LocalUsersTableTableManager(_$AppDatabase db, $LocalUsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LocalUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$LocalUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$LocalUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String> batteryMode = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String?> quietHoursStart = const Value.absent(),
                Value<String?> quietHoursEnd = const Value.absent(),
                Value<String?> activeDeviceId = const Value.absent(),
                Value<String?> activeDeviceName = const Value.absent(),
                Value<String?> fcmToken = const Value.absent(),
                Value<String?> platform = const Value.absent(),
                Value<int?> osMajorVersion = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalUsersCompanion(
                id: id,
                displayName: displayName,
                avatarUrl: avatarUrl,
                batteryMode: batteryMode,
                timezone: timezone,
                quietHoursStart: quietHoursStart,
                quietHoursEnd: quietHoursEnd,
                activeDeviceId: activeDeviceId,
                activeDeviceName: activeDeviceName,
                fcmToken: fcmToken,
                platform: platform,
                osMajorVersion: osMajorVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                Value<String?> avatarUrl = const Value.absent(),
                Value<String> batteryMode = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String?> quietHoursStart = const Value.absent(),
                Value<String?> quietHoursEnd = const Value.absent(),
                Value<String?> activeDeviceId = const Value.absent(),
                Value<String?> activeDeviceName = const Value.absent(),
                Value<String?> fcmToken = const Value.absent(),
                Value<String?> platform = const Value.absent(),
                Value<int?> osMajorVersion = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalUsersCompanion.insert(
                id: id,
                displayName: displayName,
                avatarUrl: avatarUrl,
                batteryMode: batteryMode,
                timezone: timezone,
                quietHoursStart: quietHoursStart,
                quietHoursEnd: quietHoursEnd,
                activeDeviceId: activeDeviceId,
                activeDeviceName: activeDeviceName,
                fcmToken: fcmToken,
                platform: platform,
                osMajorVersion: osMajorVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalUsersTable,
      LocalUserRow,
      $$LocalUsersTableFilterComposer,
      $$LocalUsersTableOrderingComposer,
      $$LocalUsersTableAnnotationComposer,
      $$LocalUsersTableCreateCompanionBuilder,
      $$LocalUsersTableUpdateCompanionBuilder,
      (
        LocalUserRow,
        BaseReferences<_$AppDatabase, $LocalUsersTable, LocalUserRow>,
      ),
      LocalUserRow,
      PrefetchHooks Function()
    >;
typedef $$LocalGroupsTableCreateCompanionBuilder =
    LocalGroupsCompanion Function({
      required String id,
      required String name,
      required String inviteCode,
      Value<String?> createdBy,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$LocalGroupsTableUpdateCompanionBuilder =
    LocalGroupsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> inviteCode,
      Value<String?> createdBy,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$LocalGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalGroupsTable> {
  $$LocalGroupsTableFilterComposer({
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

  ColumnFilters<String> get inviteCode => $composableBuilder(
    column: $table.inviteCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalGroupsTable> {
  $$LocalGroupsTableOrderingComposer({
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

  ColumnOrderings<String> get inviteCode => $composableBuilder(
    column: $table.inviteCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalGroupsTable> {
  $$LocalGroupsTableAnnotationComposer({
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

  GeneratedColumn<String> get inviteCode => $composableBuilder(
    column: $table.inviteCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalGroupsTable,
          LocalGroupRow,
          $$LocalGroupsTableFilterComposer,
          $$LocalGroupsTableOrderingComposer,
          $$LocalGroupsTableAnnotationComposer,
          $$LocalGroupsTableCreateCompanionBuilder,
          $$LocalGroupsTableUpdateCompanionBuilder,
          (
            LocalGroupRow,
            BaseReferences<_$AppDatabase, $LocalGroupsTable, LocalGroupRow>,
          ),
          LocalGroupRow,
          PrefetchHooks Function()
        > {
  $$LocalGroupsTableTableManager(_$AppDatabase db, $LocalGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LocalGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$LocalGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$LocalGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> inviteCode = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGroupsCompanion(
                id: id,
                name: name,
                inviteCode: inviteCode,
                createdBy: createdBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String inviteCode,
                Value<String?> createdBy = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalGroupsCompanion.insert(
                id: id,
                name: name,
                inviteCode: inviteCode,
                createdBy: createdBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalGroupsTable,
      LocalGroupRow,
      $$LocalGroupsTableFilterComposer,
      $$LocalGroupsTableOrderingComposer,
      $$LocalGroupsTableAnnotationComposer,
      $$LocalGroupsTableCreateCompanionBuilder,
      $$LocalGroupsTableUpdateCompanionBuilder,
      (
        LocalGroupRow,
        BaseReferences<_$AppDatabase, $LocalGroupsTable, LocalGroupRow>,
      ),
      LocalGroupRow,
      PrefetchHooks Function()
    >;
typedef $$LocalGroupMembersTableCreateCompanionBuilder =
    LocalGroupMembersCompanion Function({
      required String groupId,
      required String userId,
      Value<String> role,
      required int joinedAt,
      Value<int> rowid,
    });
typedef $$LocalGroupMembersTableUpdateCompanionBuilder =
    LocalGroupMembersCompanion Function({
      Value<String> groupId,
      Value<String> userId,
      Value<String> role,
      Value<int> joinedAt,
      Value<int> rowid,
    });

class $$LocalGroupMembersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalGroupMembersTable> {
  $$LocalGroupMembersTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalGroupMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalGroupMembersTable> {
  $$LocalGroupMembersTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalGroupMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalGroupMembersTable> {
  $$LocalGroupMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);
}

class $$LocalGroupMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalGroupMembersTable,
          LocalGroupMemberRow,
          $$LocalGroupMembersTableFilterComposer,
          $$LocalGroupMembersTableOrderingComposer,
          $$LocalGroupMembersTableAnnotationComposer,
          $$LocalGroupMembersTableCreateCompanionBuilder,
          $$LocalGroupMembersTableUpdateCompanionBuilder,
          (
            LocalGroupMemberRow,
            BaseReferences<
              _$AppDatabase,
              $LocalGroupMembersTable,
              LocalGroupMemberRow
            >,
          ),
          LocalGroupMemberRow,
          PrefetchHooks Function()
        > {
  $$LocalGroupMembersTableTableManager(
    _$AppDatabase db,
    $LocalGroupMembersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LocalGroupMembersTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$LocalGroupMembersTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$LocalGroupMembersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> groupId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> joinedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalGroupMembersCompanion(
                groupId: groupId,
                userId: userId,
                role: role,
                joinedAt: joinedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String groupId,
                required String userId,
                Value<String> role = const Value.absent(),
                required int joinedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalGroupMembersCompanion.insert(
                groupId: groupId,
                userId: userId,
                role: role,
                joinedAt: joinedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalGroupMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalGroupMembersTable,
      LocalGroupMemberRow,
      $$LocalGroupMembersTableFilterComposer,
      $$LocalGroupMembersTableOrderingComposer,
      $$LocalGroupMembersTableAnnotationComposer,
      $$LocalGroupMembersTableCreateCompanionBuilder,
      $$LocalGroupMembersTableUpdateCompanionBuilder,
      (
        LocalGroupMemberRow,
        BaseReferences<
          _$AppDatabase,
          $LocalGroupMembersTable,
          LocalGroupMemberRow
        >,
      ),
      LocalGroupMemberRow,
      PrefetchHooks Function()
    >;
typedef $$LocalMemberAlarmPermissionsTableCreateCompanionBuilder =
    LocalMemberAlarmPermissionsCompanion Function({
      required String groupId,
      required String senderId,
      required String recipientId,
      Value<bool> allowDirectAlarms,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$LocalMemberAlarmPermissionsTableUpdateCompanionBuilder =
    LocalMemberAlarmPermissionsCompanion Function({
      Value<String> groupId,
      Value<String> senderId,
      Value<String> recipientId,
      Value<bool> allowDirectAlarms,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$LocalMemberAlarmPermissionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMemberAlarmPermissionsTable> {
  $$LocalMemberAlarmPermissionsTableFilterComposer({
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

  ColumnFilters<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowDirectAlarms => $composableBuilder(
    column: $table.allowDirectAlarms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMemberAlarmPermissionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMemberAlarmPermissionsTable> {
  $$LocalMemberAlarmPermissionsTableOrderingComposer({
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

  ColumnOrderings<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowDirectAlarms => $composableBuilder(
    column: $table.allowDirectAlarms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMemberAlarmPermissionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMemberAlarmPermissionsTable> {
  $$LocalMemberAlarmPermissionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get allowDirectAlarms => $composableBuilder(
    column: $table.allowDirectAlarms,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalMemberAlarmPermissionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMemberAlarmPermissionsTable,
          LocalMemberAlarmPermissionRow,
          $$LocalMemberAlarmPermissionsTableFilterComposer,
          $$LocalMemberAlarmPermissionsTableOrderingComposer,
          $$LocalMemberAlarmPermissionsTableAnnotationComposer,
          $$LocalMemberAlarmPermissionsTableCreateCompanionBuilder,
          $$LocalMemberAlarmPermissionsTableUpdateCompanionBuilder,
          (
            LocalMemberAlarmPermissionRow,
            BaseReferences<
              _$AppDatabase,
              $LocalMemberAlarmPermissionsTable,
              LocalMemberAlarmPermissionRow
            >,
          ),
          LocalMemberAlarmPermissionRow,
          PrefetchHooks Function()
        > {
  $$LocalMemberAlarmPermissionsTableTableManager(
    _$AppDatabase db,
    $LocalMemberAlarmPermissionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LocalMemberAlarmPermissionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$LocalMemberAlarmPermissionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$LocalMemberAlarmPermissionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> groupId = const Value.absent(),
                Value<String> senderId = const Value.absent(),
                Value<String> recipientId = const Value.absent(),
                Value<bool> allowDirectAlarms = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMemberAlarmPermissionsCompanion(
                groupId: groupId,
                senderId: senderId,
                recipientId: recipientId,
                allowDirectAlarms: allowDirectAlarms,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String groupId,
                required String senderId,
                required String recipientId,
                Value<bool> allowDirectAlarms = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalMemberAlarmPermissionsCompanion.insert(
                groupId: groupId,
                senderId: senderId,
                recipientId: recipientId,
                allowDirectAlarms: allowDirectAlarms,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMemberAlarmPermissionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMemberAlarmPermissionsTable,
      LocalMemberAlarmPermissionRow,
      $$LocalMemberAlarmPermissionsTableFilterComposer,
      $$LocalMemberAlarmPermissionsTableOrderingComposer,
      $$LocalMemberAlarmPermissionsTableAnnotationComposer,
      $$LocalMemberAlarmPermissionsTableCreateCompanionBuilder,
      $$LocalMemberAlarmPermissionsTableUpdateCompanionBuilder,
      (
        LocalMemberAlarmPermissionRow,
        BaseReferences<
          _$AppDatabase,
          $LocalMemberAlarmPermissionsTable,
          LocalMemberAlarmPermissionRow
        >,
      ),
      LocalMemberAlarmPermissionRow,
      PrefetchHooks Function()
    >;
typedef $$LocalDailiesTableCreateCompanionBuilder =
    LocalDailiesCompanion Function({
      required String id,
      required String idempotencyKey,
      Value<String?> groupId,
      Value<String?> createdBy,
      Value<bool> createdByDeleted,
      required String title,
      required int scheduledAt,
      Value<String> alarmType,
      Value<String?> voiceClipPath,
      Value<int?> voiceClipDurationMs,
      Value<String?> noteText,
      Value<String?> fallbackNoteText,
      Value<bool> isEssential,
      Value<int?> deletedAt,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$LocalDailiesTableUpdateCompanionBuilder =
    LocalDailiesCompanion Function({
      Value<String> id,
      Value<String> idempotencyKey,
      Value<String?> groupId,
      Value<String?> createdBy,
      Value<bool> createdByDeleted,
      Value<String> title,
      Value<int> scheduledAt,
      Value<String> alarmType,
      Value<String?> voiceClipPath,
      Value<int?> voiceClipDurationMs,
      Value<String?> noteText,
      Value<String?> fallbackNoteText,
      Value<bool> isEssential,
      Value<int?> deletedAt,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$LocalDailiesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalDailiesTable> {
  $$LocalDailiesTableFilterComposer({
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

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get createdByDeleted => $composableBuilder(
    column: $table.createdByDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alarmType => $composableBuilder(
    column: $table.alarmType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voiceClipPath => $composableBuilder(
    column: $table.voiceClipPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get voiceClipDurationMs => $composableBuilder(
    column: $table.voiceClipDurationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noteText => $composableBuilder(
    column: $table.noteText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fallbackNoteText => $composableBuilder(
    column: $table.fallbackNoteText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEssential => $composableBuilder(
    column: $table.isEssential,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDailiesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalDailiesTable> {
  $$LocalDailiesTableOrderingComposer({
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

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get createdByDeleted => $composableBuilder(
    column: $table.createdByDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alarmType => $composableBuilder(
    column: $table.alarmType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceClipPath => $composableBuilder(
    column: $table.voiceClipPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get voiceClipDurationMs => $composableBuilder(
    column: $table.voiceClipDurationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noteText => $composableBuilder(
    column: $table.noteText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fallbackNoteText => $composableBuilder(
    column: $table.fallbackNoteText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEssential => $composableBuilder(
    column: $table.isEssential,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDailiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalDailiesTable> {
  $$LocalDailiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<bool> get createdByDeleted => $composableBuilder(
    column: $table.createdByDeleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alarmType =>
      $composableBuilder(column: $table.alarmType, builder: (column) => column);

  GeneratedColumn<String> get voiceClipPath => $composableBuilder(
    column: $table.voiceClipPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get voiceClipDurationMs => $composableBuilder(
    column: $table.voiceClipDurationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get noteText =>
      $composableBuilder(column: $table.noteText, builder: (column) => column);

  GeneratedColumn<String> get fallbackNoteText => $composableBuilder(
    column: $table.fallbackNoteText,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEssential => $composableBuilder(
    column: $table.isEssential,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalDailiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalDailiesTable,
          LocalDailyRow,
          $$LocalDailiesTableFilterComposer,
          $$LocalDailiesTableOrderingComposer,
          $$LocalDailiesTableAnnotationComposer,
          $$LocalDailiesTableCreateCompanionBuilder,
          $$LocalDailiesTableUpdateCompanionBuilder,
          (
            LocalDailyRow,
            BaseReferences<_$AppDatabase, $LocalDailiesTable, LocalDailyRow>,
          ),
          LocalDailyRow,
          PrefetchHooks Function()
        > {
  $$LocalDailiesTableTableManager(_$AppDatabase db, $LocalDailiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LocalDailiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$LocalDailiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$LocalDailiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String?> groupId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<bool> createdByDeleted = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> scheduledAt = const Value.absent(),
                Value<String> alarmType = const Value.absent(),
                Value<String?> voiceClipPath = const Value.absent(),
                Value<int?> voiceClipDurationMs = const Value.absent(),
                Value<String?> noteText = const Value.absent(),
                Value<String?> fallbackNoteText = const Value.absent(),
                Value<bool> isEssential = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDailiesCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                groupId: groupId,
                createdBy: createdBy,
                createdByDeleted: createdByDeleted,
                title: title,
                scheduledAt: scheduledAt,
                alarmType: alarmType,
                voiceClipPath: voiceClipPath,
                voiceClipDurationMs: voiceClipDurationMs,
                noteText: noteText,
                fallbackNoteText: fallbackNoteText,
                isEssential: isEssential,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String idempotencyKey,
                Value<String?> groupId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<bool> createdByDeleted = const Value.absent(),
                required String title,
                required int scheduledAt,
                Value<String> alarmType = const Value.absent(),
                Value<String?> voiceClipPath = const Value.absent(),
                Value<int?> voiceClipDurationMs = const Value.absent(),
                Value<String?> noteText = const Value.absent(),
                Value<String?> fallbackNoteText = const Value.absent(),
                Value<bool> isEssential = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalDailiesCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                groupId: groupId,
                createdBy: createdBy,
                createdByDeleted: createdByDeleted,
                title: title,
                scheduledAt: scheduledAt,
                alarmType: alarmType,
                voiceClipPath: voiceClipPath,
                voiceClipDurationMs: voiceClipDurationMs,
                noteText: noteText,
                fallbackNoteText: fallbackNoteText,
                isEssential: isEssential,
                deletedAt: deletedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDailiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalDailiesTable,
      LocalDailyRow,
      $$LocalDailiesTableFilterComposer,
      $$LocalDailiesTableOrderingComposer,
      $$LocalDailiesTableAnnotationComposer,
      $$LocalDailiesTableCreateCompanionBuilder,
      $$LocalDailiesTableUpdateCompanionBuilder,
      (
        LocalDailyRow,
        BaseReferences<_$AppDatabase, $LocalDailiesTable, LocalDailyRow>,
      ),
      LocalDailyRow,
      PrefetchHooks Function()
    >;
typedef $$LocalDailyChecklistItemsTableCreateCompanionBuilder =
    LocalDailyChecklistItemsCompanion Function({
      required String id,
      required String idempotencyKey,
      required String dailyId,
      required String label,
      Value<bool> isCompleted,
      Value<int> sortOrder,
      Value<String?> updatedBy,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$LocalDailyChecklistItemsTableUpdateCompanionBuilder =
    LocalDailyChecklistItemsCompanion Function({
      Value<String> id,
      Value<String> idempotencyKey,
      Value<String> dailyId,
      Value<String> label,
      Value<bool> isCompleted,
      Value<int> sortOrder,
      Value<String?> updatedBy,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$LocalDailyChecklistItemsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalDailyChecklistItemsTable> {
  $$LocalDailyChecklistItemsTableFilterComposer({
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

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dailyId => $composableBuilder(
    column: $table.dailyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDailyChecklistItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalDailyChecklistItemsTable> {
  $$LocalDailyChecklistItemsTableOrderingComposer({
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

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dailyId => $composableBuilder(
    column: $table.dailyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDailyChecklistItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalDailyChecklistItemsTable> {
  $$LocalDailyChecklistItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dailyId =>
      $composableBuilder(column: $table.dailyId, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalDailyChecklistItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalDailyChecklistItemsTable,
          LocalDailyChecklistItemRow,
          $$LocalDailyChecklistItemsTableFilterComposer,
          $$LocalDailyChecklistItemsTableOrderingComposer,
          $$LocalDailyChecklistItemsTableAnnotationComposer,
          $$LocalDailyChecklistItemsTableCreateCompanionBuilder,
          $$LocalDailyChecklistItemsTableUpdateCompanionBuilder,
          (
            LocalDailyChecklistItemRow,
            BaseReferences<
              _$AppDatabase,
              $LocalDailyChecklistItemsTable,
              LocalDailyChecklistItemRow
            >,
          ),
          LocalDailyChecklistItemRow,
          PrefetchHooks Function()
        > {
  $$LocalDailyChecklistItemsTableTableManager(
    _$AppDatabase db,
    $LocalDailyChecklistItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LocalDailyChecklistItemsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$LocalDailyChecklistItemsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$LocalDailyChecklistItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> dailyId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> updatedBy = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDailyChecklistItemsCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                dailyId: dailyId,
                label: label,
                isCompleted: isCompleted,
                sortOrder: sortOrder,
                updatedBy: updatedBy,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String idempotencyKey,
                required String dailyId,
                required String label,
                Value<bool> isCompleted = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> updatedBy = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalDailyChecklistItemsCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                dailyId: dailyId,
                label: label,
                isCompleted: isCompleted,
                sortOrder: sortOrder,
                updatedBy: updatedBy,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDailyChecklistItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalDailyChecklistItemsTable,
      LocalDailyChecklistItemRow,
      $$LocalDailyChecklistItemsTableFilterComposer,
      $$LocalDailyChecklistItemsTableOrderingComposer,
      $$LocalDailyChecklistItemsTableAnnotationComposer,
      $$LocalDailyChecklistItemsTableCreateCompanionBuilder,
      $$LocalDailyChecklistItemsTableUpdateCompanionBuilder,
      (
        LocalDailyChecklistItemRow,
        BaseReferences<
          _$AppDatabase,
          $LocalDailyChecklistItemsTable,
          LocalDailyChecklistItemRow
        >,
      ),
      LocalDailyChecklistItemRow,
      PrefetchHooks Function()
    >;
typedef $$LocalDailyRecipientRowTableTableCreateCompanionBuilder =
    LocalDailyRecipientRowTableCompanion Function({
      required String dailyId,
      required String userId,
      Value<String> syncStatus,
      Value<bool> downgradedByQuietHours,
      Value<int> snoozeCount,
      Value<int?> snoozedUntil,
      Value<int?> syncedAt,
      Value<int?> respondedAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$LocalDailyRecipientRowTableTableUpdateCompanionBuilder =
    LocalDailyRecipientRowTableCompanion Function({
      Value<String> dailyId,
      Value<String> userId,
      Value<String> syncStatus,
      Value<bool> downgradedByQuietHours,
      Value<int> snoozeCount,
      Value<int?> snoozedUntil,
      Value<int?> syncedAt,
      Value<int?> respondedAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$LocalDailyRecipientRowTableTableFilterComposer
    extends Composer<_$AppDatabase, $LocalDailyRecipientRowTableTable> {
  $$LocalDailyRecipientRowTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dailyId => $composableBuilder(
    column: $table.dailyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get downgradedByQuietHours => $composableBuilder(
    column: $table.downgradedByQuietHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozeCount => $composableBuilder(
    column: $table.snoozeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDailyRecipientRowTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalDailyRecipientRowTableTable> {
  $$LocalDailyRecipientRowTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dailyId => $composableBuilder(
    column: $table.dailyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get downgradedByQuietHours => $composableBuilder(
    column: $table.downgradedByQuietHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozeCount => $composableBuilder(
    column: $table.snoozeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDailyRecipientRowTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalDailyRecipientRowTableTable> {
  $$LocalDailyRecipientRowTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dailyId =>
      $composableBuilder(column: $table.dailyId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get downgradedByQuietHours => $composableBuilder(
    column: $table.downgradedByQuietHours,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snoozeCount => $composableBuilder(
    column: $table.snoozeCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<int> get respondedAt => $composableBuilder(
    column: $table.respondedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalDailyRecipientRowTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalDailyRecipientRowTableTable,
          LocalDailyRecipientRow,
          $$LocalDailyRecipientRowTableTableFilterComposer,
          $$LocalDailyRecipientRowTableTableOrderingComposer,
          $$LocalDailyRecipientRowTableTableAnnotationComposer,
          $$LocalDailyRecipientRowTableTableCreateCompanionBuilder,
          $$LocalDailyRecipientRowTableTableUpdateCompanionBuilder,
          (
            LocalDailyRecipientRow,
            BaseReferences<
              _$AppDatabase,
              $LocalDailyRecipientRowTableTable,
              LocalDailyRecipientRow
            >,
          ),
          LocalDailyRecipientRow,
          PrefetchHooks Function()
        > {
  $$LocalDailyRecipientRowTableTableTableManager(
    _$AppDatabase db,
    $LocalDailyRecipientRowTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LocalDailyRecipientRowTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$LocalDailyRecipientRowTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$LocalDailyRecipientRowTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> dailyId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<bool> downgradedByQuietHours = const Value.absent(),
                Value<int> snoozeCount = const Value.absent(),
                Value<int?> snoozedUntil = const Value.absent(),
                Value<int?> syncedAt = const Value.absent(),
                Value<int?> respondedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDailyRecipientRowTableCompanion(
                dailyId: dailyId,
                userId: userId,
                syncStatus: syncStatus,
                downgradedByQuietHours: downgradedByQuietHours,
                snoozeCount: snoozeCount,
                snoozedUntil: snoozedUntil,
                syncedAt: syncedAt,
                respondedAt: respondedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dailyId,
                required String userId,
                Value<String> syncStatus = const Value.absent(),
                Value<bool> downgradedByQuietHours = const Value.absent(),
                Value<int> snoozeCount = const Value.absent(),
                Value<int?> snoozedUntil = const Value.absent(),
                Value<int?> syncedAt = const Value.absent(),
                Value<int?> respondedAt = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalDailyRecipientRowTableCompanion.insert(
                dailyId: dailyId,
                userId: userId,
                syncStatus: syncStatus,
                downgradedByQuietHours: downgradedByQuietHours,
                snoozeCount: snoozeCount,
                snoozedUntil: snoozedUntil,
                syncedAt: syncedAt,
                respondedAt: respondedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDailyRecipientRowTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalDailyRecipientRowTableTable,
      LocalDailyRecipientRow,
      $$LocalDailyRecipientRowTableTableFilterComposer,
      $$LocalDailyRecipientRowTableTableOrderingComposer,
      $$LocalDailyRecipientRowTableTableAnnotationComposer,
      $$LocalDailyRecipientRowTableTableCreateCompanionBuilder,
      $$LocalDailyRecipientRowTableTableUpdateCompanionBuilder,
      (
        LocalDailyRecipientRow,
        BaseReferences<
          _$AppDatabase,
          $LocalDailyRecipientRowTableTable,
          LocalDailyRecipientRow
        >,
      ),
      LocalDailyRecipientRow,
      PrefetchHooks Function()
    >;
typedef $$LocalDailyQuickRepliesTableCreateCompanionBuilder =
    LocalDailyQuickRepliesCompanion Function({
      required String id,
      required String idempotencyKey,
      required String dailyId,
      Value<String?> senderId,
      required String message,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$LocalDailyQuickRepliesTableUpdateCompanionBuilder =
    LocalDailyQuickRepliesCompanion Function({
      Value<String> id,
      Value<String> idempotencyKey,
      Value<String> dailyId,
      Value<String?> senderId,
      Value<String> message,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$LocalDailyQuickRepliesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalDailyQuickRepliesTable> {
  $$LocalDailyQuickRepliesTableFilterComposer({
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

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dailyId => $composableBuilder(
    column: $table.dailyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDailyQuickRepliesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalDailyQuickRepliesTable> {
  $$LocalDailyQuickRepliesTableOrderingComposer({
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

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dailyId => $composableBuilder(
    column: $table.dailyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDailyQuickRepliesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalDailyQuickRepliesTable> {
  $$LocalDailyQuickRepliesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dailyId =>
      $composableBuilder(column: $table.dailyId, builder: (column) => column);

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LocalDailyQuickRepliesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalDailyQuickRepliesTable,
          LocalDailyQuickReplyRow,
          $$LocalDailyQuickRepliesTableFilterComposer,
          $$LocalDailyQuickRepliesTableOrderingComposer,
          $$LocalDailyQuickRepliesTableAnnotationComposer,
          $$LocalDailyQuickRepliesTableCreateCompanionBuilder,
          $$LocalDailyQuickRepliesTableUpdateCompanionBuilder,
          (
            LocalDailyQuickReplyRow,
            BaseReferences<
              _$AppDatabase,
              $LocalDailyQuickRepliesTable,
              LocalDailyQuickReplyRow
            >,
          ),
          LocalDailyQuickReplyRow,
          PrefetchHooks Function()
        > {
  $$LocalDailyQuickRepliesTableTableManager(
    _$AppDatabase db,
    $LocalDailyQuickRepliesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LocalDailyQuickRepliesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$LocalDailyQuickRepliesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$LocalDailyQuickRepliesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> dailyId = const Value.absent(),
                Value<String?> senderId = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalDailyQuickRepliesCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                dailyId: dailyId,
                senderId: senderId,
                message: message,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String idempotencyKey,
                required String dailyId,
                Value<String?> senderId = const Value.absent(),
                required String message,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalDailyQuickRepliesCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                dailyId: dailyId,
                senderId: senderId,
                message: message,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDailyQuickRepliesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalDailyQuickRepliesTable,
      LocalDailyQuickReplyRow,
      $$LocalDailyQuickRepliesTableFilterComposer,
      $$LocalDailyQuickRepliesTableOrderingComposer,
      $$LocalDailyQuickRepliesTableAnnotationComposer,
      $$LocalDailyQuickRepliesTableCreateCompanionBuilder,
      $$LocalDailyQuickRepliesTableUpdateCompanionBuilder,
      (
        LocalDailyQuickReplyRow,
        BaseReferences<
          _$AppDatabase,
          $LocalDailyQuickRepliesTable,
          LocalDailyQuickReplyRow
        >,
      ),
      LocalDailyQuickReplyRow,
      PrefetchHooks Function()
    >;
typedef $$SyncQueueTableCreateCompanionBuilder =
    SyncQueueCompanion Function({
      required String id,
      required String idempotencyKey,
      required String entityType,
      required String entityId,
      required String operation,
      required String payload,
      required int createdAt,
      Value<String> status,
      Value<int> retryCount,
      Value<int?> nextRetryAt,
      Value<String?> lastError,
      Value<int> rowid,
    });
typedef $$SyncQueueTableUpdateCompanionBuilder =
    SyncQueueCompanion Function({
      Value<String> id,
      Value<String> idempotencyKey,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> operation,
      Value<String> payload,
      Value<int> createdAt,
      Value<String> status,
      Value<int> retryCount,
      Value<int?> nextRetryAt,
      Value<String?> lastError,
      Value<int> rowid,
    });

class $$SyncQueueTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableFilterComposer({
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

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableOrderingComposer({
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

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$SyncQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncQueueTable,
          SyncQueueRow,
          $$SyncQueueTableFilterComposer,
          $$SyncQueueTableOrderingComposer,
          $$SyncQueueTableAnnotationComposer,
          $$SyncQueueTableCreateCompanionBuilder,
          $$SyncQueueTableUpdateCompanionBuilder,
          (
            SyncQueueRow,
            BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueRow>,
          ),
          SyncQueueRow,
          PrefetchHooks Function()
        > {
  $$SyncQueueTableTableManager(_$AppDatabase db, $SyncQueueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$SyncQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$SyncQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$SyncQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<int?> nextRetryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncQueueCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payload: payload,
                createdAt: createdAt,
                status: status,
                retryCount: retryCount,
                nextRetryAt: nextRetryAt,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String idempotencyKey,
                required String entityType,
                required String entityId,
                required String operation,
                required String payload,
                required int createdAt,
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<int?> nextRetryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncQueueCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payload: payload,
                createdAt: createdAt,
                status: status,
                retryCount: retryCount,
                nextRetryAt: nextRetryAt,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncQueueTable,
      SyncQueueRow,
      $$SyncQueueTableFilterComposer,
      $$SyncQueueTableOrderingComposer,
      $$SyncQueueTableAnnotationComposer,
      $$SyncQueueTableCreateCompanionBuilder,
      $$SyncQueueTableUpdateCompanionBuilder,
      (
        SyncQueueRow,
        BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueRow>,
      ),
      SyncQueueRow,
      PrefetchHooks Function()
    >;
typedef $$LocalVoiceClipsTableCreateCompanionBuilder =
    LocalVoiceClipsCompanion Function({
      required String dailyId,
      Value<String?> groupId,
      required String remotePath,
      required String localFilePath,
      Value<String?> iosCafPath,
      required String sha256,
      required int sizeBytes,
      required int downloadedAt,
      required int expiresAt,
      Value<int> rowid,
    });
typedef $$LocalVoiceClipsTableUpdateCompanionBuilder =
    LocalVoiceClipsCompanion Function({
      Value<String> dailyId,
      Value<String?> groupId,
      Value<String> remotePath,
      Value<String> localFilePath,
      Value<String?> iosCafPath,
      Value<String> sha256,
      Value<int> sizeBytes,
      Value<int> downloadedAt,
      Value<int> expiresAt,
      Value<int> rowid,
    });

class $$LocalVoiceClipsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalVoiceClipsTable> {
  $$LocalVoiceClipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dailyId => $composableBuilder(
    column: $table.dailyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iosCafPath => $composableBuilder(
    column: $table.iosCafPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalVoiceClipsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalVoiceClipsTable> {
  $$LocalVoiceClipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dailyId => $composableBuilder(
    column: $table.dailyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iosCafPath => $composableBuilder(
    column: $table.iosCafPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalVoiceClipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalVoiceClipsTable> {
  $$LocalVoiceClipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dailyId =>
      $composableBuilder(column: $table.dailyId, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get remotePath => $composableBuilder(
    column: $table.remotePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iosCafPath => $composableBuilder(
    column: $table.iosCafPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$LocalVoiceClipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalVoiceClipsTable,
          LocalVoiceClipRow,
          $$LocalVoiceClipsTableFilterComposer,
          $$LocalVoiceClipsTableOrderingComposer,
          $$LocalVoiceClipsTableAnnotationComposer,
          $$LocalVoiceClipsTableCreateCompanionBuilder,
          $$LocalVoiceClipsTableUpdateCompanionBuilder,
          (
            LocalVoiceClipRow,
            BaseReferences<
              _$AppDatabase,
              $LocalVoiceClipsTable,
              LocalVoiceClipRow
            >,
          ),
          LocalVoiceClipRow,
          PrefetchHooks Function()
        > {
  $$LocalVoiceClipsTableTableManager(
    _$AppDatabase db,
    $LocalVoiceClipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () =>
                  $$LocalVoiceClipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$LocalVoiceClipsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$LocalVoiceClipsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> dailyId = const Value.absent(),
                Value<String?> groupId = const Value.absent(),
                Value<String> remotePath = const Value.absent(),
                Value<String> localFilePath = const Value.absent(),
                Value<String?> iosCafPath = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<int> downloadedAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalVoiceClipsCompanion(
                dailyId: dailyId,
                groupId: groupId,
                remotePath: remotePath,
                localFilePath: localFilePath,
                iosCafPath: iosCafPath,
                sha256: sha256,
                sizeBytes: sizeBytes,
                downloadedAt: downloadedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dailyId,
                Value<String?> groupId = const Value.absent(),
                required String remotePath,
                required String localFilePath,
                Value<String?> iosCafPath = const Value.absent(),
                required String sha256,
                required int sizeBytes,
                required int downloadedAt,
                required int expiresAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalVoiceClipsCompanion.insert(
                dailyId: dailyId,
                groupId: groupId,
                remotePath: remotePath,
                localFilePath: localFilePath,
                iosCafPath: iosCafPath,
                sha256: sha256,
                sizeBytes: sizeBytes,
                downloadedAt: downloadedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalVoiceClipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalVoiceClipsTable,
      LocalVoiceClipRow,
      $$LocalVoiceClipsTableFilterComposer,
      $$LocalVoiceClipsTableOrderingComposer,
      $$LocalVoiceClipsTableAnnotationComposer,
      $$LocalVoiceClipsTableCreateCompanionBuilder,
      $$LocalVoiceClipsTableUpdateCompanionBuilder,
      (
        LocalVoiceClipRow,
        BaseReferences<_$AppDatabase, $LocalVoiceClipsTable, LocalVoiceClipRow>,
      ),
      LocalVoiceClipRow,
      PrefetchHooks Function()
    >;
typedef $$LocalScheduledAlarmsTableCreateCompanionBuilder =
    LocalScheduledAlarmsCompanion Function({
      required String dailyId,
      Value<String?> groupId,
      required int nativeAlarmId,
      required int scheduledAt,
      required String alarmEngine,
      Value<int> snoozeCount,
      required String status,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$LocalScheduledAlarmsTableUpdateCompanionBuilder =
    LocalScheduledAlarmsCompanion Function({
      Value<String> dailyId,
      Value<String?> groupId,
      Value<int> nativeAlarmId,
      Value<int> scheduledAt,
      Value<String> alarmEngine,
      Value<int> snoozeCount,
      Value<String> status,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$LocalScheduledAlarmsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalScheduledAlarmsTable> {
  $$LocalScheduledAlarmsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dailyId => $composableBuilder(
    column: $table.dailyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nativeAlarmId => $composableBuilder(
    column: $table.nativeAlarmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alarmEngine => $composableBuilder(
    column: $table.alarmEngine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozeCount => $composableBuilder(
    column: $table.snoozeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalScheduledAlarmsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalScheduledAlarmsTable> {
  $$LocalScheduledAlarmsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dailyId => $composableBuilder(
    column: $table.dailyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nativeAlarmId => $composableBuilder(
    column: $table.nativeAlarmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alarmEngine => $composableBuilder(
    column: $table.alarmEngine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozeCount => $composableBuilder(
    column: $table.snoozeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalScheduledAlarmsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalScheduledAlarmsTable> {
  $$LocalScheduledAlarmsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dailyId =>
      $composableBuilder(column: $table.dailyId, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<int> get nativeAlarmId => $composableBuilder(
    column: $table.nativeAlarmId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alarmEngine => $composableBuilder(
    column: $table.alarmEngine,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snoozeCount => $composableBuilder(
    column: $table.snoozeCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalScheduledAlarmsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalScheduledAlarmsTable,
          LocalScheduledAlarmRow,
          $$LocalScheduledAlarmsTableFilterComposer,
          $$LocalScheduledAlarmsTableOrderingComposer,
          $$LocalScheduledAlarmsTableAnnotationComposer,
          $$LocalScheduledAlarmsTableCreateCompanionBuilder,
          $$LocalScheduledAlarmsTableUpdateCompanionBuilder,
          (
            LocalScheduledAlarmRow,
            BaseReferences<
              _$AppDatabase,
              $LocalScheduledAlarmsTable,
              LocalScheduledAlarmRow
            >,
          ),
          LocalScheduledAlarmRow,
          PrefetchHooks Function()
        > {
  $$LocalScheduledAlarmsTableTableManager(
    _$AppDatabase db,
    $LocalScheduledAlarmsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LocalScheduledAlarmsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$LocalScheduledAlarmsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$LocalScheduledAlarmsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> dailyId = const Value.absent(),
                Value<String?> groupId = const Value.absent(),
                Value<int> nativeAlarmId = const Value.absent(),
                Value<int> scheduledAt = const Value.absent(),
                Value<String> alarmEngine = const Value.absent(),
                Value<int> snoozeCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalScheduledAlarmsCompanion(
                dailyId: dailyId,
                groupId: groupId,
                nativeAlarmId: nativeAlarmId,
                scheduledAt: scheduledAt,
                alarmEngine: alarmEngine,
                snoozeCount: snoozeCount,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dailyId,
                Value<String?> groupId = const Value.absent(),
                required int nativeAlarmId,
                required int scheduledAt,
                required String alarmEngine,
                Value<int> snoozeCount = const Value.absent(),
                required String status,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalScheduledAlarmsCompanion.insert(
                dailyId: dailyId,
                groupId: groupId,
                nativeAlarmId: nativeAlarmId,
                scheduledAt: scheduledAt,
                alarmEngine: alarmEngine,
                snoozeCount: snoozeCount,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalScheduledAlarmsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalScheduledAlarmsTable,
      LocalScheduledAlarmRow,
      $$LocalScheduledAlarmsTableFilterComposer,
      $$LocalScheduledAlarmsTableOrderingComposer,
      $$LocalScheduledAlarmsTableAnnotationComposer,
      $$LocalScheduledAlarmsTableCreateCompanionBuilder,
      $$LocalScheduledAlarmsTableUpdateCompanionBuilder,
      (
        LocalScheduledAlarmRow,
        BaseReferences<
          _$AppDatabase,
          $LocalScheduledAlarmsTable,
          LocalScheduledAlarmRow
        >,
      ),
      LocalScheduledAlarmRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalUsersTableTableManager get localUsers =>
      $$LocalUsersTableTableManager(_db, _db.localUsers);
  $$LocalGroupsTableTableManager get localGroups =>
      $$LocalGroupsTableTableManager(_db, _db.localGroups);
  $$LocalGroupMembersTableTableManager get localGroupMembers =>
      $$LocalGroupMembersTableTableManager(_db, _db.localGroupMembers);
  $$LocalMemberAlarmPermissionsTableTableManager
  get localMemberAlarmPermissions =>
      $$LocalMemberAlarmPermissionsTableTableManager(
        _db,
        _db.localMemberAlarmPermissions,
      );
  $$LocalDailiesTableTableManager get localDailies =>
      $$LocalDailiesTableTableManager(_db, _db.localDailies);
  $$LocalDailyChecklistItemsTableTableManager get localDailyChecklistItems =>
      $$LocalDailyChecklistItemsTableTableManager(
        _db,
        _db.localDailyChecklistItems,
      );
  $$LocalDailyRecipientRowTableTableTableManager
  get localDailyRecipientRowTable =>
      $$LocalDailyRecipientRowTableTableTableManager(
        _db,
        _db.localDailyRecipientRowTable,
      );
  $$LocalDailyQuickRepliesTableTableManager get localDailyQuickReplies =>
      $$LocalDailyQuickRepliesTableTableManager(
        _db,
        _db.localDailyQuickReplies,
      );
  $$SyncQueueTableTableManager get syncQueue =>
      $$SyncQueueTableTableManager(_db, _db.syncQueue);
  $$LocalVoiceClipsTableTableManager get localVoiceClips =>
      $$LocalVoiceClipsTableTableManager(_db, _db.localVoiceClips);
  $$LocalScheduledAlarmsTableTableManager get localScheduledAlarms =>
      $$LocalScheduledAlarmsTableTableManager(_db, _db.localScheduledAlarms);
}
