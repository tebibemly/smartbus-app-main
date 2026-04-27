import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_state.dart';

class AdminSeatManagerScreen extends StatefulWidget {
  final Trip trip;

  const AdminSeatManagerScreen({super.key, required this.trip});

  @override
  State<AdminSeatManagerScreen> createState() => _AdminSeatManagerScreenState();
}

class _AdminSeatManagerScreenState extends State<AdminSeatManagerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadSeats(widget.trip.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('${widget.trip.departureCity} ➔ ${widget.trip.destinationCity}'),
        backgroundColor: Colors.blueGrey[900],
      ),
      body: Consumer<AppState>(
        builder: (context, state, child) {
          if (state.isLoadingSeats) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.currentTripSeats.isEmpty) {
            return const Center(child: Text("No seats generated for this trip"));
          }

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blueGrey[50],
                width: double.infinity,
                child: const Text(
                  'Tap on a seat to force change its state\n(Available ↔ Reserved)',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1,
                  ),
                  itemCount: state.currentTripSeats.length,
                  itemBuilder: (context, index) {
                    final seat = state.currentTripSeats[index];
                    final isAvailable = seat.status == SeatStatus.available;

                    return GestureDetector(
                      onTap: () async {
                        await state.toggleAdminSeat(seat.id);
                        // Refresh the UI to pull new statuses
                        if (mounted) {
                          state.loadSeats(widget.trip.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Seat ${seat.seatNumber} marked as ${isAvailable ? "RESERVED" : "AVAILABLE"}'),
                              duration: const Duration(seconds: 1),
                              backgroundColor: isAvailable ? Colors.orange : Colors.green,
                            )
                          );
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isAvailable ? Colors.white : Colors.grey[300],
                          border: Border.all(
                            color: isAvailable ? Colors.green : Colors.grey,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            '${seat.seatNumber}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isAvailable ? Colors.green[700] : Colors.grey[600],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
