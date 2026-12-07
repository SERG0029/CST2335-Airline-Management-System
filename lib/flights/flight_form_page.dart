import 'package:flutter/material.dart';

/// Collects and returns the details for a new flight.
class FlightFormPage extends StatefulWidget {
  /// Creates the Add Flight page.
  const FlightFormPage({super.key});

  @override
  State<FlightFormPage> createState() => _FlightFormPageState();
}

class _FlightFormPageState extends State<FlightFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _departureCity = TextEditingController();
  final _destinationCity = TextEditingController();

  TimeOfDay? _departureTime;
  TimeOfDay? _arrivalTime;

  @override
  void dispose() {
    _departureCity.dispose();
    _destinationCity.dispose();
    super.dispose();
  }

  /// Checks that the city field contains text.
  String? _validateCity(String? value) {
    return (value ?? '').trim().isEmpty ? 'Enter a city' : null;
  }

  /// Opens a time picker for departure or arrival.
  Future<void> _pickTime({required bool isDeparture}) async {
    final currentTime = isDeparture ? _departureTime : _arrivalTime;

    final picked = await showTimePicker(
      context: context,
      initialTime: currentTime ?? const TimeOfDay(hour: 8, minute: 0),
    );

    if (!mounted || picked == null) return;

    setState(() {
      if (isDeparture) {
        _departureTime = picked;
      } else {
        _arrivalTime = picked;
      }
    });
  }

  /// Validates all four fields and returns the flight to the list page.
  void _checkForm() {
    if (!_formKey.currentState!.validate()) return;

    final departureTime = _departureTime;
    final arrivalTime = _arrivalTime;

    if (departureTime == null || arrivalTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select both flight times.')),
      );
      return;
    }

    Navigator.of(context).pop<Map<String, String>>({
      'departureCity': _departureCity.text.trim(),
      'destinationCity': _destinationCity.text.trim(),
      'departureTime': departureTime.format(context),
      'arrivalTime': arrivalTime.format(context),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Flight')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _departureCity,
              decoration: const InputDecoration(labelText: 'Departure city'),
              validator: _validateCity,
            ),
            TextFormField(
              controller: _destinationCity,
              decoration: const InputDecoration(labelText: 'Destination city'),
              validator: _validateCity,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _pickTime(isDeparture: true),
              child: Text(
                'Departure time: ${_departureTime?.format(context) ?? 'Choose'}',
              ),
            ),
            OutlinedButton(
              onPressed: () => _pickTime(isDeparture: false),
              child: Text(
                'Arrival time: ${_arrivalTime?.format(context) ?? 'Choose'}',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _checkForm,
              child: const Text('Save Flight'),
            ),
          ],
        ),
      ),
    );
  }
}