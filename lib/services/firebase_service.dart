import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- Auth ---
  Future<AppUser?> login(String email, String password) async {
    UserCredential cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    if (cred.user != null) {
      DocumentSnapshot doc = await _db.collection('users').doc(cred.user!.uid).get();
      if (doc.exists) {
        return AppUser.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
    }
    return null;
  }

  Future<AppUser?> registerUser(String name, String phone, String email, String password) async {
    UserCredential cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    if (cred.user != null) {
      AppUser newUser = AppUser(id: cred.user!.uid, name: name, phone: phone, role: 'user');
      await _db.collection('users').doc(cred.user!.uid).set(newUser.toMap());
      return newUser;
    }
    return null;
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  // --- Passenger API ---
  Future<List<Trip>> searchTrips(String from, String to) async {
    QuerySnapshot snap = await _db.collection('trips')
      .where('departureCity', isEqualTo: from)
      .where('destinationCity', isEqualTo: to)
      .get();
    
    return snap.docs.map((doc) => Trip.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
  }

  Future<List<Seat>> getSeatsForTrip(String tripId) async {
    QuerySnapshot snap = await _db.collection('seats').where('tripId', isEqualTo: tripId).get();
    return snap.docs.map((doc) => Seat.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
  }

  Future<Company> getCompany(String companyId) async {
    DocumentSnapshot doc = await _db.collection('companies').doc(companyId).get();
    return Company.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<Reservation> createReservation(AppUser user, String tripId, String seatId) async {
    // Transaction to safely reserve seat
    DocumentReference seatRef = _db.collection('seats').doc(seatId);
    DocumentReference resRef = _db.collection('reservations').doc();

    Reservation reservation = Reservation(
      id: resRef.id,
      userId: user.id,
      tripId: tripId,
      seatId: seatId,
      status: ReservationStatus.pending,
    );

    await _db.runTransaction((transaction) async {
      DocumentSnapshot seatSnap = await transaction.get(seatRef);
      if (!seatSnap.exists) throw Exception("Seat does not exist");
      
      Seat seat = Seat.fromMap(seatSnap.data() as Map<String, dynamic>, seatSnap.id);
      if (seat.status == SeatStatus.reserved) {
        throw Exception("Seat already reserved by someone else");
      }

      transaction.update(seatRef, {'status': 'reserved'});
      transaction.set(resRef, reservation.toMap());
    });

    return reservation;
  }

  Future<Payment> processPayment(String reservationId, String seatId) async {
    await Future.delayed(const Duration(seconds: 2)); // Mock payment gateway delay
    bool isSuccess = true;

    DocumentReference payRef = _db.collection('payments').doc();
    DocumentReference resRef = _db.collection('reservations').doc(reservationId);
    DocumentReference seatRef = _db.collection('seats').doc(seatId);

    Payment payment = Payment(
      id: payRef.id,
      reservationId: reservationId,
      reference: 'TXN${DateTime.now().millisecondsSinceEpoch}',
      status: isSuccess ? PaymentStatus.success : PaymentStatus.failed,
    );

    WriteBatch batch = _db.batch();
    batch.set(payRef, payment.toMap());

    if (isSuccess) {
      batch.update(resRef, {'status': 'confirmed'});
    } else {
      batch.update(resRef, {'status': 'cancelled'});
      batch.update(seatRef, {'status': 'available'});
    }

    await batch.commit();
    return payment;
  }

  // --- Mocks to read User/Trip for Admin Dashboard ---
  Future<AppUser> getUser(String id) async {
    DocumentSnapshot doc = await _db.collection('users').doc(id).get();
    return AppUser.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<Trip> getTrip(String id) async {
    DocumentSnapshot doc = await _db.collection('trips').doc(id).get();
    return Trip.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  // --- Admin API ---
  Future<List<Reservation>> getAllReservations() async {
    QuerySnapshot snap = await _db.collection('reservations').get();
    return snap.docs.map((doc) => Reservation.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
  }
}
