import 'package:flame/components.dart';
import 'package:flutter/material.dart';

enum JudgmentType {
  perfect,
  good,
  wrongOrder,
  overcooked,
}

class JudgmentComponent extends PositionComponent {
  final JudgmentType judgmentType;
  final int coinsEarned;
  double animationProgress = 0;
  bool isSlideUp = false;
  bool isWaiting = false;
  double waitTime = 0;

  JudgmentComponent({
    required this.judgmentType,
    required this.coinsEarned,
    required Vector2 position,
    required Vector2 size,
  }) : super(
          position: position,
          size: size,
        );

  String get _judgmentText {
    switch (judgmentType) {
      case JudgmentType.perfect:
        return 'Perfect!';
      case JudgmentType.good:
        return 'Good!';
      case JudgmentType.wrongOrder:
        return 'Wrong Order!';
      case JudgmentType.overcooked:
        return 'Taste like charcoal!';
    }
  }

  Color get _judgmentColor {
    switch (judgmentType) {
      case JudgmentType.perfect:
        return Colors.green;
      case JudgmentType.good:
        return Colors.lightGreen;
      case JudgmentType.wrongOrder:
        return Colors.orange;
      case JudgmentType.overcooked:
        return Colors.red;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (isWaiting) {
      // Wait for 2 seconds at the top of the plate
      waitTime += dt;
      if (waitTime >= 2.0) {
        isWaiting = false;
        isSlideUp = true;
        animationProgress = 0;
      }
    } else if (!isSlideUp && animationProgress < 1.0) {
      // Slide up from bottom (3 seconds)
      animationProgress += dt / 3.0;
      if (animationProgress >= 1.0) {
        animationProgress = 1.0;
        isWaiting = true;
      }
    } else if (isSlideUp && animationProgress < 1.0) {
      // Slide up to disappear (3 seconds)
      animationProgress += dt / 3.0;
      if (animationProgress >= 1.0) {
        removeFromParent();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Calculate Y position based on animation state
    double yOffset;
    if (!isSlideUp) {
      // Slide from bottom to top of plate
      yOffset = size.y * (1 - animationProgress);
    } else {
      // Slide up and fade out
      yOffset = -size.y * animationProgress;
    }

    // Calculate opacity for fade out
    double opacity = 1.0;
    if (isSlideUp) {
      opacity = 1.0 - animationProgress;
    }

    // Draw background
    final bgPaint = Paint()
      ..color = _judgmentColor.withOpacity(0.9 * opacity)
      ..style = PaintingStyle.fill;
    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, yOffset, size.x, size.y),
      const Radius.circular(8),
    );
    canvas.drawRRect(bgRect, bgPaint);

    // Draw border
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(bgRect, borderPaint);

    // Draw judgment text
    final textPainter = TextPainter(
      text: TextSpan(
        text: _judgmentText,
        style: TextStyle(
          color: Colors.white.withOpacity(opacity),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.x - textPainter.width) / 2,
        yOffset + 10,
      ),
    );

    // Draw coins earned (if any)
    if (coinsEarned > 0) {
      final coinTextPainter = TextPainter(
        text: TextSpan(
          text: '+$coinsEarned coins',
          style: TextStyle(
            color: Colors.yellow.withOpacity(opacity),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      coinTextPainter.layout();
      coinTextPainter.paint(
        canvas,
        Offset(
          (size.x - coinTextPainter.width) / 2,
          yOffset + 35,
        ),
      );
    }
  }
}

