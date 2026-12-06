import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'customer/customer_list_page.dart';
import 'airplane/airplane_list_page.dart';
import 'flights/flight_list_page.dart';
import 'reservations/reservation_page.dart';

/// Starts the Airline Management System application.
void main() {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const AirlineApp());
}

/// The root widget of the Airline Management System.
class AirlineApp extends StatelessWidget {
  /// Creates the application.
  const AirlineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Airline Management System',
      debugShowCheckedModeBanner: false,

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF123B64),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF3F6FA),
      ),

      home: const HomePage(),
    );
  }
}

/// Displays navigation buttons for the four application sections.
class HomePage extends StatelessWidget {
  /// Creates the home page.
  const HomePage({super.key});

  /// Opens the selected application page.
  void openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Airline Management System'),
      ),
      body: Center(
        child: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton(
                onPressed: () => openPage(
                  context,
                  const CustomerListPage(),
                ),
                child: const Text('Customers'),
              ),
              const SizedBox(height: 12),

              ElevatedButton(
                onPressed: () => openPage(
                  context,
                  const FlightListPage(),
                ),
                child: const Text('Flights'),
              ),
              const SizedBox(height: 12),

              ElevatedButton(
                onPressed: () => openPage(
                  context,
                  AirplaneListPage(),
                ),
                child: const Text('Airplanes'),
              ),
              const SizedBox(height: 12),

              ElevatedButton(
                onPressed: () => openPage(
                  context,
                  const ReservationPage(),
                ),
                child: const Text('Reservations'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}