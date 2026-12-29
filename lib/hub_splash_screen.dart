import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The hub's animated brand mark, shown once when the app opens.
class HubSplashScreen extends StatefulWidget {
  const HubSplashScreen({super.key, required this.next});

  final Widget next;

  @override
  State<HubSplashScreen> createState() => _HubSplashScreenState();
}

class _HubSplashScreenState extends State<HubSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2700),
    )..addStatusListener(_onAnimationStatus);
    _controller.forward();
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _navigated || !mounted) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, animation, secondaryAnimation) => widget.next,
        transitionsBuilder: (_, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF071C26), Color(0xFF0D3438)],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final stroke = const Interval(
                0.06,
                0.62,
                curve: Curves.easeInOutCubic,
              ).transform(_controller.value);
              final fill = const Interval(
                0.64,
                0.86,
                curve: Curves.easeOutCubic,
              ).transform(_controller.value);
              final caption = const Interval(
                0.60,
                0.88,
                curve: Curves.easeOut,
              ).transform(_controller.value);

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: 'Hub logo',
                    child: CustomPaint(
                      key: const ValueKey('hub-logo'),
                      size: const Size.square(190),
                      painter: _HubLogoPainter(stroke: stroke, fill: fill),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Opacity(
                    opacity: caption,
                    child: const Column(
                      children: [
                        Text(
                          'HUB',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 29,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 6,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'YOUR WORLD, CONNECTED',
                          style: TextStyle(
                            color: Color(0xFF9BB9B6),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Three connected shapes represent the hub's independent apps.
class _HubLogoPainter extends CustomPainter {
  const _HubLogoPainter({required this.stroke, required this.fill});

  final double stroke;
  final double fill;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 200;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);

    final petal = Path()
      ..moveTo(0, -14)
      ..cubicTo(-18, -22, -41, -42, -35, -66)
      ..cubicTo(-31, -83, -16, -91, 0, -86)
      ..cubicTo(23, -79, 31, -45, 0, -14)
      ..close();
    final colors = [
      const Color.fromARGB(255, 20, 77, 68),
      const Color(0xFF53B9DA),
      const Color(0xFF9BD97E),
    ];

    for (var i = 0; i < 3; i++) {
      canvas.save();
      canvas.rotate(i * 2 * math.pi / 3);

      if (fill > 0) {
        canvas.drawPath(
          petal,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors[i].withValues(alpha: fill),
                colors[(i + 1) % 3].withValues(alpha: fill * 0.7),
              ],
            ).createShader(const Rect.fromLTWH(-45, -95, 90, 90)),
        );
      }

      final progress = (stroke * 3 - i).clamp(0.0, 1.0);
      final outline = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final metric in petal.computeMetrics()) {
        canvas.drawPath(
          metric.extractPath(0, metric.length * progress),
          outline,
        );
      }
      canvas.restore();
    }

    if (fill > 0) {
      canvas.drawCircle(
        Offset.zero,
        5 * fill,
        Paint()..color = Colors.white.withValues(alpha: fill),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HubLogoPainter oldDelegate) =>
      oldDelegate.stroke != stroke || oldDelegate.fill != fill;
}
