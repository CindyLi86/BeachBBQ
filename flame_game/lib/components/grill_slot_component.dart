import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../models/grill_slot.dart';
import '../models/meat_state.dart';
import 'meat_component.dart';

class GrillSlotComponent extends RectangleComponent
    with DragCallbacks, HasGameReference {
  final GrillSlot slot;
  final int slotIndex;
  final Function(MeatState, int)? onMeatDropped;
  final VoidCallback? onFlip;

  GrillSlotComponent({
    required this.slot,
    required this.slotIndex,
    required Vector2 position,
    required Vector2 size,
    this.onMeatDropped,
    this.onFlip,
  }) : super(
          position: position,
          size: size,
        );

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.grey.shade200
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

    if (slot.isEmpty) {
      // Draw grill icon
      final iconPaint = Paint()..color = Colors.grey;
      canvas.drawCircle(
        Offset(size.x / 2, size.y / 2),
        size.x / 4,
        iconPaint,
      );
    }
  }

  @override
  bool onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    return false;
  }

  @override
  bool onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    return false;
  }

  @override
  bool onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    return false;
  }

  bool tryDropMeat(MeatState meat, Vector2 dropPosition) {
    if (slot.isEmpty && meat.status == MeatStatus.raw) {
      final localPos = dropPosition - position;
      if (localPos.x >= 0 &&
          localPos.x <= size.x &&
          localPos.y >= 0 &&
          localPos.y <= size.y) {
        onMeatDropped?.call(meat, slotIndex);
        return true;
      }
    }
    return false;
  }

  void addMeatComponent(MeatState meat) {
    final meatComponent = MeatComponent(
      meat: meat,
      position: position + Vector2(10, 10),
      size: size - Vector2(20, 20),
      onDragEndCallback: () {
        // Meat can be dragged out
      },
    );
    add(meatComponent);
  }
}

