import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/mock_database.dart';
import '../providers/app_state.dart';
import 'auth_screen.dart';
import 'admin_seat_manager_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.blueGrey[900],
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout Admin',
            onPressed: () {
              context.read<AppState>().logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const AuthScreen()),
              );
            },
          )
        ],
      ),
      body: _currentIndex == 0 ? const _ReservationsTab() : const _TripsTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.blueGrey[900],
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Reservations'),
          BottomNavigationBarItem(icon: Icon(Icons.directions_bus), label: 'Seat Manager'),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// TAB 1: ALL RESERVATIONS 
// -------------------------------------------------------------
class _ReservationsTab extends StatefulWidget {
  const _ReservationsTab();

  @override
  State<_ReservationsTab> createState() => _ReservationsTabState();
}

class _ReservationsTabState extends State<_ReservationsTab> {
  final MockDatabase _db = MockDatabase.instance;
  List<Reservation> _reservations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final list = await _db.getAllReservations();
    if (!mounted) return;
    setState(() {
      _reservations = list;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_reservations.isEmpty) return const Center(child: Text('No reservations found.'));

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _reservations.length,
        itemBuilder: (context, index) {
          final res = _reservations[index];
          final trip = _db.getTrip(res.tripId);
          final user = _db.getUser(res.userId);
          
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: res.status == ReservationStatus.confirmed ? Colors.green : Colors.orange,
                child: Icon(
                  res.status == ReservationStatus.confirmed ? Icons.check : Icons.access_time, 
                  color: Colors.white,
                ),
              ),
              title: Text('${user.name} - ${user.phone}', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${trip.departureCity} ➔ ${trip.destinationCity}'),
                    Text(DateFormat('MMM dd, yyyy - HH:mm').format(trip.date)),
                    Text('Status: ${res.status.name.toUpperCase()}', style: TextStyle(
                      color: res.status == ReservationStatus.confirmed ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                    )),
                  ],
                ),
              ),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }
}

// -------------------------------------------------------------
// TAB 2: TRIPS (SEAT MANAGER)
// -------------------------------------------------------------
class _TripsTab extends StatefulWidget {
  const _TripsTab();

  @override
  State<_TripsTab> createState() => _TripsTabState();
}

class _TripsTabState extends State<_TripsTab> {
  final MockDatabase _db = MockDatabase.instance;
  List<Trip> _trips = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final contextState = context.read<AppState>();
    final list = await contextState.getAllTrips();
    if (!mounted) return;
    setState(() {
      _trips = list;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_trips.isEmpty) return const Center(child: Text('No trips found.'));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _trips.length,
      itemBuilder: (context, index) {
        final trip = _trips[index];
        bool isMorning = trip.date.hour < 12;

        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: isMorning ? Colors.orange[100] : Colors.indigo[100],
              child: Icon(
                isMorning ? Icons.wb_sunny : Icons.nightlight_round,
                color: isMorning ? Colors.orange[800] : Colors.indigo[800],
              ),
            ),
            title: Text('${trip.departureCity} ➔ ${trip.destinationCity}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(DateFormat('MMM dd, yyyy - HH:mm').format(trip.date)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AdminSeatManagerScreen(trip: trip)),
              );
            },
          ),
        );
      },
    );
  }
}
