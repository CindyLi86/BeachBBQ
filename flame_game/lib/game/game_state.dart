import 'dart:async';
import 'dart:math';
import '../models/meat_type.dart';
import '../models/sauce_type.dart';
import '../models/order.dart';
import '../models/meat_state.dart';
import '../models/grill_slot.dart';

enum GameStatus {
  menu,
  playing,
  paused,
  levelComplete,
  gameOver,
}

class GameState {
  GameStatus status = GameStatus.menu;
  int level = 1;
  int coins = 0;
  int unlockedSlots = 4;
  int totalOrders = 0;
  int servedOrders = 0;
  int goodCookOrders = 0;
  List<Order> activeOrders = [];
  List<GrillSlot> grillSlots = [];
  Timer? levelTimer;
  Timer? orderSpawnTimer;
  DateTime? levelStartTime;
  Duration remainingTime = const Duration(seconds: 120);
  final Random _random = Random();

  GameState() {
    _initializeGrill();
  }

  void _initializeGrill() {
    grillSlots = List.generate(
      unlockedSlots,
      (index) => GrillSlot(index: index),
    );
  }

  /// Reinitialize the grill slots list while preserving existing meat
  void reinitializeGrill() {
    // Save existing meat from current slots
    final Map<int, MeatState> existingMeat = {};
    for (int i = 0; i < grillSlots.length; i++) {
      if (grillSlots[i].meat != null) {
        existingMeat[i] = grillSlots[i].meat!;
      }
    }
    
    // Reinitialize with new slot count
    _initializeGrill();
    
    // Restore meat to their original slots
    for (final entry in existingMeat.entries) {
      final slotIndex = entry.key;
      final meat = entry.value;
      if (slotIndex < grillSlots.length) {
        grillSlots[slotIndex].placeMeat(meat);
      }
    }
  }

  int get levelTimeSeconds {
    final baseTime = 120 - (level - 1) * 10;
    return baseTime.clamp(60, 120);
  }

  int get slotUnlockCost {
    if (unlockedSlots < 5) return 80;
    if (unlockedSlots < 6) return 120;
    if (unlockedSlots < 7) return 240;
    if (unlockedSlots < 8) return 360;
    return 999999; // Max slots
  }

  void startLevel({int? startingLevel, int? startingCoins, int? startingSlots}) {
    // Use provided values or defaults
    level = startingLevel ?? 1;
    coins = startingCoins ?? 0;
    unlockedSlots = startingSlots ?? 4;
    
    totalOrders = 0;
    servedOrders = 0;
    goodCookOrders = 0;
    activeOrders.clear();
    _initializeGrill();
    status = GameStatus.playing;
    remainingTime = Duration(seconds: levelTimeSeconds);
    levelStartTime = DateTime.now();

    // Start level timer
    levelTimer?.cancel();
    levelTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingTime.inSeconds > 0) {
        remainingTime = Duration(seconds: remainingTime.inSeconds - 1);
      } else {
        endLevel();
      }
    });

    // Start order spawning
    _startOrderSpawning();
  }

  void _startOrderSpawning() {
    orderSpawnTimer?.cancel();
    orderSpawnTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (status != GameStatus.playing) {
        timer.cancel();
        return;
      }
      if (activeOrders.length < 4) {
        spawnOrder();
      }
    });
    // Spawn first order immediately
    spawnOrder();
  }

  void spawnOrder() {
    if (activeOrders.length >= 4) return;

    final meatTypes = MeatType.values;
    final sauceTypes = SauceType.values;

    final order = Order(
      meatType: meatTypes[_random.nextInt(meatTypes.length)],
      sauceType: sauceTypes[_random.nextInt(sauceTypes.length)],
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
    );

    activeOrders.add(order);
    totalOrders++;
  }

  void updateCookingMeats() {
    for (final slot in grillSlots) {
      if (slot.meat != null) {
        slot.meat!.updateCookingStatus();
      }
    }
  }

  void flipMeat(int slotIndex) {
    if (slotIndex >= 0 && slotIndex < grillSlots.length) {
      grillSlots[slotIndex].meat?.flip();
    }
  }

  bool placeMeatOnGrill(MeatState meat, int slotIndex) {
    if (slotIndex < 0 || slotIndex >= grillSlots.length) return false;
    if (!grillSlots[slotIndex].isEmpty) return false;
    // Sauced meat cannot be placed on the grill
    if (meat.status == MeatStatus.sauced) return false;

    grillSlots[slotIndex].placeMeat(meat);
    return true;
  }

  MeatState? removeMeatFromGrill(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= grillSlots.length) return null;
    return grillSlots[slotIndex].removeMeat();
  }

  void serveOrder(Order order, MeatState meat, bool isGoodCook, int coinsEarned) {
    // Award coins
    coins += coinsEarned;
    
    // Track statistics
    if (order.matches(meat.type, meat.sauce ?? SauceType.bbq)) {
      servedOrders++;
      if (isGoodCook && coinsEarned > 0) {
        goodCookOrders++;
      }
    }
    
    // Remove order from active list
    activeOrders.remove(order);
  }
  
  /// Remove an expired order without serving it
  void removeExpiredOrder(Order order) {
    activeOrders.remove(order);
    // No coins awarded, no statistics updated for expired orders
  }

  void discardMeat() {
    coins = (coins - 1).clamp(0, 999999);
  }

  bool unlockGrillSlot() {
    if (unlockedSlots >= 8) return false;
    if (coins < slotUnlockCost) return false;

    coins -= slotUnlockCost;
    unlockedSlots++;
    _initializeGrill();
    return true;
  }

  void endLevel() {
    levelTimer?.cancel();
    orderSpawnTimer?.cancel();
    status = GameStatus.levelComplete;
  }

  int getStarRating() {
    if (totalOrders == 0) return 0;
    final servedPercentage = servedOrders / totalOrders;
    final goodCookPercentage = goodCookOrders / totalOrders;

    if (servedPercentage < 0.6) return 0; // Failure
    if (goodCookPercentage >= 0.9) return 3;
    if (goodCookPercentage >= 0.6) return 2;
    return 1;
  }

  void nextLevel() {
    level++;
    totalOrders = 0;
    servedOrders = 0;
    goodCookOrders = 0;
    activeOrders.clear();
    for (final slot in grillSlots) {
      slot.removeMeat();
    }
    status = GameStatus.playing;
    remainingTime = Duration(seconds: levelTimeSeconds);
    levelStartTime = DateTime.now();

    levelTimer?.cancel();
    levelTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingTime.inSeconds > 0) {
        remainingTime = Duration(seconds: remainingTime.inSeconds - 1);
      } else {
        endLevel();
      }
    });

    _startOrderSpawning();
  }

  void dispose() {
    levelTimer?.cancel();
    orderSpawnTimer?.cancel();
  }
}

