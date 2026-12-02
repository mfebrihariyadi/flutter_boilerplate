import 'dart:ui' show Tristate;

import 'package:boilerplate/core/components/base_field/base_field.dart';
import 'package:boilerplate/core/components/filter_bottom_sheet.dart';
import 'package:boilerplate/core/components/filter_status_selector.dart';
import 'package:boilerplate/core/constants/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'title color override leaves default and apply foreground unchanged',
    (tester) async {
      for (final color in <Color?>[null, Colors.black]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FilterBottomSheet(
                titleColor: color,
                filters: const [],
                onReset: () {},
                onApply: () {},
              ),
            ),
          ),
        );
        expect(
          tester.widget<Text>(find.text('Filter')).style!.color,
          color ?? ColorConstant.alternative2,
        );
        final apply = tester.widget<FilledButton>(
          find.byKey(const ValueKey('filter-apply')),
        );
        expect(apply.style!.foregroundColor!.resolve({}), ColorConstant.white);
      }
    },
  );

  Future<void> mount(
    WidgetTester tester, {
    Set<String> filters = const {'warehouse', 'category', 'status'},
    Size size = const Size(390, 844),
    double textScale = 1,
    double keyboardHeight = 0,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.viewInsets = FakeViewPadding(bottom: keyboardHeight);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorSchemeSeed: ColorConstant.alternative2),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: _FilterDemo(filters: filters),
      ),
    );
    await tester.tap(find.text('Buka filter'));
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('only configured warehouse and category fields are rendered', (
    tester,
  ) async {
    await mount(tester, filters: {'warehouse', 'category'});
    expect(find.text('Gudang'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Status'), findsNothing);
    expect(find.byType(FilterStatusSelector<String>), findsNothing);
    expect(find.text('Pilih Gudang'), findsOneWidget);
    expect(find.text('Pilih Kategori'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'dropdown selection and reset button clear the controlled fields',
    (tester) async {
      await mount(tester, filters: {'warehouse', 'category'});
      expect(find.text('Terapkan'), findsOneWidget);
      await tester.tap(find.byType(DropdownButton<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gudang Contoh A').last);
      await tester.pumpAndSettle();
      expect(find.text('Pilih Gudang'), findsNothing);
      expect(find.text('Gudang Contoh A'), findsWidgets);
      await tapVisible(tester, find.byKey(const ValueKey('filter-reset')));
      expect(find.text('Pilih Gudang'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('filter-apply')));
      expect(find.text('Hasil: semua'), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('status data is configurable and All maps to null', (
    tester,
  ) async {
    await mount(tester, filters: {'status'});
    expect(find.text('Gudang'), findsNothing);
    expect(find.text('Kategori'), findsNothing);
    expect(find.text('Menunggu'), findsOneWidget);
    expect(find.text('Disetujui'), findsOneWidget);
    expect(find.text('Done'), findsNothing);
    await tester.tap(find.text('Disetujui'));
    await tester.pump();
    final selected = tester.getSemantics(find.text('Disetujui'));
    expect(selected.flagsCollection.isSelected, Tristate.isTrue);
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(
      tester.getSemantics(find.text('All')).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    await tapVisible(tester, find.byKey(const ValueKey('filter-apply')));
    expect(find.text('Hasil: semua'), findsOneWidget);
  });

  testWidgets('reset forwards action while Apply returns the latest draft', (
    tester,
  ) async {
    await mount(tester, filters: {'status'});
    await tester.tap(find.text('Disetujui'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('filter-reset')));
    await tester.pump();
    expect(
      tester.getSemantics(find.text('All')).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    await tester.tap(find.text('Menunggu'));
    await tester.pump();
    await tapVisible(tester, find.byKey(const ValueKey('filter-apply')));
    expect(find.text('Hasil: pending'), findsOneWidget);
  });

  testWidgets('close returns null without applying draft', (tester) async {
    await mount(tester, filters: {'status'});
    await tester.tap(find.text('Disetujui'));
    await tester.pump();
    await tester.tap(find.byTooltip('Tutup filter'));
    await tester.pumpAndSettle();
    expect(find.text('Hasil: batal'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  for (final size in [const Size(320, 700), const Size(844, 390)]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('sheet scrolls at $size with ${scale}x text and keyboard', (
        tester,
      ) async {
        await mount(tester, size: size, textScale: scale, keyboardHeight: 120);
        expect(tester.takeException(), isNull);
        await tapVisible(tester, find.text('Disetujui'));
        await tapVisible(tester, find.byKey(const ValueKey('filter-apply')));
        expect(find.text('Hasil: approved'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('sheet uses existing colors and accessible tap targets', (
    tester,
  ) async {
    await mount(tester);
    final handle = tester.ensureSemantics();
    try {
      final apply = tester.widget<FilledButton>(
        find.byKey(const ValueKey('filter-apply')),
      );
      expect(apply.style!.backgroundColor!.resolve({}), ColorConstant.primary);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    } finally {
      handle.dispose();
    }
  });
}

class _FilterDemo extends StatefulWidget {
  const _FilterDemo({required this.filters});

  final Set<String> filters;

  @override
  State<_FilterDemo> createState() => _FilterDemoState();
}

class _FilterDemoState extends State<_FilterDemo> {
  String result = 'belum diterapkan';

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        Text('Hasil: $result'),
        TextButton(
          onPressed: () async {
            String? warehouse;
            String? category;
            String? status;
            final applied = await FilterBottomSheet.show<String>(
              context: context,
              builder: (sheetContext) => StatefulBuilder(
                builder: (context, setDraft) {
                  void clear() => setDraft(() {
                    warehouse = null;
                    category = null;
                    status = null;
                  });

                  return FilterBottomSheet(
                    filters: [
                      if (widget.filters.contains('warehouse'))
                        BaseField.filterDropdown<String>(
                          labelText: 'Gudang',
                          hintText: 'Pilih Gudang',
                          items: const ['Gudang Contoh A', 'Gudang Contoh B'],
                          selectedItem: warehouse,
                          onChanged: (value) =>
                              setDraft(() => warehouse = value),
                        ),
                      if (widget.filters.contains('category'))
                        BaseField.filterDropdown<String>(
                          labelText: 'Kategori',
                          hintText: 'Pilih Kategori',
                          items: const [
                            'Kategori Contoh A',
                            'Kategori Contoh B',
                          ],
                          selectedItem: category,
                          onChanged: (value) =>
                              setDraft(() => category = value),
                        ),
                      if (widget.filters.contains('status'))
                        FilterStatusSelector<String>(
                          options: const [
                            FilterStatusOption(
                              value: 'pending',
                              label: 'Menunggu',
                            ),
                            FilterStatusOption(
                              value: 'approved',
                              label: 'Disetujui',
                            ),
                          ],
                          value: status,
                          onChanged: (value) => setDraft(() => status = value),
                        ),
                    ],
                    onReset: clear,
                    onApply: () =>
                        Navigator.of(sheetContext)
                            .pop(status ?? warehouse ?? category ?? 'semua'),
                  );
                },
              ),
            );
            if (mounted) setState(() => result = applied ?? 'batal');
          },
          child: const Text('Buka filter'),
        ),
      ],
    ),
  );
}
