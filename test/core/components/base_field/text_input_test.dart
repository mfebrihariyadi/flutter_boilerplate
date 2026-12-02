import 'package:boilerplate/core/components/base_field/base_field.dart';
import 'package:boilerplate/core/components/base_field/enum_base_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

  for (final brightness in Brightness.values) {
    testWidgets('rounded input style follows $brightness theme', (
      tester,
    ) async {
      final scheme = ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: brightness,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(colorScheme: scheme),
          home: Scaffold(
            body: BaseField.text(
              hintText: 'Nama',
              labelText: 'Nama',
              isLabel: true,
              prefixIcon: const Icon(Icons.person_outline),
            ),
          ),
        ),
      );
      final decoration = tester
          .widget<TextField>(find.byType(TextField))
          .decoration!;
      expect(decoration.filled, isTrue);
      expect(decoration.isDense, isNot(isTrue));
      expect(
        decoration.fillColor,
        Color.alphaBlend(
          scheme.primary.withValues(alpha: .065),
          scheme.surface,
        ),
      );
      expect(
        decoration.contentPadding,
        const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      );
      expect(
        (decoration.border as OutlineInputBorder).borderRadius,
        BorderRadius.circular(28),
      );
      expect(
        decoration.focusedBorder!.borderSide,
        BorderSide(color: scheme.primary, width: 1.5),
      );
      expect(decoration.errorMaxLines, 4);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });
  }

  testWidgets('forwards autofill, editing options and submission', (
    tester,
  ) async {
    String? submitted;
    await tester.pumpWidget(
      host(
        BaseField.text(
          hintText: 'Username',
          autofillHints: const [AutofillHints.username],
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (value) => submitted = value,
        ),
      ),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.autofillHints, [AutofillHints.username]);
    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);
    await tester.enterText(find.byType(TextFormField), 'synthetic.user');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, 'synthetic.user');
  });

  testWidgets('optional decoration and style preserve field behavior', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
    );
    await tester.pumpWidget(
      host(
        BaseField.text(
          controller: controller,
          labelText: 'Lokasi',
          isLabel: true,
          hintText: 'Isi lokasi',
          errorText: 'Pesan validasi server',
          prefixIcon: const Icon(Icons.place_outlined),
          onPressed: controller.clear,
          style: const TextStyle(fontSize: 14),
          decoration: const InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: border,
            enabledBorder: border,
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          ),
        ),
      ),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.style?.fontSize, 14);
    expect(field.decoration?.fillColor, Colors.white);
    expect(field.decoration?.border, border);
    expect(field.decoration?.labelText, 'Lokasi');
    expect(field.decoration?.hintText, 'Isi lokasi');
    expect(field.decoration?.errorText, 'Pesan validasi server');
    expect(find.byIcon(Icons.place_outlined), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Rak uji');
    await tester.tap(find.byTooltip('Hapus teks'));
    await tester.pump();
    expect(controller.text, isEmpty);
  });

  testWidgets('validates required and email inputs', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      host(
        Form(
          key: formKey,
          child: BaseField.text(hintText: 'Email', textType: TextType.email),
        ),
      ),
    );
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Tidak boleh kosong'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'invalid');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Email tidak valid'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'user@example.test');
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('forwards custom validator and change callback', (tester) async {
    final formKey = GlobalKey<FormState>();
    String? changed;
    await tester.pumpWidget(
      host(
        Form(
          key: formKey,
          child: BaseField.text(
            hintText: 'Optional',
            validator: (_) => null,
            onChanged: (value) => changed = value,
          ),
        ),
      ),
    );
    expect(formKey.currentState!.validate(), isTrue);
    await tester.enterText(find.byType(TextFormField), 'Value');
    expect(changed, 'Value');
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('disabled suffix does not invoke callback', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      host(
        BaseField.text(
          hintText: 'Password',
          textType: TextType.password,
          isHide: true,
          isEnable: false,
          maxLines: 3,
          onPressed: () => presses++,
        ),
      ),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.obscureText, isTrue);
    expect(field.maxLines, 1);
    expect(field.enableSuggestions, isFalse);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    await tester.tap(find.byType(IconButton), warnIfMissed: false);
    expect(presses, 0);
  });

  testWidgets('numeric fields use numeric keyboard', (tester) async {
    await tester.pumpWidget(
      host(BaseField.text(hintText: 'Number', textType: TextType.number)),
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).keyboardType,
      TextInputType.number,
    );
  });

  testWidgets('password visibility remains controlled by the caller', (
    tester,
  ) async {
    var hidden = true;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => BaseField.text(
            hintText: 'Password',
            textType: TextType.password,
            isHide: hidden,
            onPressed: () => setState(() => hidden = !hidden),
          ),
        ),
      ),
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('Tampilkan password'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isFalse,
    );
  });

  testWidgets('next action advances focus exactly once', (tester) async {
    final first = FocusNode();
    final second = FocusNode();
    final third = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    addTearDown(third.dispose);
    await tester.pumpWidget(
      host(
        Column(
          children: [
            BaseField.text(hintText: 'First', focusNode: first),
            BaseField.text(hintText: 'Second', focusNode: second),
            BaseField.text(hintText: 'Third', focusNode: third),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(TextFormField).first);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(second.hasFocus, isTrue);
    expect(third.hasFocus, isFalse);
  });

  testWidgets('tap outside dismisses without a GetX context', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      host(
        Column(
          children: [
            BaseField.text(
              hintText: 'Name',
              focusNode: focus,
              dismissKeyboardOnTapOutside: true,
            ),
            const Expanded(child: SizedBox.expand()),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(TextFormField));
    await tester.pump();
    expect(focus.hasFocus, isTrue);
    await tester.tapAt(const Offset(100, 300));
    await tester.pump();
    expect(focus.hasFocus, isFalse);
    expect(tester.takeException(), isNull);
  });
}
