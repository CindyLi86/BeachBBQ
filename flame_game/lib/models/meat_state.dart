import 'meat_type.dart';
import 'sauce_type.dart';

enum CookingSide {
  first,
  second,
}

enum MeatStatus {
  raw,
  cookingFirstSide,
  readyToFlip,
  cookingSecondSide,
  cooked,
  burned,
  sauced,
}

class MeatState {
  final MeatType type;
  MeatStatus status;
  SauceType? sauce;
  DateTime? cookingStartTime;
  DateTime? firstSideStartTime;
  DateTime? secondSideStartTime;
  Duration firstSideCookTime = Duration.zero;
  CookingSide currentSide;
  bool isFlipped;
  bool isOnGrill; // Track whether the meat is currently on the grill
  DateTime? pauseStartTime; // Track when cooking was paused
  Duration totalPausedDuration = Duration.zero; // Track total paused time

  MeatState({
    required this.type,
    this.status = MeatStatus.raw,
    this.sauce,
    this.cookingStartTime,
    this.currentSide = CookingSide.first,
    this.isFlipped = false,
    this.isOnGrill = false, // Initially false (not on grill)
  });

  bool get isGoodCook {
    if (status != MeatStatus.cooked && status != MeatStatus.sauced) return false;
    if (firstSideStartTime == null) return false;
    if (!isFlipped || secondSideStartTime == null) return false;

    // Check if both sides were cooked within tolerance
    final expectedSideTime = type.sideCookTime;
    const tolerance = Duration(milliseconds: 2500);

    // Check first side timing
    final firstSideDiff = (firstSideCookTime - expectedSideTime).abs();
    if (firstSideDiff > tolerance) return false;

    // Check second side timing (subtract paused duration)
    final secondSideTime = DateTime.now().difference(secondSideStartTime!) - totalPausedDuration;
    final secondSideDiff = (secondSideTime - expectedSideTime).abs();
    if (secondSideDiff > tolerance) return false;

    return true;
  }

  bool get canFlip {
    if (firstSideStartTime == null) return false;
    if (status != MeatStatus.cookingFirstSide && 
        status != MeatStatus.readyToFlip &&
        status != MeatStatus.burned) return false;
    if (isFlipped) return false;

    // Allow flipping anytime during cooking (not just in tolerance window)
    return true;
  }

  void pauseCooking() {
    if (!isOnGrill) return; // Already paused
    isOnGrill = false;
    pauseStartTime = DateTime.now();
  }

  void resumeCooking() {
    if (isOnGrill) return; // Already cooking
    if (pauseStartTime != null) {
      // Add the paused duration to total
      final pausedDuration = DateTime.now().difference(pauseStartTime!);
      totalPausedDuration += pausedDuration;
      pauseStartTime = null;
    }
    isOnGrill = true;
  }

  void updateCookingStatus() {
    // Only update cooking status if meat is on the grill
    if (!isOnGrill) return;
    if (firstSideStartTime == null) return;

    final sideTime = type.sideCookTime;
    const tolerance = Duration(milliseconds: 2500);

    if (currentSide == CookingSide.first && !isFlipped) {
      // Cooking first side - subtract paused time from elapsed time
      final elapsed = DateTime.now().difference(firstSideStartTime!) - totalPausedDuration;
      
      if (elapsed < sideTime - tolerance) {
        status = MeatStatus.cookingFirstSide;
      } else if (elapsed <= sideTime + tolerance) {
        status = MeatStatus.readyToFlip;
      } else {
        // First side is overcooked
        status = MeatStatus.burned;
      }
    } else if (currentSide == CookingSide.second && isFlipped && secondSideStartTime != null) {
      // Cooking second side - subtract paused time from elapsed time
      final elapsed = DateTime.now().difference(secondSideStartTime!) - totalPausedDuration;
      
      if (elapsed < sideTime - tolerance) {
        status = MeatStatus.cookingSecondSide;
      } else if (elapsed <= sideTime + tolerance) {
        status = MeatStatus.cooked;
      } else {
        // Second side is overcooked
        status = MeatStatus.burned;
      }
    }
  }

  void flip() {
    if (isFlipped) {
      // Already flipped, do nothing
      return;
    }
    
    if (firstSideStartTime == null) {
      // Can't flip if cooking hasn't started
      return;
    }
    
    // Record first side cook time (subtract paused duration)
    firstSideCookTime = DateTime.now().difference(firstSideStartTime!) - totalPausedDuration;
    
    // Start second side cooking
    isFlipped = true;
    currentSide = CookingSide.second;
    secondSideStartTime = DateTime.now();
    status = MeatStatus.cookingSecondSide;
    // Reset paused duration for second side
    totalPausedDuration = Duration.zero;
  }

  void applySauce(SauceType sauceType) {
    // Can apply sauce to cooked or burned meat
    print('DEBUG SAUCE: Trying to apply $sauceType to $type with status $status');
    if (status == MeatStatus.cooked || status == MeatStatus.burned) {
      sauce = sauceType;
      status = MeatStatus.sauced;
      print('DEBUG SAUCE: Successfully applied $sauceType! Now sauce is: $sauce');
    } else {
      print('DEBUG SAUCE: Failed to apply sauce - wrong status: $status');
    }
  }
}

