import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../models/meat_state.dart';
import '../models/order.dart';
import '../audio/audio_manager.dart';
import 'judgment_component.dart';
import 'meat_component.dart';

class PlateComponent extends CircleComponent with DragCallbacks, HasGameReference {
  final Function(Order?, MeatState, JudgmentType, int)? onOrderServed;
  final Function()? getActiveOrders; // Function to get list of active orders
  final AudioManager? audioManager; // Audio manager for playing sounds
  List<Order> activeOrders = [];
  MeatComponent? servingMeat;
  double fadeOutProgress = 0;

  PlateComponent({
    required Vector2 position,
    required double radius,
    this.onOrderServed,
    this.getActiveOrders,
    this.audioManager,
  }) : super(
          position: position,
          radius: radius,
        );

  @override
  void update(double dt) {
    super.update(dt);
    
    // Handle fade out animation for serving meat
    if (servingMeat != null) {
      fadeOutProgress += dt / 5.0; // 5 seconds fade out
      if (fadeOutProgress >= 1.0) {
        servingMeat?.removeFromParent();
        servingMeat = null;
        fadeOutProgress = 0;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = Colors.brown.shade700
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(Offset(radius, radius), radius, paint);
    canvas.drawCircle(Offset(radius, radius), radius, borderPaint);

    // Draw plate icon
    final iconPaint = Paint()..color = Colors.brown;
    canvas.drawCircle(Offset(radius, radius), radius * 0.7, iconPaint);
  }

  bool tryDropMeat(MeatState meat, MeatComponent meatComponent, Vector2 dropPosition, List<Order> currentActiveOrders) {
    // Check if meat has sauce applied
    if (meat.sauce == null) {
      print('DEBUG: Meat has no sauce applied!');
      return false;
    }

    final distance = (dropPosition - position).length;
    if (distance <= radius * 2) { // Expand collision area a bit
      // Play plate settle sound when meat is dropped on plate
      audioManager?.playPlateSettle();
      
      // Determine judgment and coins
      JudgmentType judgment;
      int coinsEarned = 0;
      Order? matchingOrder;
      
      // Debug output
      print('DEBUG PLATE: Meat type: ${meat.type}, Sauce: ${meat.sauce}, Status: ${meat.status}');
      print('DEBUG PLATE: Active orders count: ${currentActiveOrders.length}');
      
      // Search through ALL active orders to find a match
      for (final order in currentActiveOrders) {
        print('DEBUG PLATE: Checking order - ${order.meatType} with ${order.sauceType}');
        if (order.matches(meat.type, meat.sauce!)) {
          matchingOrder = order;
          print('DEBUG PLATE: Found matching order!');
          break;
        }
      }
      
      if (matchingOrder == null) {
        // No matching order found
        print('DEBUG PLATE: No matching order found!');
        judgment = JudgmentType.wrongOrder;
        coinsEarned = 0;
      } else if (meat.status == MeatStatus.burned) {
        // Meat is overcooked (burned)
        print('DEBUG PLATE: Meat is burned!');
        judgment = JudgmentType.overcooked;
        coinsEarned = 0;
      } else if (meat.status == MeatStatus.cooked || meat.status == MeatStatus.sauced) {
        // Meat is cooked - check if it's perfectly cooked
        if (meat.isGoodCook) {
          print('DEBUG PLATE: Perfect cook!');
          judgment = JudgmentType.perfect;
          coinsEarned = meat.type.coinReward;
          // Play cash register sound for positive judgment
          audioManager?.playCashRegister();
        } else {
          // Cooked but not perfectly timed
          print('DEBUG PLATE: Good cook!');
          judgment = JudgmentType.good;
          coinsEarned = meat.type.coinReward;
          // Play cash register sound for positive judgment
          audioManager?.playCashRegister();
        }
      } else {
        // Not fully cooked yet
        print('DEBUG PLATE: Meat not fully cooked - status: ${meat.status}');
        judgment = JudgmentType.wrongOrder;
        coinsEarned = 0;
      }

      // Start fade out animation for meat
      servingMeat = meatComponent;
      fadeOutProgress = 0;
      
      // Make meat fade out visually
      meatComponent.paint.color = meatComponent.paint.color.withOpacity(0.8);
      
      // Show judgment animation
      final judgmentComponent = JudgmentComponent(
        judgmentType: judgment,
        coinsEarned: coinsEarned,
        position: position - Vector2(60, 80), // Position below plate
        size: Vector2(120, 60),
      );
      parent?.add(judgmentComponent);

      // Notify game (pass matchingOrder which may be null)
      onOrderServed?.call(matchingOrder, meat, judgment, coinsEarned);
      
      return true;
    }
    return false;
  }
}

