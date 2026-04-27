import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import 'home_screen.dart';

class TicketScreen extends StatelessWidget {
  final Trip trip;
  final Seat seat;
  final String companyName;
  final Payment payment;
  final String userName;

  const TicketScreen({
    super.key,
    required this.trip,
    required this.seat,
    required this.companyName,
    required this.payment,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Billet Électronique'),
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        centerTitle: true,
        automaticallyImplyLeading: false, // User should use the back to home button
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Success Message
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 28),
                  const SizedBox(width: 8),
                  Text(
                    'Paiement Validé',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Ticket Card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Top header - Company
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(24),
                          topRight: Radius.circular(24),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.directions_bus_rounded, color: Colors.white.withOpacity(0.9), size: 32),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              companyName.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Main info
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Route
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildRouteInfo(trip.departureCity, 'DÉPART', CrossAxisAlignment.start),
                              Icon(Icons.arrow_forward_rounded, color: Colors.grey.shade300, size: 32),
                              _buildRouteInfo(trip.destinationCity, 'ARRIVÉE', CrossAxisAlignment.end),
                            ],
                          ),
                          const SizedBox(height: 32),
                          
                          // Passenger & Date
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildDetailItem('PASSAGER', userName.toUpperCase()),
                              _buildDetailItem('DATE', DateFormat('dd MMM yyyy').format(trip.date), alignment: CrossAxisAlignment.end),
                            ],
                          ),
                          const SizedBox(height: 24),
                          
                          // Time & Seat
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildDetailItem('HEURE', DateFormat('HH:mm').format(trip.date)),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'SIÈGE',
                                    style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: colorScheme.primary.withOpacity(0.3)),
                                    ),
                                    child: Text(
                                      '${seat.seatNumber}',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    // Dotted divider
                    Row(
                      children: [
                        _buildCutout(true),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Flex(
                                direction: Axis.horizontal,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                mainAxisSize: MainAxisSize.max,
                                children: List.generate(
                                  (constraints.constrainWidth() / 10).floor(),
                                  (index) => SizedBox(
                                    width: 5,
                                    height: 2,
                                    child: DecoratedBox(decoration: BoxDecoration(color: Colors.grey.shade300)),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        _buildCutout(false),
                      ],
                    ),
                    
                    // Barcode stub
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Text(
                            'RÉFÉRENCE DE RÉSERVATION',
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            payment.reference,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 3),
                          ),
                          const SizedBox(height: 24),
                          // Simulated Barcode
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(30, (index) {
                              // Randomly generate bars of different widths for the fake barcode
                              final widths = [2.0, 4.0, 1.0, 3.0, 5.0];
                              final width = widths[(index * 7 + 3) % widths.length];
                              return Container(
                                width: width,
                                height: 60,
                                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                color: Colors.black87,
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Action Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Navigate back to Home
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const HomeScreen()),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.home_rounded),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('Retour à l\'accueil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRouteInfo(String city, String label, CrossAxisAlignment alignment) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.2),
        ),
        const SizedBox(height: 8),
        Text(
          city,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value, {CrossAxisAlignment alignment = CrossAxisAlignment.start}) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.2),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildCutout(bool isLeft) {
    return Container(
      height: 30,
      width: 15,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC), // matches default light surface color (Slate 50)
        borderRadius: isLeft
            ? const BorderRadius.only(topRight: Radius.circular(15), bottomRight: Radius.circular(15))
            : const BorderRadius.only(topLeft: Radius.circular(15), bottomLeft: Radius.circular(15)),
      ),
    );
  }
}
