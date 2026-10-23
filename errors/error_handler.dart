
import 'dart:ui';

import 'package:flutter/material.dart';
import '../services/logger_service.dart';

class ErrorHandler {
  ErrorHandler._();

  static bool _initialized = false;

  /// Register global error handlers once.
  static void initialize() {
    if (_initialized) return;
    _initialized = true;

    final previousFlutterHandler = FlutterError.onError;
    final previousPlatformHandler =
        PlatformDispatcher.instance.onError;

    // Catch Flutter framework errors.
    FlutterError.onError = (FlutterErrorDetails details) {
      AppLogger.error(
        'Flutter framework error',
        details.exception,
        details.stack,
      );

      // Preserve Flutter's normal error reporting.
      if (previousFlutterHandler != null) {
        previousFlutterHandler(details);
      } else {
        FlutterError.presentError(details);
      }
    };

    // Catch uncaught platform-level async errors.
    PlatformDispatcher.instance.onError = (
      Object error,
      StackTrace stack,
    ) {
      AppLogger.error(
        'Unhandled asynchronous error',
        error,
        stack,
      );

      // Do not silently swallow unhandled errors.
      if (previousPlatformHandler != null) {
        return previousPlatformHandler(error, stack);
      }

      return false;
    };
  }

  /// Display a user-friendly error message.
  ///
  /// Only pass safe messages, never raw exception
  /// strings or sensitive technical information.
  static void showErrorSnackBar(
    BuildContext context,
    String message,
  ) {
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.maybeOf(context);

    if (messenger == null) return;

    final safeMessage = message.trim().isEmpty
        ? 'Something went wrong. Please try again.'
        : message;

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(safeMessage),
            ),
          ],
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Handle recoverable application errors.
  static void handleRecoverableError(
    BuildContext context,
    String operation,
    Object error, [
    StackTrace? stackTrace,
  ]) {
    AppLogger.error(
      'Operation failed: $operation',
      error,
      stackTrace,
    );

    showErrorSnackBar(
      context,
      'Something went wrong. Please try again.',
    );
  }
}
