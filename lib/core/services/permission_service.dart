import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart' as permissions;

enum AppPermission { notification, location, camera, gallery }

enum AppPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  limited,
  provisional,
  notRequired,
  unsupported,
}

class PermissionResult {
  const PermissionResult({required this.status, this.locationServiceEnabled});

  final AppPermissionStatus status;

  /// Only populated for foreground location. Permission does not enable GPS.
  final bool? locationServiceEnabled;

  bool get isGranted => switch (status) {
    AppPermissionStatus.granted || AppPermissionStatus.notRequired => true,
    _ => false,
  };

  bool get isReady => isGranted && locationServiceEnabled != false;

  bool get needsAppSettings => status == AppPermissionStatus.permanentlyDenied;

  bool get needsLocationSettings => locationServiceEnabled == false;
}

/// Android-only access checks. Does not show app dialogs or request on startup.
/// Platform errors propagate to the caller; results are never cached.
class PermissionService extends GetxService {
  final _pending = <AppPermission, Future<PermissionResult>>{};
  Future<void> _requestQueue = Future<void>.value();

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Checks access without opening a runtime permission prompt.
  Future<PermissionResult> check(AppPermission permission) =>
      _resolve(permission, request: false);

  /// Joins duplicate requests and serializes prompts for different permissions.
  /// Call only in response to a user action, not during application startup.
  Future<PermissionResult> request(AppPermission permission) {
    final pending = _pending[permission];
    if (pending != null) return pending;

    final future = _requestQueue
        .then((_) => _resolve(permission, request: true))
        .whenComplete(() {
          _pending.remove(permission);
        });
    _pending[permission] = future;
    // A failed platform call must not block subsequent permission requests.
    _requestQueue = future.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return future;
  }

  Future<PermissionResult> _resolve(
    AppPermission permission, {
    required bool request,
  }) async {
    if (!isSupported) {
      return const PermissionResult(status: AppPermissionStatus.unsupported);
    }
    if (permission == AppPermission.gallery) {
      // Picker sistem (mis. image_picker) hanya memberi akses ke file terpilih.
      return const PermissionResult(status: AppPermissionStatus.notRequired);
    }

    final nativePermission = switch (permission) {
      AppPermission.notification => permissions.Permission.notification,
      AppPermission.location => permissions.Permission.locationWhenInUse,
      AppPermission.camera => permissions.Permission.camera,
      AppPermission.gallery => throw StateError(
        'Gallery uses the system picker',
      ),
    };
    final locationEnabled = permission == AppPermission.location
        ? (await permissions.Permission.locationWhenInUse.serviceStatus)
              .isEnabled
        : null;
    var status = await nativePermission.status;
    if (request && status.isDenied && locationEnabled != false) {
      // Android status checks cannot distinguish first denial from permanent denial.
      status = await nativePermission.request();
    }
    return PermissionResult(
      status: switch (status) {
        permissions.PermissionStatus.granted => AppPermissionStatus.granted,
        permissions.PermissionStatus.denied => AppPermissionStatus.denied,
        permissions.PermissionStatus.permanentlyDenied =>
          AppPermissionStatus.permanentlyDenied,
        permissions.PermissionStatus.restricted =>
          AppPermissionStatus.restricted,
        permissions.PermissionStatus.limited => AppPermissionStatus.limited,
        permissions.PermissionStatus.provisional =>
          AppPermissionStatus.provisional,
      },
      locationServiceEnabled: locationEnabled,
    );
  }

  /// Opening settings does not imply access was granted. Check again on resume.
  Future<bool> openAppSettings() async =>
      isSupported && await permissions.openAppSettings();
}
