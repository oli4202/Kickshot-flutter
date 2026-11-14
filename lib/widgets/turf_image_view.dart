import 'package:flutter/material.dart';
import 'turf_pitch_visual.dart';

class TurfImageView extends StatelessWidget {
  final String path;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final bool showGoal;

  const TurfImageView({
    super.key,
    required this.path,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.showGoal = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;
    if (path.startsWith('assets/')) {
      imageWidget = Image.asset(
        path,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => TurfPitchVisual(
          height: height ?? 180,
          borderRadius: borderRadius,
          showGoal: showGoal,
        ),
      );
    } else {
      imageWidget = Image.network(
        path,
        height: height,
        width: width,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return TurfPitchVisual(
            height: height ?? 180,
            borderRadius: borderRadius,
            showGoal: showGoal,
          );
        },
        errorBuilder: (context, error, stackTrace) => TurfPitchVisual(
          height: height ?? 180,
          borderRadius: borderRadius,
          showGoal: showGoal,
        ),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}

