import 'dart:math';
import 'package:flutter/cupertino.dart';
import '../utils/constants.dart';

class CircularTimer extends StatelessWidget {
  final double progress;
  final int remainingSeconds;
  final String label;
  final Color color;
  final bool isRunning;

  const CircularTimer({
    super.key,
    required this.progress,
    required this.remainingSeconds,
    required this.label,
    required this.color,
    required this.isRunning,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth;
        final stroke = size * 0.045;
        final fontSize = size * 0.19;
        final labelSize = size * 0.06;

        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer soft glow
              if (isRunning)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _GlowPainter(color: color, size: size),
                  ),
                ),
              // Background ring
              CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(
                  progress: 1.0,
                  color: AppConstants.ringBgColor,
                  strokeWidth: stroke,
                ),
              ),
              // Progress ring
              CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(
                  progress: progress,
                  color: color,
                  strokeWidth: stroke,
                ),
              ),
              // Center content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppConstants.formatSeconds(remainingSeconds),
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w200,
                      color: AppConstants.textPrimary,
                      letterSpacing: 2,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isRunning ? label : '开始',
                    style: TextStyle(
                      fontSize: labelSize,
                      color: color,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - strokeWidth;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color;
}

class _GlowPainter extends CustomPainter {
  final Color color;
  final double size;

  _GlowPainter({required this.color, required this.size});

  @override
  void paint(Canvas canvas, Size s) {
    final center = Offset(s.width / 2, s.height / 2);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color.withValues(alpha: 0.08), const Color(0x00000000)],
      ).createShader(Rect.fromCircle(center: center, radius: size * 0.55));
    canvas.drawCircle(center, size * 0.55, paint);
  }

  @override
  bool shouldRepaint(covariant _GlowPainter old) =>
      old.color != color || old.size != size;
}
