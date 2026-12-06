import 'dart:io';

import 'package:airline_management_system/reservations/reservation_database.dart';
import 'package:airline_management_system/reservations/reservation_models.dart';
import 'package:airline_management_system/reservations/reservation_preferences.dart';
import 'package:airline_management_system/reservations/reservation_strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Creates a synthetic booking used only by the automated database tests.
Reservation booking({int? id, String name = 'My summer vacation'}) => Reservation(
  id: id,
  name: name,
  customerId: 12,
  flightId: 7,
  customerName: 'Test Customer',
  departureCity: 'Ottawa',
  destinationCity: 'Toronto',
  departureTime: '08:00',
  arrivalTime: '09:10',
  travelDate: '2027-07-02',
);

/// Verifies persistence, targeted mutations, and encrypted previous fields.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  /// A private temporary directory for each database test.
  late Directory temporary;

  /// The isolated SQLite store used by the current test.
  late ReservationDatabase database;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    temporary = await Directory.systemTemp.createTemp('reservation_test_');
    database = ReservationDatabase(
      factory: databaseFactoryFfi,
      databasePath: '${temporary.path}/reservations.db',
    );
  });

  tearDown(() async {
    await database.close();
    await temporary.delete(recursive: true);
  });

  test('a booking survives closing and reopening its database', () async {
    final id = await database.save(booking());
    await database.close();
    final rows = await database.getReservations();
    expect(rows, hasLength(1));
    expect(rows.single.id, id);
    expect(rows.single.travelDate, '2027-07-02');
    expect(rows.single.customerName, 'Test Customer');
    expect(rows.single.arrivalTime, '09:10');
  });

  test('update changes one booking and preserves its identifier', () async {
    final first = await database.save(booking());
    final second = await database.save(booking(name: 'Second booking'));
    await database.save(booking(id: first, name: 'Updated trip'));
    final rows = await database.getReservations();
    expect(rows, hasLength(2));
    expect(rows.first.id, second);
    expect(rows.first.name, 'Second booking');
    expect(rows.last.id, first);
    expect(rows.last.name, 'Updated trip');
  });

  test('delete removes only the selected booking and persists the removal', () async {
    final first = await database.save(booking());
    final second = await database.save(booking(name: 'Keep this booking'));
    await database.delete(first);
    await database.close();
    final rows = await database.getReservations();
    expect(rows, hasLength(1));
    expect(rows.single.id, second);
  });

  test('a missing booking cannot be updated silently', () async {
    await expectLater(database.save(booking(id: 999)), throwsStateError);
  });

  test('names containing apostrophes are stored as values', () async {
    await database.save(booking(name: "Armando's holiday"));
    final rows = await database.getReservations();
    expect(rows.single.name, "Armando's holiday");
  });

  test('previous fields are encrypted and survive a new preferences wrapper', () async {
    final preferences = ReservationPreferences();
    await preferences.savePrevious(booking());
    await preferences.saveLanguage('fr');
    final raw = await SharedPreferences.getInstance();
    final value = raw.getString('armando.reservations.previous.v1')!;
    expect(value, isNot(contains('My summer vacation')));
    final reopened = ReservationPreferences();
    final previous = await reopened.loadPrevious();
    expect(previous?['name'], 'My summer vacation');
    expect(previous?['customerId'], 12);
    expect(previous?['flightId'], 7);
    expect(await reopened.loadLanguage(), 'fr');
  });

  test('French text and placeholder formatting are available', () {
    const english = ReservationStrings('en');
    const french = ReservationStrings('fr');
    expect(english.text('title'), 'Reservations');
    expect(french.text('title'), 'Réservations');
    expect(french.text('count', 3), '3 réservations enregistrées');
    expect(french.text('helpMessage'), contains('clients et les vols'));
  });
}
