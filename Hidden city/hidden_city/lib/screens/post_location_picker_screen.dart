import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class SelectedPostLocation {
  const SelectedPostLocation({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });
  final String name;
  final String address;
  final double latitude;
  final double longitude;
}

class _PlaceResult {
  const _PlaceResult({required this.name, required this.address, required this.point});
  final String name;
  final String address;
  final LatLng point;
}

class PostLocationPickerScreen extends StatefulWidget {
  const PostLocationPickerScreen({super.key});

  @override
  State<PostLocationPickerScreen> createState() => _PostLocationPickerScreenState();
}

class _PostLocationPickerScreenState extends State<PostLocationPickerScreen> {
  static const _userAgent = 'HiddenCity/1.0 (community discovery app)';
  final _search = TextEditingController();
  final _map = MapController();
  final List<_PlaceResult> _results = [];
  LatLng _selected = const LatLng(-29.8587, 31.0218); // Durban fallback view only.
  String? _selectedAddress;
  String? _selectedName;
  bool _searching = false;
  bool _mapReady = false;

  Future<void> _searchPlaces() async {
    final query = _search.text.trim();
    if (query.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter at least 3 characters to search.')),
      );
      return;
    }
    setState(() { _searching = true; _results.clear(); });
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': query,
        'format': 'jsonv2',
        'addressdetails': '1',
        'limit': '8',
      });
      final response = await http.get(uri, headers: {'User-Agent': _userAgent})
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw Exception('Place search is temporarily unavailable.');
      final data = jsonDecode(response.body) as List<dynamic>;
      final results = data.map((item) {
        final row = item as Map<String, dynamic>;
        final lat = double.parse(row['lat'] as String);
        final lon = double.parse(row['lon'] as String);
        final address = (row['display_name'] as String?) ?? '';
        final named = (row['name'] as String?)?.trim();
        return _PlaceResult(
          name: named?.isNotEmpty == true ? named! : address.split(',').first,
          address: address,
          point: LatLng(lat, lon),
        );
      }).toList();
      if (!mounted) return;
      setState(() => _results.addAll(results));
      if (results.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No places found. Try a street, landmark, business, or area name.')),
        );
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Search failed: $error')),
      );
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _resolvePinAddress(LatLng point) async {
    setState(() {
      _selected = point;
      _selectedAddress = null;
      _selectedName = null;
    });
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2', 'lat': point.latitude.toString(),
        'lon': point.longitude.toString(), 'zoom': '18',
      });
      final response = await http.get(uri, headers: {'User-Agent': _userAgent})
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) throw Exception('Address lookup failed.');
      final row = jsonDecode(response.body) as Map<String, dynamic>;
      final address = (row['display_name'] as String?)?.trim();
      if (!mounted) return;
      if (address == null || address.isEmpty) throw Exception('No address found for this pin.');
      setState(() {
        _selectedAddress = address;
        _selectedName = address.split(',').first.trim();
      });
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not resolve this pin: $error')),
      );
    }
  }

  void _selectResult(_PlaceResult result) {
    setState(() {
      _selected = result.point;
      _selectedAddress = result.address;
      _selectedName = result.name;
      _results.clear();
    });
    if (_mapReady) _map.move(result.point, 16);
  }

  void _confirmPin() {
    final address = _selectedAddress;
    if (address == null || address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Search for a place and select a result before confirming the pin.')),
      );
      return;
    }
    Navigator.of(context).pop(SelectedPostLocation(
      name: _selectedName ?? address.split(',').first,
      address: address,
      latitude: _selected.latitude,
      longitude: _selected.longitude,
    ));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Choose a place')),
    body: SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _searchPlaces(),
                decoration: const InputDecoration(
                  hintText: 'Search street, landmark, business…',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Search places',
              onPressed: _searching ? null : _searchPlaces,
              icon: _searching
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.search),
            ),
          ]),
        ),
        if (_results.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 190),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final result = _results[index];
                return ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(result.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(result.address, maxLines: 2, overflow: TextOverflow.ellipsis),
                  onTap: () => _selectResult(result),
                );
              },
            ),
          ),
        Expanded(
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _selected,
              initialZoom: 13,
              onMapReady: () => _mapReady = true,
              onTap: (_, point) {
                setState(() {
                  _selected = point;
                  // A manual pin move is deliberately not address-confirmed.
                  _selectedAddress = null;
                  _selectedName = null;
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.hiddencity.app',
              ),
              MarkerLayer(markers: [
                Marker(
                  point: _selected,
                  width: 44,
                  height: 44,
                  child: const Icon(Icons.location_pin, size: 44, color: Colors.red),
                ),
              ]),
              const RichAttributionWidget(
                attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(
              _selectedAddress ?? 'Search and select a place, then tap the map to fine-tune its pin.',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _selectedAddress == null ? null : _confirmPin,
              icon: const Icon(Icons.check_location_alt),
              label: const Text('Use this location'),
            ),
          ]),
        ),
      ]),
    ),
  );
}
