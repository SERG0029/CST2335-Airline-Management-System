import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'airplane.dart';
import 'airplane_database.dart';
import 'airplane_strings.dart';

/// The landing page for the Airplane part of the project.
class AirplaneListPage extends StatefulWidget {
  /// Creates the Airplane list page.
  const AirplaneListPage({super.key});

  @override
  State<AirplaneListPage> createState() => AirplaneListPageState();
}

/// Holds the data and the code for [AirplaneListPage].
class AirplaneListPageState extends State<AirplaneListPage> {
  /// The airplanes shown in the ListView.
  List<Airplane> airplanes = [];

  /// The database that stores the airplanes.
  AirplaneDatabase database = AirplaneDatabase();

  /// The airplane the user tapped, or null if none is selected.
  Airplane? selectedPlane;

  /// True while the user is adding a new airplane.
  bool isAdding = false;

  /// Text box for the airplane type.
  TextEditingController typeController = TextEditingController();

  /// Text box for the number of passengers.
  TextEditingController passengersController = TextEditingController();

  /// Text box for the maximum speed.
  TextEditingController speedController = TextEditingController();

  /// Text box for the range.
  TextEditingController rangeController = TextEditingController();

  /// Stores the last airplane typed, encrypted, for the "copy" option.
  EncryptedSharedPreferences prefs = EncryptedSharedPreferences();

  @override
  void initState() {
    super.initState();
    loadDatabase();
  }

  @override
  void dispose() {
    typeController.dispose();
    passengersController.dispose();
    speedController.dispose();
    rangeController.dispose();
    super.dispose();
  }

  /// Opens the database and loads the saved airplanes into the list.
  Future<void> loadDatabase() async {
    await database.open();
    await refreshList();
  }

  /// Reloads the list from the database and redraws the page.
  Future<void> refreshList() async {
    List<Airplane> list = await database.getAllAirplanes();
    if (!mounted) {
      return;
    }
    setState(() {
      airplanes = list;
    });
  }

// PART 2 GOES HERE

}