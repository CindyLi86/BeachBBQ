import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../models/meat_state.dart';

class TrashComponent extends RectangleComponent
    with DragCallbacks, HasGameReference {
  final VoidCallback? onDiscard;

  TrashComponent({
    required Vector2 position,
    required Vector2 size,
    this.onDiscard,
  }) : super(
          position: position,
          size: size,
        );

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = Colors.brown.shade700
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

    // Draw trash icon
    final iconPaint = Paint()..color = Colors.white;
    canvas.drawRect(
      Rect.fromLTWH(size.x * 0.2, size.y * 0.3, size.x * 0.6, size.y * 0.4),
      iconPaint,
    );
  }

  bool tryDropMeat(MeatState meat, Vector2 dropPosition) {
    final localPos = dropPosition - position;
    if (localPos.x >= 0 &&
        localPos.x <= size.x &&
        localPos.y >= 0 &&
        localPos.y <= size.y) {
      onDiscard?.call();
      return true;
    }
    return false;
  }
}

