import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'airplane.dart';

/// Stores the airline's airplanes in a SQLite database.
class AirplaneDatabase {
  /// The open database. Null until [open] has finished.
  Database? db;

  /// Opens the database file and creates the table the first time.
  Future<void> open() async {
    String path = join(await getDatabasesPath(), 'airplane_database.db');
    db = await openDatabase(
      path,
      version: 1,
      onCreate: (Database newDb, int version) async {
        await newDb.execute(
          'CREATE TABLE airplanes ('
              'id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'type TEXT NOT NULL, '
              'passengers INTEGER NOT NULL, '
              'maxSpeed INTEGER NOT NULL, '
              'planeRange INTEGER NOT NULL)',
        );
      },
    );
  }

  /// Returns every airplane saved in the database.
  Future<List<Airplane>> getAllAirplanes() async {
    List<Map<String, dynamic>> rows = await db!.query('airplanes');
    List<Airplane> planes = [];
    for (Map<String, dynamic> row in rows) {
      planes.add(Airplane.fromMap(row));
    }
    return planes;
  }

  /// Saves a new airplane.
  Future<void> insertAirplane(Airplane plane) async {
    await db!.insert('airplanes', plane.toMap());
  }

  /// Saves the changes made to an existing airplane.
  Future<void> updateAirplane(Airplane plane) async {
    await db!.update(
      'airplanes',
      plane.toMap(),
      where: 'id = ?',
      whereArgs: [plane.id],
    );
  }

  /// Removes an airplane from the database.
  Future<void> deleteAirplane(Airplane plane) async {
    await db!.delete(
      'airplanes',
      where: 'id = ?',
      whereArgs: [plane.id],
    );
  }
}