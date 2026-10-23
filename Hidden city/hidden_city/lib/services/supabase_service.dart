import 'package:supabase_flutter/supabase_flutter.dart';

import 'logger_service.dart';

class SupabaseService {
  SupabaseService._();

  // The publishable key is safe for client applications. Do not put a
  // Supabase service-role/secret key in the Flutter app.
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://cpovclrarxyodmncardz.supabase.co',
  );

  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_rqqyfgBteAYYYWGykI75VA_CQUxobvp',
  );

  static bool get isConfigured =>
      url.isNotEmpty && publishableKey.isNotEmpty;

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static SupabaseClient get client => Supabase.instance.client;

  static Future<bool> initialize() async {
    if (!isConfigured) {
      AppLogger.warning(
        'Supabase is not configured. The app will run without database data.',
      );
      return false;
    }

    try {
      await Supabase.initialize(
        url: url,
        publishableKey: publishableKey,
      );

      _initialized = true;
      AppLogger.info('Supabase initialized successfully.');
      return true;
    } catch (error, stackTrace) {
      _initialized = false;
      AppLogger.error(
        'Supabase initialization failed. The app will continue without '
        'database data.',
        error,
        stackTrace,
      );
      return false;
    }
  }
}
