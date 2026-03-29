// GENERATED CODE DO NOT EDIT
// This file should be version controlled
import 'package:brick_sqlite/db.dart';
part '20260329134643.migration.dart';
part '20260329164001.migration.dart';
part '20260329172400.migration.dart';

/// All intelligently-generated migrations from all `@Migratable` classes on disk
final migrations = <Migration>{
  const Migration20260329134643(),
  const Migration20260329164001(),
  const Migration20260329172400(),
};

/// A consumable database structure including the latest generated migration.
final schema = Schema(
  20260329172400,
  generatorVersion: 1,
  tables: <SchemaTable>{
    SchemaTable(
      'FlightDetails',
      columns: <SchemaColumn>{
        SchemaColumn(
          '_brick_id',
          Column.integer,
          autoincrement: true,
          nullable: false,
          isPrimaryKey: true,
        ),
        SchemaColumn('id', Column.varchar, unique: true),
        SchemaColumn('name', Column.varchar),
        SchemaColumn('user_id', Column.varchar),
        SchemaColumn('date', Column.datetime),
        SchemaColumn('from', Column.varchar),
        SchemaColumn('to', Column.varchar),
        SchemaColumn('aircraft_reg', Column.varchar),
        SchemaColumn('start_time', Column.datetime),
        SchemaColumn('end_time', Column.datetime),
        SchemaColumn('total_hours', Column.Double),
        SchemaColumn('notes', Column.varchar),
        SchemaColumn('updated_at', Column.datetime),
        SchemaColumn('sync_status', Column.varchar),
        SchemaColumn('flight_type', Column.varchar),
        SchemaColumn('pic_hours', Column.Double),
        SchemaColumn('dual_hours', Column.Double),
        SchemaColumn('night_hours', Column.Double),
        SchemaColumn('cross_country_hours', Column.Double),
        SchemaColumn('tags', Column.varchar),
      },
      indices: <SchemaIndex>{},
    ),
  },
);
