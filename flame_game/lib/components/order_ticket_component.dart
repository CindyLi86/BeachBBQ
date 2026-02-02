import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/meat_type.dart';
import '../models/sauce_type.dart';

class OrderTicketComponent extends RectangleComponent
    with TapCallbacks, HasGameReference {
  final Order order;
  final Function(Order)? onSelected;
  final Function(Order)? onExpired; // Callback when order expires
  
  // Shake animation properties
  double _shakeOffset = 0.0;
  double _shakeTime = 0.0;
  final Vector2 _basePosition;

  OrderTicketComponent({
    required this.order,
    required Vector2 position,
    required Vector2 size,
    this.onSelected,
    this.onExpired,
  }) : _basePosition = position.clone(),
       super(
          position: position,
          size: size,
        );

  Color get _meatColor {
    switch (order.meatType) {
      case MeatType.beef:
        return Colors.brown.shade700;
      case MeatType.chicken:
        return Colors.orange.shade300;
      case MeatType.fish:
        return Colors.pink.shade200;
    }
  }

  Color get _sauceColor {
    switch (order.sauceType) {
      case SauceType.bbq:
        return Colors.red.shade700;
      case SauceType.teriyaki:
        return Colors.orange.shade700;
      case SauceType.hot:
        return Colors.red.shade900;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Update order timer
    final expired = order.updateTimer(dt);
    if (expired && onExpired != null) {
      onExpired!(order);
      return;
    }
    
    // Update shake animation if order is shaking
    if (order.isShaking) {
      _shakeTime += dt;
      // Shake with increasing frequency as time runs out
      final frequency = 8.0 + (1.0 - order.timeRemainingPercentage) * 12.0;
      final amplitude = 3.0 + (1.0 - order.timeRemainingPercentage) * 5.0;
      _shakeOffset = math.sin(_shakeTime * frequency) * amplitude;
      
      // Apply shake to position
      position = _basePosition.clone() + Vector2(_shakeOffset, 0);
    }
  }

  @override
  void render(Canvas canvas) {
    // Determine background color based on timer state
    Color backgroundColor = Colors.white;
    if (order.isShaking) {
      // Flash red when shaking - more intense as time runs out
      final flashIntensity = (1.0 - order.timeRemainingPercentage) * 0.5;
      final redValue = (math.sin(_shakeTime * 10) * 0.5 + 0.5) * flashIntensity;
      backgroundColor = Color.lerp(Colors.white, Colors.red.shade100, redValue)!;
    }
    
    final paint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    
    // Border color changes when shaking
    Color borderColor = Colors.brown.shade700;
    if (order.isShaking) {
      borderColor = Colors.red.shade700;
    }
    
    final borderPaint = Paint()
      ..color = borderColor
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

    // Draw timer bar at the top
    final timerBarHeight = 4.0;
    final timerBarWidth = size.x * order.timeRemainingPercentage;
    Color timerColor = Colors.green;
    if (order.isShaking) {
      timerColor = Colors.red;
    } else if (order.timeRemainingPercentage < 0.5) {
      timerColor = Colors.orange;
    }
    
    final timerPaint = Paint()
      ..color = timerColor
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, timerBarWidth, timerBarHeight),
      timerPaint,
    );

    // Draw meat icon
    final meatIconPaint = Paint()..color = _meatColor;
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 3 + 2),
      15,
      meatIconPaint,
    );

    // Draw meat text
    final meatTextPainter = TextPainter(
      text: TextSpan(
        text: order.meatType.displayName,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    meatTextPainter.layout();
    meatTextPainter.paint(
      canvas,
      Offset((size.x - meatTextPainter.width) / 2, size.y / 3 - 18),
    );

    // Draw sauce
    final saucePaint = Paint()
      ..color = _sauceColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x / 4, size.y * 0.6, size.x / 2, size.y / 4),
        const Radius.circular(4),
      ),
      saucePaint,
    );

    // Draw sauce text
    final sauceTextPainter = TextPainter(
      text: TextSpan(
        text: order.sauceType.displayName,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    sauceTextPainter.layout();
    sauceTextPainter.paint(
      canvas,
      Offset(
        (size.x - sauceTextPainter.width) / 2,
        size.y * 0.6 + (size.y / 4 - sauceTextPainter.height) / 2,
      ),
    );
    
    // Draw remaining time text (optional, shows countdown)
    if (order.timeRemaining > 0) {
      final timeText = '${order.timeRemaining.ceil()}s';
      final timeTextPainter = TextPainter(
        text: TextSpan(
          text: timeText,
          style: TextStyle(
            color: order.isShaking ? Colors.red.shade900 : Colors.grey.shade700,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      timeTextPainter.layout();
      timeTextPainter.paint(
        canvas,
        Offset((size.x - timeTextPainter.width) / 2, size.y - 15),
      );
    }
  }

  @override
  bool onTapDown(TapDownEvent event) {
    // Orders are now matched automatically - no need to select
    if (onSelected != null) {
      onSelected?.call(order);
      return true;
    }
    return false;
  }
}

