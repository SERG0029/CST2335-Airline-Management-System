import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'reservation_models.dart';

/// Stores Armando Malumalu's reservations in their own SQLite database.
class ReservationDatabase {
  /// Creates a store; optional arguments support isolated database tests.
  ReservationDatabase({DatabaseFactory? factory, String? databasePath})
      : _factory = factory,
        _databasePath = databasePath;

  /// The store shared by reservation pages in the application.
  static final instance = ReservationDatabase();

  /// An optional factory supplied by a database test.
  final DatabaseFactory? _factory;

  /// An optional path supplied by a database test.
  final String? _databasePath;

  /// The cached connection, including an opening operation in progress.
  Future<Database>? _connection;

  /// Opens the database once and permits a retry after an opening error.
  Future<Database> get database async {
    try {
      return await (_connection ??= _open());
    } catch (_) {
      _connection = null;
      rethrow;
    }
  }

  /// Opens the database and creates the first version of the booking table.
  Future<Database> _open() async {
    final factory = _factory ?? databaseFactory;
    final location = _databasePath ??
        p.join(await factory.getDatabasesPath(), 'airline_reservations.db');
    return factory.openDatabase(
      location,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) => db.execute('''
          CREATE TABLE reservations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL CHECK(length(trim(name)) > 0),
            customerId INTEGER NOT NULL CHECK(customerId > 0),
            flightId INTEGER NOT NULL CHECK(flightId > 0),
            customerName TEXT NOT NULL,
            departureCity TEXT NOT NULL,
            destinationCity TEXT NOT NULL,
            departureTime TEXT NOT NULL,
            arrivalTime TEXT NOT NULL,
            travelDate TEXT NOT NULL
          )
        '''),
      ),
    );
  }

  /// Returns all bookings with the newest first.
  Future<List<Reservation>> getReservations() async {
    final db = await database;
    final rows = await db.query('reservations', orderBy: 'id DESC');
    return rows.map(Reservation.fromMap).toList();
  }

  /// Inserts or updates a booking and returns its database identifier.
  Future<int> save(Reservation reservation) async {
    final db = await database;
    final id = reservation.id;
    if (id == null) return db.insert('reservations', reservation.toMap());
    final changed = await db.update(
      'reservations',
      reservation.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
    if (changed != 1) throw StateError('The reservation no longer exists.');
    return id;
  }

  /// Deletes only the booking identified by [id].
  Future<void> delete(int id) async {
    final db = await database;
    final changed = await db.delete(
      'reservations',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (changed != 1) throw StateError('The reservation no longer exists.');
  }

  /// Closes this store, primarily when an isolated test finishes.
  Future<void> close() async {
    final connection = _connection;
    _connection = null;
    if (connection != null) await (await connection).close();
  }
}
