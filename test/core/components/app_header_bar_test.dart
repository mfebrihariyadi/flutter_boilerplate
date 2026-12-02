import 'package:boilerplate/core/components/app_header_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('reusable header exposes back and caller supplied actions', (
    tester,
  ) async {
    var backCalls = 0;
    var actionCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppHeaderBar(
            title: 'Detail Dokumen',
            backTooltip: 'Tutup dokumen',
            onBack: () => backCalls++,
            actions: [
              IconButton(
                tooltip: 'Aksi dokumen',
                onPressed: () => actionCalls++,
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
        ),
      ),
    );
    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(appBar.scrolledUnderElevation, 0);
    expect(appBar.clipBehavior, Clip.antiAlias);
    final gradient = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).gradient != null,
    );
    expect(tester.getSize(gradient).height, 96);
    expect(
      tester.getSize(gradient).width,
      tester.view.physicalSize.width / tester.view.devicePixelRatio,
    );
    expect(
      appBar.systemOverlayStyle!.statusBarIconBrightness,
      Brightness.light,
    );
    expect(
      tester.getSize(find.byTooltip('Tutup dokumen')).shortestSide,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.byTooltip('Tutup dokumen'));
    await tester.tap(find.byTooltip('Aksi dokumen'));
    expect(backCalls, 1);
    expect(actionCalls, 1);
  });

  testWidgets('disabled back does not pop and large text fits narrow header', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const Scaffold(
          appBar: AppHeaderBar(
            title: 'Work Order Request',
            toolbarHeight: 152,
            onBack: null,
          ),
        ),
      ),
    );
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<AppHeaderBar>(find.byType(AppHeaderBar))
          .preferredSize
          .height,
      172,
    );
  });
}
