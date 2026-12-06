/// An existing customer that can be selected when making a reservation.
class ReservationCustomer {
  /// Creates a customer choice using the customer database's identifier.
  const ReservationCustomer({required this.id, required this.name});

  /// The identifier assigned by the customer page.
  final int id;

  /// The customer's full name.
  final String name;
}

/// An existing daily flight that can be booked on a selected date.
class ReservationFlight {
  /// Creates a flight choice using the flight store's identifier.
  const ReservationFlight({
    required this.id,
    required this.departureCity,
    required this.destinationCity,
    required this.departureTime,
    required this.arrivalTime,
  });

  /// The identifier assigned by the shared flight store.
  final int id;

  /// The city where the flight starts.
  final String departureCity;

  /// The city where the flight ends.
  final String destinationCity;

  /// The departure time entered on the flight page.
  final String departureTime;

  /// The arrival time entered on the flight page.
  final String arrivalTime;

  /// The route displayed in the reservation form and list.
  String get route => '$departureCity → $destinationCity';
}

/// A saved booking, including a snapshot of its customer and flight details.
///
/// Snapshots keep an existing booking readable after a customer or route changes.
class Reservation {
  /// Creates a booking; [id] is assigned when it is inserted into SQLite.
  const Reservation({
    this.id,
    required this.name,
    required this.customerId,
    required this.flightId,
    required this.customerName,
    required this.departureCity,
    required this.destinationCity,
    required this.departureTime,
    required this.arrivalTime,
    required this.travelDate,
  });

  /// Restores a booking from a SQLite row.
  factory Reservation.fromMap(Map<String, Object?> row) => Reservation(
    id: row['id'] as int,
    name: row['name'] as String,
    customerId: row['customerId'] as int,
    flightId: row['flightId'] as int,
    customerName: row['customerName'] as String,
    departureCity: row['departureCity'] as String,
    destinationCity: row['destinationCity'] as String,
    departureTime: row['departureTime'] as String,
    arrivalTime: row['arrivalTime'] as String,
    travelDate: row['travelDate'] as String,
  );

  /// The booking's SQLite identifier, or null before insertion.
  final int? id;

  /// A user-entered title, such as "My summer vacation".
  final String name;

  /// The selected customer's identifier.
  final int customerId;

  /// The selected flight's identifier.
  final int flightId;

  /// The customer's name when the booking was last saved.
  final String customerName;

  /// The departure city when the booking was last saved.
  final String departureCity;

  /// The destination city when the booking was last saved.
  final String destinationCity;

  /// The departure time when the booking was last saved.
  final String departureTime;

  /// The arrival time when the booking was last saved.
  final String arrivalTime;

  /// The travel date in yyyy-MM-dd format, without a timezone conversion.
  final String travelDate;

  /// The route shown in the saved reservation list.
  String get route => '$departureCity → $destinationCity';

  /// Produces the column values used for an insert or update.
  Map<String, Object?> toMap() => {
    'name': name,
    'customerId': customerId,
    'flightId': flightId,
    'customerName': customerName,
    'departureCity': departureCity,
    'destinationCity': destinationCity,
    'departureTime': departureTime,
    'arrivalTime': arrivalTime,
    'travelDate': travelDate,
  };
}
