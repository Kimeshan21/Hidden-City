import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/discovery.dart';
import '../services/logger_service.dart';

class DiscoveryRepository {
  final SupabaseClient _client;

  DiscoveryRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<List<Discovery>> fetchApprovedDiscoveries() async {
    try {
      final rows = await _client
          .from('approved_discoveries')
          .select()
          .order('last_confirmed_at', ascending: false);

      final posts = rows.map((row) => Map<String, dynamic>.from(row)).toList();
      // Older deployed views omit image_path. Uploads are stored separately,
      // so resolve missing photos by post ID rather than relying on that view.
      final missingImageIds = posts
          .where(
            (post) =>
                (post['image_path'] as String?)?.trim().isNotEmpty != true,
          )
          .map((post) => post['id'] as String)
          .toList();
      if (missingImageIds.isNotEmpty) {
        final images = await _client
            .from('post_images')
            .select('post_id, storage_path')
            .inFilter('post_id', missingImageIds)
            .order('display_order', ascending: true)
            .order('created_at', ascending: true);
        final pathsByPost = <String, String>{};
        for (final image in images) {
          final path = (image['storage_path'] as String?)?.trim();
          if (path != null && path.isNotEmpty) {
            pathsByPost.putIfAbsent(image['post_id'] as String, () => path);
          }
        }
        for (final post in posts) {
          if (pathsByPost.containsKey(post['id'])) {
            post['image_path'] = pathsByPost[post['id']];
          }
        }
      }
      return posts.map(Discovery.fromMap).toList();
    } catch (error, stackTrace) {
      AppLogger.error('Unable to load approved discoveries', error, stackTrace);
      rethrow;
    }
  }
}
