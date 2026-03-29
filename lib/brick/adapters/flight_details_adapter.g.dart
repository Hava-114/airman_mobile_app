// GENERATED CODE DO NOT EDIT
part of '../brick.g.dart';

Future<FlightDetails> _$FlightDetailsFromSupabase(
  Map<String, dynamic> data, {
  required SupabaseProvider provider,
  OfflineFirstWithSupabaseRepository? repository,
}) async {
  return FlightDetails(
    id: data['id'] == null ? null : data['id'] as String?,
    name: data['name'] as String,
    userId: data['user_id'] as String,
    date: DateTime.parse(data['date'] as String),
    from: data['from'] as String,
    to: data['to'] as String,
    aircraftReg: data['aircraft_reg'] as String,
    startTime: DateTime.parse(data['start_time'] as String),
    endTime: DateTime.parse(data['end_time'] as String),
    totalHours: data['total_hours'] as double,
    notes: data['notes'] as String,
    updatedAt: DateTime.parse(data['updated_at'] as String),
  );
}

Future<Map<String, dynamic>> _$FlightDetailsToSupabase(
  FlightDetails instance, {
  required SupabaseProvider provider,
  OfflineFirstWithSupabaseRepository? repository,
}) async {
  return {
    'id': instance.id,
    'name': instance.name,
    'user_id': instance.userId,
    'date': instance.date.toIso8601String(),
    'from': instance.from,
    'to': instance.to,
    'aircraft_reg': instance.aircraftReg,
    'start_time': instance.startTime.toIso8601String(),
    'end_time': instance.endTime.toIso8601String(),
    'total_hours': instance.totalHours,
    'notes': instance.notes,
    'updated_at': instance.updatedAt.toIso8601String(),
  };
}

Future<FlightDetails> _$FlightDetailsFromSqlite(
  Map<String, dynamic> data, {
  required SqliteProvider provider,
  OfflineFirstWithSupabaseRepository? repository,
}) async {
  return FlightDetails(
    id: data['id'] == null ? null : data['id'] as String?,
    name: data['name'] as String,
    userId: data['user_id'] as String,
    date: DateTime.parse(data['date'] as String),
    from: data['from'] as String,
    to: data['to'] as String,
    aircraftReg: data['aircraft_reg'] as String,
    startTime: DateTime.parse(data['start_time'] as String),
    endTime: DateTime.parse(data['end_time'] as String),
    totalHours: data['total_hours'] as double,
    notes: data['notes'] as String,
    updatedAt: DateTime.parse(data['updated_at'] as String),
    syncStatus: data['sync_status'] as String,
    flightType: data['flight_type'] as String,
    picHours: data['pic_hours'] as double,
    dualHours: data['dual_hours'] as double,
    nightHours: data['night_hours'] as double,
    crossCountryHours: data['cross_country_hours'] as double,
    tags: data['tags'] as String,
  )..primaryKey = data['_brick_id'] as int;
}

Future<Map<String, dynamic>> _$FlightDetailsToSqlite(
  FlightDetails instance, {
  required SqliteProvider provider,
  OfflineFirstWithSupabaseRepository? repository,
}) async {
  return {
    'id': instance.id,
    'name': instance.name,
    'user_id': instance.userId,
    'date': instance.date.toIso8601String(),
    'from': instance.from,
    'to': instance.to,
    'aircraft_reg': instance.aircraftReg,
    'start_time': instance.startTime.toIso8601String(),
    'end_time': instance.endTime.toIso8601String(),
    'total_hours': instance.totalHours,
    'notes': instance.notes,
    'updated_at': instance.updatedAt.toIso8601String(),
    'sync_status': instance.syncStatus,
    'flight_type': instance.flightType,
    'pic_hours': instance.picHours,
    'dual_hours': instance.dualHours,
    'night_hours': instance.nightHours,
    'cross_country_hours': instance.crossCountryHours,
    'tags': instance.tags,
  };
}

/// Construct a [FlightDetails]
class FlightDetailsAdapter
    extends OfflineFirstWithSupabaseAdapter<FlightDetails> {
  FlightDetailsAdapter();

  @override
  final supabaseTableName = 'flight_data';
  @override
  final defaultToNull = true;
  @override
  final fieldsToSupabaseColumns = {
    'id': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'id',
    ),
    'name': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'name',
    ),
    'userId': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'user_id',
    ),
    'date': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'date',
    ),
    'from': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'from',
    ),
    'to': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'to',
    ),
    'aircraftReg': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'aircraft_reg',
    ),
    'startTime': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'start_time',
    ),
    'endTime': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'end_time',
    ),
    'totalHours': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'total_hours',
    ),
    'notes': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'notes',
    ),
    'updatedAt': const RuntimeSupabaseColumnDefinition(
      association: false,
      columnName: 'updated_at',
    ),
  };
  @override
  final ignoreDuplicates = false;
  @override
  final uniqueFields = {};
  @override
  final Map<String, RuntimeSqliteColumnDefinition> fieldsToSqliteColumns = {
    'primaryKey': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: '_brick_id',
      iterable: false,
      type: int,
    ),
    'id': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'id',
      iterable: false,
      type: String,
    ),
    'name': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'name',
      iterable: false,
      type: String,
    ),
    'userId': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'user_id',
      iterable: false,
      type: String,
    ),
    'date': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'date',
      iterable: false,
      type: DateTime,
    ),
    'from': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'from',
      iterable: false,
      type: String,
    ),
    'to': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'to',
      iterable: false,
      type: String,
    ),
    'aircraftReg': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'aircraft_reg',
      iterable: false,
      type: String,
    ),
    'startTime': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'start_time',
      iterable: false,
      type: DateTime,
    ),
    'endTime': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'end_time',
      iterable: false,
      type: DateTime,
    ),
    'totalHours': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'total_hours',
      iterable: false,
      type: double,
    ),
    'notes': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'notes',
      iterable: false,
      type: String,
    ),
    'updatedAt': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'updated_at',
      iterable: false,
      type: DateTime,
    ),
    'syncStatus': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'sync_status',
      iterable: false,
      type: String,
    ),
    'flightType': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'flight_type',
      iterable: false,
      type: String,
    ),
    'picHours': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'pic_hours',
      iterable: false,
      type: double,
    ),
    'dualHours': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'dual_hours',
      iterable: false,
      type: double,
    ),
    'nightHours': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'night_hours',
      iterable: false,
      type: double,
    ),
    'crossCountryHours': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'cross_country_hours',
      iterable: false,
      type: double,
    ),
    'tags': const RuntimeSqliteColumnDefinition(
      association: false,
      columnName: 'tags',
      iterable: false,
      type: String,
    ),
  };
  @override
  Future<int?> primaryKeyByUniqueColumns(
    FlightDetails instance,
    DatabaseExecutor executor,
  ) async {
    final results = await executor.rawQuery(
      '''
        SELECT * FROM `FlightDetails` WHERE id = ? LIMIT 1''',
      [instance.id],
    );

    // SQFlite returns [{}] when no results are found
    if (results.isEmpty || (results.length == 1 && results.first.isEmpty)) {
      return null;
    }

    return results.first['_brick_id'] as int;
  }

  @override
  final String tableName = 'FlightDetails';

  @override
  Future<FlightDetails> fromSupabase(
    Map<String, dynamic> input, {
    required provider,
    covariant OfflineFirstWithSupabaseRepository? repository,
  }) async => await _$FlightDetailsFromSupabase(
    input,
    provider: provider,
    repository: repository,
  );
  @override
  Future<Map<String, dynamic>> toSupabase(
    FlightDetails input, {
    required provider,
    covariant OfflineFirstWithSupabaseRepository? repository,
  }) async => await _$FlightDetailsToSupabase(
    input,
    provider: provider,
    repository: repository,
  );
  @override
  Future<FlightDetails> fromSqlite(
    Map<String, dynamic> input, {
    required provider,
    covariant OfflineFirstWithSupabaseRepository? repository,
  }) async => await _$FlightDetailsFromSqlite(
    input,
    provider: provider,
    repository: repository,
  );
  @override
  Future<Map<String, dynamic>> toSqlite(
    FlightDetails input, {
    required provider,
    covariant OfflineFirstWithSupabaseRepository? repository,
  }) async => await _$FlightDetailsToSqlite(
    input,
    provider: provider,
    repository: repository,
  );
}
