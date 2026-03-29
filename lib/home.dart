import 'package:brick_core/core.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:airman_mobile_app/brick/repository.dart';
import 'package:airman_mobile_app/models/data_models.model.dart';
import 'package:uuid/uuid.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  final _nameController = TextEditingController();
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final _aircraftRegController = TextEditingController();
  final _totalHoursController = TextEditingController();
  final _notesController = TextEditingController();

  TimeOfDay _flightTime = TimeOfDay.now();
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now().replacing(hour: (TimeOfDay.now().hour + 1) % 24);
  bool _isSaving = false;
  bool _isSyncing = false;
  List<FlightDetails> _flights = [];

  @override
  void initState() {
    super.initState();
    _initializeRepository();
  }

  Future<void> _initializeRepository() async {
    try {
      await Repository().initialize();
      await _loadFlights();
    } catch (e) {
      debugPrint('Repository initialization failed: $e');
    }
  }

  Future<void> _loadFlights() async {
    try {
      final flights = await Repository().get<FlightDetails>();
      if (mounted) {
        setState(() => _flights = flights);
      }
    } catch (e) {
      debugPrint('Load flights failed: $e');
    }
  }

  Future<void> _pickFlightTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _flightTime,
    );
    if (picked != null && mounted) {
      setState(() => _flightTime = picked);
    }
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked == null) return;
    if (mounted) {
      setState(() {
        if (isStart) {
          _startTime = picked;
          if (_endTime.hour <= _startTime.hour && _endTime.minute <= _startTime.minute) {
            _endTime = _startTime.replacing(hour: (_startTime.hour + 1) % 24);
          }
        } else {
          _endTime = picked;
        }
      });
    }
  }

  double _computeTotalHours() {
    final parsed = double.tryParse(_totalHoursController.text.trim());
    if (parsed != null && parsed > 0) return parsed;

    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
      _startTime.hour,
      _startTime.minute,
    );
    var end = DateTime(
      now.year,
      now.month,
      now.day,
      _endTime.hour,
      _endTime.minute,
    );
    if (end.isBefore(start)) {
      end = end.add(const Duration(days: 1));
    }
    final diff = end.difference(start).inMinutes;
    return diff / 60.0;
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _saveFlight() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sign in first to save a flight.')),
        );
      }
      return;
    }

    if (_nameController.text.trim().isEmpty ||
        _fromController.text.trim().isEmpty ||
        _toController.text.trim().isEmpty ||
        _aircraftRegController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please complete all required fields.')),
        );
      }
      return;
    }

    setState(() => _isSaving = true);

    final now = DateTime.now();
    final startDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      _startTime.hour,
      _startTime.minute,
    );
    var endDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      _endTime.hour,
      _endTime.minute,
    );
    if (endDateTime.isBefore(startDateTime)) {
      endDateTime = endDateTime.add(const Duration(days: 1));
    }

    final flight = FlightDetails(
      id: const Uuid().v4(),
      name: _nameController.text.trim(),
      userId: user.id,
      date: DateTime(1970, 1, 1, _flightTime.hour, _flightTime.minute),
      from: _fromController.text.trim(),
      to: _toController.text.trim(),
      aircraftReg: _aircraftRegController.text.trim(),
      startTime: startDateTime,
      endTime: endDateTime,
      totalHours: _computeTotalHours(),
      notes: _notesController.text.trim(),
      updatedAt: DateTime.now(),
    );

    try {
      await Repository().upsert<FlightDetails>(flight);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Flight saved offline. It will sync when network returns.'),
          ),
        );
      }
      await _loadFlights();
      _clearForm();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to save flight: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _syncNow() async {
    if (mounted) setState(() => _isSyncing = true);
    try {
      await Repository().initialize();
      await _loadFlights();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sync completed. Offline changes will upload if connected.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sync failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  void _clearForm() {
    _nameController.clear();
    _fromController.clear();
    _toController.clear();
    _aircraftRegController.clear();
    _totalHoursController.clear();
    _notesController.clear();
    _flightTime = TimeOfDay.now();
    _startTime = TimeOfDay.now();
    _endTime = _startTime.replacing(hour: (_startTime.hour + 1) % 24);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fromController.dispose();
    _toController.dispose();
    _aircraftRegController.dispose();
    _totalHoursController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Logbook Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: _isSyncing ? null : _syncNow,
            tooltip: 'Sync now',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildTextField(controller: _nameController, label: 'Pilot Name'),
                      const SizedBox(height: 12),
                      _buildTextField(controller: _fromController, label: 'From'),
                      const SizedBox(height: 12),
                      _buildTextField(controller: _toController, label: 'To'),
                      const SizedBox(height: 12),
                      _buildTextField(controller: _aircraftRegController, label: 'Aircraft Reg'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: _pickFlightTime,
                              child: InputDecorator(
                                decoration: const InputDecoration(labelText: 'Flight Time', border: OutlineInputBorder()),
                                child: Text(_formatTime(_flightTime)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickTime(isStart: true),
                              child: InputDecorator(
                                decoration: const InputDecoration(labelText: 'Start Time', border: OutlineInputBorder()),
                                child: Text(_formatTime(_startTime)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickTime(isStart: false),
                              child: InputDecorator(
                                decoration: const InputDecoration(labelText: 'End Time', border: OutlineInputBorder()),
                                child: Text(_formatTime(_endTime)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(controller: _totalHoursController, label: 'Total Hours', keyboardType: TextInputType.number),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _notesController,
                        maxLines: 3,
                        decoration: const InputDecoration(labelText: 'Notes', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveFlight,
                          child: _isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text('Save Flight'),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _buildFlightList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    );
  }

  Widget _buildFlightList() {
    if (_flights.isEmpty) {
      return const Center(child: Text('No saved flights yet.'));
    }

    return ListView.builder(
      itemCount: _flights.length,
      itemBuilder: (context, index) {
        final flight = _flights[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            title: Text(flight.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${flight.from} → ${flight.to}'),
                Text('Reg: ${flight.aircraftReg}'),
                Text('Time: ${_formatTime(TimeOfDay(hour: flight.date.toLocal().hour, minute: flight.date.toLocal().minute))}'),
                Text('Updated: ${flight.updatedAt.toLocal().toIso8601String().split('T').first}'),
              ],
            ),
          ),
        );
      },
    );
  }
}
