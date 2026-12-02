import 'package:boilerplate/core/components/app_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('page loading displays centered message with a 12 pixel gap', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: AppLoading(message: 'Memuat detail WO Request...'),
          ),
        ),
      ),
    );
    final indicator = find.byType(CircularProgressIndicator);
    final text = find.text('Memuat detail WO Request...');
    expect(indicator, findsOneWidget);
    expect(tester.widget<Text>(text).textAlign, TextAlign.center);
    expect(
      tester.getTopLeft(text).dy - tester.getBottomRight(indicator).dy,
      12,
    );
    expect(
      tester.widget<Column>(find.byType(Column)).mainAxisSize,
      MainAxisSize.min,
    );
    expect(tester.takeException(), isNull);
  });

  for (final size in [20.0, 24.0]) {
    testWidgets('compact loader preserves button size $size and semantics', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AppLoading.compact(
                size: size,
                color: Colors.white,
                strokeWidth: 2,
                semanticsLabel: 'Menyimpan permintaan',
              ),
            ),
          ),
        ),
      );
      final indicator = find.byType(CircularProgressIndicator);
      expect(tester.getSize(indicator), Size.square(size));
      expect(
        tester.widget<CircularProgressIndicator>(indicator).color,
        Colors.white,
      );
      expect(
        tester.widget<CircularProgressIndicator>(indicator).strokeWidth,
        2,
      );
      expect(find.bySemanticsLabel('Menyimpan permintaan'), findsOneWidget);
      expect(find.byType(Text), findsNothing);
      expect(find.byType(Column), findsNothing);
      semantics.dispose();
    });
  }

  testWidgets('compact loader keeps the default indicator sizing and theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          progressIndicatorTheme: const ProgressIndicatorThemeData(
            color: Colors.green,
          ),
        ),
        home: const Scaffold(body: Center(child: AppLoading.compact())),
      ),
    );
    final indicator = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(indicator.color, isNull);
    expect(indicator.strokeWidth, 4);
    expect(indicator.value, isNull);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('long loading message wraps on a narrow screen with large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 180,
                child: AppLoading(message: 'Memuat form penutupan...'),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Memuat form penutupan...'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
