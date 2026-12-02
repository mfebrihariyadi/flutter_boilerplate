import 'dart:io';

import 'package:boilerplate/core/components/base_field/daterangefield.dart';
import 'package:boilerplate/core/components/imagecachenetwork.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

  test('image provider falls back to asset for empty url', () {
    // Cache manager membuat direktori cache lewat path_provider.
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.path,
        );
    expect(
      ImageCacheNetworkProvider.image(url: '  ', fallbackAsset: 'a.png'),
      isA<AssetImage>(),
    );
    final remote = ImageCacheNetworkProvider.image(
      url: 'https://example.invalid/a.jpg',
      fallbackAsset: 'a.png',
    );
    expect(remote, isA<CachedNetworkImageProvider>());
    expect(
      (remote as CachedNetworkImageProvider).cacheManager,
      same(CustomCacheManager.instance),
    );
  });

  testWidgets('date range formats reactively and clears with callback', (
    tester,
  ) async {
    final range = Rxn<DateTimeRange>();
    DateTimeRange? changed = DateTimeRange(
      start: DateTime(2026, 1, 1),
      end: DateTime(2026, 1, 2),
    );
    await tester.pumpWidget(
      host(
        DateRangeField(
          controller: range,
          dateFormatter: (date) => '${date.day}/${date.month}',
          onChanged: (value) => changed = value,
        ),
      ),
    );
    expect(find.text('Pilih Periode'), findsOneWidget);
    range.value = changed;
    await tester.pump();
    expect(find.text('1/1 - 2/1'), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus periode'));
    await tester.pump();
    expect(range.value, isNull);
    expect(changed, isNull);
    expect(find.text('Pilih Periode'), findsOneWidget);
  });

  testWidgets('date picker opens using application locale and can cancel', (
    tester,
  ) async {
    final range = Rxn<DateTimeRange>();
    var changes = 0;
    await tester.pumpWidget(
      host(DateRangeField(controller: range, onChanged: (_) => changes++)),
    );
    await tester.tap(find.text('Pilih Periode'));
    await tester.pumpAndSettle();
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(range.value, isNull);
    expect(changes, 0);
    expect(tester.takeException(), isNull);
  });
}
