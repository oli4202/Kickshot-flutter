import 'package:flutter/material.dart';

class StripedContainer extends StatelessWidget {
  final Widget? child;
  final Color backgroundColor;
  final Color stripeColor;
  final double stripeWidth;
  final double stripeSpacing;
  final BorderRadius? borderRadius;
  final Border? border;

  const StripedContainer({
    super.key,
    this.child,
    this.backgroundColor = const Color(0xFFF0F3F1),
    this.stripeColor = const Color(0xFFE2E7E4),
    this.stripeWidth = 3.0,
    this.stripeSpacing = 8.0,
    this.borderRadius,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? BorderRadius.circular(14),
        border: border,
      ),
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(14),
        child: CustomPaint(
          painter: _DiagonalStripePainter(
            backgroundColor: backgroundColor,
            stripeColor: stripeColor,
            stripeWidth: stripeWidth,
            stripeSpacing: stripeSpacing,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _DiagonalStripePainter extends CustomPainter {
  final Color backgroundColor;
  final Color stripeColor;
  final double stripeWidth;
  final double stripeSpacing;

  _DiagonalStripePainter({
    required this.backgroundColor,
    required this.stripeColor,
    required this.stripeWidth,
    required this.stripeSpacing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Fill background
    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Draw diagonal stripes
    final stripePaint = Paint()
      ..color = stripeColor
      ..strokeWidth = stripeWidth
      ..style = PaintingStyle.stroke;

    final double step = stripeWidth + stripeSpacing;
    final double maxDim = size.width + size.height;

    for (double i = -size.height; i < maxDim; i += step) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        stripePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

