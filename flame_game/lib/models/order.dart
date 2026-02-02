import 'meat_type.dart';
import 'sauce_type.dart';

class Order {
  final MeatType meatType;
  final SauceType sauceType;
  final String id;
  final DateTime createdAt;
  
  // Timer properties
  static const int initialTimeSeconds = 30; // 30 seconds before shaking
  static const int shakeTimeSeconds = 15; // 15 seconds of shaking before disappearing
  static const int totalTimeSeconds = initialTimeSeconds + shakeTimeSeconds; // 45 seconds total
  
  double timeRemaining = totalTimeSeconds.toDouble(); // In seconds
  bool isShaking = false;

  Order({
    required this.meatType,
    required this.sauceType,
    required this.id,
    required this.createdAt,
  });

  bool matches(MeatType meat, SauceType sauce) {
    return meat == meatType && sauce == sauceType;
  }
  
  /// Update the timer by dt (delta time in seconds)
  /// Returns true if the order should be removed (expired)
  bool updateTimer(double dt) {
    timeRemaining -= dt;
    
    // Check if should start shaking
    if (timeRemaining <= shakeTimeSeconds && !isShaking) {
      isShaking = true;
    }
    
    // Check if expired
    return timeRemaining <= 0;
  }
  
  /// Get remaining time as a percentage (0.0 to 1.0)
  double get timeRemainingPercentage {
    return (timeRemaining / totalTimeSeconds).clamp(0.0, 1.0);
  }
}

