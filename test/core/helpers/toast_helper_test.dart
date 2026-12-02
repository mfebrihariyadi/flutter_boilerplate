import 'package:boilerplate/core/helpers/toast_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:toastification/toastification.dart';

void main() {
  setUp(() => Get.testMode = true);
  tearDown(() => Get.reset());

  Future<void> mount(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      ToastificationWrapper(
        config: ToastificationConfig(
          maxTitleLines: 2,
          maxDescriptionLines: 6,
          marginBuilder: (context, alignment) =>
              const EdgeInsets.fromLTRB(0, 16, 0, 110),
        ),
        child: GetMaterialApp(
          theme: ThemeData(brightness: brightness),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const Scaffold(body: Text('Home')),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> clear(WidgetTester tester) async {
    toastification.dismissAll(delayForAnimation: false);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  test('blank message does not require an overlay', () {
    expect(ToastHelper.show(message: ' \n '), isNull);
  });

  testWidgets('trims message and title and uses bottom alignment', (
    tester,
  ) async {
    await mount(tester);
    final toast = ToastHelper.show(message: ' Tersimpan ', title: ' Status ');
    await tester.pumpAndSettle();

    expect(find.text('Status: Tersimpan'), findsOneWidget);
    expect(toast!.alignment, Alignment.bottomCenter);
    expect(toast.autoCloseDuration, const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    await clear(tester);
  });

  for (final type in ToastType.values) {
    testWidgets('$type preset forwards default and custom titles', (
      tester,
    ) async {
      await mount(tester);
      final show = switch (type) {
        ToastType.success => ToastHelper.showSuccess,
        ToastType.error => ToastHelper.showError,
        ToastType.info => ToastHelper.showInfo,
      };
      final title = switch (type) {
        ToastType.success => 'Success',
        ToastType.error => 'Error',
        ToastType.info => 'Info',
      };
      show('Pesan contoh');
      await tester.pumpAndSettle();
      expect(find.text('$title: Pesan contoh'), findsOneWidget);

      show('Pesan baru', title: ' Judul khusus ');
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('Judul khusus: Pesan baru'), findsOneWidget);
      expect(find.text('$title: Pesan contoh'), findsNothing);
      expect(tester.takeException(), isNull);
      await clear(tester);
    });
  }

  testWidgets(
    'blank title is omitted and blank message preserves active toast',
    (tester) async {
      await mount(tester);
      ToastHelper.show(message: 'Tetap terlihat', title: ' ');
      await tester.pumpAndSettle();
      expect(ToastHelper.show(message: ' '), isNull);
      await tester.pump();
      expect(find.text('Tetap terlihat'), findsOneWidget);
      await clear(tester);
    },
  );

  testWidgets(
    'latest request wins when several toasts are shown in one frame',
    (tester) async {
      await mount(tester);
      ToastHelper.show(message: 'Pertama');
      ToastHelper.show(message: 'Kedua');
      ToastHelper.show(message: 'Terakhir');
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Pertama'), findsNothing);
      expect(find.text('Kedua'), findsNothing);
      expect(find.text('Terakhir'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await clear(tester);
    },
  );

  testWidgets('closes automatically after the requested duration', (
    tester,
  ) async {
    await mount(tester);
    ToastHelper.show(
      message: 'Sementara',
      duration: const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sementara'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Sementara'), findsNothing);
    expect(tester.takeException(), isNull);
    await clear(tester);
  });

  testWidgets('toast remains usable after GetX route replacement', (
    tester,
  ) async {
    await mount(tester);
    ToastHelper.showInfo('Sebelum navigasi');
    await tester.pumpAndSettle();
    Get.offAll<void>(() => const Scaffold(body: Text('Halaman baru')));
    await tester.pumpAndSettle();
    ToastHelper.showSuccess('Setelah navigasi');
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Halaman baru'), findsOneWidget);
    expect(find.text('Success: Setelah navigasi'), findsOneWidget);
    expect(find.text('Info: Sebelum navigasi'), findsNothing);
    expect(tester.takeException(), isNull);
    await clear(tester);
  });

  for (final brightness in Brightness.values) {
    for (final size in [const Size(320, 568), const Size(640, 360)]) {
      testWidgets('fits $size with enlarged text, keyboard and $brightness', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.view.viewInsets = const FakeViewPadding(bottom: 100);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetViewInsets);
        await mount(tester, brightness: brightness, textScale: 2);
        final message = List.filled(10, 'Pesan notifikasi panjang').join(' ');
        ToastHelper.show(message: message);
        await tester.pumpAndSettle();

        expect(find.text(message), findsOneWidget);
        final bounds = tester.getRect(find.text(message));
        expect(bounds.left, greaterThanOrEqualTo(0));
        expect(bounds.right, lessThanOrEqualTo(size.width));
        expect(bounds.top, greaterThanOrEqualTo(0));
        expect(bounds.bottom, lessThanOrEqualTo(size.height - 100));
        expect(tester.takeException(), isNull);
        await clear(tester);
      });
    }
  }
}
