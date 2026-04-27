import 'dart:math';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

var _uuid = const Uuid();

class MockDatabase {
  static final MockDatabase instance = MockDatabase._init();
  MockDatabase._init() {
    _seedData();
  }

  final List<AppUser> users = [];
  final List<Company> companies = [];
  final List<Trip> trips = [];
  final List<Seat> seats = [];
  final List<Reservation> reservations = [];
  final List<Payment> payments = [];

  final List<String> cities = [
    'Nouakchott', 'Nouadhibou', 'Atar', 'Zouerate', 'Rosso', 'Kaédi', 'Kiffa', 'Néma', 'Sélibaby', 'Aleg'
  ];

  void _seedData() {
    // Admin user seeded by default
    users.add(AppUser(id: 'admin_0', name: 'Master Admin', phone: '000', role: 'admin'));

    // Generate Companies
    var c1 = Company(id: 'c1', name: 'Bus Espoir');
    var c2 = Company(id: 'c2', name: 'Mauritania Transport');
    var c3 = Company(id: 'c3', name: 'Sonef');
    var c4 = Company(id: 'c4', name: 'El Moussafir');
    companies.addAll([c1, c2, c3, c4]);

    final random = Random();

    // Dynamically generate trips over the network of cities
    for (var from in cities) {
      for (var to in cities) {
        if (from == to) continue;
        
        // Ensure EVERY path has at least 1 guaranteed trip
        int tripCount = 1 + random.nextInt(3);
        
        for (int i = 0; i < tripCount; i++) {
          final comp = companies[random.nextInt(companies.length)];
          final isMorning = random.nextBool();
          final hour = isMorning ? random.nextInt(4) + 6 : random.nextInt(5) + 14; 
          
          final tripDate = DateTime(
            DateTime.now().year, 
            DateTime.now().month, 
            DateTime.now().day + random.nextInt(3), 
            hour, 
            (random.nextInt(4) * 15) // Minutes in intervals of 15
          );

          final trip = Trip(
            id: _uuid.v4(),
            companyId: comp.id,
            departureCity: from,
            destinationCity: to,
            date: tripDate,
            price: 300.0 + (random.nextInt(6) * 100).toDouble(),
            totalSeats: 20,
          );
          
          trips.add(trip);

          // Generate Seats for the trip
          for (int s = 1; s <= trip.totalSeats; s++) {
             // Randomize seed reservations (approx 1/5 reserved)
             bool isReserved = random.nextInt(5) == 0;
             seats.add(Seat(
               id: 's_${trip.id}_$s', 
               tripId: trip.id, 
               seatNumber: s, 
               status: isReserved ? SeatStatus.reserved : SeatStatus.available
             ));
          }
        }
      }
    }
  }

  // --- Auth Fake API ---
  Future<AppUser?> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Hardcoded simple admin fallback:
    if (email == 'admin@smartbus.mr') {
      return users.firstWhere((u) => u.role == 'admin');
    }

    try {
      return users.firstWhere((u) => u.id == email);
    } catch (_) {
      return null;
    }
  }

  Future<AppUser?> registerUser(String name, String phone, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    AppUser newUser = AppUser(id: email, name: name, phone: phone, role: 'user');
    users.add(newUser);
    return newUser;
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  // --- Passenger API ---
  Future<List<Trip>> searchTrips(String from, String to) async {
    await Future.delayed(const Duration(seconds: 1)); // simulate network
    return trips.where((t) {
      return t.departureCity == from && t.destinationCity == to;
    }).toList();
  }

  Future<List<Seat>> getSeatsForTrip(String tripId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return seats.where((s) => s.tripId == tripId).toList();
  }

  Future<Company> getCompany(String companyId) async {
    return companies.firstWhere((c) => c.id == companyId);
  }

  String _generateAcademicTxn() {
     return 'TXN2026${(100 + Random().nextInt(899)).toString()}';
  }

  Future<Reservation> createReservation(AppUser user, String tripId, String seatId) async {
    var seat = seats.firstWhere((s) => s.id == seatId);
    if (seat.status == SeatStatus.reserved) {
      throw Exception("Seat already reserved");
    }
    seat.status = SeatStatus.reserved;

    var reservation = Reservation(
      id: _uuid.v4(),
      userId: user.id, // email in our fake auth
      tripId: tripId,
      seatId: seatId,
      status: ReservationStatus.pending,
    );
    reservations.add(reservation);
    return reservation;
  }

  Future<Payment> processPayment(String reservationId, String seatId) async {
     await Future.delayed(const Duration(seconds: 2)); // Simulating payment gateway

     var resIndex = reservations.indexWhere((r) => r.id == reservationId);
     if(resIndex == -1) throw Exception("Reservation not found");

     // In academic mode, we guarantee success to show the flow.
     bool isSuccess = true; 
     
     var payment = Payment(
       id: _uuid.v4(),
       reservationId: reservationId,
       reference: _generateAcademicTxn(),
       status: isSuccess ? PaymentStatus.success : PaymentStatus.failed,
     );
     payments.add(payment);

     if (isSuccess) {
       reservations[resIndex].status = ReservationStatus.confirmed;
     } else {
       reservations[resIndex].status = ReservationStatus.cancelled;
       var seat = seats.firstWhere((s) => s.id == reservations[resIndex].seatId);
       seat.status = SeatStatus.available;
     }

     return payment;
  }

  AppUser getUser(String id) {
    if (id == 'admin_0') return users.first;
    return users.firstWhere((u) => u.id == id);
  }
  
  Trip getTrip(String id) {
    return trips.firstWhere((t) => t.id == id);
  }

  // --- Admin API ---
  Future<List<Reservation>> getAllReservations() async {
    await Future.delayed(const Duration(seconds: 1));
    return reservations;
  }

  Future<List<Trip>> getAllTrips() async {
    return trips;
  }

  Future<void> toggleSeatStatus(String seatId) async {
    final seat = seats.firstWhere((s) => s.id == seatId);
    if (seat.status == SeatStatus.available) {
      seat.status = SeatStatus.reserved;
    } else {
      seat.status = SeatStatus.available;
    }
  }
}
