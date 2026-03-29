import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:airman_mobile_app/models/data_models.model.dart';
import 'package:airman_mobile_app/brick/repository.dart';

class AddFlightWizard extends StatefulWidget {
  const AddFlightWizard({super.key});

  @override
  State<AddFlightWizard> createState() => _AddFlightWizardState();
}

class _AddFlightWizardState extends State<AddFlightWizard> {
  int _currentStep = 0;
  bool _isSaving = false;

  // Step 1 fields
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final _regController = TextEditingController();
  DateTime _flightDate = DateTime.now();
  String _flightType = 'Dual';

  // Step 2 fields
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay(
    hour: (TimeOfDay.now().hour + 1) % 24,
    minute: TimeOfDay.now().minute,
  );
  double _picHours = 0.0;
  double _dualHoursExtra = 0.0;
  double _nightHours = 0.0;
  double _crossCountryHours = 0.0;

  // Step 3 fields
  final _notesController = TextEditingController();
  final _tagsController = TextEditingController();

  final List<String> _flightTypes = [
    'Dual',
    'Solo',
    'Cross-country',
    'Simulator',
  ];

  double get _totalHours {
    final startMinutes = _startTime.hour * 60 + _startTime.minute;
    final endMinutes = _endTime.hour * 60 + _endTime.minute;
    final diff = endMinutes - startMinutes;
    return diff > 0 ? diff / 60.0 : 0.0;
  }

  // Validation
  String? _validateStep1() {
    if (_fromController.text.trim().length != 4) {
      return 'Departure ICAO must be exactly 4 characters (e.g. VOMM)';
    }
    if (_toController.text.trim().length != 4) {
      return 'Arrival ICAO must be exactly 4 characters (e.g. VIDP)';
    }
    if (_regController.text.trim().isEmpty) {
      return 'Aircraft registration is required';
    }
    return null;
  }

  String? _validateStep2() {
    if (_totalHours <= 0) {
      return 'End time must be after start time!';
    }
    return null;
  }

  Future<void> _saveAsDraft() async {
    await _saveFlight(asDraft: true);
  }

  Future<void> _submitFlight() async {
    await _saveFlight(asDraft: false);
  }

  Future<void> _saveFlight({required bool asDraft}) async {
    setState(() => _isSaving = true);

    try {
      final user = Supabase.instance.client.auth.currentUser!;
      final meta = user.userMetadata;

      // Combine date + time properly for full DateTime
      final now = DateTime.now();
      final start = DateTime(
        _flightDate.year,
        _flightDate.month,
        _flightDate.day,
        _startTime.hour,
        _startTime.minute,
      );
      final end = DateTime(
        _flightDate.year,
        _flightDate.month,
        _flightDate.day,
        _endTime.hour,
        _endTime.minute,
      );

      final connectResult = await Connectivity().checkConnectivity();
      final isOnline = connectResult != ConnectivityResult.none;

      final flight = FlightDetails(
        id: const Uuid().v4(),
        name: meta?['name'] ?? 'Pilot',
        userId: user.id,
        date: _flightDate,
        from: _fromController.text.trim().toUpperCase(),
        to: _toController.text.trim().toUpperCase(),
        aircraftReg: _regController.text.trim().toUpperCase(),
        startTime: start,
        endTime: end,
        totalHours: _totalHours,
        notes: _notesController.text.trim(),
        updatedAt: now,
        syncStatus: asDraft ? 'draft' : (isOnline ? 'queued' : 'draft'),
        flightType: _flightType,
        picHours: _picHours,
        dualHours: _dualHoursExtra,
        nightHours: _nightHours,
        crossCountryHours: _crossCountryHours,
        tags: _tagsController.text.trim(),
      );

      await Repository().upsert<FlightDetails>(flight);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            asDraft
                ? '✅ Saved as draft (offline)'
                : '✅ Flight submitted!',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _regController.dispose();
    _notesController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
appBar: AppBar(
  backgroundColor: const Color(0xFF0D1120),
  foregroundColor: Colors.white,
  title: const Text(
    'Log New Flight',
    style: TextStyle(fontWeight: FontWeight.w700),
  ),
  elevation: 0,
),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Stepper(
            currentStep: _currentStep,
            onStepTapped: (step) => setState(() => _currentStep = step),
            controlsBuilder: (context, details) {
              return Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Row(
                  children: [
                    if (_currentStep < 2)
                      ElevatedButton(
                        onPressed: () {
                          // Validate before going to next step
                          if (_currentStep == 0) {
                            final err = _validateStep1();
                            if (err != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('⚠️ $err')),
                              );
                              return;
                            }
                          }
                          if (_currentStep == 1) {
                            final err = _validateStep2();
                            if (err != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('⚠️ $err')),
                              );
                              return;
                            }
                          }
                          details.onStepContinue?.call();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E90FF),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Next'),
                      ),
                    if (_currentStep == 2) ...[
                      ElevatedButton(
                        onPressed: _isSaving ? null : _saveAsDraft,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[800],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Save Draft'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _isSaving ? null : _submitFlight,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Submit'),
                      ),
                    ],
                    if (_currentStep > 0) ...[
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: details.onStepCancel,
                        child: const Text(
                          'Back',
                          style: TextStyle(color: Colors.white54),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
            onStepContinue: () {
              if (_currentStep < 2) {
                setState(() => _currentStep++);
              }
            },
            onStepCancel: () {
              if (_currentStep > 0) {
                setState(() => _currentStep--);
              }
            },
            steps: [
              Step(
                title: const Text(
                  'Basic Flight Info',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Route, aircraft, and type',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
                isActive: _currentStep >= 0,
                content: _buildStep1(),
              ),
              Step(
                title: const Text(
                  'Time & Hours',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Block off / on and hour breakdown',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
                isActive: _currentStep >= 1,
                content: _buildStep2(),
              ),
              Step(
                title: const Text(
                  'Notes & Review',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Remarks, tags, and final review',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
                isActive: _currentStep >= 2,
                content: _buildStep3(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date picker
        _label('Flight Date'),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _flightDate,
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.dark(
                      primary: Color(0xFF1E90FF),
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) setState(() => _flightDate = picked);
          },
          child: _infoBox(
            '${_flightDate.day}/${_flightDate.month}/${_flightDate.year}',
            Icons.calendar_today,
          ),
        ),
        const SizedBox(height: 16),

        // From / To
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Departure (ICAO)'),
                  const SizedBox(height: 8),
                  _textField(
                    controller: _fromController,
                    hint: 'VOMM',
                    maxLength: 4,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            const Icon(Icons.arrow_forward, color: Colors.white38),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Arrival (ICAO)'),
                  const SizedBox(height: 8),
                  _textField(
                    controller: _toController,
                    hint: 'VIDP',
                    maxLength: 4,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Aircraft Reg
        _label('Aircraft Registration'),
        const SizedBox(height: 8),
        _textField(
          controller: _regController,
          hint: 'VT-ABC',
        ),
        const SizedBox(height: 16),

        // Flight Type
        _label('Flight Type'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _flightTypes.map((type) {
            final isSelected = _flightType == type;
            return GestureDetector(
              onTap: () => setState(() => _flightType = type),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF1E90FF)
                      : const Color(0xFF1A2035),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF1E90FF)
                        : Colors.white12,
                  ),
                ),
                child: Text(
                  type,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white54,
                    fontSize: 13,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Start / End time
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Block Off (Start)'),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: _startTime,
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: Color(0xFF1E90FF),
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (t != null) setState(() => _startTime = t);
                    },
                    child: _infoBox(
                      _startTime.format(context),
                      Icons.access_time,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Block On (End)'),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: _endTime,
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: Color(0xFF1E90FF),
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (t != null) setState(() => _endTime = t);
                    },
                    child: _infoBox(
                      _endTime.format(context),
                      Icons.access_time_filled,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Auto-calculated total
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E90FF).withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF1E90FF).withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.timer, color: Color(0xFF1E90FF), size: 20),
              const SizedBox(width: 12),
              Text(
                'Total Duration: ${_totalHours.toStringAsFixed(2)} hours',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Hour buckets
        _label('Hour Buckets (Optional)'),
        const SizedBox(height: 12),
        _hoursField('PIC Hours', _picHours, (v) => _picHours = v),
        const SizedBox(height: 10),
        _hoursField('Dual Hours', _dualHoursExtra, (v) => _dualHoursExtra = v),
        const SizedBox(height: 10),
        _hoursField('Night Hours', _nightHours, (v) => _nightHours = v),
        const SizedBox(height: 10),
        _hoursField(
          'Cross-Country Hours',
          _crossCountryHours,
          (v) => _crossCountryHours = v,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Review card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF141824),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _reviewRow('Route',
                  '${_fromController.text.toUpperCase()} → ${_toController.text.toUpperCase()}'),
              _reviewRow('Aircraft', _regController.text.toUpperCase()),
              _reviewRow('Date',
                  '${_flightDate.day}/${_flightDate.month}/${_flightDate.year}'),
              _reviewRow('Type', _flightType),
              _reviewRow('Block Off / On',
                  '${_startTime.format(context)} → ${_endTime.format(context)}'),
              _reviewRow('Total Hours', '${_totalHours.toStringAsFixed(2)}h'),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Notes
        _label('Remarks'),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF141824),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: TextField(
            controller: _notesController,
            style: const TextStyle(color: Colors.white),
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Write any remarks about the flight...',
              hintStyle: TextStyle(
                color: Colors.white.withOpacity(0.25),
                fontSize: 13,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Tags
        _label('Tags (comma-separated)'),
        const SizedBox(height: 8),
        _textField(
          controller: _tagsController,
          hint: 'Circuits, Nav, Checkride prep',
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _label(String text) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        color: Colors.white.withOpacity(0.5),
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    int? maxLength,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: TextField(
        controller: controller,
        maxLength: maxLength,
        style: const TextStyle(color: Colors.white),
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.25)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          counterText: '',
        ),
      ),
    );
  }

  Widget _infoBox(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white38, size: 16),
          const SizedBox(width: 10),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _hoursField(
    String label,
    double value,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
        Expanded(
          flex: 3,
          child: Slider(
            value: value,
            min: 0,
            max: 12,
            divisions: 24,
            activeColor: const Color(0xFF1E90FF),
            inactiveColor: Colors.white12,
            onChanged: (v) => setState(() => onChanged(v)),
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(
            value.toStringAsFixed(1),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _reviewRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(
              key,
              style: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
