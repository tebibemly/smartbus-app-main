import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import 'booking_screen.dart';

class SeatSelectionScreen extends StatefulWidget {
  final Trip trip;
  final String companyName;

  const SeatSelectionScreen({super.key, required this.trip, required this.companyName});

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  Seat? selectedSeat;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadSeats(widget.trip.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Choisissez votre place'),
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        centerTitle: true,
      ),
      body: Consumer<AppState>(
        builder: (context, state, child) {
          if (state.isLoadingSeats) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text('Chargement du plan du bus...', style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            );
          }

          if (state.currentTripSeats.isEmpty) {
            return const Center(child: Text('Aucune place trouvée pour ce trajet.'));
          }

          return Column(
            children: [
              // Legend
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLegendItem(Colors.white, 'Libre', true),
                    const SizedBox(width: 24),
                    _buildLegendItem(colorScheme.primary, 'Sélection', false),
                    const SizedBox(width: 24),
                    _buildLegendItem(Colors.grey.shade300, 'Occupé', false, iconColor: Colors.grey.shade500),
                  ],
                ),
              ),

              // Bus Layout
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: const BorderRadius.all(Radius.circular(40)),
                        border: Border.all(color: Colors.grey.shade300, width: 2),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Steering Wheel / Front of bus
                          Padding(
                            padding: const EdgeInsets.only(bottom: 24.0, right: 16),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Icon(Icons.radio_button_checked, color: Colors.grey.shade400, size: 32),
                            ),
                          ),
                          const Divider(height: 1),
                          const SizedBox(height: 24),
                          
                          // Seats Matrix
                          _buildSeatRows(state.currentTripSeats, colorScheme),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom Action Bar
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, -5),
                    )
                  ],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      // Price info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Prix Total',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                            ),
                            Text(
                              '${widget.trip.price.toStringAsFixed(0)} MRU',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Continue Button
                      Expanded(
                        child: ElevatedButton(
                          onPressed: selectedSeat == null
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => BookingScreen(
                                        trip: widget.trip,
                                        seat: selectedSeat!,
                                        companyName: widget.companyName,
                                      ),
                                    ),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: colorScheme.primary,
                            disabledBackgroundColor: Colors.grey.shade300,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text(
                            selectedSeat == null 
                                ? 'Choisissez' 
                                : 'Place ${selectedSeat!.seatNumber}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label, bool hasBorder, {Color? iconColor}) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: hasBorder ? Border.all(color: Colors.grey.shade400) : null,
          ),
          child: iconColor != null ? Icon(Icons.close, size: 14, color: iconColor) : null,
        ),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildSeatRows(List<Seat> seats, ColorScheme colorScheme) {
    // Assuming 20 seats: 5 rows of 4 seats. Left: 2, Right: 2
    List<Widget> rows = [];
    int totalRows = (seats.length / 4).ceil();

    for (int r = 0; r < totalRows; r++) {
      int baseIndex = r * 4;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left side seats
              Row(
                children: [
                  _buildSeat(seats, baseIndex + 1, colorScheme),
                  const SizedBox(width: 12),
                  _buildSeat(seats, baseIndex + 2, colorScheme),
                ],
              ),
              // Aisle
              const SizedBox(width: 32),
              // Right side seats
              Row(
                children: [
                  _buildSeat(seats, baseIndex + 3, colorScheme),
                  const SizedBox(width: 12),
                  _buildSeat(seats, baseIndex + 4, colorScheme),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Column(children: rows);
  }

  Widget _buildSeat(List<Seat> seats, int seatNumber, ColorScheme colorScheme) {
    // Find the seat
    Seat? seat;
    try {
      seat = seats.firstWhere((s) => s.seatNumber == seatNumber);
    } catch (_) {
      return const SizedBox(width: 45, height: 45); // Empty space if seat not found
    }

    bool isReserved = seat.status == SeatStatus.reserved;
    bool isSelected = selectedSeat?.id == seat.id;

    Color seatColor = Colors.white;
    Color borderColor = Colors.grey.shade300;
    Color textColor = Colors.grey.shade600;

    if (isReserved) {
      seatColor = Colors.grey.shade200;
      borderColor = Colors.transparent;
      textColor = Colors.grey.shade400;
    } else if (isSelected) {
      seatColor = colorScheme.primary;
      borderColor = colorScheme.primary;
      textColor = Colors.white;
    }

    return GestureDetector(
      onTap: isReserved
          ? null
          : () {
              setState(() {
                if (isSelected) {
                  selectedSeat = null; // deselect
                } else {
                  selectedSeat = seat; // select
                }
              });
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 45,
        height: 45,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: seatColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: colorScheme.primary.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: isReserved
            ? Icon(Icons.close_rounded, color: Colors.grey.shade400, size: 20)
            : Text(
                '$seatNumber',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
      ),
    );
  }
}
