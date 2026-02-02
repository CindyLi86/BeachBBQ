import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../models/sauce_type.dart';
import '../models/meat_state.dart';

class SauceComponent extends RectangleComponent
    with DragCallbacks, HasGameReference {
  final SauceType sauceType;
  final Function(MeatState, SauceType)? onSauceApplied;

  SauceComponent({
    required this.sauceType,
    required Vector2 position,
    required Vector2 size,
    this.onSauceApplied,
  }) : super(
          position: position,
          size: size,
        );

  Color get _sauceColor {
    switch (sauceType) {
      case SauceType.bbq:
        return Colors.red.shade700;
      case SauceType.teriyaki:
        return Colors.orange.shade700;
      case SauceType.hot:
        return Colors.red.shade900;
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = _sauceColor
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = Colors.brown.shade900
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
      text: TextSpan(
        text: sauceType.displayName,
        style: const TextStyle(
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

  bool tryDropMeat(MeatState meat, Vector2 dropPosition) {
    // Can apply sauce to cooked or burned meat
    if (meat.status == MeatStatus.cooked || meat.status == MeatStatus.burned) {
      final localPos = dropPosition - position;
      if (localPos.x >= 0 &&
          localPos.x <= size.x &&
          localPos.y >= 0 &&
          localPos.y <= size.y) {
        onSauceApplied?.call(meat, sauceType);
        return true;
      }
    }
    return false;
  }
}

