import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/discovery.dart';
import '../repositories/category_repository.dart';
import 'discovery_detail_screen.dart';
import '../widgets/discovery_card.dart';
import '../repositories/discovery_repository.dart';
import '../services/supabase_service.dart';
import '../theme/hidden_city_theme.dart';

/// OpenStreetMap-powered Explore map.
///
/// Approved discoveries come from the Supabase approved_discoveries view.
/// When Supabase credentials are not supplied, the screen remains usable as
/// an empty map so UI development can continue without exposing secrets.
class ExploreMapScreen extends StatefulWidget {
  const ExploreMapScreen({super.key, this.isActive = true});

  final bool isActive;

  @override
  State<ExploreMapScreen> createState() => _ExploreMapScreenState();
}

class _ExploreMapScreenState extends State<ExploreMapScreen> {
  // Default viewport: Durban, KwaZulu-Natal, South Africa.
  // Keep this as the opening map view; location permission must not
  // unexpectedly move the user away from the requested city view.
  static const LatLng _defaultCenter = LatLng(-29.8587, 31.0218);

  List<String> _categories = ['All'];

  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  LatLng _currentLocation = _defaultCenter;
  List<Discovery> _discoveries = const [];
  String _selectedCategory = 'All';
  bool _isLoadingLocation = true;
  bool _isLoadingDiscoveries = true;
  String? _discoveryError;
  bool _fetchingDiscoveries = false;

  @override
  void initState() {
    super.initState();
    _determinePosition();
    _loadDiscoveries();
  }

  @override
  void didUpdateWidget(covariant ExploreMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) _loadDiscoveries();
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
    if (_fetchingDiscoveries) return;
    if (!SupabaseService.isConfigured) {
      if (mounted) setState(() => _isLoadingDiscoveries = false);
      return;
    }

    _fetchingDiscoveries = true;
    setState(() {
      _isLoadingDiscoveries = true;
      _discoveryError = null;
    });
    try {
      final discoveries = await DiscoveryRepository()
          .fetchApprovedDiscoveries();

      if (!mounted) return;

      setState(() {
        _discoveries = discoveries;
        _categories = [
          'All',
          ...{
            ..._categories.where((name) => name != 'All'),
            ...discoveries.map((item) => item.categoryName).whereType<String>(),
          },
        ];
        _isLoadingDiscoveries = false;
        _discoveryError = null;
      });
      // Use the same category names as the post form, even for categories
      // that do not have approved discoveries yet.
      try {
        final categories = await CategoryRepository().fetchCategories();
        if (!mounted) return;
        setState(() {
          _categories = [
            'All',
            ...{
              ...categories.map((category) => category.name),
              ...discoveries
                  .map((item) => item.categoryName)
                  .whereType<String>(),
            },
          ];
        });
      } catch (_) {
        // Categories already present in the feed remain usable offline.
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoadingDiscoveries = false;
        _discoveryError = 'Could not load nearby discoveries.';
      });
    } finally {
      _fetchingDiscoveries = false;
    }
  }

  List<Discovery> get _filteredDiscoveries {
    final query = _searchController.text.trim().toLowerCase();

    return _discoveries.where((discovery) {
      final categoryMatches =
          _selectedCategory == 'All' ||
          discovery.categoryName?.trim().toLowerCase() ==
              _selectedCategory.trim().toLowerCase();

      final searchMatches =
          query.isEmpty ||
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
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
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
                        border: Border.all(color: HC.teal, width: 2),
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
                        child: _DiscoveryMarker(
                          color: HC.accentFor(
                            discovery.categoryName ?? 'Hidden gem',
                          ),
                        ),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: HC.lilac,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.location_city, color: HC.orange, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Durban, KwaZulu-Natal, South Africa',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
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
                          color: HC.lilacLight,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.40),
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          style: HC.fieldText,
                          cursorColor: HC.ocean,
                          decoration: InputDecoration(
                            hintText: 'Search hidden spots, dining...',
                            filled: true,
                            fillColor: Colors.white,
                            hintStyle: const TextStyle(
                              color: Color(0xFF4A6B73),
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: HC.ocean,
                            ),
                            suffixIcon: _searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    icon: const Icon(
                                      Icons.clear,
                                      color: HC.ocean,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                  ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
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
                            backgroundColor: HC.lilac,
                            selectedColor: HC.orange,
                            checkmarkColor: Colors.white,
                            labelStyle: TextStyle(
                              color: Colors.white,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: selected
                                    ? Colors.transparent
                                    : Colors.white.withValues(alpha: 0.40),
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

          if (!_isLoadingDiscoveries &&
              _discoveryError == null &&
              discoveries.isEmpty)
            Align(
              alignment: Alignment.center,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 28),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: HC.teal, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Text(
                  'No approved places match these filters.\n\n'
                  'New posts appear after admin approval.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF263238),
                    height: 1.45,
                  ),
                ),
              ),
            ),

          Positioned(
            right: 16,
            bottom: 90,
            child: IconButton.filled(
              tooltip: 'Refresh approved places',
              onPressed: _isLoadingDiscoveries ? null : _loadDiscoveries,
              icon: const Icon(Icons.refresh),
            ),
          ),

          Positioned(
            right: 16,
            bottom: 30,
            child: FloatingActionButton.small(
              backgroundColor: HC.lilac,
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
                  valueColor: AlwaysStoppedAnimation<Color>(HC.orange),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showDiscoveryDetails(BuildContext context, Discovery discovery) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.75,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DiscoveryCard(discovery: discovery),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    DiscoveryDetailScreen.open(context, discovery);
                  },
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('View full review'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
