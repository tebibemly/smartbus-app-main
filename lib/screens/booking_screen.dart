import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import 'ticket_screen.dart';

class BookingScreen extends StatefulWidget {
  final Trip trip;
  final Seat seat;
  final String companyName;

  const BookingScreen({
    super.key,
    required this.trip,
    required this.seat,
    required this.companyName,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  Future<void> _processBooking() async {
    final scaffoldMsg = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final appState = context.read<AppState>();
    
    final payment = await appState.bookAndPay(
      tripId: widget.trip.id,
      seatId: widget.seat.id,
    );

    if (!mounted) return;

    if (payment.status == PaymentStatus.success) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          final colorScheme = Theme.of(context).colorScheme;
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_circle, color: Colors.green, size: 48),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Paiement Validé',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Votre transaction a été traitée avec succès.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        _buildDialogRow('Montant', '${widget.trip.price.toStringAsFixed(2)} MRU', isBold: true),
                        const Divider(height: 24),
                        _buildDialogRow('Réf.', payment.reference),
                        const Divider(height: 24),
                        _buildDialogRow('Statut', 'CONFIRMÉ', color: Colors.green.shade700),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        nav.pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => TicketScreen(
                              trip: widget.trip,
                              seat: widget.seat,
                              companyName: widget.companyName,
                              payment: payment,
                              userName: appState.currentUser?.name ?? 'Inconnu',
                            ),
                          ),
                          (route) => route.isFirst,
                        );
                      },
                      child: const Text('Voir le Ticket'),
                    ),
                  )
                ],
              ),
            ),
          );
        }
      );
    } else {
      scaffoldMsg.showSnackBar(
        const SnackBar(
          content: Text('Paiement échoué. Veuillez réessayer.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Widget _buildDialogRow(String label, String value, {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
        Text(
          value, 
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color ?? Colors.black87,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Confirmation & Paiement'),
      ),
      body: Consumer<AppState>(
        builder: (context, state, child) {
          if (state.isProcessing) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 24),
                  Text(
                    'Traitement du paiement...',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.primary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Veuillez ne pas quitter cet écran',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Trip Summary Card
                Text('Résumé du Voyage', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.primary)),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.directions_bus, color: colorScheme.secondary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                widget.companyName,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildCityItem(widget.trip.departureCity, 'Départ'),
                            Icon(Icons.arrow_forward_rounded, color: Colors.grey.shade400),
                            _buildCityItem(widget.trip.destinationCity, 'Destination', isEnd: true),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.event_seat, size: 20, color: Colors.grey.shade600),
                                const SizedBox(width: 8),
                                Text(
                                  'Siège ${widget.seat.seatNumber}',
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                                ),
                              ],
                            ),
                            Text(
                              '${widget.trip.price.toStringAsFixed(2)} MRU',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Passenger Info
                Text('Détails du Passager', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.primary)),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: colorScheme.primary.withOpacity(0.1), shape: BoxShape.circle),
                              child: Icon(Icons.person, color: colorScheme.primary),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.currentUser?.name ?? 'Inconnu',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    state.currentUser?.phone ?? 'Non spécifié',
                                    style: TextStyle(color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Payment Button
                ElevatedButton(
                  onPressed: _processBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981), // Emerald Green
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_outline, size: 20),
                      const SizedBox(width: 12),
                      const Text('Payer de manière sécurisée', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Ceci est une simulation académique. Aucun montant réel ne sera prélevé.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey, fontSize: 13),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCityItem(String city, String label, {bool isEnd = false}) {
    return Column(
      crossAxisAlignment: isEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        Text(
          city,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
