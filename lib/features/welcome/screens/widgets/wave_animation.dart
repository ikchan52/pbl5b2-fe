import 'dart:math' as math;
import 'package:flutter/material.dart';

double smoothStep(double value) {
  final t = value.clamp(0.0, 1.0);
  return t * t * (3.0 - 2.0 * t);
}

double waveSurfaceY({
  required double x,
  required double width,
  required double height,
  required double heightFactor,
  required double animationValue,
}) {
  final safeWidth = width <= 0 ? 1.0 : width;
  final progress = (x / safeWidth).clamp(0.0, 1.0);
  final time = animationValue * 2 * math.pi;

  final baseWaterLevel = height * (1.0 - (heightFactor * 0.75));
  final bottomCover = 60.0 * (1.0 - heightFactor.clamp(0.0, 1.0));
  final amplitude = 14.0 + (13.0 * (0.5 + 0.5 * math.sin(time)));
  final secondaryAmplitude = 5.0 + (8.0 * (0.5 + 0.5 * math.cos(time * 1.0)));
  final phase = (progress * 2.5 * math.pi) - time;
  final secondaryPhase = (progress * 5.0 * math.pi) + (time * 1.35);

  return baseWaterLevel -
      10.0 +
      bottomCover +
      (math.cos(phase) * amplitude * heightFactor) +
      (math.sin(secondaryPhase) * secondaryAmplitude * heightFactor);
}

class ResponsiveWavePainter extends CustomPainter {
  final double heightFactor;
  final double animationValue;

  ResponsiveWavePainter({
    required this.heightFactor,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double alphaFactor =
        heightFactor > 1.0 ? (1.6 - heightFactor).clamp(0.0, 1.0) : 1.0;

    final paintDeepWater = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF00E5FF).withOpacity(0.35 * alphaFactor),
          const Color(0xFF0077B6).withOpacity(0.6 * alphaFactor),
          const Color(0xFF030B1E).withOpacity(0.95 * alphaFactor),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final paintSurfaceWave = Paint()
      ..color = const Color(0xFFE0FBFC).withOpacity(0.18 * alphaFactor)
      ..style = PaintingStyle.fill;

    final pathDeep = Path()..moveTo(0, size.height);
    final pathSurface = Path()..moveTo(0, size.height);

    for (double x = 0; x <= size.width; x += 1.0) {
      final y = waveSurfaceY(
        x: x,
        width: size.width,
        height: size.height,
        heightFactor: heightFactor,
        animationValue: animationValue,
      );
      pathDeep.lineTo(x, y);
      pathSurface.lineTo(x, y);
    }

    pathDeep
      ..lineTo(size.width, size.height)
      ..close();

    pathSurface
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(pathDeep, paintDeepWater);
    canvas.drawPath(pathSurface, paintSurfaceWave);
  }

  @override
  bool shouldRepaint(covariant ResponsiveWavePainter oldDelegate) {
    return oldDelegate.heightFactor != heightFactor ||
        oldDelegate.animationValue != animationValue;
  }
}

class WaveAboveClipper extends CustomClipper<Path> {
  final double heightFactor;
  final double animationValue;

  WaveAboveClipper({
    required this.heightFactor,
    required this.animationValue,
  });

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0);

    for (double x = size.width; x >= 0; x -= 1.0) {
      final y = waveSurfaceY(
        x: x,
        width: size.width,
        height: size.height,
        heightFactor: heightFactor,
        animationValue: animationValue,
      );
      path.lineTo(x, y);
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant WaveAboveClipper oldClipper) {
    return oldClipper.heightFactor != heightFactor ||
        oldClipper.animationValue != animationValue;
  }
}
