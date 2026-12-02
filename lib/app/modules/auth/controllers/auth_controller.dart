import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/helpers/toast_helper.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/services/session_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../routes/app_routes.dart';
import '../../../domain/usecases/login_usecase.dart';

class AuthController extends GetxController {
  final LoginUseCase _loginUseCase;
  final StorageService _storageService;
  final SessionService _sessionService;

  AuthController(
    this._loginUseCase,
    this._storageService,
    this._sessionService,
  );

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final isLoading = false.obs;
  final isPasswordHidden = true.obs;

  void togglePasswordVisibility() => isPasswordHidden.toggle();

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> login() async {
    if (isLoading.value) return;
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      AppLogger.w(
        'Login blocked because credentials are incomplete',
        tag: 'AuthController',
        data: {'username': AppLogger.mask(usernameController.text)},
      );
      ToastHelper.showError('Please enter username and password');
      return;
    }

    AppLogger.i(
      'Submitting login request',
      tag: 'AuthController',
      data: {'username': AppLogger.mask(usernameController.text)},
    );
    isLoading.value = true;
    try {
      final result = await _loginUseCase.execute(
        usernameController.text,
        passwordController.text,
      );

      await result.fold<Future<void>>(
        (failure) async {
          AppLogger.w(
            'Login failed',
            tag: 'AuthController',
            data: {'failureType': failure.runtimeType.toString()},
          );
          ToastHelper.showError(failure.message);
        },
        (user) async {
          AppLogger.i('Login succeeded', tag: 'AuthController');
          try {
            await _storageService.saveSession(user);
          } catch (_) {
            ToastHelper.showError('Sesi tidak dapat disimpan.');
            return;
          }
          _sessionService.setCurrentUser(user);
          ToastHelper.showSuccess('Welcome ${user.username}');
          // Future navigasi baru selesai saat halaman di-pop; jangan di-await.
          Get.offAllNamed(AppRoutes.home);
        },
      );
    } finally {
      isLoading.value = false;
    }
  }
}
