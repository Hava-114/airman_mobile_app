import 'package:flutter/material.dart';
import 'package:airman_mobile_app/models/data_models.model.dart';

class FlightDetailPage extends StatelessWidget {
  final FlightDetails flight;

  const FlightDetailPage({super.key, required this.flight});

  @override
  Widget build(BuildContext context) {
    final syncColor = {
      'draft': Colors.orange,
      'queued': Colors.blue,
      'synced': Colors.green,
      'failed': Colors.red,
    }[flight.syncStatus] ?? Colors.grey;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1120),
        foregroundColor: Colors.white,
        title: Text(
          '${flight.from} → ${flight.to}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141824),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.06)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${flight.from}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Icon(
                              Icons.flight_takeoff,
                              color: Color(0xFF1E90FF),
                              size: 24,
                            ),
                          ),
                          Text(
                            '${flight.to}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              flight.flightType,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: syncColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: syncColor.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              flight.syncStatus.toUpperCase(),
                              style: TextStyle(
                                color: syncColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Details section
                _section('Flight Details', [
                  _row('Aircraft', flight.aircraftReg),
                  _row('Date',
                      '${flight.date.day}/${flight.date.month}/${flight.date.year}'),
                  _row('Block Off',
                      '${flight.startTime.hour.toString().padLeft(2, '0')}:${flight.startTime.minute.toString().padLeft(2, '0')}'),
                  _row('Block On',
                      '${flight.endTime.hour.toString().padLeft(2, '0')}:${flight.endTime.minute.toString().padLeft(2, '0')}'),
                  _row('Total Hours', '${flight.totalHours.toStringAsFixed(2)} hrs'),
                  _row('Pilot', flight.name),
                ]),
                const SizedBox(height: 16),

                _section('Hours Breakdown', [
                  _row('PIC', '${flight.picHours.toStringAsFixed(1)} hrs'),
                  _row('Dual', '${flight.dualHours.toStringAsFixed(1)} hrs'),
                  _row('Night', '${flight.nightHours.toStringAsFixed(1)} hrs'),
                  _row('Cross-Country',
                      '${flight.crossCountryHours.toStringAsFixed(1)} hrs'),
                ]),
                const SizedBox(height: 16),

                if (flight.notes.isNotEmpty)
                  _section('Remarks', [
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        flight.notes,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ]),

                if (flight.tags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _section(
                    'Tags',
                    [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: flight.tags
                            .split(',')
                            .map((tag) => tag.trim())
                            .where((t) => t.isNotEmpty)
                            .map(
                              (tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E90FF)
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF1E90FF)
                                        .withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  tag,
                                  style: const TextStyle(
                                    color: Color(0xFF1E90FF),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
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
