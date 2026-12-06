import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'airplane/airplane_list_page.dart';

/// Starts the Airline Management System app.
void main() {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(AirlineApp());
}

/// The root of the app.
class AirlineApp extends StatelessWidget {
  /// Creates the app.
  const AirlineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Airline Management System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: HomePage(),
    );
  }
}

/// The main page, with one button for each part of the project.
class HomePage extends StatelessWidget {
  /// Creates the home page.
  const HomePage({super.key});

  /// Opens [page] on top of the home page.
  void openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  /// Shows a message for a part that is not merged yet.
  void comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('This part is not ready yet')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Airline Management System')),
      body: Center(
        child: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton(
                onPressed: () => comingSoon(context),
                child: Text('Customers'),
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => comingSoon(context),
                child: Text('Flights'),
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => openPage(context, AirplaneListPage()),
                child: Text('Airplanes'),
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => comingSoon(context),
                child: Text('Reservations'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}