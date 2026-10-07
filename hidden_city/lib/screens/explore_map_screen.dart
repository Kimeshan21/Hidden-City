import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/discovery.dart';
import '../repositories/discovery_repository.dart';
import '../services/supabase_service.dart';

/// OpenStreetMap-powered map for the Hidden City Explore screen.
///
/// Discovery data is local for now so the map can be tested independently.
/// It can later be replaced with the Supabase approved_discoveries view.
class ExploreMapScreen extends StatefulWidget {
  const ExploreMapScreen({super.key});

  @override
  State<ExploreMapScreen> createState() => _ExploreMapScreenState();
}

class _ExploreMapScreenState extends State<ExploreMapScreen> {
  static const LatLng _defaultCenter = LatLng(-29.8587, 31.0218);

  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  LatLng _currentLocation = _defaultCenter;
  bool _isLoadingLocation = true;
  String _selectedCategory = 'All';
  List<Discovery> _discoveries = const [];
  bool _isLoadingDiscoveries = true;
  String? _discoveryError;

  final List<_DiscoveryPin> _discoveries = const [
    _DiscoveryPin(
      title: 'Street Tacos Pop-Up',
      category: 'Food',
      location: LatLng(-29.8587, 31.0218),
      distance: '0.4 km away',
      status: 'Active Now',
      likes: 24,
      rating: 4.8,
      icon: Icons.restaurant,
      color: Colors.deepOrange,
      imageUrl:
          'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=500',
    ),
    _DiscoveryPin(
      title: 'Secret Viewpoint',
      category: 'Nature',
      location: LatLng(-29.8500, 31.0250),
      distance: '1.2 km away',
      status: 'Open 24/7',
      likes: 42,
      rating: 4.9,
      icon: Icons.terrain,
      color: Colors.teal,
      imageUrl:
          'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=500',
    ),
  ];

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

      _mapController.move(location, 14.5);
    } catch (_) {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _loadDiscoveries() async {
    if (!SupabaseService.isConfigured) {
      if (mounted) {
        setState(() => _isLoadingDiscoveries = false);
      }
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
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: _defaultCenter,
              initialZoom: 14.5,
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
                        color: Colors.blueAccent.withOpacity(0.25),
                        border: Border.all(
                          color: Colors.blueAccent,
                          width: 2,
                        ),
                      ),
                      child: const Center(
                        child: CircleAvatar(
                          radius: 8,
                          backgroundColor: Colors.blueAccent,
                        ),
                      ),
                    ),
                  ),
                  ..._filteredDiscoveries.map(
                    (discovery) => Marker(
                      point: discovery.location,
                      width: 52,
                      height: 52,
                      child: GestureDetector(
                        onTap: () => _showDiscoveryDetails(context, discovery),
                        child: const _DiscoveryMarker(),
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
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.20),
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Search hidden spots, dining...',
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.60),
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
                      children: ['All', 'Food', 'Nature', 'Events'].map((cat) {
                        final selected = _selectedCategory == cat;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(cat),
                            selected: selected,
                            onSelected: (_) {
                              setState(() => _selectedCategory = cat);
                            },
                            backgroundColor: Colors.black.withOpacity(0.50),
                            selectedColor: Colors.deepOrangeAccent,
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
                                    : Colors.white.withOpacity(0.20),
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
          Positioned(
            right: 16,
            bottom: 30,
            child: FloatingActionButton.small(
              backgroundColor: const Color(0xFF1F1F1F),
              onPressed: _recenterMap,
              child: const Icon(Icons.my_location, color: Colors.white),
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
                  child: Text('Could not load nearby discoveries.'),
                ),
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
                      AlwaysStoppedAnimation<Color>(Colors.deepOrangeAccent),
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
      backgroundColor: const Color(0xFF1E1E1E),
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
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        discovery.imageUrl,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 90,
                          height: 90,
                          color: Colors.grey.shade800,
                          child: const Icon(
                            Icons.image_not_supported,
                            color: Colors.white38,
                          ),
                        ),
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
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Recent',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '•  ${discovery.locationName ?? 'Nearby'}',
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.teal.withOpacity(0.20),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              \${_confirmationLabel(discovery.lastConfirmedAt)},
                              style: const TextStyle(
                                color: Colors.tealAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrangeAccent,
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
  const _DiscoveryMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.deepOrangeAccent,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.deepOrangeAccent.withOpacity(0.40),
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
