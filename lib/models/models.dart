import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String name;
  final String phone;
  final String role; // 'user' or 'admin'

  AppUser({required this.id, required this.name, required this.phone, this.role = 'user'});

  factory AppUser.fromMap(Map<String, dynamic> data, String id) {
    return AppUser(
      id: id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      role: data['role'] ?? 'user',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'role': role,
    };
  }
}

class Company {
  final String id;
  final String name;

  Company({required this.id, required this.name});

  factory Company.fromMap(Map<String, dynamic> data, String id) {
    return Company(
      id: id,
      name: data['name'] ?? '',
    );
  }
  
  Map<String, dynamic> toMap() => {'name': name};
}

class Trip {
  final String id;
  final String companyId;
  final String departureCity;
  final String destinationCity;
  final DateTime date;
  final double price;
  final int totalSeats;

  Trip({
    required this.id,
    required this.companyId,
    required this.departureCity,
    required this.destinationCity,
    required this.date,
    required this.price,
    required this.totalSeats,
  });

  factory Trip.fromMap(Map<String, dynamic> data, String id) {
    return Trip(
      id: id,
      companyId: data['companyId'] ?? '',
      departureCity: data['departureCity'] ?? '',
      destinationCity: data['destinationCity'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      price: (data['price'] ?? 0).toDouble(),
      totalSeats: data['totalSeats'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'companyId': companyId,
      'departureCity': departureCity,
      'destinationCity': destinationCity,
      'date': Timestamp.fromDate(date),
      'price': price,
      'totalSeats': totalSeats,
    };
  }
}

enum SeatStatus { available, reserved }

class Seat {
  final String id;
  final String tripId;
  final int seatNumber;
  SeatStatus status;

  Seat({
    required this.id,
    required this.tripId,
    required this.seatNumber,
    this.status = SeatStatus.available,
  });

  factory Seat.fromMap(Map<String, dynamic> data, String id) {
    return Seat(
      id: id,
      tripId: data['tripId'] ?? '',
      seatNumber: data['seatNumber'] ?? 0,
      status: data['status'] == 'reserved' ? SeatStatus.reserved : SeatStatus.available,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tripId': tripId,
      'seatNumber': seatNumber,
      'status': status == SeatStatus.reserved ? 'reserved' : 'available',
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Seat && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

enum ReservationStatus { pending, confirmed, cancelled }

class Reservation {
  final String id;
  final String userId;
  final String tripId;
  final String seatId;
  ReservationStatus status;

  Reservation({
    required this.id,
    required this.userId,
    required this.tripId,
    required this.seatId,
    this.status = ReservationStatus.pending,
  });

  factory Reservation.fromMap(Map<String, dynamic> data, String id) {
    ReservationStatus status = ReservationStatus.pending;
    if (data['status'] == 'confirmed') status = ReservationStatus.confirmed;
    if (data['status'] == 'cancelled') status = ReservationStatus.cancelled;

    return Reservation(
      id: id,
      userId: data['userId'] ?? '',
      tripId: data['tripId'] ?? '',
      seatId: data['seatId'] ?? '',
      status: status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'tripId': tripId,
      'seatId': seatId,
      'status': status.name,
    };
  }
}

enum PaymentStatus { success, failed, pending }

class Payment {
  final String id;
  final String reservationId;
  final String reference;
  PaymentStatus status;

  Payment({
    required this.id,
    required this.reservationId,
    required this.reference,
    this.status = PaymentStatus.pending,
  });

  factory Payment.fromMap(Map<String, dynamic> data, String id) {
    PaymentStatus status = PaymentStatus.pending;
    if (data['status'] == 'success') status = PaymentStatus.success;
    if (data['status'] == 'failed') status = PaymentStatus.failed;

    return Payment(
      id: id,
      reservationId: data['reservationId'] ?? '',
      reference: data['reference'] ?? '',
      status: status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'reservationId': reservationId,
      'reference': reference,
      'status': status.name,
    };
  }
}
