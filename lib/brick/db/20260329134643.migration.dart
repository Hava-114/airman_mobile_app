// GENERATED CODE EDIT WITH CAUTION
// THIS FILE **WILL NOT** BE REGENERATED
// This file should be version controlled and can be manually edited.
part of 'schema.g.dart';

// While migrations are intelligently created, the difference between some commands, such as
// DropTable vs. RenameTable, cannot be determined. For this reason, please review migrations after
// they are created to ensure the correct inference was made.

// The migration version must **always** mirror the file name

const List<MigrationCommand> _migration_20260329134643_up = [
  InsertTable('FlightDetails'),
  InsertColumn('id', Column.varchar, onTable: 'FlightDetails', unique: true),
  InsertColumn('name', Column.varchar, onTable: 'FlightDetails'),
  InsertColumn('user_id', Column.varchar, onTable: 'FlightDetails'),
  InsertColumn('date', Column.datetime, onTable: 'FlightDetails'),
  InsertColumn('from', Column.varchar, onTable: 'FlightDetails'),
  InsertColumn('to', Column.varchar, onTable: 'FlightDetails'),
  InsertColumn('aircraft_reg', Column.varchar, onTable: 'FlightDetails'),
  InsertColumn('start_time', Column.datetime, onTable: 'FlightDetails'),
  InsertColumn('end_time', Column.datetime, onTable: 'FlightDetails'),
  InsertColumn('total_hours', Column.Double, onTable: 'FlightDetails'),
  InsertColumn('notes', Column.varchar, onTable: 'FlightDetails'),
  InsertColumn('updated_at', Column.datetime, onTable: 'FlightDetails')
];

const List<MigrationCommand> _migration_20260329134643_down = [
  DropTable('FlightDetails'),
  DropColumn('id', onTable: 'FlightDetails'),
  DropColumn('name', onTable: 'FlightDetails'),
  DropColumn('user_id', onTable: 'FlightDetails'),
  DropColumn('date', onTable: 'FlightDetails'),
  DropColumn('from', onTable: 'FlightDetails'),
  DropColumn('to', onTable: 'FlightDetails'),
  DropColumn('aircraft_reg', onTable: 'FlightDetails'),
  DropColumn('start_time', onTable: 'FlightDetails'),
  DropColumn('end_time', onTable: 'FlightDetails'),
  DropColumn('total_hours', onTable: 'FlightDetails'),
  DropColumn('notes', onTable: 'FlightDetails'),
  DropColumn('updated_at', onTable: 'FlightDetails')
];

//
// DO NOT EDIT BELOW THIS LINE
//

@Migratable(
  version: '20260329134643',
  up: _migration_20260329134643_up,
  down: _migration_20260329134643_down,
)
class Migration20260329134643 extends Migration {
  const Migration20260329134643()
    : super(
        version: 20260329134643,
        up: _migration_20260329134643_up,
        down: _migration_20260329134643_down,
      );
}
