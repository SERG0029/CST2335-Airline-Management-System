import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// A shared persistent connection between the flight and reservation pages.
///
/// Uses the four field names already returned by Owen's FlightFormPage.
class FlightStore {
  /// Prevents separate stores from opening competing application connections.
  FlightStore._();

  /// The flight store shared throughout the application.
  static final instance = FlightStore._();

  /// The cached opening operation or database connection.
  Future<Database>? _connection;

  /// Opens the shared flight database, permitting a retry after a failure.
  Future<Database> get database async {
    try {
      return await (_connection ??= _open());
    } catch (_) {
      _connection = null;
      rethrow;
    }
  }

  /// Creates the table used to share real flight records with reservations.
  Future<Database> _open() async => openDatabase(
    p.join(await getDatabasesPath(), 'airline_flights.db'),
    version: 1,
    onCreate: (db, version) => db.execute('''
      CREATE TABLE flights (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        departureCity TEXT NOT NULL,
        destinationCity TEXT NOT NULL,
        departureTime TEXT NOT NULL,
        arrivalTime TEXT NOT NULL
      )
    '''),
  );

  /// Returns the saved flights in the map format used by FlightListPage.
  Future<List<Map<String, String>>> getFlights() async {
    final db = await database;
    final rows = await db.query('flights', orderBy: 'id DESC');
    return rows.map((row) => row.map(
          (key, value) => MapEntry(key, value.toString()),
    )).toList();
  }

  /// Saves a real flight and returns its fields with a permanent identifier.
  Future<Map<String, String>> addFlight(Map<String, String> flight) async {
    final values = _values(flight);
    final db = await database;
    final id = await db.insert('flights', values);
    return {...values, 'id': id.toString()};
  }

  /// Updates an existing route without changing its permanent identifier.
  Future<void> updateFlight(int id, Map<String, String> flight) async {
    final db = await database;
    await db.update('flights', _values(flight), where: 'id = ?', whereArgs: [id]);
  }

  /// Removes a flight from the available routes without deleting old bookings.
  Future<void> deleteFlight(int id) async {
    final db = await database;
    await db.delete('flights', where: 'id = ?', whereArgs: [id]);
  }

  /// Accepts exactly the four fields supplied by the existing flight form.
  Map<String, String> _values(Map<String, String> flight) {
    const columns = [
      'departureCity', 'destinationCity', 'departureTime', 'arrivalTime',
    ];
    final values = <String, String>{};
    for (final column in columns) {
      final value = flight[column]?.trim() ?? '';
      if (value.isEmpty) throw ArgumentError('Missing flight field: $column');
      values[column] = value;
    }
    return values;
  }
}
