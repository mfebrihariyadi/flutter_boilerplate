import 'package:logger/logger.dart';

class AppLogger {
  AppLogger();

  static final Logger _logger = Logger(
    // filter: _DebugOnlyFilter(),
    // printer: PrettyPrinter(
    //   methodCount: 0,
    //   errorMethodCount: 8,
    //   lineLength: 100,
    //   colors: false,
    //   printEmojis: false,
    // ),
  );

  static void d(String message, {String tag = 'APP', Object? data}) {
    _logger.d(_formatMessage(tag: tag, message: message, data: data));
  }

  static void i(String message, {String tag = 'APP', Object? data}) {
    _logger.i(_formatMessage(tag: tag, message: message, data: data));
  }

  static void w(String message, {String tag = 'APP', Object? data}) {
    _logger.w(_formatMessage(tag: tag, message: message, data: data));
  }

  static void e(
    String message, {
    String tag = 'APP',
    Object? error,
    StackTrace? stackTrace,
    Object? data,
  }) {
    _logger.e(
      _formatMessage(tag: tag, message: message, data: data),
      // Pesan exception dan stack trace bisa memuat data request.
      error: error == null ? null : '<redacted:${error.runtimeType}>',
      stackTrace: stackTrace,
    );
  }

  /// Menyamarkan nilai sensitif. Nilai asli tidak pernah ditampilkan.
  static String mask(String? value) {
    if (value == null) return 'null';
    if (value.trim().isEmpty) return '<empty>';
    return '<redacted>';
  }

  static String tokenState(String? token) {
    if (token == null) {
      return 'missing';
    }

    if (token.isEmpty) {
      return 'empty';
    }

    return 'available';
  }

  static Object? sanitizeValue(Object? value, {String? key}) {
    if (_isSensitiveKey(key)) {
      return '<redacted>';
    }

    if (value is Map) {
      return <String, Object?>{
        for (final entry in value.entries)
          entry.key.toString(): sanitizeValue(
            entry.value,
            key: entry.key.toString(),
          ),
      };
    }

    if (value is Iterable) {
      return value.map((item) => sanitizeValue(item)).toList(growable: false);
    }

    if (value == null || value is String || value is num || value is bool) {
      return value;
    }

    // Objek arbitrer bisa membocorkan kredensial/profil lewat toString().
    return '<redacted:${value.runtimeType}>';
  }

  static String _formatMessage({
    required String tag,
    required String message,
    Object? data,
  }) {
    final buffer = StringBuffer('[$tag] $message');

    if (data != null) {
      buffer.write(' | data=${sanitizeValue(data)}');
    }

    return buffer.toString();
  }

  static bool _isSensitiveKey(String? key) {
    if (key == null || key.isEmpty) {
      return false;
    }

    final normalizedKey = key.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
    const sensitiveFragments = [
      'password',
      'token',
      'authorization',
      'secret',
      'cookie',
      'credential',
      'apikey',
      'email',
      'phone',
      'address',
    ];
    const sensitiveKeys = {
      'username',
      'name',
      'firstname',
      'lastname',
      'fullname',
      'user',
      'profile',
      'image',
    };
    return sensitiveFragments.any(normalizedKey.contains) ||
        sensitiveKeys.contains(normalizedKey);
  }
}
