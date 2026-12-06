import 'package:flutter_test/flutter_test.dart';
import 'package:airline_management_system/main.dart';

void main() {
  testWidgets('Airline Management System loads', (WidgetTester tester) async {
    await tester.pumpWidget(const AirlineApp());

    expect(find.text('Airline Management System'), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);
    expect(find.text('Flights'), findsOneWidget);
    expect(find.text('Airplanes'), findsOneWidget);
    expect(find.text('Reservations'), findsOneWidget);
  });
}