import 'package:flutter/foundation.dart';

/// Lightweight logger that replaces raw print() calls.
/// Only outputs in debug mode via [debugPrint].
class AppLogger {
  static void info(String message) {
    debugPrint('ℹ️ $message');
  }

  static void success(String message) {
    debugPrint('✅ $message');
  }

  static void warning(String message) {
    debugPrint('⚠️ $message');
  }

  static void error(String message, [Object? error]) {
    debugPrint('❌ $message${error != null ? ': $error' : ''}');
  }

  static void debug(String message) {
    debugPrint('🐛 $message');
  }
}
