import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../app/data/models/user_model.dart';
import '../../app/domain/entities/user_entity.dart';
import '../constants/app_constant.dart';
import '../logger/app_logger.dart';

class StorageService extends GetxService {
  /// Box opsional untuk pengujian; default memakai [GetStorage] global.
  final GetStorage? storage;
  late GetStorage _box;

  StorageService({this.storage});

  static const String _accessTokenKey = 'ACCESS_TOKEN';
  static const String _refreshTokenKey = 'REFRESH_TOKEN';
  static const String _currentUserKey = 'CURRENT_USER';

  Future<StorageService> init() async {
    if (storage == null) await GetStorage.init();
    _box = storage ?? GetStorage();
    await _scrubTokensFromStoredUser();
    AppLogger.i('Local storage initialized', tag: 'Storage');
    return this;
  }

  /// Menyimpan token dan profil hasil login sebagai satu kesatuan.
  /// Bila salah satu penulisan gagal, sesi dibersihkan agar tidak setengah jadi.
  Future<void> saveSession(UserEntity user) async {
    final accessToken = user.accessToken;
    if (AuthConfig.requiresAccessTokenInResponse &&
        (accessToken == null || accessToken.trim().isEmpty)) {
      throw ArgumentError('Access token tidak boleh kosong.');
    }
    try {
      await saveCurrentUser(user);
      await saveAuthTokens(
        accessToken: accessToken,
        refreshToken: user.refreshToken,
      );
    } catch (_) {
      await clearSession();
      rethrow;
    }
  }

  Future<void> saveAccessToken(String token) =>
      _box.write(_accessTokenKey, token);

  Future<void> saveRefreshToken(String token) =>
      _box.write(_refreshTokenKey, token);

  Future<void> saveAuthTokens({
    String? accessToken,
    String? refreshToken,
  }) async {
    if (accessToken != null && accessToken.isNotEmpty) {
      await saveAccessToken(accessToken);
    }
    if (AuthConfig.supportsRefreshToken &&
        refreshToken != null &&
        refreshToken.isNotEmpty) {
      await saveRefreshToken(refreshToken);
    }
  }

  /// Profil disimpan tanpa token; token punya key tersendiri.
  Future<void> saveCurrentUser(UserEntity user) =>
      _box.write(_currentUserKey, UserModel.fromEntity(user).toJson());

  String? getAccessToken() => _readString(_accessTokenKey);

  String? getRefreshToken() => _readString(_refreshTokenKey);

  UserModel? getCurrentUser() {
    final user = _box.read<dynamic>(_currentUserKey);
    if (user is! Map) return null;
    try {
      return UserModel.fromJson(Map<String, dynamic>.from(user));
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  bool hasAuthSession() {
    final hasAccess = getAccessToken()?.isNotEmpty == true;
    if (!AuthConfig.supportsRefreshToken) return hasAccess;
    return hasAccess && getRefreshToken()?.isNotEmpty == true;
  }

  Future<void> removeAccessToken() => _box.remove(_accessTokenKey);

  Future<void> removeRefreshToken() => _box.remove(_refreshTokenKey);

  Future<void> removeCurrentUser() => _box.remove(_currentUserKey);

  Future<void> removeAuthTokens() async {
    await Future.wait([removeAccessToken(), removeRefreshToken()]);
  }

  Future<void> clearSession() async {
    await Future.wait([removeAuthTokens(), removeCurrentUser()]);
  }

  Future<void> clearAll() async {
    AppLogger.w('Clearing all local storage values', tag: 'Storage');
    await _box.erase();
  }

  String? _readString(String key) {
    final value = _box.read<dynamic>(key);
    return value is String ? value : null;
  }

  /// Versi lama menyimpan token di dalam CURRENT_USER; hapus salinan itu.
  Future<void> _scrubTokensFromStoredUser() async {
    final user = _box.read<dynamic>(_currentUserKey);
    if (user is Map &&
        (user.containsKey('accessToken') || user.containsKey('refreshToken'))) {
      final cleaned = Map<String, dynamic>.from(user)
        ..remove('accessToken')
        ..remove('refreshToken');
      await _box.write(_currentUserKey, cleaned);
    }
  }
}
