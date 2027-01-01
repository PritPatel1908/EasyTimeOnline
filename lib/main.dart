import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const EasyTimeOnlineApp());
}

class EasyTimeOnlineApp extends StatelessWidget {
  const EasyTimeOnlineApp({super.key, this.initialization});

  static const _background = Color(0xFFFFFFFF);

  final Future<void>? initialization;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EasyTime Online',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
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
          transitionDuration: const Duration(milliseconds: 420),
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
        statusBarColor: Color(0xFFFFFFFF),
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFFFFFFFF),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              label: 'EasyTime Online. Attendance, Leave, Payroll and HRMS.',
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
                      foregroundColor: const Color(0xFFEA580C),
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
                    color: const Color(0xFF57534E).withAlpha(204),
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
      backgroundColor: Color(0xFFFFFFFF),
      body: Center(
        child: Text(
          'EASYTIME ONLINE',
          style: TextStyle(
            color: Color(0xFF292524),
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

  static const _background = Color(0xFFFFFFFF);
  static const _teal = Color(0xFFFBBF24);
  static const _magenta = Color(0xFFF97316);
  static const _deviceCyan = Color(0xFFF59E0B);
  static const _deviceMagenta = Color(0xFFEA580C);
  static const _white = Color(0xFFFFFFFF);
  static const _ink = Color(0xFF292524);
  static const _mutedInk = Color(0xFF78716C);
  static const _surface = Color(0xFFFFFBEB);

  static const _logoPhase = Interval(0.02, 0.30, curve: Curves.easeOutCubic);
  static const _devicePhase = Interval(
    0.10,
    0.37,
    curve: Curves.easeInOutCubic,
  );
  static const _peoplePhase = Interval(
    0.26,
    0.50,
    curve: Curves.easeInOutCubic,
  );
  static const _touchPhase = Interval(0.48, 0.59, curve: Curves.easeInOutCubic);
  static const _impactPhase = Interval(0.57, 0.75, curve: Curves.easeOutCubic);
  static const _successPhase = Interval(0.58, 0.66, curve: Curves.easeOutCubic);
  static const _tickPhase = Interval(0.64, 0.74, curve: Curves.easeOutBack);
  static const _iconLaunchPhase = Interval(
    0.68,
    0.73,
    curve: Curves.easeOutCubic,
  );
  static const _iconExitPhase = Interval(0.84, 0.92, curve: Curves.easeInCubic);
  static const _peopleExitPhase = Interval(
    0.76,
    0.84,
    curve: Curves.easeInOutCubic,
  );
  static const _deviceFadePhase = Interval(
    0.78,
    0.84,
    curve: Curves.easeInCubic,
  );
  static const _logoMergePhase = Interval(
    0.78,
    0.87,
    curve: Curves.easeOutCubic,
  );
  static const _brandExitPhase = Interval(
    0.78,
    0.82,
    curve: Curves.easeInCubic,
  );
  static const _finalTitlePhase = Interval(
    0.82,
    0.90,
    curve: Curves.easeOutCubic,
  );
  static const _underlinePhase = Interval(
    0.87,
    0.94,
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
  late Path _successTickPath;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = _animation.value;
    canvas.drawColor(_background, BlendMode.src);
    _paintBackground(canvas, size);
    _paintAmbientParticles(canvas, size, progress);

    final logoProgress = _logoPhase.transform(progress);
    final deviceProgress = _devicePhase.transform(progress);
    final peopleProgress = _peoplePhase.transform(progress);
    final touchProgress = _touchPhase.transform(progress);
    final impactProgress = _impactPhase.transform(progress);
    final successProgress = _successPhase.transform(progress);
    final tickProgress = _tickPhase.transform(progress);
    final iconLaunchProgress = _iconLaunchPhase.transform(progress);
    final iconExitProgress = _iconExitPhase.transform(progress);
    final peopleVisibility =
        peopleProgress * (1 - _peopleExitPhase.transform(progress));
    final deviceVisibility = 1 - _deviceFadePhase.transform(progress);
    final logoMergeProgress = _logoMergePhase.transform(progress);
    final brandVisibility = 1 - _brandExitPhase.transform(progress);
    final finalTitleProgress = _finalTitlePhase.transform(progress);
    final underlineProgress = _underlinePhase.transform(progress);
    final wordmarkProgress = _wordmarkPhase.transform(progress);
    final servicesProgress = _servicesPhase.transform(progress);
    final progressBarProgress = _progressPhase.transform(progress);

    final radius = math
        .min(size.width * 0.22, size.height * 0.11)
        .clamp(48.0, 90.0)
        .toDouble();
    final center = Offset(
      size.width / 2,
      size.height *
          (size.height < 560
              ? 0.25
              : size.height < 680
              ? 0.30
              : 0.35),
    );
    _cacheGeometry(size, center, radius);
    _paintHeroHalo(canvas, center, radius);

    _paintDevice(
      canvas,
      center,
      radius,
      logoProgress,
      deviceProgress,
      successProgress,
      deviceVisibility,
    );
    _paintPeople(
      canvas,
      size,
      center,
      radius,
      peopleProgress,
      peopleVisibility,
      touchProgress,
      successProgress,
    );
    _paintServiceIcons(
      canvas,
      size,
      center,
      progress,
      iconLaunchProgress,
      iconExitProgress,
    );
    _paintWordmark(
      canvas,
      size,
      center,
      radius,
      wordmarkProgress * brandVisibility,
      servicesProgress * brandVisibility,
    );
    _paintFooter(canvas, size, progressBarProgress);
    _paintImpact(canvas, center, radius, impactProgress);
    _paintSuccessTick(canvas, center, radius, tickProgress * deviceVisibility);
    _paintMergedLogo(canvas, size, logoMergeProgress);
    _paintFinalTitle(canvas, size, finalTitleProgress, underlineProgress);
  }

  void _cacheGeometry(Size size, Offset center, double radius) {
    if (_geometrySize == size) return;

    _geometrySize = size;
    _devicePath = _MeasuredPath(_deviceOutline(center, radius));
    _successTickPath = _createSuccessTick(center, radius);
  }

  void _paintBackground(Canvas canvas, Size size) {
    const tealOpacity = 0.045;
    const magentaOpacity = 0.035;

    final glowRadius = math.max(size.width, size.height) * 0.78;
    canvas.drawCircle(
      Offset(size.width * 0.04, size.height * 0.06),
      glowRadius,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                _withOpacity(_teal, tealOpacity),
                _withOpacity(_teal, tealOpacity * 0.35),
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
                _withOpacity(_magenta, magentaOpacity * 0.35),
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
        colors: [_withOpacity(_background, 0), _withOpacity(_surface, 0.32)],
        stops: const [0.35, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, vignette);
  }

  void _paintHeroHalo(Canvas canvas, Offset center, double radius) {
    final bounds = Rect.fromCenter(
      center: center + Offset(0, radius * 0.08),
      width: radius * 4.4,
      height: radius * 3.1,
    );
    canvas.drawOval(
      bounds,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _withOpacity(_teal, 0.09),
            _withOpacity(_magenta, 0.035),
            _withOpacity(_background, 0),
          ],
          stops: const [0, 0.56, 1],
        ).createShader(bounds),
    );
  }

  void _paintAmbientParticles(Canvas canvas, Size size, double progress) {
    const anchors = [
      Offset(0.10, 0.24),
      Offset(0.90, 0.32),
      Offset(0.13, 0.63),
      Offset(0.87, 0.78),
    ];
    const colors = [_teal, _magenta, _deviceCyan, _deviceMagenta];

    for (var index = 0; index < anchors.length; index++) {
      final phase = progress * math.pi * 2 + index * math.pi / 2;
      final anchor = Offset(
        anchors[index].dx * size.width,
        anchors[index].dy * size.height,
      );
      final position =
          anchor + Offset(math.sin(phase) * 5, math.cos(phase) * 9);
      final pulse = (math.sin(phase) + 1) / 2;
      canvas.drawCircle(
        position,
        1.3 + pulse * 1.1,
        Paint()..color = _withOpacity(colors[index], 0.08 + pulse * 0.08),
      );
    }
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
      RRect.fromRectAndRadius(
        bounds.shift(Offset(0, radius * 0.045)),
        Radius.circular(radius * 0.2),
      ),
      Paint()
        ..color = _withOpacity(_ink, deviceVisibility * 0.08)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.12),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds, Radius.circular(radius * 0.2)),
      Paint()
        ..color = _withOpacity(
          Color.lerp(_surface, _white, successProgress)!,
          deviceVisibility,
        ),
    );
    final screen = Rect.fromLTRB(
      center.dx - radius * 0.49,
      center.dy - radius * 0.76,
      center.dx + radius * 0.49,
      center.dy - radius * 0.14,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        screen.deflate(radius * 0.025),
        Radius.circular(radius * 0.065),
      ),
      Paint()..color = _withOpacity(_white, deviceVisibility),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bounds.deflate(radius * 0.035),
        Radius.circular(radius * 0.18),
      ),
      Paint()
        ..color = _withOpacity(_teal, 0.12 * logoProgress * deviceVisibility),
    );

    _drawProgressiveStroke(
      canvas,
      body,
      progress: deviceProgress,
      color: _deviceMagenta,
      offset: Offset.zero,
      opacity: logoProgress * deviceVisibility,
    );
    if (successProgress > 0 && deviceVisibility > 0) {
      _drawProgressiveStroke(
        canvas,
        body,
        progress: 1,
        color: _deviceMagenta,
        offset: Offset.zero,
        opacity: successProgress * deviceVisibility,
        lineWidth: 2.2,
      );
    }
    _paintAttendanceScreen(
      canvas,
      center,
      radius,
      logoProgress * deviceVisibility,
      successProgress,
    );

    canvas.restore();
  }

  void _paintAttendanceScreen(
    Canvas canvas,
    Offset center,
    double radius,
    double opacity,
    double successProgress,
  ) {
    if (opacity <= 0) return;

    final screenLeft = center.dx - radius * 0.49;
    final screenTop = center.dy - radius * 0.76;
    final avatarCenter = Offset(
      screenLeft + radius * 0.13,
      screenTop + radius * 0.14,
    );
    canvas.drawCircle(
      avatarCenter,
      radius * 0.075,
      Paint()..color = _withOpacity(_deviceCyan, opacity),
    );

    final initials = TextPainter(
      text: TextSpan(
        text: 'RS',
        style: TextStyle(
          color: _withOpacity(_white, opacity),
          fontSize: radius * 0.065,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    initials.paint(
      canvas,
      avatarCenter - Offset(initials.width / 2, initials.height / 2),
    );

    final employee = TextPainter(
      text: TextSpan(
        text: 'Riya Sharma',
        style: TextStyle(
          color: _withOpacity(_ink, opacity),
          fontSize: radius * 0.095,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: radius * 0.66);
    employee.paint(
      canvas,
      Offset(screenLeft + radius * 0.24, screenTop + radius * 0.055),
    );

    final subheading = TextPainter(
      text: TextSpan(
        text: 'TODAY',
        style: TextStyle(
          color: _withOpacity(_mutedInk, opacity),
          fontSize: radius * 0.06,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    subheading.paint(
      canvas,
      Offset(screenLeft + radius * 0.24, screenTop + radius * 0.15),
    );

    final time = TextPainter(
      text: TextSpan(
        text: '09:41 AM',
        style: TextStyle(
          color: _withOpacity(_ink, opacity),
          fontSize: radius * 0.16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: radius * 0.84);
    time.paint(
      canvas,
      Offset(screenLeft + radius * 0.08, screenTop + radius * 0.27),
    );

    final status = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        screenLeft + radius * 0.08,
        screenTop + radius * 0.48,
        radius * 0.47,
        radius * 0.105,
      ),
      Radius.circular(radius * 0.055),
    );
    final checkedProgress = successProgress.clamp(0.0, 1.0);
    canvas.drawRRect(
      status,
      Paint()
        ..color = _withOpacity(
          Color.lerp(_teal, _deviceMagenta, checkedProgress)!,
          opacity * 0.35,
        ),
    );
    if (checkedProgress > 0 && checkedProgress < 1) {
      final shimmerWidth = radius * 0.12;
      final shimmerCenter = Offset(
        status.left +
            (status.width + shimmerWidth) * checkedProgress -
            shimmerWidth / 2,
        status.center.dy,
      );
      canvas.save();
      canvas.clipRRect(status);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: shimmerCenter,
            width: shimmerWidth,
            height: status.height * 1.8,
          ),
          Radius.circular(shimmerWidth / 2),
        ),
        Paint()
          ..color = _withOpacity(
            _white,
            opacity * math.sin(math.pi * checkedProgress) * 0.48,
          ),
      );
      canvas.restore();
    }
    final statusLabel = TextPainter(
      text: TextSpan(
        text: successProgress > 0.5 ? 'CHECKED IN' : 'CHECK IN',
        style: TextStyle(
          color: _withOpacity(
            Color.lerp(_deviceMagenta, _white, checkedProgress)!,
            opacity,
          ),
          fontSize: radius * 0.064,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: radius * 0.45);
    statusLabel.paint(
      canvas,
      Offset(
        status.left + (status.width - statusLabel.width) / 2,
        status.top + (status.height - statusLabel.height) / 2,
      ),
    );
  }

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

    final clockTop = sensorCenter.dy - radius * 0.13;
    path
      ..addOval(Rect.fromCircle(center: sensorCenter, radius: radius * 0.15))
      ..moveTo(center.dx, sensorCenter.dy)
      ..lineTo(center.dx, clockTop)
      ..moveTo(center.dx, sensorCenter.dy)
      ..lineTo(center.dx + radius * 0.10, sensorCenter.dy + radius * 0.07);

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
            2.5,
            Paint()..color = _withOpacity(color, opacity),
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
    double movementProgress,
    double visibility,
    double touchProgress,
    double successProgress,
  ) {
    if (visibility <= 0) return;

    final leftTarget = center.dx - radius * 1.42;
    final leftStart = -radius * 0.5;
    final workerX = leftStart + (leftTarget - leftStart) * movementProgress;
    final rightTarget = center.dx + radius * 1.42;
    final rightStart = size.width + radius * 0.5;
    final employeeProgress = Curves.easeInOutCubic.transform(
      ((movementProgress - 0.16) / 0.84).clamp(0.0, 1.0),
    );
    final employeeX =
        rightStart + (rightTarget - rightStart) * employeeProgress;
    final workerBob =
        math.sin(movementProgress * math.pi * 8) *
        radius *
        0.035 *
        (1 - movementProgress);
    final employeeBob =
        math.sin(employeeProgress * math.pi * 8) *
        radius *
        0.035 *
        (1 - employeeProgress);
    _paintWalkingPerson(
      canvas,
      Offset(employeeX, center.dy + employeeBob),
      radius * (0.86 + employeeProgress * 0.07),
      skin: const Color(0xFFE8BC93),
      hair: const Color(0xFF3E322B),
      shirt: _deviceCyan,
      walkProgress: employeeProgress,
      tapProgress: 0,
      facesRight: false,
      opacity: visibility * employeeProgress,
    );
    _paintWalkingPerson(
      canvas,
      Offset(workerX, center.dy - workerBob),
      radius * (0.88 + movementProgress * 0.07),
      skin: const Color(0xFFD8A17B),
      hair: const Color(0xFF4B342A),
      shirt: _deviceMagenta,
      walkProgress: movementProgress,
      tapProgress: touchProgress * (1 - successProgress),
      celebrationProgress: successProgress,
      facesRight: true,
      opacity: visibility,
    );
  }

  void _paintWalkingPerson(
    Canvas canvas,
    Offset center,
    double radius, {
    required Color skin,
    required Color hair,
    required Color shirt,
    required double walkProgress,
    required double tapProgress,
    required bool facesRight,
    required double opacity,
    double celebrationProgress = 0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final stride =
        math.sin(walkProgress * math.pi * 6) *
        radius *
        0.12 *
        (1 - walkProgress);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, radius * 0.88),
        width: radius * 0.92,
        height: radius * 0.15,
      ),
      Paint()..color = _withOpacity(_mutedInk, opacity * 0.12),
    );

    void drawLimb(List<Offset> points, Color color, double width) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = _withOpacity(color, opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final pants = const Color(0xFF57534E);
    final leftLegSwing = stride;
    final rightLegSwing = -stride;
    drawLimb(
      [
        Offset(-radius * 0.12, radius * 0.29),
        Offset(-radius * 0.15 + leftLegSwing * 0.45, radius * 0.56),
        Offset(-radius * 0.18 + leftLegSwing, radius * 0.80),
      ],
      pants,
      radius * 0.10,
    );
    drawLimb(
      [
        Offset(radius * 0.12, radius * 0.29),
        Offset(radius * 0.15 + rightLegSwing * 0.45, radius * 0.56),
        Offset(radius * 0.18 + rightLegSwing, radius * 0.80),
      ],
      pants,
      radius * 0.10,
    );
    drawLimb(
      [
        Offset(-radius * 0.18 + leftLegSwing, radius * 0.80),
        Offset(-radius * 0.06 + leftLegSwing, radius * 0.82),
      ],
      _ink,
      radius * 0.095,
    );
    drawLimb(
      [
        Offset(radius * 0.18 + rightLegSwing, radius * 0.80),
        Offset(radius * 0.30 + rightLegSwing, radius * 0.82),
      ],
      _ink,
      radius * 0.095,
    );

    final torso = Path()
      ..moveTo(-radius * 0.23, -radius * 0.20)
      ..quadraticBezierTo(-radius * 0.30, -radius * 0.18, -radius * 0.31, 0)
      ..lineTo(-radius * 0.22, radius * 0.34)
      ..quadraticBezierTo(0, radius * 0.42, radius * 0.22, radius * 0.34)
      ..lineTo(radius * 0.31, 0)
      ..quadraticBezierTo(
        radius * 0.30,
        -radius * 0.18,
        radius * 0.23,
        -radius * 0.20,
      )
      ..close();
    final shirtBounds = Rect.fromLTRB(
      -radius * 0.32,
      -radius * 0.22,
      radius * 0.32,
      radius * 0.42,
    );
    canvas.drawPath(
      torso,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(shirt, _white, 0.14)!,
            shirt,
            Color.lerp(shirt, _ink, 0.07)!,
          ],
        ).createShader(shirtBounds)
        ..color = _withOpacity(_white, opacity),
    );

    final leftShoulder = Offset(-radius * 0.23, -radius * 0.14);
    final restingElbow = Offset(-radius * 0.39, radius * 0.02 + stride * 0.25);
    final raisedElbow = Offset(-radius * 0.38, -radius * 0.35);
    final leftElbow = Offset.lerp(
      restingElbow,
      raisedElbow,
      celebrationProgress,
    )!;
    final restingHand = Offset(-radius * 0.32, radius * 0.20 + stride * 0.25);
    final raisedHand = Offset(-radius * 0.49, -radius * 0.52);
    final leftHand = Offset.lerp(restingHand, raisedHand, celebrationProgress)!;
    drawLimb([leftShoulder, leftElbow], shirt, radius * 0.085);
    drawLimb([leftElbow, leftHand], skin, radius * 0.06);
    canvas.drawCircle(
      leftHand,
      radius * 0.055,
      Paint()..color = _withOpacity(skin, opacity),
    );

    final shoulder = Offset(radius * 0.23, -radius * 0.14);
    final elbow = Offset(radius * 0.39, -radius * 0.02);
    final relaxedHand = Offset(radius * 0.32, radius * 0.21 + stride * 0.25);
    final tapHand = Offset(radius * 1.05, -radius * 0.24);
    final hand = Offset.lerp(relaxedHand, tapHand, tapProgress)!;
    final tapElbow = Offset(radius * 0.45, -radius * 0.12);
    final activeElbow = Offset.lerp(elbow, tapElbow, tapProgress)!;
    drawLimb([shoulder, activeElbow], shirt, radius * 0.085);
    drawLimb([activeElbow, hand], skin, radius * 0.06);
    canvas.drawCircle(
      hand,
      radius * 0.055,
      Paint()..color = _withOpacity(skin, opacity),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, -radius * 0.25),
          width: radius * 0.18,
          height: radius * 0.20,
        ),
        Radius.circular(radius * 0.06),
      ),
      Paint()..color = _withOpacity(skin, opacity),
    );
    canvas.drawCircle(
      Offset(0, -radius * 0.43),
      radius * 0.19,
      Paint()..color = _withOpacity(hair, opacity),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -radius * 0.40),
        width: radius * 0.31,
        height: radius * 0.39,
      ),
      Paint()..color = _withOpacity(skin, opacity),
    );
    final fringe = Path()
      ..moveTo(-radius * 0.16, -radius * 0.41)
      ..quadraticBezierTo(
        -radius * 0.13,
        -radius * 0.65,
        radius * 0.12,
        -radius * 0.61,
      )
      ..quadraticBezierTo(
        radius * 0.20,
        -radius * 0.53,
        radius * 0.16,
        -radius * 0.40,
      )
      ..lineTo(radius * 0.10, -radius * 0.49)
      ..lineTo(-radius * 0.02, -radius * 0.45)
      ..close();
    canvas.drawPath(fringe, Paint()..color = _withOpacity(hair, opacity));

    final gaze = facesRight ? 1.0 : -1.0;
    final eyes = Paint()..color = _withOpacity(_ink, opacity);
    canvas.drawCircle(
      Offset(-radius * 0.07 + gaze * radius * 0.02, -radius * 0.41),
      radius * 0.018,
      eyes,
    );
    canvas.drawCircle(
      Offset(radius * 0.07 + gaze * radius * 0.02, -radius * 0.41),
      radius * 0.018,
      eyes,
    );
    final smile = Path()
      ..moveTo(-radius * 0.035, -radius * 0.34)
      ..quadraticBezierTo(0, -radius * 0.31, radius * 0.035, -radius * 0.34);
    canvas.drawPath(
      smile,
      Paint()
        ..color = _withOpacity(_ink, opacity * 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.014
        ..strokeCap = StrokeCap.round,
    );

    final collar = Path()
      ..moveTo(-radius * 0.08, -radius * 0.20)
      ..lineTo(0, -radius * 0.08)
      ..lineTo(radius * 0.08, -radius * 0.20);
    canvas.drawPath(
      collar,
      Paint()
        ..color = _withOpacity(_white, opacity * 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.035
        ..strokeCap = StrokeCap.round,
    );

    if (tapProgress > 0) {
      canvas.drawCircle(
        hand,
        radius * (0.08 + tapProgress * 0.05),
        Paint()
          ..color = _withOpacity(
            _deviceMagenta,
            opacity * (1 - tapProgress) * 0.3,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.02,
      );
    }
    canvas.restore();
  }

  void _paintServiceIcons(
    Canvas canvas,
    Size size,
    Offset heroCenter,
    double progress,
    double launchProgress,
    double exitProgress,
  ) {
    if (launchProgress <= 0 || exitProgress >= 1) return;

    const sidePadding = 24.0;
    final columns = size.width < 640 ? 2 : 4;
    final gap = columns == 2 ? 12.0 : 8.0;
    final cardHeight = columns == 2 ? 60.0 : 68.0;
    const rowGap = 10.0;
    final availableWidth = size.width - sidePadding * 2 - gap * (columns - 1);
    final cardWidth = math
        .min(columns == 2 ? 180.0 : 112.0, availableWidth / columns)
        .toDouble();
    final rowCount = (4 + columns - 1) ~/ columns;
    final totalWidth = cardWidth * columns + gap * (columns - 1);
    final firstCenterX = (size.width - totalWidth) / 2 + cardWidth / 2;
    final bottomRowY = math.max(size.height * 0.74, size.height - 108);
    const labels = ['Attendance', 'Leave', 'Payroll', 'HRMS'];
    const captions = [
      'Timesheets',
      'Leave balance',
      'Payslips',
      'People & teams',
    ];
    const colors = [_deviceCyan, _deviceMagenta, _deviceCyan, _deviceMagenta];
    final dropDistance = math.min(size.height * 0.08, 44.0);
    final exitFade = math.pow(1 - exitProgress, 2).toDouble();

    for (var index = 0; index < labels.length; index++) {
      final delay = index * 0.15;
      final cardProgress = Curves.easeOutCubic.transform(
        ((launchProgress - delay) / (1 - delay)).clamp(0.0, 1.0),
      );
      final opacity = launchProgress * exitFade * cardProgress;
      final scale = (0.96 + 0.04 * cardProgress) * (1 - exitProgress * 0.14);
      final row = index ~/ columns;
      final column = index % columns;
      final targetX = firstCenterX + column * (cardWidth + gap);
      final targetY = bottomRowY - (rowCount - row - 1) * (cardHeight + rowGap);
      final rowPosition = Offset(
        targetX,
        targetY +
            (1 - cardProgress) * dropDistance +
            math.sin(progress * math.pi * 2 + index * 0.8) *
                1.2 *
                launchProgress *
                exitFade -
            exitProgress * 10,
      );
      final cardCenter =
          rowPosition +
          Offset((heroCenter.dx - targetX) * exitProgress * 0.08, 0);
      final direction = index.isEven ? 1.0 : -1.0;
      final rotation = direction * (1 - cardProgress) * 0.04;

      canvas.save();
      canvas.translate(cardCenter.dx, cardCenter.dy);
      canvas.rotate(rotation);
      canvas.scale(scale);
      final card = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: cardWidth,
          height: cardHeight,
        ),
        const Radius.circular(18),
      );
      canvas.drawRRect(
        card.shift(const Offset(0, 4)),
        Paint()
          ..color = _withOpacity(_ink, opacity * 0.05)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10),
      );
      canvas.drawRRect(
        card,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _withOpacity(_white, opacity * 0.92),
              _withOpacity(colors[index], opacity * 0.055),
            ],
          ).createShader(card.outerRect),
      );
      canvas.drawRRect(
        card,
        Paint()
          ..color = _withOpacity(colors[index], opacity * 0.24)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75,
      );
      final iconTileCenter = Offset(-cardWidth / 2 + 28, 0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: iconTileCenter, width: 36, height: 36),
          const Radius.circular(11),
        ),
        Paint()
          ..shader =
              LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _withOpacity(colors[index], opacity * 0.17),
                  _withOpacity(colors[index], opacity * 0.07),
                ],
              ).createShader(
                Rect.fromCenter(center: iconTileCenter, width: 36, height: 36),
              ),
      );

      final iconScale =
          0.90 + 0.10 * Curves.easeOutCubic.transform(cardProgress);
      canvas.save();
      canvas.translate(iconTileCenter.dx, iconTileCenter.dy);
      canvas.scale(iconScale);
      _paintModuleIcon(canvas, index, colors[index], cardProgress, opacity);
      canvas.restore();

      final textLeft = iconTileCenter.dx + 23;
      final textWidth = cardWidth / 2 - textLeft - 9;
      final label = TextPainter(
        text: TextSpan(
          text: labels[index],
          style: TextStyle(
            color: _withOpacity(_ink, opacity),
            fontSize: math.min(12.0, cardWidth * 0.08),
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: textWidth);
      label.paint(canvas, Offset(textLeft, -10));

      final caption = TextPainter(
        text: TextSpan(
          text: captions[index],
          style: TextStyle(
            color: _withOpacity(_mutedInk, opacity * 0.88),
            fontSize: 8,
            fontWeight: FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: textWidth);
      caption.paint(canvas, Offset(textLeft, 6));
      canvas.restore();
    }
  }

  void _paintModuleIcon(
    Canvas canvas,
    int index,
    Color color,
    double progress,
    double opacity,
  ) {
    canvas.save();
    final stroke = Paint()
      ..color = _withOpacity(color, opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (index) {
      case 0:
        canvas.drawCircle(Offset.zero, 9, stroke);
        for (var tick = 0; tick < 4; tick++) {
          final angle = tick * math.pi / 2 - math.pi / 2;
          canvas.drawLine(
            Offset(math.cos(angle) * 6.5, math.sin(angle) * 6.5),
            Offset(math.cos(angle) * 8, math.sin(angle) * 8),
            stroke,
          );
        }
        final minuteAngle = progress * math.pi * 1.25 - math.pi / 2;
        final hourAngle = progress * math.pi * 0.35 - math.pi / 2;
        canvas.drawLine(
          Offset.zero,
          Offset(math.cos(minuteAngle) * 5.5, math.sin(minuteAngle) * 5.5),
          stroke,
        );
        canvas.drawLine(
          Offset.zero,
          Offset(math.cos(hourAngle) * 3.5, math.sin(hourAngle) * 3.5),
          stroke,
        );
        canvas.drawCircle(
          Offset.zero,
          1.3,
          Paint()..color = _withOpacity(color, opacity),
        );
      case 1:
        final calendar = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 22, height: 20),
          const Radius.circular(3.5),
        );
        canvas.drawRRect(calendar, stroke);
        canvas.drawLine(const Offset(-9, -3), const Offset(9, -3), stroke);
        canvas.drawLine(const Offset(-5, -11), const Offset(-5, -7), stroke);
        canvas.drawLine(const Offset(5, -11), const Offset(5, -7), stroke);
        const checkStart = Offset(-5, 2);
        const checkMiddle = Offset(-1, 6);
        const checkEnd = Offset(6, -1);
        final checkProgress = progress.clamp(0.0, 1.0);
        if (checkProgress <= 0.5) {
          canvas.drawLine(
            checkStart,
            Offset.lerp(checkStart, checkMiddle, checkProgress * 2)!,
            stroke,
          );
        } else {
          canvas.drawLine(checkStart, checkMiddle, stroke);
          canvas.drawLine(
            checkMiddle,
            Offset.lerp(checkMiddle, checkEnd, (checkProgress - 0.5) * 2)!,
            stroke,
          );
        }
      case 2:
        final wallet = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 22, height: 16),
          const Radius.circular(3),
        );
        canvas.drawRRect(wallet, stroke);
        canvas.drawLine(const Offset(-8, -3), const Offset(8, -3), stroke);
        final coinCenter = Offset(5, 2 - (1 - progress) * 3);
        canvas.drawCircle(
          coinCenter,
          2.8,
          Paint()..color = _withOpacity(color, opacity),
        );
        final currency = TextPainter(
          text: TextSpan(
            text: '₹',
            style: TextStyle(
              color: _withOpacity(_white, opacity * progress),
              fontSize: 6.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        currency.paint(
          canvas,
          coinCenter - Offset(currency.width / 2, currency.height / 2),
        );
      case 3:
        for (var member = 0; member < 3; member++) {
          final reveal = Curves.easeOutCubic.transform(
            ((progress - member * 0.18) / (1 - member * 0.18)).clamp(0.0, 1.0),
          );
          final x = member == 0
              ? -6.5
              : member == 2
              ? 6.5
              : 0.0;
          final y = member == 1 ? -5.5 : -3.5;
          canvas.save();
          canvas.translate(x, y + (1 - reveal) * 3);
          canvas.scale(0.86 + reveal * 0.14);
          canvas.drawCircle(
            Offset.zero,
            member == 1 ? 3.2 : 2.7,
            Paint()..color = _withOpacity(color, opacity * reveal),
          );
          final shoulders = Path()
            ..moveTo(-4.5, 9)
            ..quadraticBezierTo(-4.5, 2.5, 0, 2.5)
            ..quadraticBezierTo(4.5, 2.5, 4.5, 9);
          canvas.drawPath(
            shoulders,
            Paint()
              ..color = _withOpacity(color, opacity * reveal)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8
              ..strokeCap = StrokeCap.round,
          );
          canvas.restore();
        }
    }
    canvas.restore();
  }

  void _paintMergedLogo(Canvas canvas, Size size, double progress) {
    if (progress <= 0) return;

    final energy = math.sin(progress * math.pi);
    final easedProgress = Curves.easeOutCubic.transform(progress);
    final screenBounds = Offset.zero & size;
    final diagonal = math.sqrt(
      size.width * size.width + size.height * size.height,
    );
    final center = Offset(size.width / 2, size.height * 0.36);

    canvas.drawRect(
      screenBounds,
      Paint()..color = _withOpacity(_white, progress),
    );
    canvas.drawRect(
      screenBounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _withOpacity(_teal, energy * 0.14),
            _withOpacity(_white, energy * 0.08),
            _withOpacity(_magenta, energy * 0.16),
          ],
        ).createShader(screenBounds),
    );

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.34);
    final beamWidth = diagonal * 0.18;
    final beamX = -diagonal * 0.72 + easedProgress * diagonal * 1.44;
    final beamRect = Rect.fromLTWH(beamX, -diagonal, beamWidth, diagonal * 2);
    canvas.drawRect(
      beamRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            _withOpacity(_white, 0),
            _withOpacity(_teal, energy * 0.18),
            _withOpacity(_magenta, energy * 0.5),
            _withOpacity(_teal, energy * 0.18),
            _withOpacity(_white, 0),
          ],
          stops: const [0, 0.25, 0.5, 0.75, 1],
        ).createShader(beamRect),
    );
    canvas.restore();

    final markWidth = _brandMarkWidth(size);
    final barHeight = math.max(8.0, markWidth * 0.14);
    final barGap = barHeight * 0.52;
    final markHeight = barHeight * 3 + barGap * 2;
    final markLeft = center.dx - markWidth / 2;
    final markTop = center.dy - markHeight / 2;
    final barLengths = [1.0, 0.64, 0.86];

    for (var index = 0; index < barLengths.length; index++) {
      final barProgress = Curves.easeOutCubic.transform(
        ((progress - index * 0.12) / 0.58).clamp(0.0, 1.0),
      );
      final fullWidth = markWidth * barLengths[index];
      final bounds = Rect.fromLTWH(
        markLeft,
        markTop + index * (barHeight + barGap),
        fullWidth * barProgress,
        barHeight,
      );
      if (bounds.width <= 0) continue;
      final bar = RRect.fromRectAndRadius(
        bounds,
        Radius.circular(barHeight / 2),
      );
      canvas.drawRRect(
        bar.shift(Offset(0, barHeight * 0.12)),
        Paint()
          ..color = _withOpacity(_deviceMagenta, barProgress * 0.18)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, barHeight * 0.65),
      );
      canvas.drawRRect(
        bar,
        Paint()
          ..shader = LinearGradient(
            colors: [_magenta, _teal],
          ).createShader(bounds),
      );
    }
  }

  void _paintFinalTitle(
    Canvas canvas,
    Size size,
    double titleProgress,
    double underlineProgress,
  ) {
    final center = Offset(size.width / 2, size.height * 0.36);
    final markWidth = _brandMarkWidth(size);
    final markHeight = math.max(8.0, markWidth * 0.14) * 4.04;
    final fontSize = (size.width * 0.115).clamp(30.0, 88.0).toDouble();
    final titleStyle = TextStyle(
      fontSize: fontSize,
      letterSpacing: -fontSize * 0.04,
    );
    final title = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'EasyTime',
            style: titleStyle.copyWith(
              color: _withOpacity(_ink, titleProgress),
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(
            text: ' Online',
            style: titleStyle.copyWith(
              color: _withOpacity(_deviceMagenta, titleProgress),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: math.max(1.0, size.width - 32));
    final fitWidth = math.max(1.0, size.width - 32).toDouble();
    final titleScale = math.min(1.0, fitWidth / title.width);
    final titleTop = center.dy + markHeight / 2 + 28;
    canvas.save();
    canvas.translate(
      (size.width - title.width * titleScale) / 2,
      titleTop + (1 - titleProgress) * 18,
    );
    canvas.scale(titleScale * (0.97 + titleProgress * 0.03));
    title.paint(canvas, Offset.zero);
    canvas.restore();

    final caption = TextPainter(
      text: TextSpan(
        text: 'ATTENDANCE  •  LEAVE  •  PAYROLL  •  HRMS',
        style: TextStyle(
          color: _withOpacity(_mutedInk, titleProgress * 0.9),
          fontSize: math.min(11.0, size.width * 0.032),
          fontWeight: FontWeight.w500,
          letterSpacing: 1.3,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: size.width - 32);
    final captionTop = titleTop + title.height * titleScale + 12;
    caption.paint(canvas, Offset((size.width - caption.width) / 2, captionTop));

    if (underlineProgress <= 0) return;

    final lineWidth = math.min(size.width * 0.24, 112.0);
    final lineY = captionTop + caption.height + 17;
    final lineStart = Offset((size.width - lineWidth) / 2, lineY);
    final lineEnd = Offset(lineStart.dx + lineWidth * underlineProgress, lineY);
    final linePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          _withOpacity(_teal, underlineProgress),
          _withOpacity(_magenta, underlineProgress),
        ],
      ).createShader(Rect.fromLTWH(lineStart.dx, lineY - 1, lineWidth, 2))
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(lineStart, lineEnd, linePaint);
  }

  double _brandMarkWidth(Size size) => math
      .min(size.width * 0.28, size.height * 0.17)
      .clamp(64.0, 210.0)
      .toDouble();

  void _paintImpact(
    Canvas canvas,
    Offset center,
    double radius,
    double impactProgress,
  ) {
    if (impactProgress <= 0) return;

    final sensor = Offset(center.dx - radius * 0.41, center.dy - radius * 0.23);
    final phase = impactProgress.clamp(0.0, 1.0);
    canvas.drawCircle(
      sensor,
      radius * (0.35 + phase * 0.9),
      Paint()
        ..color = _withOpacity(_deviceMagenta, (1 - phase) * 0.26)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  void _paintSuccessTick(
    Canvas canvas,
    Offset center,
    double radius,
    double progress,
  ) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = _withOpacity(_ink, progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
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
              color: _withOpacity(_ink, wordmarkProgress),
              fontSize: 31,
              fontWeight: FontWeight.w600,
              letterSpacing: -1.3,
            ),
          ),
          TextSpan(
            text: ' Online',
            style: TextStyle(
              color: _withOpacity(_deviceMagenta, wordmarkProgress),
              fontSize: 31,
              fontWeight: FontWeight.w400,
              letterSpacing: -1.3,
            ),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final fitWidth = math.max(1.0, size.width - 32).toDouble();
    final titleScale = math.min(1.0, fitWidth / title.width);
    final titleTop = center.dy + radius + 30 + (1 - wordmarkProgress) * 12;
    canvas.save();
    canvas.translate((size.width - title.width * titleScale) / 2, titleTop);
    canvas.scale(titleScale);
    title.paint(canvas, Offset.zero);
    canvas.restore();

    final services = TextPainter(
      text: TextSpan(
        text: 'ATTENDANCE  •  LEAVE  •  PAYROLL  •  HRMS',
        style: TextStyle(
          color: _withOpacity(_mutedInk, servicesProgress * 0.9),
          fontSize: 9,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.6,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 1,
      ellipsis: '…',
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

    final trackPaint = Paint()..color = _withOpacity(_mutedInk, 0.16);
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
        text: 'PEOPLE  •  TIME  •  PAY',
        style: TextStyle(
          color: _withOpacity(_mutedInk, 0.78),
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
