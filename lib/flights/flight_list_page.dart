import 'package:flutter/material.dart';

import 'flight_form_page.dart';

/// Displays the flights entered during the current session.
class FlightListPage extends StatefulWidget {
  /// Creates the Flights page.
  const FlightListPage({super.key});

  @override
  State<FlightListPage> createState() => _FlightListPageState();
}

class _FlightListPageState extends State<FlightListPage> {
  /// Holds the flights returned by the form.
  final List<Map<String, String>> _flights = [];

  /// Opens the form and adds the returned flight to the list.
  Future<void> _addFlight() async {
    final flight = await Navigator.of(context).push(
      MaterialPageRoute<Map<String, String>>(
        builder: (_) => const FlightFormPage(),
      ),
    );

    if (!mounted || flight == null) return;

    setState(() {
      _flights.add(flight);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Flight added to the list')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flights')),
      body: _flights.isEmpty
          ? const Center(child: Text('No flights yet'))
          : ListView.builder(
        itemCount: _flights.length,
        itemBuilder: (context, index) {
          final flight = _flights[index];
          return ListTile(
            leading: const Icon(Icons.flight),
            title: Text(
              '${flight['departureCity']} → ${flight['destinationCity']}',
            ),
            subtitle: Text(
              '${flight['departureTime']} – ${flight['arrivalTime']}',
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addFlight,
        icon: const Icon(Icons.add),
        label: const Text('Add Flight'),
      ),
    );
  }
}