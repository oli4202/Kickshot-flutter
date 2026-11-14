import 'package:flutter/material.dart';

class TurfPitchVisual extends StatelessWidget {
  final double height;
  final double? width;
  final BorderRadius? borderRadius;
  final bool showGoal;
  final bool compact;

  const TurfPitchVisual({
    super.key,
    this.height = 160,
    this.width,
    this.borderRadius,
    this.showGoal = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      child: Container(
        height: height,
        width: width ?? double.infinity,
        color: const Color(0xFF042414), // Deep night sky
        child: CustomPaint(
          painter: _TurfPitchPainter(
            showGoal: showGoal,
            compact: compact,
          ),
        ),
      ),
    );
  }
}

class _TurfPitchPainter extends CustomPainter {
  final bool showGoal;
  final bool compact;

  _TurfPitchPainter({
    required this.showGoal,
    required this.compact,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Floodlights glow in night background
    final floodlightPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.9),
          const Color(0xFFD4F833).withOpacity(0.6),
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(w * 0.5, h * 0.08),
        radius: h * 0.45,
      ));
    canvas.drawCircle(Offset(w * 0.5, h * 0.08), h * 0.45, floodlightPaint);

    final leftLightPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.8),
          const Color(0xFFD4F833).withOpacity(0.4),
          Colors.transparent,
        ],
        stops: const [0.0, 0.4, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(w * 0.15, h * 0.08),
        radius: h * 0.4,
      ));
    canvas.drawCircle(Offset(w * 0.15, h * 0.08), h * 0.4, leftLightPaint);

    final rightLightPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.8),
          const Color(0xFFD4F833).withOpacity(0.4),
          Colors.transparent,
        ],
        stops: const [0.0, 0.4, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(w * 0.85, h * 0.08),
        radius: h * 0.4,
      ));
    canvas.drawCircle(Offset(w * 0.85, h * 0.08), h * 0.4, rightLightPaint);

    // 2. Football Pitch (Trapezoid with perspective)
    final pitchTop = h * 0.38;
    final pitchBottom = h;
    final pitchTopLeft = w * 0.08;
    final pitchTopRight = w * 0.92;
    final pitchBottomLeft = -w * 0.15;
    final pitchBottomRight = w * 1.15;

    final pitchPath = Path()
      ..moveTo(pitchTopLeft, pitchTop)
      ..lineTo(pitchTopRight, pitchTop)
      ..lineTo(pitchBottomRight, pitchBottom)
      ..lineTo(pitchBottomLeft, pitchBottom)
      ..close();

    // Grass stripes (alternating green tones in horizontal perspective bands)
    canvas.save();
    canvas.clipPath(pitchPath);

    final stripeColors = [
      const Color(0xFF13773F),
      const Color(0xFF1EA85B),
      const Color(0xFF13773F),
      const Color(0xFF1EA85B),
      const Color(0xFF13773F),
      const Color(0xFF1EA85B),
    ];

    final int numStripes = stripeColors.length;
    for (int i = 0; i < numStripes; i++) {
      final y1 = pitchTop + (pitchBottom - pitchTop) * (i / numStripes);
      final y2 = pitchTop + (pitchBottom - pitchTop) * ((i + 1) / numStripes);

      final stripePaint = Paint()
        ..color = stripeColors[i]
        ..style = PaintingStyle.fill;

      canvas.drawRect(Rect.fromLTRB(-w * 0.2, y1, w * 1.2, y2), stripePaint);
    }

    // White Pitch Markings
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.2 : 2.0;

    // Pitch perimeter line
    final markingPath = Path()
      ..moveTo(w * 0.12, pitchTop + 4)
      ..lineTo(w * 0.88, pitchTop + 4)
      ..lineTo(w * 1.05, pitchBottom - 4)
      ..lineTo(-w * 0.05, pitchBottom - 4)
      ..close();
    canvas.drawPath(markingPath, linePaint);

    // Center circle & halfway line
    final centerLineY = pitchTop + (pitchBottom - pitchTop) * 0.52;
    final halfLineLeft = w * 0.05;
    final halfLineRight = w * 0.95;
    canvas.drawLine(Offset(halfLineLeft, centerLineY), Offset(halfLineRight, centerLineY), linePaint);

    // Center circle (stretched ellipse for perspective)
    final ovalRect = Rect.fromCenter(
      center: Offset(w * 0.5, centerLineY),
      width: w * 0.45,
      height: (pitchBottom - pitchTop) * 0.35,
    );
    canvas.drawOval(ovalRect, linePaint);

    // Center spot
    final spotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, centerLineY), compact ? 1.5 : 2.5, spotPaint);

    // Football on pitch (as seen in screenshots page 4, 5)
    final ballCenter = Offset(w * 0.72, centerLineY + (pitchBottom - centerLineY) * 0.4);
    final ballRadius = compact ? 4.0 : 7.0;
    final ballPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(ballCenter, ballRadius, ballPaint);

    final ballInnerPaint = Paint()
      ..color = const Color(0xFF042414)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(ballCenter, ballRadius * 0.4, ballInnerPaint);

    canvas.restore();

    // 3. Goalpost on the top horizon
    if (showGoal) {
      final goalW = w * 0.28;
      final goalH = h * 0.16;
      final goalX = (w - goalW) / 2;
      final goalY = pitchTop - goalH + 4;

      // Goal frame
      final goalFramePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 1.5 : 2.5;

      final goalRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(goalX, goalY, goalW, goalH),
        const Radius.circular(2),
      );
      canvas.drawRRect(goalRect, goalFramePaint);

      // Goal net vertical grid
      final netPaint = Paint()
        ..color = Colors.white.withOpacity(0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      final int netBars = 5;
      for (int i = 1; i < netBars; i++) {
        final barX = goalX + (goalW / netBars) * i;
        canvas.drawLine(Offset(barX, goalY), Offset(barX, goalY + goalH), netPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

