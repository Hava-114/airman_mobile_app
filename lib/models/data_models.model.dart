import 'package:brick_offline_first_with_supabase/brick_offline_first_with_supabase.dart';
import 'package:brick_sqlite/brick_sqlite.dart';
import 'package:brick_supabase/brick_supabase.dart';

@ConnectOfflineFirstWithSupabase(
  supabaseConfig: SupabaseSerializable(tableName: 'flight_data'),
)
class FlightDetails extends OfflineFirstWithSupabaseModel {
  @Sqlite(unique: true)
  final String? id;

  final String name;

  @Sqlite(name: 'user_id')
  @Supabase(name: 'user_id')
  final String userId;

  final DateTime date;
  final String from;
  final String to;

  @Sqlite(name: 'aircraft_reg')
  @Supabase(name: 'aircraft_reg')
  final String aircraftReg;

  @Sqlite(name: 'start_time')
  @Supabase(name: 'start_time')
  final DateTime startTime;

  @Sqlite(name: 'end_time')
  @Supabase(name: 'end_time')
  final DateTime endTime;

  @Sqlite(name: 'total_hours')
  @Supabase(name: 'total_hours')
  final double totalHours;

  final String notes;

  @Sqlite(name: 'updated_at')
  @Supabase(name: 'updated_at')
  final DateTime updatedAt;

  // Extra local-only fields (not in Supabase — stored only in SQLite)
  @Sqlite(name: 'sync_status')
  @Supabase(ignore: true)
  final String syncStatus; // 'draft' | 'queued' | 'synced' | 'failed'

  @Sqlite(name: 'flight_type')
  @Supabase(ignore: true)
  final String flightType; // 'Dual' | 'Solo' | 'Cross-country' | 'Simulator'

  @Sqlite(name: 'pic_hours')
  @Supabase(ignore: true)
  final double picHours;

  @Sqlite(name: 'dual_hours')
  @Supabase(ignore: true)
  final double dualHours;

  @Sqlite(name: 'night_hours')
  @Supabase(ignore: true)
  final double nightHours;

  @Sqlite(name: 'cross_country_hours')
  @Supabase(ignore: true)
  final double crossCountryHours;

  @Sqlite(name: 'tags')
  @Supabase(ignore: true)
  final String tags; // comma-separated e.g. "Circuits,Nav"

  FlightDetails({
    this.id,
    required this.name,
    required this.userId,
    required this.date,
    required this.from,
    required this.to,
    required this.aircraftReg,
    required this.startTime,
    required this.endTime,
    required this.totalHours,
    required this.notes,
    required this.updatedAt,
    this.syncStatus = 'draft',
    this.flightType = 'Dual',
    this.picHours = 0.0,
    this.dualHours = 0.0,
    this.nightHours = 0.0,
    this.crossCountryHours = 0.0,
    this.tags = '',
  });
}
