import 'dart:ui' show Tristate;

import 'package:boilerplate/core/components/filter_status_selector.dart';
import 'package:boilerplate/core/constants/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _options = [
  FilterStatusOption(value: 0, label: 'Requested'),
  FilterStatusOption(value: 1, label: 'Hold'),
  FilterStatusOption(value: 2, label: 'On Progress'),
  FilterStatusOption(value: 3, label: 'Done'),
  FilterStatusOption(value: 4, label: 'Rejected'),
  FilterStatusOption(value: 5, label: 'Cancelled'),
  FilterStatusOption(value: 6, label: 'Approved'),
  FilterStatusOption(value: 7, label: 'Closed'),
];

Finder _button(int? value) => find.byKey(ValueKey<int?>(value));

void main() {
  testWidgets(
    'text override preserves white selected text and blue background',
    (tester) async {
      for (final color in <Color?>[null, Colors.black]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FilterStatusSelector<int>(
                options: const [FilterStatusOption(value: 1, label: 'Open')],
                value: null,
                onChanged: (_) {},
                textColor: color,
              ),
            ),
          ),
        );
        expect(
          tester.widget<Text>(find.text('Status')).style!.color,
          color ?? ColorConstant.alternative2,
        );
        final open = tester.widget<OutlinedButton>(_button(1));
        final all = tester.widget<OutlinedButton>(_button(null));
        expect(
          open.style!.foregroundColor!.resolve({}),
          color ?? ColorConstant.alternative2,
        );
        expect(all.style!.foregroundColor!.resolve({}), ColorConstant.white);
        expect(
          all.style!.backgroundColor!.resolve({}),
          ColorConstant.alternative2,
        );
      }
    },
  );

  Future<void> mount(
    WidgetTester tester, {
    List<FilterStatusOption<int>> options = _options,
    int? value,
    ValueChanged<int?>? onChanged,
    bool enabled = true,
    Size size = const Size(390, 844),
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var selected = value;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorSchemeSeed: ColorConstant.alternative2),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(textDirection: direction, child: child!),
        ),
        home: Scaffold(
          backgroundColor: ColorConstant.white,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: StatefulBuilder(
              builder: (context, setState) => FilterStatusSelector<int>(
                options: options,
                value: selected,
                onChanged: enabled
                    ? (value) {
                        onChanged?.call(value);
                        setState(() => selected = value);
                      }
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('pills use content width, rounded outline and selected fill', (
    tester,
  ) async {
    await mount(
      tester,
      options: _options.take(2).toList(),
      size: const Size(440, 844),
    );
    final all = tester.widget<OutlinedButton>(_button(null));
    final requested = tester.widget<OutlinedButton>(_button(0));
    expect(all.style!.shape!.resolve({}), isA<StadiumBorder>());
    expect(all.style!.backgroundColor!.resolve({}), ColorConstant.alternative2);
    expect(all.style!.foregroundColor!.resolve({}), ColorConstant.white);
    expect(requested.style!.backgroundColor!.resolve({}), ColorConstant.white);
    expect(
      requested.style!.foregroundColor!.resolve({}),
      ColorConstant.alternative2,
    );
    expect(
      requested.style!.side!.resolve({})!.color,
      ColorConstant.alternative2.withValues(alpha: .18),
    );
    expect(
      tester.getSize(_button(null)).width,
      lessThan(tester.getSize(_button(0)).width),
    );
    expect(
      tester.getTopLeft(_button(0)).dy,
      tester.getTopLeft(_button(null)).dy,
    );
    expect(
      tester.getTopLeft(_button(1)).dy,
      tester.getTopLeft(_button(null)).dy,
    );
    expect(find.byType(DecoratedBox), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all eight options are selectable and All emits null', (
    tester,
  ) async {
    final changes = <int?>[];
    await mount(tester, onChanged: changes.add);
    expect(find.byType(OutlinedButton), findsNWidgets(9));
    expect(
      tester.getTopLeft(_button(7)).dy,
      greaterThan(tester.getTopLeft(_button(null)).dy),
    );
    for (final option in _options) {
      await tester.ensureVisible(_button(option.value));
      await tester.tap(_button(option.value));
      await tester.pumpAndSettle();
      expect(changes.last, option.value);
      expect(
        tester.getSemantics(_button(option.value)).flagsCollection.isSelected,
        Tristate.isTrue,
      );
      expect(
        tester.getSemantics(_button(null)).flagsCollection.isSelected,
        Tristate.isFalse,
      );
    }
    await tester.ensureVisible(_button(null));
    await tester.tap(_button(null));
    await tester.pump();
    expect(changes, [0, 1, 2, 3, 4, 5, 6, 7, null]);
    expect(
      tester.getSemantics(_button(null)).flagsCollection.isSelected,
      Tristate.isTrue,
    );
  });

  for (final size in [
    const Size(320, 700),
    const Size(390, 844),
    const Size(844, 390),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('eight pills wrap without clipping at $size, ${scale}x', (
        tester,
      ) async {
        await mount(tester, size: size, textScale: scale);
        for (final value in <int?>[
          null,
          ..._options.map((item) => item.value),
        ]) {
          final button = _button(value);
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          final rect = tester.getRect(button);
          expect(rect.left, greaterThanOrEqualTo(20));
          expect(rect.right, lessThanOrEqualTo(size.width - 20 + .01));
          expect(rect.width, greaterThanOrEqualTo(48));
          expect(rect.height, greaterThanOrEqualTo(48));
          await tester.tap(button);
          await tester.pump();
          expect(
            tester.getSemantics(button).flagsCollection.isSelected,
            Tristate.isTrue,
          );
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  testWidgets('supports more than eight options, long labels and RTL', (
    tester,
  ) async {
    await mount(
      tester,
      size: const Size(320, 700),
      textScale: 2,
      direction: TextDirection.rtl,
      options: [
        for (var i = 0; i < 12; i++)
          FilterStatusOption(
            value: i,
            label: 'Pilihan filter contoh panjang $i',
          ),
      ],
    );
    expect(find.byType(OutlinedButton), findsNWidgets(13));
    await tester.ensureVisible(_button(11));
    await tester.tap(_button(11));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(_button(11)).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('null callback disables all pills', (tester) async {
    await mount(tester, enabled: false, value: 1);
    for (final button in tester.widgetList<OutlinedButton>(
      find.byType(OutlinedButton),
    )) {
      expect(button.onPressed, isNull);
    }
    await tester.tap(_button(0));
    await tester.pump();
    expect(
      tester.getSemantics(_button(1)).flagsCollection.isSelected,
      Tristate.isTrue,
    );
  });

  testWidgets('empty options retain All and meet accessibility guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await mount(tester, options: []);
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    } finally {
      handle.dispose();
    }
  });

  testWidgets('keyboard traversal reaches all eight options', (tester) async {
    final changes = <int?>[];
    await mount(tester, onChanged: changes.add);
    for (var i = 0; i < 9; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }
    expect(changes, [null, 0, 1, 2, 3, 4, 5, 6, 7]);
  });
}
