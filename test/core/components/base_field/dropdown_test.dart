import 'package:boilerplate/core/components/base_field/abstract_base_dropdown.dart';
import 'package:boilerplate/core/components/base_field/dropdown_multi.dart';
import 'package:boilerplate/core/components/base_field/dropdown_single.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
  localizationsDelegates: BaseDropdownField.localizationsDelegates,
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(24), child: child),
  ),
);

enum _Option { first, second }

void main() {
  test('multi comparator uses equality fallback and honors an override', () {
    final fallback = MultiDropdownField<_Option>(
      hintText: 'Choose options',
      items: (_, _) => _Option.values,
    );
    expect(fallback.compareItems(_Option.first, _Option.first), isTrue);
    expect(fallback.compareItems(_Option.first, _Option.second), isFalse);

    final overridden = MultiDropdownField<_Option>(
      hintText: 'Choose options',
      items: (_, _) => _Option.values,
      compareFn: (_, _) => true,
    );
    expect(overridden.compareItems(_Option.first, _Option.second), isTrue);
  });

  group('dropdown rendering', () {
    testWidgets('single dropdown opens, selects and clears an item', (
      tester,
    ) async {
      String? selection;
      await tester.pumpWidget(
        _host(
          SingleDropdownField<String>(
            hintText: 'Choose one',
            items: (_, _) => ['Alpha', 'Beta'],
            onChanged: (value) => selection = value,
          ),
        ),
      );

      expect(find.text('Choose one', findRichText: true), findsOneWidget);
      await tester.tap(find.byType(DropdownSearch<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beta'));
      await tester.pumpAndSettle();

      expect(selection, 'Beta');
      expect(find.text('Beta', findRichText: true), findsOneWidget);
      await tester.tap(find.byTooltip('Clear Value'));
      await tester.pumpAndSettle();
      expect(selection, isNull);
      expect(find.text('Choose one', findRichText: true), findsOneWidget);
    });

    testWidgets('multi dropdown selects with one checkbox per item', (
      tester,
    ) async {
      List<String>? selection;
      await tester.pumpWidget(
        _host(
          MultiDropdownField<String>(
            hintText: 'Choose several',
            items: (_, _) => ['Alpha', 'Beta'],
            onChanged: (value) => selection = value,
            selectedItemsBuilder: (_, values) =>
                Text('Selected: ${values.join(', ')}'),
          ),
        ),
      );

      await tester.tap(find.byType(DropdownSearch<String>));
      await tester.pumpAndSettle();
      // material_ui's Checkbox is a different class from Flutter's Checkbox.
      final checkboxes = find.byWidgetPredicate(
        (widget) => widget.runtimeType.toString() == 'Checkbox',
      );
      expect(checkboxes, findsNWidgets(2));
      await tester.tap(find.text('Alpha'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DONE', findRichText: true));
      await tester.pumpAndSettle();

      expect(selection, ['Alpha', 'Beta']);
      expect(find.text('Selected: Alpha, Beta'), findsOneWidget);
    });

    testWidgets('multi dropdown forwards label, hint and external error', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          MultiDropdownField<String>(
            hintText: 'Choose several',
            labelText: 'Departments',
            isLabel: true,
            errorText: 'Selection rejected',
            items: (_, _) => ['Alpha'],
          ),
        ),
      );

      expect(find.text('Departments', findRichText: true), findsOneWidget);
      expect(find.text('Choose several', findRichText: true), findsOneWidget);
      expect(
        find.text('Selection rejected', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('generic selections work without an explicit comparator', (
      tester,
    ) async {
      _Option? selection;
      await tester.pumpWidget(
        _host(
          SingleDropdownField<_Option>(
            hintText: 'Choose option',
            items: (_, _) => _Option.values,
            itemAsString: (item) => item.name,
            onChanged: (value) => selection = value,
          ),
        ),
      );

      await tester.tap(find.byType(DropdownSearch<_Option>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('second'));
      await tester.pumpAndSettle();
      expect(selection, _Option.second);
      expect(tester.takeException(), isNull);
    });

    testWidgets('search receives focus node and keyboard action', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SingleDropdownField<String>(
            hintText: 'Choose one',
            focusNode: focusNode,
            textInputAction: TextInputAction.search,
            searchHintText: 'Search options',
            items: (_, _) => ['Alpha'],
          ),
        ),
      );

      await tester.tap(find.byType(DropdownSearch<String>));
      await tester.pumpAndSettle();
      final input = tester.widget<EditableText>(find.byType(EditableText));
      expect(input.focusNode, same(focusNode));
      expect(input.textInputAction, TextInputAction.search);
      expect(find.text('Search options', findRichText: true), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });

    testWidgets('single validator override permits an empty selection', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SingleDropdownField<String>(
            hintText: 'Optional',
            items: (_, _) => ['Alpha'],
            validator: (_) => null,
          ),
        ),
      );
      final dropdown = tester.widget<DropdownSearch<String>>(
        find.byType(DropdownSearch<String>),
      );
      expect(dropdown.validator!(null), isNull);
    });
  });
}
