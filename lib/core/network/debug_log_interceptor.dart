import 'package:dio/dio.dart';

import '../logger/app_logger.dart';

/// Log HTTP untuk mode debug. Header, body, dan nilai query tidak pernah
/// dicatat karena dapat memuat kredensial atau data pribadi.
class DebugLogInterceptor extends Interceptor {
  static const _methods = {
    'GET',
    'POST',
    'PUT',
    'PATCH',
    'DELETE',
    'HEAD',
    'OPTIONS',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.d('HTTP request', tag: 'HTTP', data: _describe(options));
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    AppLogger.d(
      'HTTP response',
      tag: 'HTTP',
      data: {
        ..._describe(response.requestOptions),
        'statusCode': response.statusCode,
      },
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.e(
      'HTTP error',
      tag: 'HTTP',
      data: {
        ..._describe(err.requestOptions),
        'statusCode': err.response?.statusCode,
        'errorType': err.type.name,
      },
    );
    super.onError(err, handler);
  }

  static Map<String, Object?> _describe(RequestOptions options) {
    final method = options.method.toUpperCase();
    return {
      'method': _methods.contains(method) ? method : 'OTHER',
      'path': options.uri.path,
      // Hanya nama parameter, nilainya bisa berisi teks bebas.
      'queryKeys': options.uri.queryParameters.keys.toList(growable: false),
    };
  }
}
