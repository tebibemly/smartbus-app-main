import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../services/mock_database.dart';
import 'agency_selection_screen.dart';
import 'auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _cities = MockDatabase.instance.cities;
  String? _selectedFrom;
  String? _selectedTo;

  @override
  void initState() {
    super.initState();
    _selectedFrom = _cities[0]; // Nouakchott
    _selectedTo = _cities[1]; // Nouadhibou
  }

  void _swapCities() {
    setState(() {
      final temp = _selectedFrom;
      _selectedFrom = _selectedTo;
      _selectedTo = temp;
    });
  }

  void _search() {
    if (_selectedFrom == _selectedTo) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le départ et la destination doivent être différents.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    context.read<AppState>().searchTrips(_selectedFrom!, _selectedTo!);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TransportSelectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('SmartBus'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Déconnexion',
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Section
            Container(
              padding: const EdgeInsets.only(left: 24, right: 24, top: 32, bottom: 64),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Où allez-vous ?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Réservez votre billet de bus simplement et rapidement.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            
            // Search Card (overlapping the hero section)
            Transform.translate(
              offset: const Offset(0, -40),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // From Field
                        DropdownButtonFormField<String>(
                          value: _selectedFrom,
                          onChanged: (val) => setState(() => _selectedFrom = val),
                          items: _cities.map((city) => DropdownMenuItem(value: city, child: Text(city, style: const TextStyle(fontWeight: FontWeight.w500)))).toList(),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          decoration: InputDecoration(
                            labelText: 'Ville de départ',
                            prefixIcon: Icon(Icons.my_location_rounded, color: colorScheme.secondary),
                          ),
                        ),
                        
                        // Swap Button
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            onPressed: _swapCities,
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.swap_vert_rounded, color: colorScheme.primary),
                            ),
                          ),
                        ),
                        
                        // To Field
                        DropdownButtonFormField<String>(
                          value: _selectedTo,
                          onChanged: (val) => setState(() => _selectedTo = val),
                          items: _cities.map((city) => DropdownMenuItem(value: city, child: Text(city, style: const TextStyle(fontWeight: FontWeight.w500)))).toList(),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          decoration: InputDecoration(
                            labelText: 'Ville de destination',
                            prefixIcon: Icon(Icons.location_on_rounded, color: colorScheme.primary),
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Search Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _search,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: Text('Rechercher des trajets', style: TextStyle(fontSize: 18)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Popular Destinations Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Destinations Populaires',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      children: [
                        _buildCityChip(context, 'Atar', Icons.landscape_rounded),
                        const SizedBox(width: 12),
                        _buildCityChip(context, 'Zouerate', Icons.train_rounded),
                        const SizedBox(width: 12),
                        _buildCityChip(context, 'Rosso', Icons.water_drop_rounded),
                        const SizedBox(width: 12),
                        _buildCityChip(context, 'Nouadhibou', Icons.sailing_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCityChip(BuildContext context, String cityName, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTo = cityName;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.secondary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: colorScheme.secondary, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              cityName,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
