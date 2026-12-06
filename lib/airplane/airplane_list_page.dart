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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AirplaneStrings.get('title')),
        actions: [
          IconButton(
            icon: Icon(Icons.translate),
            tooltip: AirplaneStrings.get('language'),
            onPressed: switchLanguage,
          ),
          IconButton(
            icon: Icon(Icons.help_outline),
            onPressed: showHelp,
          ),
        ],
      ),
      body: buildBody(),
    );
  }

  /// Shows the list and the form side by side on a wide screen,
  /// or only one of them on a phone.
  Widget buildBody() {
    Size size = MediaQuery.of(context).size;
    bool wideScreen = size.width > size.height && size.width > 720;
    bool showForm = isAdding || selectedPlane != null;

    if (wideScreen) {
      return Row(
        children: [
          Expanded(flex: 1, child: buildList()),
          VerticalDivider(width: 1),
          Expanded(
            flex: 2,
            child: showForm
                ? buildForm()
                : Center(child: Text(AirplaneStrings.get('selectPlane'))),
          ),
        ],
      );
    }

    if (showForm) {
      return buildForm();
    }
    return buildList();
  }

  /// Builds the Add button and the ListView of airplanes.
  Widget buildList() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(8),
          child: ElevatedButton.icon(
            onPressed: onAddPressed,
            icon: Icon(Icons.add),
            label: Text(AirplaneStrings.get('add')),
          ),
        ),
        Expanded(
          child: airplanes.isEmpty
              ? Center(child: Text(AirplaneStrings.get('noPlanes')))
              : ListView.builder(
            itemCount: airplanes.length,
            itemBuilder: (context, index) {
              Airplane plane = airplanes[index];
              return ListTile(
                leading: Icon(Icons.flight),
                title: Text(plane.type),
                subtitle: Text(
                    '${plane.passengers} ${AirplaneStrings.get('seats')}'),
                selected: selectedPlane?.id == plane.id,
                onTap: () => onPlaneTapped(plane),
              );
            },
          ),
        ),
      ],
    );
  }

// PART 3

}