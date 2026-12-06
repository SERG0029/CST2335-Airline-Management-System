import 'package:flutter/material.dart';

import 'flight_form_page.dart';
import 'flight_store.dart';

/// Displays flights saved in the shared SQLite flight store.
class FlightListPage extends StatefulWidget {
  /// Creates the Flights page.
  const FlightListPage({super.key});

  @override
  State<FlightListPage> createState() => _FlightListPageState();
}

/// Loads saved flights and shares them with the reservation page.
class _FlightListPageState extends State<FlightListPage> {
  /// Holds the persistent flights displayed by this page.
  final List<Map<String, String>> _flights = [];

  /// Prevents additions before existing flights have loaded.
  bool _loadingFlights = true;

  /// Prevents duplicate form launches and concurrent saves.
  bool _savingFlight = false;

  /// Whether the last database read failed.
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _loadFlights();
  }

  /// Restores flights saved during previous application sessions.
  Future<void> _loadFlights() async {
    if (_savingFlight) return;

    setState(() {
      _loadingFlights = true;
      _loadFailed = false;
    });

    try {
      final flights = await FlightStore.instance.getFlights();

      if (!mounted) return;

      setState(() {
        _flights.clear();
        _flights.addAll(flights);
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loadFailed = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingFlights = false;
        });
      }
    }
  }

  /// Opens the flight form and saves the returned flight to SQLite.
  Future<void> _addFlight() async {
    if (_loadingFlights || _savingFlight || _loadFailed) return;

    setState(() {
      _savingFlight = true;
    });

    try {
      final flight =
      await Navigator.of(context).push<Map<String, String>>(
        MaterialPageRoute<Map<String, String>>(
          builder: (_) => const FlightFormPage(),
        ),
      );

      // A null result means the user cancelled the form.
      if (!mounted || flight == null) return;

      // Save first so Reservations can read the flight and its database ID.
      final savedFlight =
      await FlightStore.instance.addFlight(flight);

      if (!mounted) return;

      setState(() {
        _flights.insert(0, savedFlight);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Flight saved and available for reservations',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save the flight. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingFlight = false;
        });
      }
    }
  }

  /// Builds the loading, retry, empty or saved-flight view.
  Widget _buildBody() {
    if (_loadingFlights) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_loadFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load saved flights.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _loadFlights,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_flights.isEmpty) {
      return const Center(
        child: Text('No flights yet. Add a flight to begin.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: _flights.length,
      itemBuilder: (context, index) {
        final flight = _flights[index];

        return ListTile(
          key: ValueKey(flight['id']),
          leading: const Icon(Icons.flight),
          title: Text(
            '${flight['departureCity']} → '
                '${flight['destinationCity']}',
          ),
          subtitle: Text(
            '${flight['departureTime']} – '
                '${flight['arrivalTime']}',
          ),
        );
      },
    );
  }

  /// Builds the flight list and its Add and Refresh actions.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flights'),
        actions: [
          IconButton(
            tooltip: 'Refresh flights',
            onPressed: _loadingFlights || _savingFlight
                ? null
                : _loadFlights,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed:
        _loadingFlights || _savingFlight || _loadFailed
            ? null
            : _addFlight,
        icon: const Icon(Icons.add),
        label: const Text('Add Flight'),
      ),
    );
  }
}