import 'dart:async';

import 'package:boilerplate/core/services/permission_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const permissionChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late PermissionService service;
  late List<MethodCall> calls;
  late int nativeStatus;
  late int requestedStatus;
  late bool locationEnabled;
  late bool settingsOpened;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    service = PermissionService();
    calls = [];
    nativeStatus = 0;
    requestedStatus = 1;
    locationEnabled = true;
    settingsOpened = true;
    messenger.setMockMethodCallHandler(permissionChannel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'checkPermissionStatus' => nativeStatus,
        'requestPermissions' => {
          for (final id in call.arguments as List) id: requestedStatus,
        },
        'checkServiceStatus' => locationEnabled ? 1 : 0,
        'openAppSettings' => settingsOpened,
        _ => throw StateError('Unexpected permission method: ${call.method}'),
      };
    });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(permissionChannel, null);
  });

  test('construction does not call native APIs or request permissions', () {
    expect(service.isSupported, isTrue);
    expect(calls, isEmpty);
  });

  for (final (permission, nativeId) in [
    (AppPermission.camera, 1),
    (AppPermission.location, 5),
    (AppPermission.notification, 17),
  ]) {
    test('check $permission maps native group without prompting', () async {
      final result = await service.check(permission);
      expect(result.status, AppPermissionStatus.denied);
      expect(result.isReady, isFalse);
      expect(
        calls.where((call) => call.method == 'requestPermissions'),
        isEmpty,
      );
      expect(calls.last.method, 'checkPermissionStatus');
      expect(calls.last.arguments, nativeId);
    });

    test('request $permission asks only for its native permission', () async {
      final result = await service.request(permission);
      expect(result.status, AppPermissionStatus.granted);
      expect(result.isReady, isTrue);
      expect(calls.last.method, 'requestPermissions');
      expect(calls.last.arguments, [nativeId]);
    });
  }

  for (final (native, expected) in [
    (0, AppPermissionStatus.denied),
    (1, AppPermissionStatus.granted),
    (2, AppPermissionStatus.restricted),
    (3, AppPermissionStatus.limited),
    (4, AppPermissionStatus.permanentlyDenied),
    (5, AppPermissionStatus.provisional),
  ]) {
    test(
      'preserves native status $expected without treating it as full access',
      () async {
        nativeStatus = native;
        final result = await service.check(AppPermission.camera);
        expect(result.status, expected);
        expect(result.isGranted, native == 1);
        expect(result.isReady, native == 1);
        expect(result.needsAppSettings, native == 4);
        expect(result.locationServiceEnabled, isNull);
        expect(result.needsLocationSettings, isFalse);
      },
    );
  }

  for (final status in [1, 2, 3, 4, 5]) {
    test(
      'does not prompt again for non-denied native status $status',
      () async {
        nativeStatus = status;
        await service.request(AppPermission.camera);
        expect(calls.single.method, 'checkPermissionStatus');
      },
    );
  }

  test(
    'request result distinguishes permanent denial without opening settings',
    () async {
      requestedStatus = 4;
      final result = await service.request(AppPermission.camera);
      expect(result.status, AppPermissionStatus.permanentlyDenied);
      expect(result.needsAppSettings, isTrue);
      expect(result.isReady, isFalse);
      expect(calls.map((call) => call.method), [
        'checkPermissionStatus',
        'requestPermissions',
      ]);
    },
  );

  test('ordinary denial remains retryable and does not imply settings are required', () async {
    requestedStatus = 0;
    final result = await service.request(AppPermission.notification);
    expect(result.status, AppPermissionStatus.denied);
    expect(result.needsAppSettings, isFalse);
    expect(result.isGranted, isFalse);
  });

  test(
    'gallery selection requires no broad media or storage permission',
    () async {
      for (final result in [
        await service.check(AppPermission.gallery),
        await service.request(AppPermission.gallery),
      ]) {
        expect(result.status, AppPermissionStatus.notRequired);
        expect(result.isReady, isTrue);
        expect(result.locationServiceEnabled, isNull);
      }
      expect(calls, isEmpty);
    },
  );

  for (final status in [0, 1]) {
    test(
      'disabled GPS is distinct from permission status $status and does not prompt',
      () async {
        locationEnabled = false;
        nativeStatus = status;
        final result = await service.request(AppPermission.location);
        expect(result.locationServiceEnabled, isFalse);
        expect(result.needsLocationSettings, isTrue);
        expect(result.isGranted, status == 1);
        expect(result.isReady, isFalse);
        expect(calls.map((call) => call.method), [
          'checkServiceStatus',
          'checkPermissionStatus',
        ]);
      },
    );
  }

  test(
    'location can be requested after GPS is enabled without recreating service',
    () async {
      locationEnabled = false;
      expect((await service.request(AppPermission.location)).isReady, isFalse);
      locationEnabled = true;
      final result = await service.request(AppPermission.location);
      expect(result.isReady, isTrue);
      expect(result.locationServiceEnabled, isTrue);
      expect(
        calls.where((call) => call.method == 'requestPermissions'),
        hasLength(1),
      );
    },
  );

  test(
    'checks read current state after settings changes rather than caching it',
    () async {
      expect((await service.check(AppPermission.camera)).isReady, isFalse);
      nativeStatus = 1;
      expect((await service.check(AppPermission.camera)).isReady, isTrue);
      nativeStatus = 0;
      expect((await service.check(AppPermission.camera)).isReady, isFalse);
      expect(calls, hasLength(3));
    },
  );

  test('duplicate requests share one future and later permissions wait for the first', () async {
    final cameraStarted = Completer<void>();
    final cameraResult = Completer<Map<int, int>>();
    final requestIds = <int>[];
    messenger.setMockMethodCallHandler(permissionChannel, (call) async {
      if (call.method == 'checkPermissionStatus') return 0;
      expect(call.method, 'requestPermissions');
      final id = (call.arguments as List).single as int;
      requestIds.add(id);
      if (id == 1) {
        cameraStarted.complete();
        return cameraResult.future;
      }
      return {id: 1};
    });

    final camera = service.request(AppPermission.camera);
    expect(service.request(AppPermission.camera), same(camera));
    final notification = service.request(AppPermission.notification);
    await cameraStarted.future;
    expect(requestIds, [1]);
    cameraResult.complete({1: 1});
    expect((await camera).isReady, isTrue);
    expect((await notification).isReady, isTrue);
    expect(requestIds, [1, 17]);
  });

  test('failed requests propagate, release duplicate entry, and do not poison the queue', () async {
    var failCamera = true;
    messenger.setMockMethodCallHandler(permissionChannel, (call) async {
      if (call.method == 'checkPermissionStatus') return 0;
      final id = (call.arguments as List).single as int;
      if (id == 1 && failCamera) {
        throw PlatformException(code: 'synthetic_error');
      }
      return {id: 1};
    });

    final camera = service.request(AppPermission.camera);
    final notification = service.request(AppPermission.notification);
    await expectLater(camera, throwsA(isA<PlatformException>()));
    expect((await notification).isReady, isTrue);
    failCamera = false;
    expect((await service.request(AppPermission.camera)).isReady, isTrue);
  });

  for (final opened in [false, true]) {
    test(
      'settings return launch outcome $opened without checking or requesting access',
      () async {
        settingsOpened = opened;
        expect(await service.openAppSettings(), opened);
        expect(calls.map((call) => call.method), ['openAppSettings']);
      },
    );
  }

  test('settings platform failures propagate instead of implying permission denial', () async {
    messenger.setMockMethodCallHandler(permissionChannel, (_) async {
      throw PlatformException(code: 'synthetic_error');
    });
    await expectLater(
      service.openAppSettings(),
      throwsA(isA<PlatformException>()),
    );
    await expectLater(
      service.check(AppPermission.camera),
      throwsA(isA<PlatformException>()),
    );
  });

  for (final platform in TargetPlatform.values.where(
    (value) => value != TargetPlatform.android,
  )) {
    test(
      '$platform is explicitly unsupported without calling native plugins',
      () async {
        debugDefaultTargetPlatformOverride = platform;
        expect(service.isSupported, isFalse);
        for (final permission in AppPermission.values) {
          for (final result in [
            await service.check(permission),
            await service.request(permission),
          ]) {
            expect(result.status, AppPermissionStatus.unsupported);
            expect(result.isReady, isFalse);
          }
        }
        expect(await service.openAppSettings(), isFalse);
        expect(calls, isEmpty);
      },
    );
  }
}
