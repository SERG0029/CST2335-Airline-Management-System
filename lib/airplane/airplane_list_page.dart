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

  /// Builds one text box with a label.
  /// Set [isNumber] to true to show a number keyboard.
  Widget buildTextField(
      TextEditingController controller, String labelKey, bool isNumber) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: AirplaneStrings.get(labelKey),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  /// Builds the form used both to add a plane and to show its details.
  /// Adding shows Submit; an existing plane shows Update and Delete.
  Widget buildForm() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isAdding
                ? AirplaneStrings.get('newPlane')
                : AirplaneStrings.get('details'),
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          buildTextField(typeController, 'type', false),
          buildTextField(passengersController, 'passengers', true),
          buildTextField(speedController, 'maxSpeed', true),
          buildTextField(rangeController, 'range', true),
          SizedBox(height: 8),
          buildButtons(),
          TextButton(
            onPressed: closeForm,
            child: Text(AirplaneStrings.get('close')),
          ),
        ],
      ),
    );
  }

  /// Returns the Submit button when adding,
  /// or the Update and Delete buttons for an existing plane.
  Widget buildButtons() {
    if (isAdding) {
      return ElevatedButton(
        onPressed: submitPlane,
        child: Text(AirplaneStrings.get('submit')),
      );
    }
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: updatePlane,
            child: Text(AirplaneStrings.get('update')),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: deletePlane,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(AirplaneStrings.get('delete')),
          ),
        ),
      ],
    );
  }

  /// Fills the form with [plane] so the user can update or delete it.
  void onPlaneTapped(Airplane plane) {
    typeController.text = plane.type;
    passengersController.text = plane.passengers.toString();
    speedController.text = plane.maxSpeed.toString();
    rangeController.text = plane.range.toString();
    setState(() {
      selectedPlane = plane;
      isAdding = false;
    });
  }

  /// Hides the form and goes back to the list.
  void closeForm() {
    setState(() {
      selectedPlane = null;
      isAdding = false;
    });
  }

  /// Returns true if every field has a value and the numbers are numbers.
  /// Otherwise shows an AlertDialog and returns false.
  bool fieldsAreValid() {
    bool valid = typeController.text.trim().isNotEmpty &&
        int.tryParse(passengersController.text.trim()) != null &&
        int.tryParse(speedController.text.trim()) != null &&
        int.tryParse(rangeController.text.trim()) != null;
    if (!valid) {
      showMessageDialog(AirplaneStrings.get('missingTitle'),
          AirplaneStrings.get('missingText'));
    }
    return valid;
  }

  /// Makes an Airplane from what is typed in the form.
  Airplane planeFromFields(int? id) {
    return Airplane(
      id,
      typeController.text.trim(),
      int.parse(passengersController.text.trim()),
      int.parse(speedController.text.trim()),
      int.parse(rangeController.text.trim()),
    );
  }

  /// Saves a new airplane in the database and adds it to the list.
  Future<void> submitPlane() async {
    if (!fieldsAreValid()) {
      return;
    }
    await database.insertAirplane(planeFromFields(null));
    await saveLastPlane();
    closeForm();
    await refreshList();
    showSnackBar(AirplaneStrings.get('added'));
  }

  /// Saves the changes to the selected airplane.
  Future<void> updatePlane() async {
    if (!fieldsAreValid()) {
      return;
    }
    await database.updateAirplane(planeFromFields(selectedPlane!.id));
    closeForm();
    await refreshList();
    showSnackBar(AirplaneStrings.get('updated'));
  }

  /// Removes the selected airplane from the database and the list.
  Future<void> deletePlane() async {
    await database.deleteAirplane(selectedPlane!);
    closeForm();
    await refreshList();
    showSnackBar(AirplaneStrings.get('deleted'));
  }

  /// Shows a SnackBar at the bottom of the screen with [message].
  void showSnackBar(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Shows an AlertDialog with a [title], a [message] and an OK button.
  void showMessageDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text(AirplaneStrings.get('ok')),
            ),
          ],
        );
      },
    );
  }

  /// Shows how to use the page. Called by the ? button in the AppBar.
  void showHelp() {
    showMessageDialog(
      AirplaneStrings.get('helpTitle'),
      AirplaneStrings.get('helpText'),
    );
  }

  /// Switches the page between English and French.
  void switchLanguage() {
    setState(() {
      AirplaneStrings.french = !AirplaneStrings.french;
    });
  }

  /// Called by the Add button. Asks if the user wants to copy the
  /// previous airplane, then opens the form.
  void onAddPressed() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(AirplaneStrings.get('copyTitle')),
          content: Text(AirplaneStrings.get('copyText')),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                startAdding(false);
              },
              child: Text(AirplaneStrings.get('no')),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                startAdding(true);
              },
              child: Text(AirplaneStrings.get('yes')),
            ),
          ],
        );
      },
    );
  }

  /// Opens the add form. If [copyPrevious] is true, fills it with the
  /// last airplane saved in EncryptedSharedPreferences.
  Future<void> startAdding(bool copyPrevious) async {
    if (copyPrevious) {
      typeController.text = await prefs.getString('lastType');
      passengersController.text = await prefs.getString('lastPassengers');
      speedController.text = await prefs.getString('lastSpeed');
      rangeController.text = await prefs.getString('lastRange');
    } else {
      typeController.clear();
      passengersController.clear();
      speedController.clear();
      rangeController.clear();
    }
    if (!mounted) {
      return;
    }
    setState(() {
      selectedPlane = null;
      isAdding = true;
    });
  }

  /// Saves what was typed for the new airplane, encrypted, so it can be
  /// copied next time, even after the app restarts.
  Future<void> saveLastPlane() async {
    await prefs.setString('lastType', typeController.text.trim());
    await prefs.setString('lastPassengers', passengersController.text.trim());
    await prefs.setString('lastSpeed', speedController.text.trim());
    await prefs.setString('lastRange', rangeController.text.trim());
  }

}