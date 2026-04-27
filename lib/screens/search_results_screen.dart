import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import 'seat_selection_screen.dart';

class SearchResultsScreen extends StatelessWidget {
  final String selectedAgencyId;
  final String selectedAgencyName;

  const SearchResultsScreen({
    super.key, 
    required this.selectedAgencyId, 
    required this.selectedAgencyName
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Trajets disponibles', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.white70)),
            Text(selectedAgencyName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
        elevation: 0,
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AppState>(
        builder: (context, state, child) {
          if (state.isSearching) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text('Recherche des trajets...', style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            );
          }

          final filteredTrips = state.searchResults.where((t) => t.companyId == selectedAgencyId).toList();

          if (filteredTrips.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off_rounded, size: 80, color: Colors.grey.shade300),
                    const SizedBox(height: 24),
                    Text(
                      'Aucun trajet trouvé',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colorScheme.primary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Il n\'y a actuellement aucun trajet disponible pour cette agence aux dates sélectionnées.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Retour aux recherches'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary.withOpacity(0.1),
                        foregroundColor: colorScheme.primary,
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            itemCount: filteredTrips.length,
            itemBuilder: (context, index) {
              final trip = filteredTrips[index];
              return _buildTripCard(context, trip, colorScheme);
            },
          );
        },
      ),
    );
  }

  Widget _buildTripCard(BuildContext context, Trip trip, ColorScheme colorScheme) {
    final isMorning = trip.date.hour < 12;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SeatSelectionScreen(trip: trip, companyName: selectedAgencyName),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Time & Price
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded, color: colorScheme.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('HH:mm').format(trip.date),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${trip.price.toStringAsFixed(0)} MRU',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF10B981), // Emerald green
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Route line
                Row(
                  children: [
                    Column(
                      children: [
                        Icon(Icons.my_location_rounded, size: 16, color: colorScheme.secondary),
                        Container(
                          width: 2,
                          height: 24,
                          color: Colors.grey.shade300,
                        ),
                        Icon(Icons.location_on_rounded, size: 16, color: colorScheme.primary),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip.departureCity,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            trip.destinationCity,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(),
                ),
                
                // Footer details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_month_rounded, size: 18, color: Colors.grey.shade500),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('MMM dd, yyyy').format(trip.date),
                          style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isMorning ? Colors.orange.shade50 : colorScheme.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isMorning ? Colors.orange.shade200 : colorScheme.primary.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isMorning ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded,
                            size: 14,
                            color: isMorning ? Colors.orange.shade700 : colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isMorning ? 'Matin' : 'Soir',
                            style: TextStyle(
                              color: isMorning ? Colors.orange.shade700 : colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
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
      ),
    );
  }
}
