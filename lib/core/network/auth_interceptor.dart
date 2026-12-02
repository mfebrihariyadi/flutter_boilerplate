import 'package:dio/dio.dart';

import '../../app/data/models/auth_tokens_model.dart';
import '../constants/api_constant.dart';
import '../constants/app_constant.dart';
import '../logger/app_logger.dart';
import '../services/storage_service.dart';

/// Menyisipkan bearer token dan menangani 401.
///
/// - Bila refresh token didukung ([AuthConfig.supportsRefreshToken]), token
///   diperbarui lewat `POST /auth/refresh` (DummyJSON) lalu request diulang.
///   Beberapa 401 bersamaan hanya memicu satu refresh.
/// - Bila refresh tidak didukung atau gagal, [onUnauthorized] dipanggil satu
///   kali untuk membersihkan sesi.
/// - 401 dari request yang membawa token lama (sesi sudah berganti) tidak
///   menghapus sesi baru; request cukup diulang dengan token terbaru.
class AuthInterceptor extends Interceptor {
  static const _retriedKey = 'retriedAfterUnauthorized';
  static const refreshExpiresInMins = 30;

  final StorageService _storageService;
  final Future<void> Function() onUnauthorized;
  final Dio _retryClient;

  Future<AuthTokensModel>? _refreshing;
  Future<void>? _invalidation;

  AuthInterceptor(
    this._storageService, {
    required this.onUnauthorized,
    Dio? retryClient,
  }) : _retryClient =
           retryClient ??
           Dio(
             BaseOptions(
               baseUrl: ApiConstants.baseUrl,
               connectTimeout: const Duration(
                 seconds: AppConstant.connectionTimeout,
               ),
               receiveTimeout: const Duration(
                 seconds: AppConstant.receiveTimeout,
               ),
               responseType: ResponseType.json,
             ),
           );

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _removeAuthorization(options);
    final token = _storageService.getAccessToken();
    if (!_isPublic(options) && token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        _isPublic(options) ||
        options.extra[_retriedKey] == true) {
      handler.next(err);
      return;
    }

    final currentToken = _storageService.getAccessToken();
    final sentHeader = options.headers['Authorization'];

    // Token sudah berganti sejak request dikirim (mis. refresh paralel).
    if (currentToken != null &&
        currentToken.isNotEmpty &&
        sentHeader != 'Bearer $currentToken') {
      await _retry(options, currentToken, err, handler);
      return;
    }

    // Tidak ada sesi aktif: 401 milik sesi lama, jangan sentuh storage.
    if (currentToken == null || currentToken.isEmpty) {
      handler.next(err);
      return;
    }

    final refreshToken = _storageService.getRefreshToken();
    if (!AuthConfig.supportsRefreshToken ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      await _invalidate();
      handler.next(err);
      return;
    }

    final AuthTokensModel tokens;
    try {
      tokens = await (_refreshing ??= _refresh(refreshToken)
          .whenComplete(() => _refreshing = null));
    } catch (_) {
      AppLogger.w(
        'Token refresh failed, invalidating session',
        tag: 'AuthInterceptor',
        data: {'path': options.uri.path},
      );
      await _invalidate();
      handler.next(err);
      return;
    }

    await _retry(options, tokens.accessToken!, err, handler);
  }

  Future<AuthTokensModel> _refresh(String refreshToken) async {
    AppLogger.i('401 received, refreshing token', tag: 'AuthInterceptor');
    final response = await _retryClient.post<dynamic>(
      ApiConstants.refreshToken,
      data: {
        'refreshToken': refreshToken,
        'expiresInMins': refreshExpiresInMins,
      },
    );
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Invalid refresh response');
    }
    final tokens = AuthTokensModel.fromJson(Map<String, dynamic>.from(data));
    final accessToken = tokens.accessToken;
    if (accessToken == null || accessToken.isEmpty) {
      throw const FormatException('Refresh response has no access token');
    }
    await _storageService.saveAuthTokens(
      accessToken: accessToken,
      refreshToken: tokens.refreshToken,
    );
    return tokens;
  }

  Future<void> _retry(
    RequestOptions options,
    String token,
    DioException original,
    ErrorInterceptorHandler handler,
  ) async {
    _removeAuthorization(options);
    options.headers['Authorization'] = 'Bearer $token';
    options.extra[_retriedKey] = true;
    try {
      handler.resolve(await _retryClient.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    } catch (_) {
      handler.next(original);
    }
  }

  Future<void> _invalidate() async {
    try {
      await (_invalidation ??= onUnauthorized().whenComplete(
        () => _invalidation = null,
      ));
    } catch (_) {
      // Request asal harus tetap selesai walau pembersihan sesi gagal.
    }
  }

  static bool _isPublic(RequestOptions options) =>
      ApiConstants.publicPaths.contains(options.uri.path);

  static void _removeAuthorization(RequestOptions options) {
    // Jangan pakai removeWhere: map header Dio bersifat case-insensitive dan
    // removeWhere merusaknya sehingga penulisan berikutnya melempar TypeError.
    final keys = options.headers.keys
        .where((key) => key.toLowerCase() == 'authorization')
        .toList(growable: false);
    for (final key in keys) {
      options.headers.remove(key);
    }
  }
}
