import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/mock_database.dart';

class AppState extends ChangeNotifier {
  final MockDatabase _db = MockDatabase.instance;

  // AUTH STATE
  AppUser? currentUser;
  bool isAuthLoading = false;

  Future<bool> login(String email, String password) async {
    isAuthLoading = true;
    notifyListeners();
    try {
      currentUser = await _db.login(email, password);
    } catch (_) {
      currentUser = null;
    }
    isAuthLoading = false;
    notifyListeners();
    return currentUser != null;
  }

  Future<bool> register(String name, String phone, String email, String password) async {
    isAuthLoading = true;
    notifyListeners();
    try {
      currentUser = await _db.registerUser(name, phone, email, password);
    } catch (_) {
      currentUser = null;
    }
    isAuthLoading = false;
    notifyListeners();
    return currentUser != null;
  }

  Future<void> logout() async {
    await _db.logout();
    currentUser = null;
    notifyListeners();
  }

  // SEARCH STATE
  List<Trip> searchResults = [];
  bool isSearching = false;
  String currentDeparture = '';
  String currentDestination = '';

  Future<void> searchTrips(String from, String to) async {
    isSearching = true;
    currentDeparture = from;
    currentDestination = to;
    notifyListeners();

    try {
        if (from.isEmpty && to.isEmpty) {
            searchResults = await _db.searchTrips('Nouakchott', 'Nouadhibou'); 
        } else {
            searchResults = await _db.searchTrips(from, to);
        }
    } catch (e) {
        searchResults = [];
    }

    isSearching = false;
    notifyListeners();
  }

  Future<Company> getCompanyDetails(String companyId) async {
    return await _db.getCompany(companyId);
  }

  // SEATS STATE
  List<Seat> currentTripSeats = [];
  bool isLoadingSeats = false;

  Future<void> loadSeats(String tripId) async {
    isLoadingSeats = true;
    notifyListeners();

    try {
        currentTripSeats = await _db.getSeatsForTrip(tripId);
    } catch (e) {
        currentTripSeats = [];
    }
    
    isLoadingSeats = false;
    notifyListeners();
  }

  // BOOKING & PAYMENT
  bool isProcessing = false;
  Payment? lastPayment;
  Reservation? lastReservation;

  Future<Payment> bookAndPay({
    required String tripId,
    required String seatId,
  }) async {
    isProcessing = true;
    notifyListeners();

    try {
      if (currentUser == null) throw Exception("User not logged in");
      lastReservation = await _db.createReservation(currentUser!, tripId, seatId);
      lastPayment = await _db.processPayment(lastReservation!.id, seatId);
    } catch (e) {
       lastPayment = Payment(id: 'err', reservationId: 'err', reference: 'err', status: PaymentStatus.failed);
    }

    isProcessing = false;
    notifyListeners();
    return lastPayment!;
  }

  // ADMIN STATE
  Future<List<Trip>> getAllTrips() async {
    return await _db.getAllTrips();
  }

  Future<void> toggleAdminSeat(String seatId) async {
    await _db.toggleSeatStatus(seatId);
    notifyListeners();
  }
}
