import 'package:boilerplate/core/components/mybutton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(Widget button) => MaterialApp(
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal)),
    home: Scaffold(body: button),
  );

  testWidgets('renders label, follows theme and invokes callback', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      host(MyButton(label: 'Simpan', onPressed: () => presses++)),
    );
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    final scheme = Theme.of(tester.element(find.byType(MyButton))).colorScheme;
    expect(button.style!.backgroundColor!.resolve({}), scheme.primary);
    expect(button.style!.shape!.resolve({}), isA<StadiumBorder>());
    expect(tester.getSize(find.byType(ElevatedButton)).width, 800);
    await tester.tap(find.text('Simpan'));
    expect(presses, 1);
  });

  testWidgets('loading blocks taps and restores label when finished', (
    tester,
  ) async {
    var loading = true;
    var presses = 0;
    late StateSetter update;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return MyButton(
              label: 'Simpan',
              isLoading: loading,
              loadingLabel: 'Sedang menyimpan',
              onPressed: () => presses++,
            );
          },
        ),
      ),
    );
    expect(find.text('Simpan'), findsNothing);
    final progress = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(progress.semanticsLabel, 'Sedang menyimpan');
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
    await tester.tap(find.byType(ElevatedButton));
    expect(presses, 0);
    update(() => loading = false);
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.text('Simpan'));
    expect(presses, 1);
  });

  testWidgets('null callback disables button and width is configurable', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const MyButton(label: 'Nonaktif', onPressed: null, width: 240)),
    );
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.getSize(find.byType(ElevatedButton)).width, 240);
  });
}
