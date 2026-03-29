import 'package:flutter/material.dart';
import 'package:airman_mobile_app/models/data_models.model.dart';
import 'package:airman_mobile_app/brick/repository.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  List<FlightDetails> _flights = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final flights = await Repository().get<FlightDetails>();
      setState(() {
        _flights = flights;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  double get _totalHours =>
      _flights.fold(0, (sum, f) => sum + f.totalHours);

  double get _dualHours =>
      _flights.where((f) => f.flightType == 'Dual').fold(0, (s, f) => s + f.totalHours);

  double get _soloHours =>
      _flights.where((f) => f.flightType == 'Solo').fold(0, (s, f) => s + f.totalHours);

  double _hoursInLastDays(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _flights
        .where((f) => f.date.isAfter(cutoff))
        .fold(0.0, (s, f) => s + f.totalHours);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF1E90FF)),
      );
    }

    final last7 = _hoursInLastDays(7);
    final last30 = _hoursInLastDays(30);
    final dualPct = _totalHours > 0 ? _dualHours / _totalHours : 0.0;
    final soloPct = _totalHours > 0 ? _soloHours / _totalHours : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                'Analytics',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 24),

              // Top stats
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      'Total Hours',
                      _totalHours.toStringAsFixed(1),
                      'hrs',
                      Icons.flight,
                      const Color(0xFF1E90FF),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _statCard(
                      'Total Flights',
                      _flights.length.toString(),
                      'flights',
                      Icons.list_alt,
                      Colors.purple,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _statCard(
                      'Last 7 Days',
                      last7.toStringAsFixed(1),
                      'hrs',
                      Icons.today,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _statCard(
                      'Last 30 Days',
                      last30.toStringAsFixed(1),
                      'hrs',
                      Icons.calendar_month,
                      Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Dual vs Solo distribution
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF141824),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'FLIGHT TYPE DISTRIBUTION',
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _barRow('Dual', _dualHours, _totalHours, const Color(0xFF1E90FF)),
                    const SizedBox(height: 12),
                    _barRow('Solo', _soloHours, _totalHours, Colors.green),
                    const SizedBox(height: 12),
                    _barRow(
                      'Cross-country',
                      _flights
                          .where((f) => f.flightType == 'Cross-country')
                          .fold(0.0, (s, f) => s + f.totalHours),
                      _totalHours,
                      Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    _barRow(
                      'Simulator',
                      _flights
                          .where((f) => f.flightType == 'Simulator')
                          .fold(0.0, (s, f) => s + f.totalHours),
                      _totalHours,
                      Colors.purple,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Hours tile grid
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF141824),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'HOUR BUCKETS',
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _hourTile('PIC', _flights.fold(0.0, (s, f) => s + f.picHours)),
                        _hourTile('Dual', _flights.fold(0.0, (s, f) => s + f.dualHours)),
                        _hourTile('Night', _flights.fold(0.0, (s, f) => s + f.nightHours)),
                        _hourTile('Cross-Country', _flights.fold(0.0, (s, f) => s + f.crossCountryHours)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(
    String label,
    String value,
    String unit,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color.withOpacity(0.8),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _barRow(String label, double value, double total, Color color) {
    final pct = total > 0 ? (value / total).clamp(0.0, 1.0) : 0.0;
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: pct,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '${value.toStringAsFixed(1)}h',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _hourTile(String label, double hours) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${hours.toStringAsFixed(1)}h',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
