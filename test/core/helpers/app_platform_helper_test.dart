import 'package:boilerplate/core/helpers/app_platform_helper.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/url_launcher');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'reads installed app name, version and package without build number',
    () async {
      PackageInfo.setMockInitialValues(
        appName: 'Synthetic app',
        packageName: 'com.example.synthetic',
        version: '2.3.4',
        buildNumber: '99',
        buildSignature: '',
      );
      expect(await AppPlatformHelper().readAppInfo(), (
        version: '2.3.4',
        packageName: 'com.example.synthetic',
        appName: 'Synthetic app',
      ));
    },
  );

  for (final values in [
    (version: '', packageName: 'com.example.synthetic'),
    (version: '  ', packageName: 'com.example.synthetic'),
    (version: '1.0.0', packageName: ''),
    (version: '1.0.0', packageName: '  '),
  ]) {
    test('rejects missing installed metadata: $values', () async {
      PackageInfo.setMockInitialValues(
        appName: 'Synthetic app',
        packageName: values.packageName,
        version: values.version,
        buildNumber: '1',
        buildSignature: '',
      );
      await expectLater(AppPlatformHelper().readAppInfo(), throwsStateError);
    });
  }

  for (final url in [
    'https://example.test/article?q=synthetic#section',
    'http://example.test/article',
    'market://details?id=com.example.synthetic',
  ]) {
    test('default launcher opens externally: $url', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return true;
          });
      expect(await AppPlatformHelper().openExternal(Uri.parse(url)), isTrue);
      expect(calls, hasLength(1));
      expect(calls.single.method, 'launch');
      final arguments = calls.single.arguments as Map;
      expect(arguments['url'], url);
      expect(arguments['useWebView'], isFalse);
      expect(arguments['useSafariVC'], isFalse);
    });
  }

  for (final result in [true, false]) {
    test('injected launcher preserves target and result: $result', () async {
      final target = Uri.parse('market://details?id=com.example.synthetic');
      final calls = <Uri>[];
      final helper = AppPlatformHelper(
        launch: (uri) async {
          calls.add(uri);
          return result;
        },
      );
      expect(await helper.openExternal(target), result);
      expect(calls, [target]);
    });
  }

  test('launcher errors propagate so callers retain error handling', () async {
    final error = PlatformException(code: 'synthetic_failure');
    final helper = AppPlatformHelper(launch: (_) async => throw error);
    await expectLater(
      helper.openExternal(Uri.parse('https://example.test')),
      throwsA(same(error)),
    );
  });

  test('HTTP validator is separate from scheme-agnostic launching', () {
    for (final url in ['http://example.test', 'https://example.test/path']) {
      expect(AppPlatformHelper.isHttpUrl(Uri.parse(url)), isTrue);
    }
    for (final url in [
      '',
      '/relative',
      'https://',
      'https://user:password@example.test',
      'market://details?id=com.example.synthetic',
      'mailto:synthetic@example.test',
      'javascript:alert(1)',
    ]) {
      expect(AppPlatformHelper.isHttpUrl(Uri.parse(url)), isFalse);
    }
  });
}
