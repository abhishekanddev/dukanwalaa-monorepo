import 'package:dukannwalaa/database/database.dart';
import 'package:floor/floor.dart';

class InitDatabase {
  static AppDatabase? appDatabase;
  final migration1to2 = Migration(1, 2, (database) async {
    await database.execute(
        'ALTER TABLE Cart ADD COLUMN vendorId TEXT'); // SQL to add the new column
  });

  Future<AppDatabase?> init() async => await $FloorAppDatabase
      .databaseBuilder('app_database.db')
      .addMigrations([migration1to2]).build();
}
