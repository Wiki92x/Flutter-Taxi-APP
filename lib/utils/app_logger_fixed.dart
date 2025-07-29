// lib/utils/app_logger_fixed.dart
import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

/// A production-ready logger for Ahmed Taxi app
/// Supports console output, file logging, and structured logs for easier debugging
class AppLogger {
  static bool _enableLogging = true;
  static bool _enableFileLogging = false;
  static const String _defaultTag = 'AhmedTaxi';
  static final List<String> _logBuffer = [];
  static const int _maxBufferSize = 1000; // Max number of logs to keep in memory
  static Directory? _logDirectory;
  static File? _currentLogFile;
  static final DateFormat _dateFormatter = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');

  // Log levels for different types of messages
  static const int _levelInfo = 0;
  static const int _levelDebug = 1;
  static const int _levelWarning = 2;
  static const int _levelError = 3;
  static const int _levelCritical = 4;

  // Emoji prefixes for different log types for better visibility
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
  
  // Print trace level logs (most verbose, for detailed tracing)
  static void trace(String message, {String tag = _defaultTag}) {
    _log(message, _levelDebug, tag);
  }

  // Initialize file logging system
  static Future<void> initFileLogging() async {
    try {
      if (!_enableFileLogging) return;
      
      final appDir = await getApplicationDocumentsDirectory();
      _logDirectory = Directory('${appDir.path}/logs');
      
      if (!await _logDirectory!.exists()) {
        await _logDirectory!.create(recursive: true);
      }
      
      final now = DateTime.now();
      final fileName = 'ahmed_taxi_${now.year}-${now.month}-${now.day}.log';
      _currentLogFile = File('${_logDirectory!.path}/$fileName');
      
      info('File logging initialized', tag: 'Logger');
    } catch (e) {
      print('Failed to initialize file logging: $e');
      _enableFileLogging = false;
    }
  }
  
  // Enable or disable file logging
  static void enableFileLogging(bool enabled) {
    _enableFileLogging = enabled;
    if (enabled && _logDirectory == null) {
      initFileLogging();
    }
  }
  
  // Get all logs as a single string (useful for sharing logs)
  static String getLogsAsText() {
    return _logBuffer.join('\n');
  }
  
  // Common logging method with standard formatting
  static void _log(String message, int level, String tag, {Object? error, StackTrace? stackTrace}) {
    if (!_enableLogging && !kDebugMode) return;
    
    final now = _dateFormatter.format(DateTime.now());
    final prefix = _prefixes[level] ?? '';
    final formattedMessage = '$prefix$message';
    final fullLogMessage = '[$now] [$tag] $formattedMessage';
    
    // Keep log in buffer
    _logBuffer.add(fullLogMessage);
    if (_logBuffer.length > _maxBufferSize) {
      _logBuffer.removeAt(0);
    }
    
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
      print(fullLogMessage);
      if (error != null) print('[$now] [$tag] Error: $error');
      if (stackTrace != null) print('[$now] [$tag] Stack trace: $stackTrace');
    }
    
    // Write to file if enabled
    _writeLogToFile('$fullLogMessage${error != null ? '\nError: $error' : ''}${stackTrace != null ? '\nStack trace: $stackTrace' : ''}');
  }
  
  // Write log to file
  static Future<void> _writeLogToFile(String logMessage) async {
    if (!_enableFileLogging || _currentLogFile == null) return;
    
    try {
      await _currentLogFile!.writeAsString('$logMessage\n', mode: FileMode.append);
    } catch (e) {
      print('Failed to write log to file: $e');
    }
  }
  
  // Log method entry with params for better debugging
  static void enter(String method, {String tag = _defaultTag, Map<String, dynamic>? params}) {
    String message = 'Entering $method';
    if (params != null && params.isNotEmpty) {
      message += ' with params: $params';
    }
    _log(message, _levelDebug, tag);
  }
  
  // Log method exit with result for better debugging
  static void exit(String method, {String tag = _defaultTag, dynamic result}) {
    String message = 'Exiting $method';
    if (result != null) {
      message += ' with result: $result';
    }
    _log(message, _levelDebug, tag);
  }
  
  // Log a network request with comprehensive details
  static void networkRequest(String url, String method, {
    String tag = 'Network', 
    Map<String, dynamic>? headers,
    dynamic body,
  }) {
    _log('$method request to $url', _levelInfo, tag);
  }
  
  // Log a network response
  static void networkResponse(String url, int statusCode, {String tag = 'Network'}) {
    final level = statusCode >= 400 ? _levelError : _levelInfo;
    _log('Response from $url with status $statusCode', level, tag);
  }
}
