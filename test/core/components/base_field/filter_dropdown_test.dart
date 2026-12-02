import 'package:boilerplate/core/components/base_field/base_field.dart';
import 'package:boilerplate/core/constants/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child, {double textScale = 1}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: child!,
  ),
  home: Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: child,
    ),
  ),
);

enum _Option { first, second }

void main() {
  testWidgets('hint color can be overridden without changing the default', (
    tester,
  ) async {
    for (final color in <Color?>[null, Colors.black]) {
      await tester.pumpWidget(
        _host(
          BaseField.filterDropdown<int>(
            labelText: 'Kategori',
            hintText: 'Pilih kategori',
            items: const [1],
            hintColor: color,
            onChanged: (_) {},
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Pilih kategori')).style!.color,
        color ??
            Color.alphaBlend(
              ColorConstant.alternative2.withValues(alpha: .65),
              ColorConstant.grey,
            ),
      );
    }
  });

  testWidgets('selects, clears and follows an external controlled reset', (
    tester,
  ) async {
    _Option? selection;
    late StateSetter updateHost;
    final changes = <_Option?>[];
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) {
            updateHost = setState;
            return BaseField.filterDropdown<_Option>(
              labelText: 'Departemen',
              hintText: 'Pilih departemen',
              items: _Option.values,
              selectedItem: selection,
              itemAsString: (item) => item.name,
              onChanged: (value) {
                changes.add(value);
                setState(() => selection = value);
              },
            );
          },
        ),
      ),
    );

    expect(
      tester
          .widget<DropdownButton<_Option>>(find.byType(DropdownButton<_Option>))
          .value,
      isNull,
    );
    await tester.tap(find.byType(DropdownButton<_Option>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('second').last);
    await tester.pumpAndSettle();
    expect(selection, _Option.second);
    expect(changes, [_Option.second]);

    await tester.tap(find.byTooltip('Hapus pilihan'));
    await tester.pumpAndSettle();
    expect(selection, isNull);
    expect(changes, [_Option.second, null]);
    expect(find.byTooltip('Hapus pilihan'), findsNothing);

    updateHost(() => selection = _Option.first);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<_Option>>(find.byType(DropdownButton<_Option>))
          .value,
      _Option.first,
    );
    updateHost(() => selection = null);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<_Option>>(find.byType(DropdownButton<_Option>))
          .value,
      isNull,
    );
    expect(changes, [_Option.second, null]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not retain selection or clear without a caller rebuild', (
    tester,
  ) async {
    final changes = <String?>[];
    await tester.pumpWidget(
      _host(
        BaseField.filterDropdown<String>(
          labelText: 'Lokasi',
          hintText: 'Pilih lokasi',
          items: const ['Alpha', 'Beta'],
          selectedItem: 'Alpha',
          onChanged: changes.add,
        ),
      ),
    );

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beta').last);
    await tester.pumpAndSettle();
    expect(changes, ['Beta']);
    expect(
      tester
          .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .value,
      'Alpha',
    );
    await tester.tap(find.byTooltip('Hapus pilihan'));
    await tester.pumpAndSettle();
    expect(changes, ['Beta', null]);
    expect(
      tester
          .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .value,
      'Alpha',
    );
  });

  for (final disableWithFlag in [true, false]) {
    testWidgets(
      'disables selection and clear with ${disableWithFlag ? 'flag' : 'null callback'}',
      (tester) async {
        var calls = 0;
        await tester.pumpWidget(
          _host(
            BaseField.filterDropdown<String>(
              labelText: 'Lokasi',
              hintText: 'Pilih lokasi',
              items: const ['Alpha', 'Beta'],
              selectedItem: 'Alpha',
              isEnable: !disableWithFlag,
              onChanged: disableWithFlag ? (_) => calls++ : null,
            ),
          ),
        );

        expect(
          tester
              .widget<DropdownButton<String>>(
                find.byType(DropdownButton<String>),
              )
              .onChanged,
          isNull,
        );
        expect(
          tester.widget<IconButton>(find.byType(IconButton)).onPressed,
          isNull,
        );
        await tester.tap(find.byType(DropdownButton<String>));
        await tester.tap(find.byTooltip('Hapus pilihan'));
        await tester.pumpAndSettle();
        expect(calls, 0);
        expect(find.text('Beta').hitTestable(), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('uses a static label, optional hint, error and core colors', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        BaseField.filterDropdown<String>(
          labelText: 'Departemen',
          hintText: 'Pilih departemen',
          items: const ['Alpha'],
          errorText: 'Pilihan tidak tersedia',
          onChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Departemen'), findsOneWidget);
    expect(find.text('Pilih departemen'), findsOneWidget);
    expect(find.text('Pilihan tidak tersedia'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Departemen')).dy,
      lessThan(tester.getTopLeft(find.byType(InputDecorator)).dy),
    );
    final decoration = tester
        .widget<InputDecorator>(find.byType(InputDecorator))
        .decoration;
    expect(decoration.labelText, isNull);
    expect(decoration.fillColor, ColorConstant.white);
    expect(decoration.errorStyle!.color, ColorConstant.dangerous);
    final border = decoration.enabledBorder! as OutlineInputBorder;
    expect(border.borderRadius, BorderRadius.circular(14));
    expect(border.borderSide.color, ColorConstant.border);
    expect(
      (decoration.focusedBorder! as OutlineInputBorder).borderSide.color,
      ColorConstant.primary,
    );
    expect(tester.widget<Text>(find.text('Departemen')).style!.color, isNull);
    expect(
      tester.widget<Text>(find.text('Pilih departemen')).style!.color,
      Color.alphaBlend(
        ColorConstant.alternative2.withValues(alpha: .65),
        ColorConstant.grey,
      ),
    );
    expect(
      tester
          .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .dropdownColor,
      ColorConstant.white,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty optional items render without validation or overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        BaseField.filterDropdown<String>(
          labelText: 'Lokasi',
          hintText: 'Semua lokasi',
          items: const [],
          onChanged: (_) {},
        ),
      ),
    );
    expect(find.text('Semua lokasi'), findsOneWidget);
    expect(
      tester.getSize(find.byType(DropdownButton<String>)).height,
      greaterThanOrEqualTo(48),
    );
    expect(find.text('Tidak boleh kosong'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports 320px, 2x text, long options and keyboard inset', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 220);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    const option = 'Departemen perawatan fasilitas gedung';
    await tester.pumpWidget(
      _host(
        BaseField.filterDropdown<String>(
          labelText: 'Departemen dan penanggung jawab',
          hintText: 'Pilih departemen yang tersedia',
          items: const [option, 'Operasional'],
          selectedItem: option,
          errorText: 'Pilihan departemen belum dapat digunakan saat ini',
          onChanged: (_) {},
        ),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(DropdownButton<String>)).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byType(IconButton)).shortestSide,
      greaterThanOrEqualTo(48),
    );
    final dropdown = tester.widget<DropdownButton<String>>(
      find.byType(DropdownButton<String>),
    );
    expect(dropdown.itemHeight, isNull);
    expect(dropdown.isExpanded, isTrue);
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens with keyboard focus and dismisses with escape', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        BaseField.filterDropdown<String>(
          labelText: 'Lokasi',
          hintText: 'Pilih lokasi',
          items: const ['Alpha', 'Beta'],
          onChanged: (_) {},
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Beta').hitTestable(), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Beta').hitTestable(), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
