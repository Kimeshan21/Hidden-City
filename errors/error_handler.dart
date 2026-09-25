import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/logger_service.dart';

class ErrorHandler {
  /// Initializes global exception catching for async and framework errors
  static void initialize() {
    // Intercept Flutter framework / UI errors
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      AppLogger.error('Flutter Framework Error', details.exception, details.stack);
    };

    // Intercept unhandled asynchronous errors
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      AppLogger.error('Unhandled Async Error', error, stack);
      return true;
    };
  }

  /// Displays non-fatal errors to the user via SnackBar
  static void showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}