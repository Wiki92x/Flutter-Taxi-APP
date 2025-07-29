// lib/utils/app_logger.dart
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// A utility class for standardized logging across the app
class AppLogger {
  static bool _enableLogging = true;
  static const String _defaultTag = 'AhmedTaxi';

  // Log levels for different types of messages
  static const int _levelInfo = 0;
  static const int _levelDebug = 1;
  static const int _levelWarning = 2;
  static const int _levelError = 3;
  static const int _levelCritical = 4;

  // Emoji prefixes for different log types
  static const Map<int, String> _prefixes = {
    _levelInfo: '💡 INFO: ',
    _levelDebug: '🔍 DEBUG: ',
    _levelWarning: '⚠️ WARNING: ',
    _levelError: '❌ ERROR: ',
    _levelCritical: '🔥 CRITICAL: ',
  };

  // Enable or disable logging (useful for production builds)
  static void enableLogging(bool enabled) {
    _enableLogging = enabled;
  }

  // Print info level logs
  static void info(String message, {String tag = _defaultTag}) {
    _log(message, _levelInfo, tag);
  }

  // Print debug level logs
  static void debug(String message, {String tag = _defaultTag}) {
    _log(message, _levelDebug, tag);
  }

  // Print warning level logs
  static void warning(String message, {String tag = _defaultTag, Object? error, StackTrace? stackTrace}) {
    _log(message, _levelWarning, tag, error: error, stackTrace: stackTrace);
  }

  // Print error level logs
  static void error(String message, {String tag = _defaultTag, Object? error, StackTrace? stackTrace}) {
    _log(message, _levelError, tag, error: error, stackTrace: stackTrace);
  }

  // Print critical level logs
  static void critical(String message, {String tag = _defaultTag, Object? error, StackTrace? stackTrace}) {
    _log(message, _levelCritical, tag, error: error, stackTrace: stackTrace);
  }

  // Common logging method with standard formatting
  static void _log(String message, int level, String tag, {Object? error, StackTrace? stackTrace}) {
    if (!_enableLogging && !kDebugMode) return;
    
    final prefix = _prefixes[level] ?? '';
    final formattedMessage = '$prefix$message';
    
    // In debug mode, use developer.log for better formatting in DevTools
    if (kDebugMode) {
      developer.log(
        formattedMessage,
        name: tag,
        error: error,
        stackTrace: stackTrace,
      );
    } else {
      // In release mode, use print with a simpler format
      print('[$tag] $formattedMessage');
      if (error != null) print('[$tag] Error: $error');
      if (stackTrace != null) print('[$tag] Stack trace: $stackTrace');
    }
  }
  
  // Log method entry
  static void enter(String method, {String tag = _defaultTag}) {
    _log('Entering $method', _levelDebug, tag);
  }
  
  // Log method exit
  static void exit(String method, {String tag = _defaultTag}) {
    _log('Exiting $method', _levelDebug, tag);
  }
  
  // Log a network request
  static void networkRequest(String url, String method, {String tag = 'Network'}) {
    _log('$method request to $url', _levelInfo, tag);
  }
  
  // Log a network response
  static void networkResponse(String url, int statusCode, {String tag = 'Network'}) {
    final level = statusCode >= 400 ? _levelError : _levelInfo;
    _log('Response from $url with status $statusCode', level, tag);
  }
}
