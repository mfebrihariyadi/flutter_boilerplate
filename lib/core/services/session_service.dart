import 'package:get/get.dart';

import '../../app/domain/entities/user_entity.dart';
import '../../app/domain/usecases/get_current_user_usecase.dart';
import '../../routes/app_routes.dart';
import '../logger/app_logger.dart';
import 'storage_service.dart';

class SessionService extends GetxService {
  final StorageService _storageService;
  final GetCurrentUserUseCase _getCurrentUserUseCase;

  SessionService(this._storageService, this._getCurrentUserUseCase);

  final Rxn<UserEntity> currentUser = Rxn<UserEntity>();
  Future<void>? _redirectFuture;

  SessionService init() {
    currentUser.value = _storageService.getCurrentUser();
    return this;
  }

  bool hasStoredSession() {
    return _storageService.hasAuthSession();
  }

  Future<String> resolveStartupRoute() async {
    final user = await getStoredOrValidatedUser();
    return user == null ? AppRoutes.login : AppRoutes.home;
  }

  Future<UserEntity?> getStoredOrValidatedUser() async {
    if (!hasStoredSession()) {
      AppLogger.i('No stored session found', tag: 'SessionService');
      currentUser.value = null;
      return null;
    }

    final storedUser = _storageService.getCurrentUser();
    if (storedUser != null) {
      currentUser.value = storedUser;
    }

    AppLogger.i('Validating stored session', tag: 'SessionService');
    final result = await _getCurrentUserUseCase.execute();
    return result.fold<Future<UserEntity?>>(
      (failure) async {
        AppLogger.w(
          'Stored session is invalid',
          tag: 'SessionService',
          data: {'failureType': failure.runtimeType.toString()},
        );
        await clearSession();
        return null;
      },
      (user) async {
        AppLogger.i(
          'Stored session validated successfully',
          tag: 'SessionService',
        );
        await updateCurrentUser(user);
        return user;
      },
    );
  }

  Future<void> redirectFromSplash() {
    return _redirectFuture ??= _handleSplashRedirect().whenComplete(() {
      _redirectFuture = null;
    });
  }

  Future<void> _handleSplashRedirect() async {
    final route = await resolveStartupRoute();
    if (Get.currentRoute != route) {
      // Future navigasi baru selesai saat halaman tujuan di-pop, jadi tidak
      // di-await agar redirect tidak menggantung.
      Get.offAllNamed(route);
    }
  }

  void setCurrentUser(UserEntity? user) {
    currentUser.value = user;
  }

  /// Memperbarui profil di memori dan storage tanpa menyentuh token.
  Future<void> updateCurrentUser(UserEntity user) async {
    currentUser.value = user;
    await _storageService.saveCurrentUser(user);
  }

  Future<void> clearSession() async {
    currentUser.value = null;
    await _storageService.clearSession();
  }

  Future<void> logout() async {
    AppLogger.i('Logging out current user', tag: 'SessionService');
    await _endSession();
  }

  /// Dipanggil [AuthInterceptor] saat token tidak lagi valid.
  Future<void> handleUnauthorized() async {
    AppLogger.w('Session expired, redirecting to login', tag: 'SessionService');
    await _endSession();
  }

  Future<void> _endSession() async {
    try {
      await clearSession();
    } finally {
      if (Get.currentRoute != AppRoutes.login) {
        Get.offAllNamed(AppRoutes.login);
      }
    }
  }
}
