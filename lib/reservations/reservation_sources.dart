import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../flights/flight_store.dart';
import 'reservation_models.dart';

/// Reads the group's existing customer and shared flight records.
class ReservationSources {
  /// Reads Serge's actual customer schema without creating or changing it.
  ///
  /// A separate read-only connection avoids closing the customer page's
  /// connection. An empty list means no customer database has been created yet.
  static Future<List<ReservationCustomer>> loadCustomers() async {
    final location = p.join(await getDatabasesPath(), 'airline_customers.db');
    if (!await databaseExists(location)) return [];
    final db = await openDatabase(
      location,
      readOnly: true,
      singleInstance: false,
    );
    try {
      final rows = await db.query(
        'customers',
        columns: ['id', 'firstName', 'lastName'],
        orderBy: 'firstName COLLATE NOCASE, lastName COLLATE NOCASE, id',
      );
      return rows.map((row) => ReservationCustomer(
        id: row['id'] as int,
        name: '${row['firstName']} ${row['lastName']}'.trim(),
      )).toList();
    } finally {
      await db.close();
    }
  }

  /// Reads flights entered through Owen's form and saved in the shared store.
  static Future<List<ReservationFlight>> loadFlights() async {
    final rows = await FlightStore.instance.getFlights();
    return rows.map((row) => ReservationFlight(
      id: int.parse(row['id']!),
      departureCity: row['departureCity']!,
      destinationCity: row['destinationCity']!,
      departureTime: row['departureTime']!,
      arrivalTime: row['arrivalTime']!,
    )).toList();
  }
}
