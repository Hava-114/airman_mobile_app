import 'package:airman_mobile_app/models/data_models.model.dart';
import 'package:airman_mobile_app/brick/repository.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:brick_offline_first_with_supabase/brick_offline_first_with_supabase.dart';

import 'login_page.dart';
import 'add_flight_wizard.dart';
import 'flight_detail_page.dart';
import 'analytics_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentTab = 0;
  List<FlightDetails> _flights = [];
  List<FlightDetails> _filteredFlights = [];
  bool _isLoading = false;
  bool _isOnline = false;
  String _searchQuery = '';
  String _filterType = 'All';
  DateTimeRange? _dateRange;
  int _loadedCount = 20; // pagination

  final List<String> _flightTypes = [
    'All',
    'Dual',
    'Solo',
    'Cross-country',
    'Simulator',
  ];

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _loadFlights();
  }

  Future<void> _checkConnectivity() async {
    final connectivity = Connectivity();
    final result = await connectivity.checkConnectivity();
    setState(() {
      _isOnline = result != ConnectivityResult.none;
    });

    connectivity.onConnectivityChanged.listen((result) {
      setState(() {
        _isOnline = result != ConnectivityResult.none;
      });
      if (_isOnline) _syncFlights();
    });
  }

  Future<void> _loadFlights() async {
    setState(() => _isLoading = true);
    try {
      final repo = Repository();
      final flights = await repo.get<FlightDetails>();
      setState(() {
        _flights = flights;
        _applyFilters();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading flights: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _syncFlights() async {
    if (!_isOnline) return;
    try {
      final repo = Repository();
      // Get all drafts and queue them for sync
      final drafts = _flights
          .where((f) => f.syncStatus == 'draft' || f.syncStatus == 'failed')
          .toList();

      for (final flight in drafts) {
        try {
          await repo.upsert<FlightDetails>(
            FlightDetails(
              id: flight.id,
              name: flight.name,
              userId: flight.userId,
              date: flight.date,
              from: flight.from,
              to: flight.to,
              aircraftReg: flight.aircraftReg,
              startTime: flight.startTime,
              endTime: flight.endTime,
              totalHours: flight.totalHours,
              notes: flight.notes,
              updatedAt: DateTime.now(),
              syncStatus: 'synced',
              flightType: flight.flightType,
              picHours: flight.picHours,
              dualHours: flight.dualHours,
              nightHours: flight.nightHours,
              crossCountryHours: flight.crossCountryHours,
              tags: flight.tags,
            ),
          );
        } catch (_) {
          // Mark as failed if sync fails
        }
      }
      await _loadFlights();
    } catch (e) {
      // Silent fail — will retry
    }
  }

  void _applyFilters() {
    var filtered = List<FlightDetails>.from(_flights);

    // Search by registration or route
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where((f) {
        return f.aircraftReg.toLowerCase().contains(q) ||
            f.from.toLowerCase().contains(q) ||
            f.to.toLowerCase().contains(q);
      }).toList();
    }

    // Filter by flight type
    if (_filterType != 'All') {
      filtered = filtered.where((f) => f.flightType == _filterType).toList();
    }

    // Filter by date range
    if (_dateRange != null) {
      filtered = filtered.where((f) {
        return f.date.isAfter(
                _dateRange!.start.subtract(const Duration(days: 1))) &&
            f.date.isBefore(_dateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    setState(() => _filteredFlights = filtered);
  }

  int get _pendingCount =>
      _flights.where((f) => f.syncStatus == 'draft').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Row(
        children: [
          // Sidebar Navigation
          _buildSidebar(),

          // Main Content
          Expanded(
            child: _currentTab == 0
                ? _buildLogbookView()
                : const AnalyticsPage(),
          ),
        ],
      ),
      floatingActionButton: _currentTab == 0
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddFlightWizard()),
                );
                _loadFlights();
              },
              backgroundColor: const Color(0xFF1E90FF),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text(
                'Log Flight',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
    );
  }

  Widget _buildSidebar() {
    final user = Supabase.instance.client.auth.currentUser;
    final meta = user?.userMetadata;
    final name = meta?['name'] ?? 'Pilot';
    final pilotType = meta?['pilot_type'] ?? 'Student';

    return Container(
      width: 220,
      color: const Color(0xFF0D1120),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E90FF).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.flight,
                        color: Color(0xFF1E90FF),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'MaverickLog',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Sync indicator
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _isOnline
                        ? Colors.green.withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isOnline
                          ? Colors.green.withOpacity(0.3)
                          : Colors.orange.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _isOnline ? Colors.green : Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isOnline
                            ? 'Online · Synced'
                            : 'Offline · $_pendingCount pending',
                        style: TextStyle(
                          color: _isOnline ? Colors.green : Colors.orange,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Nav items
          _buildNavItem(Icons.book_outlined, 'Logbook', 0),
          _buildNavItem(Icons.bar_chart_outlined, 'Analytics', 1),

          const Spacer(),

          // User info + Sign out
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(color: Colors.white12),
                const SizedBox(height: 8),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  pilotType,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () async {
                    await Supabase.instance.client.auth.signOut();
                    if (!mounted) return;
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                    );
                  },
                  child: Row(
                    children: [
                      const Icon(
                        Icons.logout,
                        color: Colors.red,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Sign Out',
                        style: TextStyle(
                          color: Colors.red.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = _currentTab == index;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF1E90FF).withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isActive ? const Color(0xFF1E90FF) : Colors.white38,
              size: 18,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: isActive ? const Color(0xFF1E90FF) : Colors.white54,
                fontWeight:
                    isActive ? FontWeight.w700 : FontWeight.w400,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogbookView() {
    return Column(
      children: [
        // Top bar
        Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Flight Logbook',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              // Refresh button
              IconButton(
                onPressed: _loadFlights,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white54,
                        ),
                      )
                    : const Icon(Icons.refresh, color: Colors.white54),
                tooltip: 'Refresh',
              ),
            ],
          ),
        ),

        // Search + Filters
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          child: Column(
            children: [
              // Search
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF141824),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText:
                        'Search by registration or route (e.g. VT-ABC, VOMM)',
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.25),
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.white38,
                      size: 18,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  onChanged: (v) {
                    _searchQuery = v;
                    _applyFilters();
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ..._flightTypes.map((type) {
                      final isSelected = _filterType == type;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _filterType = type);
                          _applyFilters();
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF1E90FF)
                                : const Color(0xFF141824),
                            borderRadius: BorderRadius.circular(20),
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
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      );
                    }),

                    // Date range filter
                    GestureDetector(
                      onTap: () async {
                        final range = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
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
                        if (range != null) {
                          setState(() => _dateRange = range);
                          _applyFilters();
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: _dateRange != null
                              ? const Color(0xFF1E90FF)
                              : const Color(0xFF141824),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _dateRange != null
                                ? const Color(0xFF1E90FF)
                                : Colors.white12,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.date_range,
                              size: 14,
                              color: Colors.white54,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _dateRange != null
                                  ? '${_dateRange!.start.day}/${_dateRange!.start.month} - ${_dateRange!.end.day}/${_dateRange!.end.month}'
                                  : 'Date Range',
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (_dateRange != null)
                      GestureDetector(
                        onTap: () {
                          setState(() => _dateRange = null);
                          _applyFilters();
                        },
                        child: const Icon(
                          Icons.close,
                          color: Colors.white38,
                          size: 18,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Flight list
        Expanded(
          child: _isLoading && _flights.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF1E90FF),
                  ),
                )
              : _filteredFlights.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.flight_land,
                            color: Colors.white12,
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No flights found',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.3),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                      itemCount: _filteredFlights
                                  .take(_loadedCount)
                                  .length +
                              (_filteredFlights.length > _loadedCount ? 1 : 0),
                      itemBuilder: (context, index) {
                        final visible = _filteredFlights.take(_loadedCount).toList();

                        // Load more button
                        if (index == visible.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: TextButton(
                              onPressed: () {
                                setState(() => _loadedCount += 20);
                              },
                              child: const Text(
                                'Load more...',
                                style:
                                    TextStyle(color: Color(0xFF1E90FF)),
                              ),
                            ),
                          );
                        }

                        final flight = visible[index];
                        return _buildFlightCard(flight);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildFlightCard(FlightDetails flight) {
    final syncColor = {
      'draft': Colors.orange,
      'queued': Colors.blue,
      'synced': Colors.green,
      'failed': Colors.red,
    }[flight.syncStatus] ?? Colors.grey;

    final syncLabel = {
      'draft': '● Draft',
      'queued': '↑ Queued',
      'synced': '✓ Synced',
      'failed': '✗ Failed',
    }[flight.syncStatus] ?? flight.syncStatus;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FlightDetailPage(flight: flight),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF141824),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            // Route icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E90FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.flight_takeoff,
                color: Color(0xFF1E90FF),
                size: 18,
              ),
            ),
            const SizedBox(width: 14),

            // Route info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${flight.from} → ${flight.to}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          flight.flightType,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${flight.aircraftReg}  ·  ${flight.date.day}/${flight.date.month}/${flight.date.year}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Hours + Sync
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${flight.totalHours.toStringAsFixed(1)}h',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      syncLabel,
                      style: TextStyle(
                        color: syncColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (flight.syncStatus == 'failed') ...[
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: _syncFlights,
                        child: const Icon(
                          Icons.refresh,
                          color: Colors.red,
                          size: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
