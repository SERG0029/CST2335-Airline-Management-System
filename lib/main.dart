import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'airplane/airplane_list_page.dart';
import 'customer/customer_list_page.dart';
import 'flights/flight_list_page.dart';
import 'reservations/reservation_page.dart';

/// Starts the Airline Management System.
void main() {
  // Initialize Flutter before using database plugins.
  WidgetsFlutterBinding.ensureInitialized();

  // Configure SQLite for Windows and Linux.
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const MyApp());
}

/// Configures the application theme, languages and starting page.
class MyApp extends StatelessWidget {
  /// Creates the application.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Airline Management System',
      debugShowCheckedModeBanner: false,

      // Enable English and French controls.
      supportedLocales: const [
        Locale('en'),
        Locale('fr'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF123B64),
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F6FA),
      ),

      home: const AirlineHomePage(),
    );
  }
}

/// Displays the four sections of the group project.
class AirlineHomePage extends StatelessWidget {
  /// Creates the home page.
  const AirlineHomePage({super.key});

  /// Opens a selected page while keeping Home available through Back.
  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => page,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Airline Management System'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Airline management',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Create a customer and a flight, '
                      'then book a reservation.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),

                // Open customer management.
                FilledButton.icon(
                  onPressed: () => _open(
                    context,
                    const CustomerListPage(),
                  ),
                  icon: const Icon(Icons.people_outline),
                  label: const Text('Customers'),
                ),
                const SizedBox(height: 12),

                // Open flight management.
                FilledButton.icon(
                  onPressed: () => _open(
                    context,
                    const FlightListPage(),
                  ),
                  icon: const Icon(Icons.flight_takeoff),
                  label: const Text('Flights'),
                ),
                const SizedBox(height: 12),

                // Open airplane management.
                FilledButton.icon(
                  onPressed: () => _open(
                    context,
                    const AirplaneListPage(),
                  ),
                  icon: const Icon(Icons.airplanemode_active),
                  label: const Text('Airplanes'),
                ),
                const SizedBox(height: 12),

                // Open reservation management.
                FilledButton.icon(
                  onPressed: () => _open(
                    context,
                    const ReservationPage(),
                  ),
                  icon: const Icon(
                    Icons.confirmation_number_outlined,
                  ),
                  label: const Text('Reservations'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}