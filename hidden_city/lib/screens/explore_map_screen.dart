import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/discovery.dart';
import '../repositories/discovery_repository.dart';
import '../services/supabase_service.dart';
import '../theme/hidden_city_theme.dart';

/// OpenStreetMap-powered Explore map.
///
/// Approved discoveries come from the Supabase approved_discoveries view.
/// When Supabase credentials are not supplied, the screen remains usable as
/// an empty map so UI development can continue without exposing secrets.
class ExploreMapScreen extends StatefulWidget {
  const ExploreMapScreen({super.key});

  @override
  State<ExploreMapScreen> createState() => _ExploreMapScreenState();
}

class _ExploreMapScreenState extends State<ExploreMapScreen> {
  // Default viewport: Durban, KwaZulu-Natal, South Africa.
  // Keep this as the opening map view; location permission must not
  // unexpectedly move the user away from the requested city view.
  static const LatLng _defaultCenter = LatLng(-29.8587, 31.0218);

  static const List<String> _categories = [
    'All',
    'Food & Drinks',
    'Markets',
    'Parks & Nature',
    'Animals & Wildlife',
    'Activities',
    'Other',
  ];

  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  LatLng _currentLocation = _defaultCenter;
  List<Discovery> _discoveries = const [];
  String _selectedCategory = 'All';
  bool _isLoadingLocation = true;
  bool _isLoadingDiscoveries = true;
  String? _discoveryError;

  @override
  void initState() {
    super.initState();
    _determinePosition();
    _loadDiscoveries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _determinePosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (mounted) setState(() => _isLoadingLocation = false);
        return;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) setState(() => _isLoadingLocation = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;

      final location = LatLng(position.latitude, position.longitude);

      setState(() {
        _currentLocation = location;
        _isLoadingLocation = false;
      });

      // The map stays centred on Durban by default. Users can tap the
      // location button to move to their current position when desired.
    } catch (_) {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _loadDiscoveries() async {
    if (!SupabaseService.isConfigured) {
      if (mounted) setState(() => _isLoadingDiscoveries = false);
      return;
    }

    try {
      final discoveries =
          await DiscoveryRepository().fetchApprovedDiscoveries();

      if (!mounted) return;

      setState(() {
        _discoveries = discoveries;
        _isLoadingDiscoveries = false;
        _discoveryError = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoadingDiscoveries = false;
        _discoveryError = 'Could not load nearby discoveries.';
      });
    }
  }

  List<Discovery> get _filteredDiscoveries {
    final query = _searchController.text.trim().toLowerCase();

    return _discoveries.where((discovery) {
      final categoryMatches = _selectedCategory == 'All' ||
          discovery.categoryName == _selectedCategory;

      final searchMatches = query.isEmpty ||
          discovery.title.toLowerCase().contains(query) ||
          (discovery.description).toLowerCase().contains(query) ||
          (discovery.categoryName ?? '').toLowerCase().contains(query) ||
          (discovery.locationName ?? '').toLowerCase().contains(query);

      return categoryMatches && searchMatches;
    }).toList();
  }

  void _recenterMap() {
    _mapController.move(_currentLocation, 14.5);
  }

  @override
  Widget build(BuildContext context) {
    final discoveries = _filteredDiscoveries;

    return Scaffold(
      backgroundColor: HC.cream,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _defaultCenter,
              initialZoom: 12.5,
              minZoom: 3,
              maxZoom: 19,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.hiddencity.app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _currentLocation,
                    width: 50,
                    height: 50,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: HC.teal.withValues(alpha: 0.25),
                        border: Border.all(
                          color: HC.teal,
                          width: 2,
                        ),
                      ),
                      child: const Center(
                        child: CircleAvatar(
                          radius: 8,
                          backgroundColor: HC.teal,
                        ),
                      ),
                    ),
                  ),
                  ...discoveries.map(
                    (discovery) => Marker(
                      point: discovery.location,
                      width: 52,
                      height: 52,
                      child: GestureDetector(
                        onTap: () => _showDiscoveryDetails(context, discovery),
                        child: _DiscoveryMarker(color: HC.accentFor(discovery.categoryName ?? 'Hidden gem')),
                      ),
                    ),
                  ),
                ],
              ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),

          // Search and category controls.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: HC.purpleDeep.withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.location_city, color: HC.orange, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Durban, KwaZulu-Natal, South Africa',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Search hidden spots, dining...',
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.60),
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Colors.white70,
                            ),
                            suffixIcon: _searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    icon: const Icon(
                                      Icons.clear,
                                      color: Colors.white70,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                  ),
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _categories.map((category) {
                        final selected = _selectedCategory == category;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(category),
                            selected: selected,
                            onSelected: (_) {
                              setState(() => _selectedCategory = category);
                            },
                            backgroundColor: HC.purpleDeep.withValues(alpha: 0.85),
                            selectedColor: HC.orange,
                            checkmarkColor: Colors.white,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : Colors.white70,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: selected
                                    ? Colors.transparent
                                    : Colors.white.withValues(alpha: 0.20),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_isLoadingDiscoveries)
            const Positioned(
              top: 150,
              left: 20,
              right: 20,
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Text('Loading discoveries...'),
                ),
              ),
            ),

          if (_discoveryError != null)
            Positioned(
              top: 150,
              left: 20,
              right: 20,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(_discoveryError!),
                ),
              ),
            ),

          Positioned(
            right: 16,
            bottom: 30,
            child: FloatingActionButton.small(
              backgroundColor: HC.purple,
              onPressed: _recenterMap,
              child: const Icon(Icons.my_location, color: Colors.white),
            ),
          ),

          if (_isLoadingLocation)
            const Positioned(
              top: 120,
              right: 20,
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(HC.orange),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showDiscoveryDetails(
    BuildContext context,
    Discovery discovery,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: HC.purpleDeep,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: HC.orange.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.place,
                        color: HC.orange,
                        size: 42,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            discovery.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (discovery.categoryName != null)
                            Text(
                              discovery.categoryName!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            discovery.locationName ?? 'Nearby discovery',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _confirmationLabel(discovery.lastConfirmedAt),
                            style: const TextStyle(
                              color: HC.amber,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  discovery.description,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HC.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text(
                      'Explore Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _confirmationLabel(DateTime confirmedAt) {
  final age = DateTime.now().difference(confirmedAt);

  if (age.inMinutes < 60) return 'Confirmed ${age.inMinutes}m ago';
  if (age.inHours < 24) return 'Confirmed ${age.inHours}h ago';
  return 'Confirmed ${age.inDays}d ago';
}

class _DiscoveryMarker extends StatelessWidget {
  const _DiscoveryMarker({this.color = HC.orange});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.40),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: const Center(
        child: Icon(Icons.place, color: Colors.white, size: 24),
      ),
    );
  }
}
