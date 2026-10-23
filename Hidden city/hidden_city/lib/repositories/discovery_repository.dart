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

      return (rows as List)
          .map((row) => Discovery.fromMap(
                Map<String, dynamic>.from(row as Map),
              ))
          .toList();
    } catch (error, stackTrace) {
      AppLogger.error(
        'Unable to load approved discoveries',
        error,
        stackTrace,
      );
      rethrow;
    }
  }
}
