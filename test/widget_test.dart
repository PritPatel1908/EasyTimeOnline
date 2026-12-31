import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:easy_time_online/main.dart';

void main() {
  testWidgets('renders the EasyTime Online splash animation', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const EasyTimeOnlineApp());

    expect(find.byType(EasyTimeSplashScreen), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(
      find.bySemanticsLabel('EasyTime Online. Attendance, Leave and Payroll.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 5400));
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('waits for app initialization after the animation finishes', (
    WidgetTester tester,
  ) async {
    final initialization = Completer<void>();
    await tester.pumpWidget(
      EasyTimeOnlineApp(initialization: initialization.future),
    );

    await tester.tap(find.text('Skip'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();

    expect(find.byType(EasyTimeSplashScreen), findsOneWidget);
    expect(find.byType(EasyTimeHomeScreen), findsNothing);

    initialization.complete();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(EasyTimeHomeScreen), findsOneWidget);
  });

  testWidgets('waits for the animation after app initialization finishes', (
    WidgetTester tester,
  ) async {
    final initialization = Completer<void>();
    await tester.pumpWidget(
      EasyTimeOnlineApp(initialization: initialization.future),
    );

    initialization.complete();
    await tester.pump();
    expect(find.byType(EasyTimeSplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 6500));
    await tester.pumpAndSettle();

    expect(find.byType(EasyTimeHomeScreen), findsOneWidget);
  });

  testWidgets('skips motion when reduced motion is enabled', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const EasyTimeSplashScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(EasyTimeHomeScreen), findsOneWidget);
  });
}
