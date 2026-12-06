import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'reservation_database.dart';
import 'reservation_models.dart';
import 'reservation_preferences.dart';
import 'reservation_sources.dart';
import 'reservation_strings.dart';

/// The different views within the reservation activity.
enum _ReservationView { list, details, create, edit }

/// Armando Malumalu's customer-to-flight reservation activity.
///
/// Customers and flights come from the group's real records. The optional
/// loaders and database allow isolated verification without sample app data.
class ReservationPage extends StatefulWidget {
  /// Creates the reservation page for the group's home screen.
  const ReservationPage({
    super.key,
    this.database,
    this.preferences,
    this.customerLoader,
    this.flightLoader,
  });

  /// An optional isolated reservation store.
  final ReservationDatabase? database;

  /// An optional preferences wrapper for an isolated test.
  final ReservationPreferences? preferences;

  /// An optional customer reader; the default reads Serge's database.
  final Future<List<ReservationCustomer>> Function()? customerLoader;

  /// An optional flight reader; the default reads the group's shared store.
  final Future<List<ReservationFlight>> Function()? flightLoader;

  @override
  State<ReservationPage> createState() => _ReservationPageState();
}

/// Coordinates the list, booking details, form and database operations.
class _ReservationPageState extends State<ReservationPage> {
  /// Validates the name, customer, flight and date together.
  final _formKey = GlobalKey<FormState>();

  /// Controls the reservation name entered in the form.
  final _name = TextEditingController();

  /// The persistent reservation store used by this page.
  late final _database = widget.database ?? ReservationDatabase.instance;

  /// The encrypted previous-form and language preferences.
  late final _preferences = widget.preferences ?? ReservationPreferences();

  /// The reservations displayed in the list.
  List<Reservation> _reservations = [];

  /// The existing customers available for new or updated bookings.
  List<ReservationCustomer> _customers = [];

  /// The existing flights available for new or updated bookings.
  List<ReservationFlight> _flights = [];

  /// The booking currently being viewed or edited.
  Reservation? _selected;

  /// The current list, details or form view.
  _ReservationView _view = _ReservationView.list;

  /// The current form's customer identifier.
  int? _customerId;

  /// The current form's flight identifier.
  int? _flightId;

  /// The current form's travel date.
  DateTime? _travelDate;

  /// The previous successfully created reservation's form values.
  Map<String, dynamic>? _previous;

  /// The page's selected English or French language code.
  String _language = 'en';

  /// Whether a data refresh is in progress.
  bool _loading = true;

  /// Whether a database write or confirmation is in progress.
  bool _busy = false;

  /// Whether loading failed and the retry message should be displayed.
  bool _loadFailed = false;

  /// Changes when form selections must be recreated from their new values.
  int _formVersion = 0;

  /// The currently selected translations.
  ReservationStrings get _strings => ReservationStrings(_language);

  /// Whether the right-hand panel, or its phone equivalent, is open.
  bool get _hasPanel => _view != _ReservationView.list;

  /// Whether a booking form is being displayed.
  bool get _hasForm =>
      _view == _ReservationView.create || _view == _ReservationView.edit;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Loads encrypted preferences independently of the required booking data.
  Future<void> _initialize() async {
    var preferenceWarning = false;
    try {
      final language = await _preferences.loadLanguage();
      if (!mounted) return;
      setState(() => _language = language);
      final previous = await _preferences.loadPrevious();
      if (!mounted) return;
      setState(() {
        _previous = previous;
      });
    } catch (_) {
      preferenceWarning = true;
    }
    if (!mounted) return;
    await _refresh(announce: false);
    if (mounted && preferenceWarning) _notify('preferencesLoadError');
  }

  /// Reads current reservations and the actual available customer/flight data.
  Future<void> _refresh({bool announce = true}) async {
    if (_busy || !mounted) return;
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final reservations = await _database.getReservations();
      final customers = await _readCustomers();
      final flights = await _readFlights();
      if (!mounted) return;
      setState(() {
        _reservations = reservations;
        _customers = customers;
        _flights = flights;
        if (!_customers.any((item) => item.id == _customerId)) {
          _customerId = null;
        }
        if (!_flights.any((item) => item.id == _flightId)) _flightId = null;
        final selection = _selected;
        if (selection != null) {
          final matches = reservations.where((item) => item.id == selection.id);
          if (matches.isEmpty) {
            _selected = null;
            _view = _ReservationView.list;
          } else {
            _selected = matches.first;
          }
        }
        _formVersion++;
        _loading = false;
      });
      if (announce) _notify('refreshed');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  /// Uses the group's customer reader or an explicitly supplied test reader.
  Future<List<ReservationCustomer>> _readCustomers() =>
      (widget.customerLoader ?? ReservationSources.loadCustomers)();

  /// Uses the group's flight reader or an explicitly supplied test reader.
  Future<List<ReservationFlight>> _readFlights() =>
      (widget.flightLoader ?? ReservationSources.loadFlights)();

  /// Displays a localized notification using this page's ScaffoldMessenger.
  void _notify(String key) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(_strings.text(key))));
  }

  /// Refreshes the choices, then offers a blank form or previous-field copy.
  Future<void> _add(BuildContext localizedContext) async {
    if (_busy || _loading) return;
    await _refresh(announce: false);
    if (!mounted || _loadFailed || !localizedContext.mounted) return;
    final copy = await showDialog<bool>(
      context: localizedContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(_strings.text('copyTitle')),
        content: Text(_strings.text('copyMessage')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(_strings.text('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_strings.text('blank')),
          ),
          FilledButton(
            onPressed: _previous == null
                ? null
                : () => Navigator.pop(dialogContext, true),
            child: Text(_strings.text('copy')),
          ),
        ],
      ),
    );
    if (!mounted || copy == null) return;
    final previous = copy ? _previous : null;
    final customerId = previous?['customerId'] as int?;
    final flightId = previous?['flightId'] as int?;
    final customerExists = _customers.any((item) => item.id == customerId);
    final flightExists = _flights.any((item) => item.id == flightId);
    setState(() {
      _selected = null;
      _view = _ReservationView.create;
      _name.text = previous?['name'] as String? ?? '';
      _customerId = customerExists ? customerId : null;
      _flightId = flightExists ? flightId : null;
      _travelDate = DateTime.tryParse(previous?['travelDate'] as String? ?? '');
      _formVersion++;
    });
    if (copy) _notify(customerExists && flightExists ? 'copied' : 'copyChanged');
  }

  /// Selects an existing booking without changing any of its saved data.
  void _select(Reservation reservation) {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _selected = reservation;
      _view = _ReservationView.details;
    });
  }

  /// Opens a form for the selected booking and clears unavailable choices.
  void _edit() {
    final selected = _selected;
    if (selected == null || _busy) return;
    setState(() {
      _name.text = selected.name;
      _customerId = _customers.any((item) => item.id == selected.customerId)
          ? selected.customerId : null;
      _flightId = _flights.any((item) => item.id == selected.flightId)
          ? selected.flightId : null;
      _travelDate = DateTime.parse(selected.travelDate);
      _view = _ReservationView.edit;
      _formVersion++;
    });
  }

  /// Returns from an edit to details, or closes a new form/details panel.
  void _back() {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      if (_view == _ReservationView.edit) {
        _view = _ReservationView.details;
      } else {
        _selected = null;
        _view = _ReservationView.list;
      }
    });
  }

  /// Opens a localized calendar and updates the form's date field.
  Future<void> _pickDate(
      BuildContext localizedContext,
      FormFieldState<DateTime> field,
      ) async {
    final selected = await showDatePicker(
      context: localizedContext,
      locale: Locale(_language),
      initialDate: _travelDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      builder: (context, child) => Localizations.override(
        context: context,
        locale: Locale(_language),
        delegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        child: child!,
      ),
    );
    if (!mounted || selected == null || !field.mounted) return;
    field.didChange(selected);
    setState(() => _travelDate = selected);
  }

  /// Validates and saves a booking, using freshly loaded real source records.
  Future<void> _save() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    final date = _travelDate;
    if (date == null || _customerId == null || _flightId == null) {
      _notify('required');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final customers = await _readCustomers();
      final flights = await _readFlights();
      if (!mounted) return;
      final matchingCustomers = customers.where((item) => item.id == _customerId);
      final matchingFlights = flights.where((item) => item.id == _flightId);
      if (matchingCustomers.isEmpty || matchingFlights.isEmpty) {
        setState(() {
          _customers = customers;
          _flights = flights;
          if (matchingCustomers.isEmpty) _customerId = null;
          if (matchingFlights.isEmpty) _flightId = null;
          _formVersion++;
        });
        _notify('changed');
        return;
      }
      final customer = matchingCustomers.first;
      final flight = matchingFlights.first;
      final isNew = _view == _ReservationView.create;
      final reservation = Reservation(
        id: isNew ? null : _selected!.id,
        name: _name.text.trim(),
        customerId: customer.id,
        flightId: flight.id,
        customerName: customer.name,
        departureCity: flight.departureCity,
        destinationCity: flight.destinationCity,
        departureTime: flight.departureTime,
        arrivalTime: flight.arrivalTime,
        travelDate: '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}',
      );
      final id = await _database.save(reservation);
      var preferenceWarning = false;
      if (isNew) {
        try {
          await _preferences.savePrevious(reservation);
        } catch (_) {
          preferenceWarning = true;
        }
      }
      if (!mounted) return;
      final saved = Reservation.fromMap({...reservation.toMap(), 'id': id});
      setState(() {
        _reservations = [saved, ..._reservations.where((item) => item.id != id)]
          ..sort((a, b) => b.id!.compareTo(a.id!));
        _customers = customers;
        _flights = flights;
        _selected = saved;
        _view = _ReservationView.details;
        if (isNew) {
          _previous = {
            'name': saved.name,
            'customerId': saved.customerId,
            'flightId': saved.flightId,
            'travelDate': saved.travelDate,
          };
        }
      });
      _notify(preferenceWarning ? 'preferencesError' : isNew ? 'added' : 'updated');
    } catch (_) {
      _notify('saveError');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Confirms deletion before removing the booking from SQLite and the list.
  Future<void> _delete(BuildContext localizedContext) async {
    final selected = _selected;
    if (_busy || selected == null || selected.id == null) return;
    setState(() => _busy = true);
    try {
      final confirmed = await showDialog<bool>(
        context: localizedContext,
        builder: (dialogContext) => AlertDialog(
          title: Text(_strings.text('deleteTitle')),
          content: Text(_strings.text('deleteMessage', selected.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(_strings.text('cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(_strings.text('delete')),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      await _database.delete(selected.id!);
      if (!mounted) return;
      setState(() {
        _reservations.removeWhere((item) => item.id == selected.id);
        _selected = null;
        _view = _ReservationView.list;
      });
      _notify('deleted');
    } catch (_) {
      _notify('deleteError');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Changes this page's language and remembers the choice for the next launch.
  Future<void> _changeLanguage(String language) async {
    setState(() => _language = language);
    try {
      await _preferences.saveLanguage(language);
    } catch (_) {
      _notify('languageError');
    }
  }

  /// Shows the required action-bar instructions in an AlertDialog.
  Future<void> _help(BuildContext localizedContext) => showDialog<void>(
    context: localizedContext,
    builder: (dialogContext) => AlertDialog(
      title: Text(_strings.text('helpTitle')),
      content: SingleChildScrollView(child: Text(_strings.text('helpMessage'))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(_strings.text('ok')),
        ),
      ],
    ),
  );

  /// Formats a stored date using the page's selected Material localization.
  String _formatDate(BuildContext context, String value) =>
      MaterialLocalizations.of(context).formatMediumDate(DateTime.parse(value));

  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    locale: Locale(_language),
    delegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    child: Builder(builder: _buildPage),
  );

  /// Builds the responsive activity inside the localized widget subtree.
  Widget _buildPage(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 900 &&
          MediaQuery.orientationOf(context) == Orientation.landscape;
      final formOpen = _hasForm;
      return PopScope(
        canPop: !_busy && (wide || !_hasPanel),
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && !_busy) _back();
        },
        child: Scaffold(
          backgroundColor: const Color(0xFFF3F6FA),
          appBar: AppBar(
            title: Text(_strings.text('title')),
            leading: !wide && _hasPanel
                ? IconButton(
              tooltip: _strings.text('back'),
              onPressed: _busy ? null : _back,
              icon: const Icon(Icons.arrow_back),
            )
                : null,
            actions: [
              IconButton(
                tooltip: _strings.text('refresh'),
                onPressed: _busy || _loading ? null : () => _refresh(),
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                tooltip: _strings.text('help'),
                onPressed: _busy ? null : () => _help(context),
                icon: const Icon(Icons.help_outline),
              ),
              PopupMenuButton<String>(
                tooltip: _strings.text('language'),
                enabled: !_busy && !_loading,
                initialValue: _language,
                icon: const Icon(Icons.language),
                onSelected: _changeLanguage,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'en', child: Text('English')),
                  PopupMenuItem(value: 'fr', child: Text('Français')),
                ],
              ),
            ],
          ),
          body: SafeArea(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _loadFailed
                ? _errorPanel()
                : Padding(
              padding: const EdgeInsets.all(16),
              child: wide
                  ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 4, child: _listPanel(context)),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: _panel(context)),
                ],
              )
                  : _hasPanel ? _panel(context) : _listPanel(context),
            ),
          ),
          floatingActionButton: !_loading && !_loadFailed && !formOpen &&
              (wide || !_hasPanel)
              ? FloatingActionButton.extended(
            onPressed: _busy ? null : () => _add(context),
            icon: const Icon(Icons.add),
            label: Text(_strings.text('add')),
          )
              : null,
        ),
      );
    },
  );

  /// Provides a visible loading failure with a retry action.
  Widget _errorPanel() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 40),
          const SizedBox(height: 12),
          Text(_strings.text('loadError'), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => _refresh(), child: Text(_strings.text('retry'))),
        ],
      ),
    ),
  );

  /// Displays the required ListView of bookings restored from SQLite.
  Widget _listPanel(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_strings.text('subtitle'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(_strings.text('count', _reservations.length)),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _reservations.isEmpty
              ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.confirmation_number_outlined, size: 48),
                  const SizedBox(height: 16),
                  Text(_strings.text('empty'), style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(_strings.text('emptyHint'), textAlign: TextAlign.center),
                ],
              ),
            ),
          )
              : ListView.separated(
            primary: false,
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: _reservations.length,
            separatorBuilder: (_, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final reservation = _reservations[index];
              return ListTile(
                key: ValueKey('reservation-${reservation.id}'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: const Icon(Icons.flight_takeoff),
                selected: _selected?.id == reservation.id,
                selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
                title: Text(reservation.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text('${reservation.customerName}\n'
                    '${reservation.route}\n'
                    '${_formatDate(context, reservation.travelDate)}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _busy ? null : () => _select(reservation),
              );
            },
          ),
        ),
      ],
    ),
  );

  /// Chooses the empty, booking-detail or form content for the detail panel.
  Widget _panel(BuildContext context) {
    if (_hasForm) return _formPanel(context);
    final selected = _selected;
    if (selected == null) {
      return Card(
        margin: EdgeInsets.zero,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_strings.text('select'), textAlign: TextAlign.center),
          ),
        ),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      child: ListView(
        primary: false,
        padding: const EdgeInsets.all(24),
        children: [
          Text(_strings.text('details'), style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(_strings.text('savedDetails')),
          const SizedBox(height: 20),
          _detail(context, 'id', '${selected.id}'),
          _detail(context, 'name', selected.name),
          _detail(context, 'customer', selected.customerName),
          _detail(context, 'customerId', '${selected.customerId}'),
          _detail(context, 'flightId', '${selected.flightId}'),
          _detail(context, 'date', _formatDate(context, selected.travelDate)),
          _detail(context, 'departure', selected.departureCity),
          _detail(context, 'destination', selected.destinationCity),
          _detail(context, 'departureTime', selected.departureTime),
          _detail(context, 'arrivalTime', selected.arrivalTime),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : _edit,
                icon: const Icon(Icons.edit_outlined),
                label: Text(_strings.text('edit')),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _delete(context),
                icon: const Icon(Icons.delete_outline),
                label: Text(_strings.text('delete')),
              ),
              TextButton(onPressed: _busy ? null : _back, child: Text(_strings.text('close'))),
            ],
          ),
          if (_busy) const Padding(
            padding: EdgeInsets.only(top: 16),
            child: LinearProgressIndicator(),
          ),
        ],
      ),
    );
  }

  /// Shows one labeled value without truncating saved booking details.
  Widget _detail(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_strings.text(label), style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        SelectableText(value, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );

  /// Builds the same validated booking form for both creation and updates.
  Widget _formPanel(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Form(
      key: _formKey,
      child: ListView(
        primary: false,
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            _strings.text(_view == _ReservationView.create ? 'new' : 'edit'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          if (_customers.isEmpty || _flights.isEmpty) Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Text(_strings.text('missing')),
          ),
          TextFormField(
            key: const ValueKey('reservation-name'),
            controller: _name,
            enabled: !_busy,
            maxLength: 80,
            decoration: InputDecoration(
              labelText: _strings.text('name'),
              hintText: _strings.text('nameHint'),
              border: const OutlineInputBorder(),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? _strings.text('requiredField') : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            key: ValueKey('customer-$_formVersion'),
            initialValue: _customerId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: _strings.text('customer'),
              border: const OutlineInputBorder(),
            ),
            items: _customers.map((customer) => DropdownMenuItem(
              value: customer.id,
              child: Text('${customer.name} (#${customer.id})', overflow: TextOverflow.ellipsis),
            )).toList(),
            onChanged: _busy ? null : (value) => setState(() => _customerId = value),
            validator: (value) => value == null ? _strings.text('requiredField') : null,
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<int>(
            key: ValueKey('flight-$_formVersion'),
            initialValue: _flightId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: _strings.text('flight'),
              border: const OutlineInputBorder(),
            ),
            items: _flights.map((flight) => DropdownMenuItem(
              value: flight.id,
              child: Text('${flight.route} · ${flight.departureTime} '
                  '– ${flight.arrivalTime} (#${flight.id})', overflow: TextOverflow.ellipsis),
            )).toList(),
            onChanged: _busy ? null : (value) => setState(() => _flightId = value),
            validator: (value) => value == null ? _strings.text('requiredField') : null,
          ),
          const SizedBox(height: 20),
          FormField<DateTime>(
            key: ValueKey('date-$_formVersion'),
            initialValue: _travelDate,
            validator: (value) => value == null ? _strings.text('requiredField') : null,
            builder: (field) => InputDecorator(
              decoration: InputDecoration(
                labelText: _strings.text('date'),
                errorText: field.errorText,
                border: const OutlineInputBorder(),
              ),
              child: TextButton.icon(
                onPressed: _busy ? null : () => _pickDate(context, field),
                icon: const Icon(Icons.calendar_month),
                label: Text(field.value == null
                    ? _strings.text('chooseDate')
                    : MaterialLocalizations.of(context).formatMediumDate(field.value!)),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: _busy || _customers.isEmpty || _flights.isEmpty ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(_strings.text(_view == _ReservationView.create ? 'save' : 'update')),
              ),
              TextButton(onPressed: _busy ? null : _back, child: Text(_strings.text('cancel'))),
            ],
          ),
          if (_busy) const Padding(
            padding: EdgeInsets.only(top: 16),
            child: LinearProgressIndicator(),
          ),
        ],
      ),
    ),
  );
}
