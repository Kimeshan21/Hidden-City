import 'package:supabase_flutter/supabase_flutter.dart';

import 'logger_service.dart';
import 'supabase_service.dart';

class AuthService {
  AuthService._();

  static SupabaseClient get _client => SupabaseService.client;

  static User? get currentUser => SupabaseService.isInitialized
      ? _client.auth.currentUser
      : null;

  static Stream<AuthState> get authStateChanges =>
      _client.auth.onAuthStateChange;

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      AppLogger.info('User signed in successfully.');
      return response;
    } on AuthException catch (error, stackTrace) {
      AppLogger.error('Supabase sign-in failed.', error, stackTrace);
      rethrow;
    }
  }

  static Future<bool> isUsernameAvailable(String username) async {
    final result = await _client.rpc(
      'is_username_available',
      params: {'candidate_username': username.trim()},
    );
    return result == true;
  }

  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String displayName,
    String? username,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'display_name': displayName.trim(),
          if (username != null && username.trim().isNotEmpty)
            'username': username.trim(),
        },
      );
      AppLogger.info('Supabase sign-up completed.');
      return response;
    } on AuthException catch (error, stackTrace) {
      AppLogger.error('Supabase sign-up failed.', error, stackTrace);
      rethrow;
    }
  }

  static Future<void> signOut() async {
    try {
      await _client.auth.signOut();
      AppLogger.info('User signed out.');
    } on AuthException catch (error, stackTrace) {
      AppLogger.error('Supabase sign-out failed.', error, stackTrace);
      rethrow;
    }
  }
}
