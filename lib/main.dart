import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const EasyTimeOnlineApp());
}

class EasyTimeOnlineApp extends StatelessWidget {
  const EasyTimeOnlineApp({super.key, this.initialization});

  static const _background = Color(0xFF05040F);

  final Future<void>? initialization;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EasyTime Online',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _background,
        useMaterial3: true,
      ),
      home: EasyTimeSplashScreen(initialization: initialization),
    );
  }
}

class EasyTimeSplashScreen extends StatefulWidget {
  const EasyTimeSplashScreen({super.key, this.initialization});

  final Future<void>? initialization;

  @override
  State<EasyTimeSplashScreen> createState() => _EasyTimeSplashScreenState();
}

class _EasyTimeSplashScreenState extends State<EasyTimeSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _animationComplete = false;
  bool _initializationComplete = false;
  bool _hasStarted = false;
  bool _hasNavigated = false;
  bool _animationsDisabled = false;
  Object? _initializationError;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6500),
    )..addStatusListener(_handleAnimationStatus);

    final initialization = widget.initialization;
    if (initialization == null) {
      _initializationComplete = true;
    } else {
      initialization.then<void>(
        (_) {
          if (!mounted) return;
          _initializationComplete = true;
          _maybeNavigate();
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!mounted) return;
          setState(() => _initializationError = error);
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stackTrace,
              library: 'app initialization',
              context: ErrorDescription('while initializing EasyTime Online'),
            ),
          );
        },
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animationsDisabled = MediaQuery.of(context).disableAnimations;
    if (!_hasStarted) {
      _hasStarted = true;
      if (_animationsDisabled) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    } else if (_animationsDisabled && !_controller.isCompleted) {
      _controller.value = 1;
    }
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _animationComplete) return;
    _markAnimationComplete();
  }

  void _markAnimationComplete() {
    if (_animationComplete) return;
    _animationComplete = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {});
    });
    _maybeNavigate();
  }

  void _maybeNavigate() {
    if (!mounted ||
        !_animationComplete ||
        !_initializationComplete ||
        _hasNavigated) {
      return;
    }

    _hasNavigated = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement<void, void>(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 180),
          pageBuilder: (_, _, _) => const EasyTimeHomeScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _skip() {
    _controller.value = 1;
    _markAnimationComplete();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF05040F),
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF05040F),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              label: 'EasyTime Online. Attendance, Leave and Payroll.',
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _SplashPainter(animation: _controller),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            if (!_animationComplete)
              Positioned(
                top: 0,
                right: 12,
                child: SafeArea(
                  child: TextButton(
                    onPressed: _skip,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFF5F5FA),
                    ),
                    child: const Text('Skip'),
                  ),
                ),
              ),
            if (_initializationError != null)
              Positioned(
                left: 24,
                right: 24,
                bottom: 88,
                child: Text(
                  'Unable to initialize EasyTime Online',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFFF5F5FA).withAlpha(204),
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class EasyTimeHomeScreen extends StatelessWidget {
  const EasyTimeHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF05040F),
      body: Center(
        child: Text(
          'EASYTIME ONLINE',
          style: TextStyle(
            color: Color(0xFFF5F5FA),
            fontSize: 11,
            fontWeight: FontWeight.w400,
            letterSpacing: 4.2,
          ),
        ),
      ),
    );
  }
}

class _SplashPainter extends CustomPainter {
  _SplashPainter({required Animation<double> animation})
    : _animation = animation,
      super(repaint: animation);

  static const _background = Color(0xFF05040F);
  static const _teal = Color(0xFF39E6D0);
  static const _magenta = Color(0xFFCC56F3);
  static const _deviceCyan = Color(0xFF22E6E0);
  static const _deviceMagenta = Color(0xFFFF2E88);
  static const _white = Color(0xFFF5F5FA);

  static const _logoPhase = Interval(0.02, 0.30, curve: Curves.easeOutCubic);
  static const _devicePhase = Interval(
    0.10,
    0.37,
    curve: Curves.easeInOutCubic,
  );
  static const _peoplePhase = Interval(0.32, 0.49, curve: Curves.easeOutCubic);
  static const _touchPhase = Interval(0.48, 0.58, curve: Curves.easeInOutCubic);
  static const _trailPhase = Interval(0.50, 0.60, curve: Curves.easeOutCubic);
  static const _flashPhase = Interval(0.57, 0.66, curve: Curves.easeInOutCubic);
  static const _impactPhase = Interval(0.57, 0.75, curve: Curves.easeOutCubic);
  static const _successPhase = Interval(0.58, 0.66, curve: Curves.easeOutCubic);
  static const _tickPhase = Interval(0.64, 0.74, curve: Curves.easeOutBack);
  static const _iconLaunchPhase = Interval(
    0.68,
    0.73,
    curve: Curves.easeOutCubic,
  );
  static const _iconOrbitPhase = Interval(
    0.72,
    0.79,
    curve: Curves.easeInOutCubic,
  );
  static const _iconSpiralPhase = Interval(
    0.79,
    0.84,
    curve: Curves.easeInCubic,
  );
  static const _iconExitPhase = Interval(0.82, 0.86, curve: Curves.easeInCubic);
  static const _peopleExitPhase = Interval(
    0.58,
    0.64,
    curve: Curves.easeInCubic,
  );
  static const _trailExitPhase = Interval(
    0.60,
    0.65,
    curve: Curves.easeInCubic,
  );
  static const _deviceFadePhase = Interval(
    0.82,
    0.87,
    curve: Curves.easeInCubic,
  );
  static const _logoMergePhase = Interval(
    0.84,
    0.87,
    curve: Curves.easeOutCubic,
  );
  static const _initialBrandExitPhase = Interval(
    0.59,
    0.66,
    curve: Curves.easeInCubic,
  );
  static const _finalTitlePhase = Interval(
    0.86,
    0.90,
    curve: Curves.easeOutCubic,
  );
  static const _underlinePhase = Interval(
    0.89,
    0.92,
    curve: Curves.easeOutCubic,
  );
  static const _finalTitleFadePhase = Interval(
    0.935,
    0.965,
    curve: Curves.easeInCubic,
  );
  static const _logoZoomPhase = Interval(0.955, 0.99, curve: Curves.easeInExpo);
  static const _nextScreenPhase = Interval(
    0.985,
    1.0,
    curve: Curves.easeOutCubic,
  );
  static const _wordmarkPhase = Interval(
    0.34,
    0.61,
    curve: Curves.easeOutCubic,
  );
  static const _servicesPhase = Interval(
    0.52,
    0.75,
    curve: Curves.easeOutCubic,
  );
  static const _progressPhase = Interval(
    0.70,
    0.98,
    curve: Curves.easeInOutCubic,
  );

  final Animation<double> _animation;
  Size? _geometrySize;
  late _MeasuredPath _devicePath;
  late _MeasuredPath _fingerTrailPath;
  late Path _workerFigurePath;
  late Path _employeeFigurePath;
  late Path _workerArmPath;
  late PathMetric _workerArmMetric;
  late Path _successTickPath;
  late Path _clockHandsPath;
  late List<Path> _serviceIconPaths;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = _animation.value;
    canvas.drawColor(_background, BlendMode.src);
    _paintBackground(canvas, size, progress);

    final logoProgress = _logoPhase.transform(progress);
    final deviceProgress = _devicePhase.transform(progress);
    final peopleProgress = _peoplePhase.transform(progress);
    final touchProgress = _touchPhase.transform(progress);
    final trailProgress = _trailPhase.transform(progress);
    final flashProgress = _flashPhase.transform(progress);
    final impactProgress = _impactPhase.transform(progress);
    final successProgress = _successPhase.transform(progress);
    final tickProgress = _tickPhase.transform(progress);
    final iconLaunchProgress = _iconLaunchPhase.transform(progress);
    final iconOrbitProgress = _iconOrbitPhase.transform(progress);
    final iconSpiralProgress = _iconSpiralPhase.transform(progress);
    final iconExitProgress = _iconExitPhase.transform(progress);
    final iconVisibility = iconLaunchProgress * (1 - iconExitProgress);
    final peopleVisibility =
        peopleProgress * (1 - _peopleExitPhase.transform(progress));
    final trailVisibility =
        trailProgress * (1 - _trailExitPhase.transform(progress));
    final deviceVisibility = 1 - _deviceFadePhase.transform(progress);
    final logoMergeProgress = _logoMergePhase.transform(progress);
    final initialBrandVisibility =
        1 - _initialBrandExitPhase.transform(progress);
    final finalTitleProgress = _finalTitlePhase.transform(progress);
    final titleFadeProgress = _finalTitleFadePhase.transform(progress);
    final underlineProgress = _underlinePhase.transform(progress);
    final logoZoomProgress = _logoZoomPhase.transform(progress);
    final nextScreenProgress = _nextScreenPhase.transform(progress);
    final wordmarkProgress = _wordmarkPhase.transform(progress);
    final servicesProgress = _servicesPhase.transform(progress);
    final progressBarProgress = _progressPhase.transform(progress);

    final radius = math
        .min(size.width * 0.17, size.height * 0.095)
        .clamp(42.0, 70.0)
        .toDouble();
    final center = Offset(size.width / 2, size.height * 0.39);
    _cacheGeometry(size, center, radius);

    _paintDevice(
      canvas,
      center,
      radius,
      logoProgress,
      deviceProgress,
      successProgress,
      deviceVisibility,
    );
    _paintPeople(canvas, size, center, radius, peopleVisibility, touchProgress);
    _paintFingerTrail(canvas, trailVisibility);
    _paintServiceIcons(
      canvas,
      size,
      center,
      radius,
      iconLaunchProgress,
      iconOrbitProgress,
      iconSpiralProgress,
      iconVisibility,
    );
    _paintWordmark(
      canvas,
      size,
      center,
      radius,
      wordmarkProgress * initialBrandVisibility,
      servicesProgress * initialBrandVisibility,
    );
    _paintFooter(canvas, size, progressBarProgress);
    _paintImpact(canvas, size, center, radius, flashProgress, impactProgress);
    _paintSuccessTick(canvas, center, radius, tickProgress * deviceVisibility);
    _paintMergedLogo(
      canvas,
      center,
      radius,
      logoMergeProgress * (1 - logoZoomProgress),
    );
    _paintFinalTitle(
      canvas,
      size,
      center,
      radius,
      finalTitleProgress,
      underlineProgress,
      1 - titleFadeProgress,
    );
    if (logoZoomProgress > 0) {
      _paintMergedLogo(
        canvas,
        center,
        radius,
        logoZoomProgress,
        scale: 1 + 24 * logoZoomProgress,
      );
    }
    _paintNextScreen(canvas, size, nextScreenProgress);
  }

  void _cacheGeometry(Size size, Offset center, double radius) {
    if (_geometrySize == size) return;

    _geometrySize = size;
    _devicePath = _MeasuredPath(_deviceOutline(center, radius));
    _fingerTrailPath = _MeasuredPath(_createFingerTrail(center, radius));
    _workerFigurePath = _workerPath(radius);
    _employeeFigurePath = _employeePath(radius);
    _workerArmPath = _workerArm(radius);
    _workerArmMetric = _workerArmPath.computeMetrics().first;
    _successTickPath = _createSuccessTick(center, radius);
    _clockHandsPath = _createClockHands(center, radius);
    _serviceIconPaths = List<Path>.generate(4, _serviceIconPath);
  }

  void _paintBackground(Canvas canvas, Size size, double progress) {
    final breath = 0.5 - 0.5 * math.cos(progress * math.pi * 2);
    final tealOpacity = 0.11 + breath * 0.07;
    final magentaOpacity = 0.09 + (1 - breath) * 0.07;

    final glowRadius = math.max(size.width, size.height) * 0.78;
    canvas.drawCircle(
      Offset(size.width * 0.04, size.height * 0.06),
      glowRadius,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                _withOpacity(_teal, tealOpacity),
                _withOpacity(_teal, tealOpacity * 0.28),
                _withOpacity(_teal, 0),
              ],
              stops: const [0, 0.42, 1],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * 0.04, size.height * 0.06),
                radius: glowRadius,
              ),
            ),
    );
    canvas.drawCircle(
      Offset(size.width * 0.96, size.height * 0.94),
      glowRadius,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                _withOpacity(_magenta, magentaOpacity),
                _withOpacity(_magenta, magentaOpacity * 0.25),
                _withOpacity(_magenta, 0),
              ],
              stops: const [0, 0.43, 1],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * 0.96, size.height * 0.94),
                radius: glowRadius,
              ),
            ),
    );

    final vignette = Paint()
      ..shader = RadialGradient(
        colors: [_withOpacity(_background, 0), _withOpacity(_background, 0.42)],
        stops: const [0.35, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, vignette);
  }

  void _paintDevice(
    Canvas canvas,
    Offset center,
    double radius,
    double logoProgress,
    double deviceProgress,
    double successProgress,
    double deviceVisibility,
  ) {
    if (logoProgress <= 0) return;

    final scale = 0.78 + 0.22 * logoProgress;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy);

    final body = _devicePath;
    final bounds = Rect.fromCenter(
      center: center,
      width: radius * 1.5,
      height: radius * 2.16,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds, Radius.circular(radius * 0.2)),
      Paint()
        ..color = _withOpacity(
          Color.lerp(const Color(0xFF0B101B), _white, successProgress)!,
          deviceVisibility,
        ),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bounds.deflate(radius * 0.035),
        Radius.circular(radius * 0.18),
      ),
      Paint()
        ..color = _withOpacity(
          _deviceCyan,
          0.08 * logoProgress * deviceVisibility,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );

    _drawProgressiveStroke(
      canvas,
      body,
      progress: deviceProgress,
      color: _deviceMagenta,
      offset: const Offset(1.4, 0.8),
      opacity: logoProgress * deviceVisibility * 0.9,
    );
    _drawProgressiveStroke(
      canvas,
      body,
      progress: deviceProgress,
      color: _deviceCyan,
      offset: const Offset(-1.4, -0.8),
      opacity: logoProgress * deviceVisibility,
    );
    if (successProgress > 0 && deviceVisibility > 0) {
      _drawProgressiveStroke(
        canvas,
        body,
        progress: 1,
        color: _white,
        offset: Offset.zero,
        opacity: successProgress * deviceVisibility,
        lineWidth: 2.2,
      );
    }

    canvas.restore();
  }

  Path _createFingerTrail(Offset center, double radius) => Path()
    ..moveTo(center.dx - radius * 0.70, center.dy + radius * 0.52)
    ..quadraticBezierTo(
      center.dx - radius * 0.34,
      center.dy + radius * 0.40,
      center.dx,
      center.dy + radius * 0.52,
    );

  Path _deviceOutline(Offset center, double radius) {
    final bounds = Rect.fromCenter(
      center: center,
      width: radius * 1.5,
      height: radius * 2.16,
    );
    final screen = Rect.fromLTRB(
      center.dx - radius * 0.49,
      center.dy - radius * 0.76,
      center.dx + radius * 0.49,
      center.dy - radius * 0.14,
    );
    final sensorCenter = Offset(center.dx, center.dy + radius * 0.52);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(bounds, Radius.circular(radius * 0.2)))
      ..addRRect(
        RRect.fromRectAndRadius(screen, Radius.circular(radius * 0.075)),
      )
      ..addOval(Rect.fromCircle(center: sensorCenter, radius: radius * 0.25));

    for (var index = 0; index < 3; index++) {
      final y = screen.top + radius * (0.19 + index * 0.13);
      final line = Path()
        ..moveTo(screen.left + radius * 0.14, y)
        ..lineTo(screen.right - radius * 0.14, y);
      path.addPath(line, Offset.zero);
    }

    final fingerprintTop = sensorCenter.dy - radius * 0.14;
    final fingerprintBottom = sensorCenter.dy + radius * 0.15;
    path
      ..moveTo(center.dx - radius * 0.13, fingerprintBottom)
      ..cubicTo(
        center.dx - radius * 0.17,
        sensorCenter.dy - radius * 0.19,
        center.dx + radius * 0.17,
        sensorCenter.dy - radius * 0.19,
        center.dx + radius * 0.13,
        fingerprintBottom,
      )
      ..moveTo(center.dx - radius * 0.075, fingerprintBottom)
      ..cubicTo(
        center.dx - radius * 0.10,
        fingerprintTop,
        center.dx + radius * 0.10,
        fingerprintTop,
        center.dx + radius * 0.075,
        fingerprintBottom,
      )
      ..moveTo(center.dx, sensorCenter.dy - radius * 0.105)
      ..lineTo(center.dx, sensorCenter.dy + radius * 0.065)
      ..moveTo(center.dx - radius * 0.19, sensorCenter.dy + radius * 0.035)
      ..quadraticBezierTo(
        center.dx - radius * 0.16,
        sensorCenter.dy + radius * 0.17,
        center.dx - radius * 0.08,
        sensorCenter.dy + radius * 0.21,
      )
      ..moveTo(center.dx + radius * 0.19, sensorCenter.dy + radius * 0.035)
      ..quadraticBezierTo(
        center.dx + radius * 0.16,
        sensorCenter.dy + radius * 0.17,
        center.dx + radius * 0.08,
        sensorCenter.dy + radius * 0.21,
      );

    final ledCenter = Offset(
      center.dx + radius * 0.47,
      center.dy - radius * 0.91,
    );
    path.addOval(Rect.fromCircle(center: ledCenter, radius: radius * 0.035));
    return path;
  }

  Path _createSuccessTick(Offset center, double radius) => Path()
    ..moveTo(center.dx - radius * 0.20, center.dy + radius * 0.015)
    ..lineTo(center.dx - radius * 0.045, center.dy + radius * 0.18)
    ..lineTo(center.dx + radius * 0.23, center.dy - radius * 0.15);

  Path _createClockHands(Offset center, double radius) => Path()
    ..moveTo(center.dx, center.dy)
    ..lineTo(center.dx - radius * 0.02, center.dy - radius * 0.35)
    ..moveTo(center.dx, center.dy)
    ..lineTo(center.dx + radius * 0.28, center.dy + radius * 0.17);

  void _drawProgressiveStroke(
    Canvas canvas,
    _MeasuredPath path, {
    required double progress,
    required Color color,
    required Offset offset,
    required double opacity,
    double lineWidth = 1.35,
  }) {
    final metrics = path.metrics;
    final totalLength = path.totalLength;
    if (totalLength == 0) return;

    final distance = totalLength * progress.clamp(0.0, 1.0);
    var traversed = 0.0;
    final glowPaint = Paint()
      ..color = _withOpacity(color, opacity * 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final linePaint = Paint()
      ..color = _withOpacity(color, opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    for (final metric in metrics) {
      final segmentDistance = (distance - traversed)
          .clamp(0.0, metric.length)
          .toDouble();
      if (segmentDistance > 0) {
        final segment = metric.extractPath(0, segmentDistance);
        canvas.drawPath(segment, glowPaint);
        canvas.drawPath(segment, linePaint);
      }

      final isTip =
          distance > traversed && distance <= traversed + metric.length;
      final isFinalTip =
          progress >= 1 && traversed + metric.length == totalLength;
      if (isTip || isFinalTip) {
        final tangent = metric.getTangentForOffset(segmentDistance);
        if (tangent != null) {
          canvas.drawCircle(
            tangent.position,
            5.5,
            Paint()
              ..color = _withOpacity(color, opacity * 0.85)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
          );
          canvas.drawCircle(
            tangent.position,
            2.1,
            Paint()..color = _withOpacity(_white, opacity),
          );
        }
      }
      traversed += metric.length;
    }
    canvas.restore();
  }

  void _paintPeople(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
    double peopleProgress,
    double touchProgress,
  ) {
    if (peopleProgress <= 0) return;

    final leftTarget = center.dx - radius * 1.42;
    final leftStart = -radius * 0.5;
    final workerX = leftStart + (leftTarget - leftStart) * peopleProgress;
    final rightTarget = center.dx + radius * 1.42;
    final rightStart = size.width + radius * 0.5;
    final employeeX = rightStart + (rightTarget - rightStart) * peopleProgress;
    final workerOrigin = Offset(workerX, center.dy);
    final employeeOrigin = Offset(employeeX, center.dy);

    _drawNeonFigure(
      canvas,
      _workerFigurePath,
      workerOrigin,
      primary: _deviceCyan,
      secondary: _deviceMagenta,
      opacity: peopleProgress,
    );
    final arm = _workerArmMetric.extractPath(
      0,
      _workerArmMetric.length * (0.55 + 0.45 * touchProgress),
    );
    _drawNeonFigure(
      canvas,
      arm,
      workerOrigin,
      primary: _deviceCyan,
      secondary: _deviceMagenta,
      opacity: peopleProgress,
    );
    _drawNeonFigure(
      canvas,
      _employeeFigurePath,
      employeeOrigin,
      primary: _deviceMagenta,
      secondary: _deviceCyan,
      opacity: peopleProgress,
    );
  }

  Path _workerPath(double radius) {
    final path = Path()
      ..moveTo(-radius * 0.25, -radius * 0.34)
      ..cubicTo(
        -radius * 0.26,
        -radius * 0.52,
        radius * 0.26,
        -radius * 0.52,
        radius * 0.25,
        -radius * 0.34,
      )
      ..lineTo(radius * 0.33, -radius * 0.30)
      ..lineTo(-radius * 0.33, -radius * 0.30)
      ..moveTo(-radius * 0.19, -radius * 0.30)
      ..quadraticBezierTo(-radius * 0.21, -radius * 0.06, 0, -radius * 0.035)
      ..quadraticBezierTo(
        radius * 0.20,
        -radius * 0.06,
        radius * 0.19,
        -radius * 0.30,
      )
      ..moveTo(-radius * 0.08, -radius * 0.015)
      ..lineTo(-radius * 0.08, radius * 0.09)
      ..lineTo(-radius * 0.24, radius * 0.17)
      ..quadraticBezierTo(
        -radius * 0.30,
        radius * 0.20,
        -radius * 0.30,
        radius * 0.30,
      )
      ..lineTo(-radius * 0.28, radius * 0.55)
      ..moveTo(radius * 0.08, -radius * 0.015)
      ..lineTo(radius * 0.08, radius * 0.09)
      ..lineTo(radius * 0.24, radius * 0.17)
      ..quadraticBezierTo(
        radius * 0.30,
        radius * 0.20,
        radius * 0.30,
        radius * 0.30,
      )
      ..lineTo(radius * 0.28, radius * 0.55)
      ..moveTo(-radius * 0.28, radius * 0.55)
      ..lineTo(-radius * 0.18, radius * 0.57)
      ..lineTo(-radius * 0.15, radius * 0.88)
      ..lineTo(-radius * 0.30, radius * 0.91)
      ..lineTo(-radius * 0.34, radius * 0.65)
      ..moveTo(radius * 0.28, radius * 0.55)
      ..lineTo(radius * 0.18, radius * 0.57)
      ..lineTo(radius * 0.15, radius * 0.88)
      ..lineTo(radius * 0.30, radius * 0.91)
      ..lineTo(radius * 0.34, radius * 0.65)
      ..moveTo(-radius * 0.12, radius * 0.14)
      ..lineTo(radius * 0.12, radius * 0.14)
      ..lineTo(radius * 0.10, radius * 0.27)
      ..lineTo(-radius * 0.10, radius * 0.27);
    return path;
  }

  Path _workerArm(double radius) {
    final handX = radius * 1.42;
    final handY = radius * 0.52;
    return Path()
      ..moveTo(radius * 0.22, radius * 0.015)
      ..cubicTo(
        radius * 0.48,
        radius * 0.12,
        radius * 0.47,
        radius * 0.27,
        radius * 0.62,
        radius * 0.31,
      )
      ..quadraticBezierTo(handX - radius * 0.19, handY, handX, handY)
      ..lineTo(handX + radius * 0.035, handY - radius * 0.025);
  }

  Path _employeePath(double radius) {
    final head = Rect.fromCircle(
      center: Offset(0, -radius * 0.31),
      radius: radius * 0.19,
    );
    return Path()
      ..addOval(head)
      ..moveTo(-radius * 0.20, -radius * 0.35)
      ..quadraticBezierTo(
        -radius * 0.17,
        -radius * 0.56,
        radius * 0.12,
        -radius * 0.50,
      )
      ..quadraticBezierTo(
        radius * 0.23,
        -radius * 0.44,
        radius * 0.19,
        -radius * 0.31,
      )
      ..moveTo(-radius * 0.09, -radius * 0.12)
      ..lineTo(-radius * 0.09, radius * 0.015)
      ..lineTo(-radius * 0.25, radius * 0.11)
      ..quadraticBezierTo(
        -radius * 0.30,
        radius * 0.15,
        -radius * 0.30,
        radius * 0.28,
      )
      ..lineTo(-radius * 0.28, radius * 0.56)
      ..moveTo(radius * 0.09, -radius * 0.12)
      ..lineTo(radius * 0.09, radius * 0.015)
      ..lineTo(radius * 0.25, radius * 0.11)
      ..quadraticBezierTo(
        radius * 0.30,
        radius * 0.15,
        radius * 0.30,
        radius * 0.28,
      )
      ..lineTo(radius * 0.28, radius * 0.56)
      ..moveTo(-radius * 0.28, radius * 0.56)
      ..lineTo(-radius * 0.18, radius * 0.58)
      ..lineTo(-radius * 0.15, radius * 0.89)
      ..lineTo(-radius * 0.31, radius * 0.91)
      ..lineTo(-radius * 0.34, radius * 0.66)
      ..moveTo(radius * 0.28, radius * 0.56)
      ..lineTo(radius * 0.18, radius * 0.58)
      ..lineTo(radius * 0.15, radius * 0.89)
      ..lineTo(radius * 0.31, radius * 0.91)
      ..lineTo(radius * 0.34, radius * 0.66)
      ..moveTo(-radius * 0.23, radius * 0.12)
      ..lineTo(-radius * 0.07, radius * 0.015)
      ..lineTo(0, radius * 0.15)
      ..lineTo(radius * 0.07, radius * 0.015)
      ..lineTo(radius * 0.23, radius * 0.12)
      ..moveTo(0, radius * 0.15)
      ..lineTo(-radius * 0.045, radius * 0.41)
      ..lineTo(0, radius * 0.48)
      ..lineTo(radius * 0.045, radius * 0.41)
      ..lineTo(0, radius * 0.15)
      ..moveTo(-radius * 0.24, radius * 0.20)
      ..lineTo(-radius * 0.07, radius * 0.20)
      ..lineTo(-radius * 0.07, radius * 0.40)
      ..lineTo(-radius * 0.24, radius * 0.40)
      ..close();
  }

  void _drawNeonFigure(
    Canvas canvas,
    Path path,
    Offset origin, {
    required Color primary,
    required Color secondary,
    required double opacity,
  }) {
    for (final stroke in [
      (color: secondary, offset: const Offset(1.3, 0.8), alpha: 0.72),
      (color: primary, offset: const Offset(-1.3, -0.8), alpha: 1.0),
    ]) {
      canvas.save();
      canvas.translate(
        origin.dx + stroke.offset.dx,
        origin.dy + stroke.offset.dy,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = _withOpacity(stroke.color, opacity * stroke.alpha * 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = _withOpacity(stroke.color, opacity * stroke.alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
    }
  }

  void _paintFingerTrail(Canvas canvas, double trailProgress) {
    if (trailProgress <= 0) return;

    _drawProgressiveStroke(
      canvas,
      _fingerTrailPath,
      progress: trailProgress,
      color: _deviceMagenta,
      offset: const Offset(1.2, 0.7),
      opacity: trailProgress * 0.8,
      lineWidth: 1.1,
    );
    _drawProgressiveStroke(
      canvas,
      _fingerTrailPath,
      progress: trailProgress,
      color: _deviceCyan,
      offset: const Offset(-1.2, -0.7),
      opacity: trailProgress,
      lineWidth: 1.5,
    );
  }

  void _paintServiceIcons(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
    double launchProgress,
    double orbitProgress,
    double spiralProgress,
    double visibility,
  ) {
    if (visibility <= 0) return;

    final orbitRadius = math.min(
      radius * 1.65,
      math.min(size.width * 0.31, size.height * 0.2),
    );
    final travelRadius = math.min(
      orbitRadius * launchProgress,
      orbitRadius * (1 - spiralProgress),
    );
    final opacity = visibility.clamp(0.0, 1.0).toDouble();
    final scale = 0.72 + 0.28 * (1 - spiralProgress);
    const labels = ['Leave', 'Holiday', 'Week Off', 'Salary'];
    const colors = [_deviceCyan, _deviceMagenta, _deviceCyan, _deviceMagenta];

    for (var index = 0; index < labels.length; index++) {
      final angle =
          -math.pi / 2 +
          index * math.pi / 2 +
          orbitProgress * math.pi * 2 +
          spiralProgress * math.pi * 3;
      final iconCenter =
          center +
          Offset(
            math.cos(angle) * travelRadius,
            math.sin(angle) * travelRadius,
          );

      canvas.save();
      canvas.translate(iconCenter.dx, iconCenter.dy);
      canvas.scale(scale);
      final card = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 68, height: 54),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        card,
        Paint()..color = _withOpacity(const Color(0xFF0A0E1A), opacity * 0.92),
      );
      canvas.drawRRect(
        card,
        Paint()
          ..color = _withOpacity(colors[index], opacity * 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      canvas.drawRRect(
        card,
        Paint()
          ..color = _withOpacity(colors[index], opacity * 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );

      _drawNeonFigure(
        canvas,
        _serviceIconPaths[index],
        const Offset(-12, -21),
        primary: colors[index],
        secondary: index.isEven ? _deviceMagenta : _deviceCyan,
        opacity: opacity,
      );
      if (index == 2) {
        canvas.drawCircle(
          const Offset(5, -6),
          2.1,
          Paint()..color = _withOpacity(_deviceMagenta, opacity),
        );
      } else if (index == 3) {
        final amount = TextPainter(
          text: TextSpan(
            text: '₹',
            style: TextStyle(
              color: _withOpacity(_white, opacity),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        amount.paint(canvas, Offset(-amount.width / 2, -15));
      }

      final label = TextPainter(
        text: TextSpan(
          text: labels[index],
          style: TextStyle(
            color: _withOpacity(_white, opacity),
            fontSize: 8,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 62);
      label.paint(canvas, Offset(-label.width / 2, 11));
      canvas.restore();
    }
  }

  Path _serviceIconPath(int index) {
    switch (index) {
      case 0:
        return Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(3, 3, 18, 18),
              const Radius.circular(2.5),
            ),
          )
          ..moveTo(3, 8)
          ..lineTo(21, 8)
          ..moveTo(7, 2)
          ..lineTo(7, 6)
          ..moveTo(17, 2)
          ..lineTo(17, 6)
          ..moveTo(7, 14)
          ..lineTo(10, 17)
          ..lineTo(17, 11);
      case 1:
        return Path()
          ..moveTo(2, 13)
          ..quadraticBezierTo(12, -1, 22, 13)
          ..lineTo(2, 13)
          ..moveTo(7, 8)
          ..lineTo(9, 13)
          ..moveTo(12, 5)
          ..lineTo(12, 13)
          ..moveTo(17, 8)
          ..lineTo(15, 13)
          ..moveTo(12, 13)
          ..lineTo(12, 21)
          ..quadraticBezierTo(12, 24, 16, 22);
      case 2:
        return Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(3, 3, 18, 18),
              const Radius.circular(2.5),
            ),
          )
          ..moveTo(3, 8)
          ..lineTo(21, 8)
          ..moveTo(7, 2)
          ..lineTo(7, 6)
          ..moveTo(17, 2)
          ..lineTo(17, 6)
          ..addRect(const Rect.fromLTWH(15, 11, 4, 4))
          ..moveTo(6, 12)
          ..lineTo(10, 12)
          ..moveTo(6, 16)
          ..lineTo(10, 16);
      case 3:
        return Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(3, 2, 18, 20),
              const Radius.circular(2),
            ),
          )
          ..moveTo(7, 6)
          ..lineTo(17, 6)
          ..moveTo(7, 18)
          ..lineTo(17, 18);
      default:
        return Path();
    }
  }

  void _paintMergedLogo(
    Canvas canvas,
    Offset center,
    double radius,
    double progress, {
    double scale = 1,
  }) {
    if (progress <= 0) return;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy);

    final flash = math.sin(math.pi * progress);
    canvas.drawCircle(
      center,
      radius * 1.1,
      Paint()
        ..color = _withOpacity(Colors.white, flash * 0.42 * progress)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );
    canvas.drawCircle(
      center,
      radius * 0.76,
      Paint()
        ..color = _withOpacity(_deviceCyan, 0.2 * progress)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawCircle(
      center,
      radius * 0.67,
      Paint()..color = _withOpacity(const Color(0xFF0A101B), progress),
    );

    for (final stroke in [
      (color: _deviceMagenta, offset: const Offset(1.5, 0.8)),
      (color: _deviceCyan, offset: const Offset(-1.5, -0.8)),
    ]) {
      canvas.drawCircle(
        center + stroke.offset,
        radius * 0.66,
        Paint()
          ..color = _withOpacity(stroke.color, progress)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    }
    canvas.drawCircle(
      center,
      radius * 0.66,
      Paint()
        ..color = _withOpacity(_white, progress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final tickPaint = Paint()
      ..color = _withOpacity(_white, progress * 0.7)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < 12; index++) {
      final angle = index * math.pi / 6;
      final inner = radius * 0.55;
      final outer = radius * (index % 3 == 0 ? 0.62 : 0.59);
      canvas.drawLine(
        center + Offset(math.cos(angle) * inner, math.sin(angle) * inner),
        center + Offset(math.cos(angle) * outer, math.sin(angle) * outer),
        tickPaint,
      );
    }

    canvas.drawPath(
      _clockHandsPath,
      Paint()
        ..color = _withOpacity(_white, progress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      center,
      radius * 0.045,
      Paint()..color = _withOpacity(_deviceCyan, progress),
    );
    canvas.restore();
  }

  void _paintFinalTitle(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
    double titleProgress,
    double underlineProgress,
    double visibility,
  ) {
    final textOpacity = titleProgress * visibility;
    final title = TextPainter(
      text: TextSpan(
        text: 'EasyTime Online',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 27,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 32);
    final titleOffset = Offset(
      (size.width - title.width) / 2,
      center.dy + radius + 27 + (1 - titleProgress) * 15,
    );

    for (final stroke in [
      (color: _deviceMagenta, offset: const Offset(1.4, 0.7), alpha: 0.76),
      (color: _deviceCyan, offset: const Offset(-1.4, -0.7), alpha: 0.9),
    ]) {
      final chromaticTitle = TextPainter(
        text: TextSpan(
          text: 'EasyTime Online',
          style: TextStyle(
            color: _withOpacity(stroke.color, textOpacity * stroke.alpha),
            fontSize: 27,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width - 32);
      chromaticTitle.paint(canvas, titleOffset + stroke.offset);
    }
    final whiteTitle = TextPainter(
      text: TextSpan(
        text: 'EasyTime Online',
        style: TextStyle(
          color: _withOpacity(Colors.white, textOpacity),
          fontSize: 27,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 32);
    whiteTitle.paint(canvas, titleOffset);

    final lineProgress = underlineProgress * visibility;
    if (lineProgress > 0) {
      const lineWidth = 58.0;
      final lineY = titleOffset.dy + title.height + 8;
      final lineStart = Offset((size.width - lineWidth) / 2, lineY);
      final lineEnd = Offset(lineStart.dx + lineWidth * lineProgress, lineY);
      final linePaint = Paint()
        ..shader = LinearGradient(
          colors: [
            _withOpacity(_deviceCyan, lineProgress),
            _withOpacity(_deviceMagenta, lineProgress),
          ],
        ).createShader(Rect.fromLTWH(lineStart.dx, lineY - 1, lineWidth, 2))
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        lineStart,
        lineEnd,
        Paint()
          ..color = _withOpacity(_deviceCyan, lineProgress * 0.65)
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawLine(lineStart, lineEnd, linePaint);
    }
  }

  void _paintNextScreen(Canvas canvas, Size size, double progress) {
    if (progress <= 0) return;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = _withOpacity(_background, progress),
    );
    final title = TextPainter(
      text: TextSpan(
        text: 'EASYTIME ONLINE',
        style: TextStyle(
          color: _withOpacity(_white, progress),
          fontSize: 11,
          fontWeight: FontWeight.w400,
          letterSpacing: 4.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 32);
    title.paint(
      canvas,
      Offset((size.width - title.width) / 2, (size.height - title.height) / 2),
    );
  }

  void _paintImpact(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
    double flashProgress,
    double impactProgress,
  ) {
    if (flashProgress > 0 && flashProgress < 1) {
      final flash = math.sin(math.pi * flashProgress) * 0.88;
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = _withOpacity(Colors.white, flash),
      );
    }
    if (impactProgress <= 0) return;

    final sensor = Offset(center.dx, center.dy + radius * 0.52);
    for (var wave = 0; wave < 2; wave++) {
      final delay = wave * 0.22;
      if (impactProgress <= delay) continue;
      final phase = ((impactProgress - delay) / (1 - delay)).clamp(0.0, 1.0);
      final waveOpacity = (1 - phase) * 0.8;
      final waveRadius = radius * (0.28 + phase * 1.45);
      for (final stroke in [
        (color: _deviceMagenta, offset: const Offset(1.5, 0.7)),
        (color: _deviceCyan, offset: const Offset(-1.5, -0.7)),
      ]) {
        canvas.drawCircle(
          sensor + stroke.offset,
          waveRadius,
          Paint()
            ..color = _withOpacity(stroke.color, waveOpacity * 0.65)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
        canvas.drawCircle(
          sensor + stroke.offset,
          waveRadius,
          Paint()
            ..color = _withOpacity(stroke.color, waveOpacity)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      }
    }

    final particleFade = 1 - impactProgress;
    for (var index = 0; index < 16; index++) {
      final angle = index * math.pi * 2 / 16;
      final distance = radius * (0.42 + (index % 4) * 0.16) * impactProgress;
      final point =
          sensor +
          Offset(math.cos(angle) * distance, math.sin(angle) * distance);
      final color = index.isEven ? _deviceCyan : _deviceMagenta;
      canvas.drawCircle(
        point,
        4,
        Paint()
          ..color = _withOpacity(color, particleFade * 0.8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(
        point,
        index % 3 == 0 ? 2.5 : 1.7,
        Paint()..color = _withOpacity(Colors.white, particleFade),
      );
    }
  }

  void _paintSuccessTick(
    Canvas canvas,
    Offset center,
    double radius,
    double progress,
  ) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = _withOpacity(const Color(0xFF08121D), progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      _successTickPath,
      Paint()
        ..color = _withOpacity(_deviceMagenta, progress * 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(_successTickPath, paint);
  }

  void _paintWordmark(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
    double wordmarkProgress,
    double servicesProgress,
  ) {
    final title = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'EasyTime',
            style: TextStyle(
              color: _withOpacity(_white, wordmarkProgress),
              fontSize: 31,
              fontWeight: FontWeight.w600,
              letterSpacing: -1.3,
            ),
          ),
          TextSpan(
            text: ' Online',
            style: TextStyle(
              color: _withOpacity(_teal, wordmarkProgress),
              fontSize: 31,
              fontWeight: FontWeight.w400,
              letterSpacing: -1.3,
            ),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 32);
    title.paint(
      canvas,
      Offset(
        (size.width - title.width) / 2,
        center.dy + radius + 30 + (1 - wordmarkProgress) * 12,
      ),
    );

    final services = TextPainter(
      text: TextSpan(
        text: 'ATTENDANCE  •  LEAVE  •  PAYROLL',
        style: TextStyle(
          color: _withOpacity(const Color(0xFFB6B8C8), servicesProgress * 0.8),
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 2.1,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: size.width - 36);
    services.paint(
      canvas,
      Offset(
        (size.width - services.width) / 2,
        center.dy + radius + 79 + (1 - servicesProgress) * 8,
      ),
    );
  }

  void _paintFooter(Canvas canvas, Size size, double progressBarProgress) {
    const sidePadding = 38.0;
    const barHeight = 2.0;
    final barY = size.height - 61;
    final barWidth = size.width - sidePadding * 2;

    final trackPaint = Paint()..color = _withOpacity(_white, 0.11);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(sidePadding, barY, barWidth, barHeight),
        const Radius.circular(2),
      ),
      trackPaint,
    );

    if (progressBarProgress > 0) {
      final fillWidth = barWidth * progressBarProgress;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(sidePadding, barY, fillWidth, barHeight),
          const Radius.circular(2),
        ),
        Paint()
          ..shader = const LinearGradient(
            colors: [_teal, _magenta],
          ).createShader(Rect.fromLTWH(sidePadding, barY, barWidth, barHeight)),
      );
    }

    final caption = TextPainter(
      text: TextSpan(
        text: 'YOUR WORKDAY, IN SYNC',
        style: TextStyle(
          color: _withOpacity(const Color(0xFF858698), 0.72),
          fontSize: 9,
          fontWeight: FontWeight.w500,
          letterSpacing: 2.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    caption.paint(canvas, Offset((size.width - caption.width) / 2, barY + 17));
  }

  static Color _withOpacity(Color color, double opacity) =>
      color.withAlpha((opacity.clamp(0.0, 1.0) * 255).round());

  @override
  bool shouldRepaint(covariant _SplashPainter oldDelegate) => true;
}

class _MeasuredPath {
  factory _MeasuredPath(Path path) {
    final metrics = path.computeMetrics().toList(growable: false);
    final totalLength = metrics.fold<double>(
      0,
      (length, metric) => length + metric.length,
    );
    return _MeasuredPath._(metrics, totalLength);
  }

  const _MeasuredPath._(this.metrics, this.totalLength);

  final List<PathMetric> metrics;
  final double totalLength;
}
