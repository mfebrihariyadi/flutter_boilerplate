import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constant.dart';
import '../constants/app_constant.dart';
import 'auth_interceptor.dart';
import 'debug_log_interceptor.dart';

class DioClient {
  late final Dio _dio;

  DioClient(
    AuthInterceptor authInterceptor, {
    String baseUrl = ApiConstants.baseUrl,
  }) {
    validateBaseUrl(baseUrl);
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: AppConstant.connectionTimeout),
        receiveTimeout: const Duration(seconds: AppConstant.receiveTimeout),
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(authInterceptor);

    if (kDebugMode) {
      _dio.interceptors.add(DebugLogInterceptor());
    }
  }

  Dio get dio => _dio;

  /// baseUrl harus berupa origin HTTP(S); path endpoint ada di [ApiConstants].
  static void validateBaseUrl(String baseUrl) {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.userInfo.isNotEmpty) {
      throw ArgumentError.value(
        baseUrl,
        'baseUrl',
        'harus berupa origin HTTP(S) tanpa path, query, atau kredensial',
      );
    }
  }
}
