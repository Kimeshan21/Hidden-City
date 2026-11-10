import 'dart:convert';
import 'package:http/http.dart' as http;

/// OpenStreetMap screening for a user-selected place. Map data is only a
/// signal; administrators must still independently review real-world access.
class LocationAssessment {
  const LocationAssessment({required this.latitude, required this.longitude, required this.address, required this.pedestrianAccessDetected, required this.accessSummary});
  final double latitude;
  final double longitude;
  final String address;
  final bool pedestrianAccessDetected;
  final String accessSummary;
}

class PostLocationValidator {
  static const _userAgent = 'HiddenCity/1.0 (community discovery app)';

  Future<LocationAssessment> assessSelectedLocation(
    double latitude,
    double longitude, {
    String? address,
  }) async {
    final resolvedAddress = address?.trim().isNotEmpty == true
        ? address!.trim()
        : await _reverseGeocode(latitude, longitude);
    final access = await _checkPedestrianInfrastructure(latitude, longitude);
    return LocationAssessment(
      latitude: latitude,
      longitude: longitude,
      address: resolvedAddress,
      pedestrianAccessDetected: access,
      accessSummary: access
        ? 'OpenStreetMap shows pedestrian infrastructure nearby. Check the actual route and conditions before submitting.'
        : 'Pedestrian access could not be confirmed from map data. Do not assume the location is safe; choose another location or request review.',
    );
  }

  Future<String> _reverseGeocode(double lat, double lon) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2', 'lat': lat.toString(), 'lon': lon.toString(),
      'zoom': '18', 'addressdetails': '1',
    });
    final response = await http.get(uri, headers: {'User-Agent': _userAgent}).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) throw Exception('Could not identify the address for this location.');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final result = (data['display_name'] as String?)?.trim();
    if (result == null || result.isEmpty) throw Exception('No address was found for this location.');
    return result;
  }

  Future<bool> _checkPedestrianInfrastructure(double lat, double lon) async {
    final query = '[out:json][timeout:8];(way(around:80,$lat,$lon)["highway"~"footway|pedestrian|path|steps|living_street"];way(around:80,$lat,$lon)["foot"!="no"]["highway"~"residential|service|tertiary|unclassified"];);out 1;';
    try {
      final response = await http.post(
        Uri.https('overpass-api.de', '/api/interpreter'),
        headers: {'User-Agent': _userAgent, 'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'data': query},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return false;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['elements'] as List<dynamic>? ?? const []).isNotEmpty;
    } catch (_) {
      return false; // Unknown data is never treated as safe access.
    }
  }
}
