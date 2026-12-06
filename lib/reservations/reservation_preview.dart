import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'reservation_page.dart';

/// Runs only the reservation activity while the group home page is assembled.
///
/// Run with: flutter run -t lib/reservations/reservation_preview.dart
/// Uses the same application storage as the group's normal entry point.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const ReservationPreview());
}

/// A temporary entry point that opens the real reservation activity directly.
class ReservationPreview extends StatelessWidget {
  /// Creates the reservation-only preview application.
  const ReservationPreview({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Airline Reservations',
    supportedLocales: const [Locale('en'), Locale('fr')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF123B64)),
    ),
    home: const ReservationPage(),
  );
}
