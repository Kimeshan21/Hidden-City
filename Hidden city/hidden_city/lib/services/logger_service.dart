import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    filter: DevelopmentFilter(),
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 0,
      lineLength: 100,
      colors: false,
      printEmojis: false,
    ),
    level: kDebugMode ? Level.debug : Level.off,
  );

  /// Redact common sensitive values from log messages.
  static String sanitize(String message) {
    var result = message;

    result = result.replaceAll(
      RegExp(r'Bearer\s+[A-Za-z0-9._~+/\-=]+', caseSensitive: false),
      'Bearer [REDACTED]',
    );

    // Capture the key and separator separately from the secret. Quoted
    // values may contain spaces, separators or escaped quote characters.
    result = result.replaceAllMapped(
      RegExp(
        r'''(["']?[\w-]*(?:password|token|secret|api[_-]?key)[\w-]*["']?)\s*([:=])\s*(?:"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|[^\s,;&}\]]+)''',
        caseSensitive: false,
      ),
      (match) => '${match.group(1)}${match.group(2)}'
          '${match.group(1)!.endsWith('"') || match.group(1)!.endsWith("'") ? ' ' : ''}'
          '[REDACTED]',
    );

    return result;
  }

  /// Debug logs: development only.
  static void debug(String message) {
    if (kDebugMode) {
      _logger.d(sanitize(message));
    }
  }

  /// Information logs: development only.
  static void info(String message) {
    if (kDebugMode) {
      _logger.i(sanitize(message));
    }
  }

  /// Warning logs: development only.
  static void warning(String message) {
    if (kDebugMode) {
      _logger.w(sanitize(message));
    }
  }

  /// Error logs: development only.
  ///
  /// Avoid printing raw exceptions and stack traces
  /// because they may contain sensitive information.
  static void error(
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    if (!kDebugMode) return;

    final safeMessage = sanitize(message);
    final errorType = error?.runtimeType.toString();

    _logger.e(
      errorType == null
          ? safeMessage
          : '$safeMessage | Type: $errorType',
    );
  }
}
