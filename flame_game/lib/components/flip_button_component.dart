import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

class FlipButtonComponent extends RectangleComponent
    with TapCallbacks, HasGameReference {
  final VoidCallback? onFlip;

  FlipButtonComponent({
    required Vector2 position,
    required Vector2 size,
    this.onFlip,
  }) : super(
          position: position,
          size: size,
        );

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.yellow.shade600
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = Colors.orange.shade900
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), const Radius.circular(8)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), const Radius.circular(8)),
      borderPaint,
    );

    // Draw text
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'FLIP',
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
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
        (size.y - textPainter.height) / 2,
      ),
    );
  }

  @override
  bool onTapDown(TapDownEvent event) {
    onFlip?.call();
    return true;
  }
}

