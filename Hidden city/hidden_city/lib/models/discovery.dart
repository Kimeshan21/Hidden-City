import 'package:latlong2/latlong.dart';

class Discovery {
  final String id;
  final String title;
  final String description;
  final String? categoryName;
  final LatLng location;
  final String? locationName;
  final String? address;
  final DateTime lastConfirmedAt;
  final DateTime createdAt;
  final String? authorName;
  final String? authorAvatar;
  final String? imagePath;

  const Discovery({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryName,
    required this.location,
    required this.locationName,
    required this.address,
    required this.lastConfirmedAt,
    required this.createdAt,
    required this.authorName,
    required this.authorAvatar,
    required this.imagePath,
  });

  factory Discovery.fromMap(Map<String, dynamic> map) {
    return Discovery(
      id: map['id'] as String,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      categoryName: map['category_name'] as String?,
      location: LatLng(
        (map['latitude'] as num).toDouble(),
        (map['longitude'] as num).toDouble(),
      ),
      locationName: map['location_name'] as String?,
      address: map['address'] as String?,
      lastConfirmedAt: DateTime.parse(map['last_confirmed_at'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      authorName: map['author_name'] as String?,
      authorAvatar: map['author_avatar'] as String?,
      imagePath: map['image_path'] as String?,
    );
  }
}
