// GENERATED CODE EDIT WITH CAUTION
// THIS FILE **WILL NOT** BE REGENERATED
// This file should be version controlled and can be manually edited.
part of 'schema.g.dart';

// While migrations are intelligently created, the difference between some commands, such as
// DropTable vs. RenameTable, cannot be determined. For this reason, please review migrations after
// they are created to ensure the correct inference was made.

// The migration version must **always** mirror the file name

const List<MigrationCommand> _migration_20260329164001_up = [
  InsertColumn('flight_type', Column.varchar, onTable: 'FlightDetails'),
  InsertColumn('pic_hours', Column.Double, onTable: 'FlightDetails'),
  InsertColumn('dual_hours', Column.Double, onTable: 'FlightDetails'),
  InsertColumn('night_hours', Column.Double, onTable: 'FlightDetails'),
  InsertColumn('cross_country_hours', Column.Double, onTable: 'FlightDetails'),
  InsertColumn('tags', Column.varchar, onTable: 'FlightDetails')
];

const List<MigrationCommand> _migration_20260329164001_down = [
  DropColumn('flight_type', onTable: 'FlightDetails'),
  DropColumn('pic_hours', onTable: 'FlightDetails'),
  DropColumn('dual_hours', onTable: 'FlightDetails'),
  DropColumn('night_hours', onTable: 'FlightDetails'),
  DropColumn('cross_country_hours', onTable: 'FlightDetails'),
  DropColumn('tags', onTable: 'FlightDetails')
];

//
// DO NOT EDIT BELOW THIS LINE
//

@Migratable(
  version: '20260329164001',
  up: _migration_20260329164001_up,
  down: _migration_20260329164001_down,
)
class Migration20260329164001 extends Migration {
  const Migration20260329164001()
    : super(
        version: 20260329164001,
        up: _migration_20260329164001_up,
        down: _migration_20260329164001_down,
      );
}
