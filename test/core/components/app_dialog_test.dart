import 'package:boilerplate/core/components/app_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  Future<Future<bool?>> open(
    WidgetTester tester,
    Future<bool?> Function() show,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    final result = show();
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('confirm returns true', (tester) async {
    final result = await open(
      tester,
      () => AppDialog.show(title: 'Logout', message: 'Keluar?'),
    );
    expect(find.text('Keluar?'), findsOneWidget);
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });

  testWidgets('cancel returns false', (tester) async {
    final result = await open(tester, () => AppDialog.show(title: 'Logout'));
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });

  testWidgets('confirmOnly hides the cancel button', (tester) async {
    final result = await open(
      tester,
      () => AppDialog.show(title: 'Info', confirmOnly: true),
    );
    expect(find.text('Batal'), findsNothing);
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });

  testWidgets('confirmDelete uses destructive wording', (tester) async {
    final result = await open(
      tester,
      () => AppDialog.confirmDelete(itemName: 'data'),
    );
    expect(
      find.text('Apakah Anda yakin ingin menghapus data ini?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Hapus').last);
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });
}
