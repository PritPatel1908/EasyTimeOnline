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
      find.bySemanticsLabel(
        'EasyTime Online. Attendance, Leave, Payroll and HRMS.',
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      const Color(0xFFFFFFFF),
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

  testWidgets('animates employee avatars through check-in and fade-out', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: EasyTimeSplashScreen()));

    for (final duration in [
      const Duration(milliseconds: 2200),
      const Duration(milliseconds: 700),
      const Duration(milliseconds: 700),
      const Duration(milliseconds: 500),
      const Duration(milliseconds: 400),
      const Duration(milliseconds: 600),
      const Duration(milliseconds: 400),
    ]) {
      await tester.pump(duration);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('keeps splash text readable on a compact viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: EasyTimeSplashScreen()));
    for (final duration in [
      const Duration(seconds: 2),
      const Duration(seconds: 2),
      const Duration(seconds: 2),
    ]) {
      await tester.pump(duration);
      expect(tester.takeException(), isNull);
    }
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
