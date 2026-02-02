import 'package:shared_preferences/shared_preferences.dart';
import 'game_difficulty.dart';

class LevelProgress {
  final int totalLevels = 10; // Total available levels per difficulty
  
  // Track unlocked levels for each difficulty
  Map<GameDifficulty, int> _unlockedLevels = {
    GameDifficulty.easy: 1,
    GameDifficulty.medium: 1,
    GameDifficulty.hard: 1,
  };
  
  // Track global player resources (shared across all difficulties)
  int _totalCoins = 0;
  int _unlockedSlots = 4; // Start with 4 unlocked slots
  
  // Keys for shared preferences
  static const String _keyEasyProgress = 'level_progress_easy';
  static const String _keyMediumProgress = 'level_progress_medium';
  static const String _keyHardProgress = 'level_progress_hard';
  static const String _keyTotalCoins = 'total_coins';
  static const String _keyUnlockedSlots = 'unlocked_slots';
  
  /// Get the total coins the player has accumulated
  int get totalCoins => _totalCoins;
  
  /// Get the number of unlocked grill slots
  int get unlockedSlots => _unlockedSlots;
  
  /// Add coins to the player's total
  void addCoins(int amount) {
    _totalCoins += amount;
    save(); // Auto-save when coins change
  }
  
  /// Spend coins (returns true if successful, false if not enough coins)
  bool spendCoins(int amount) {
    if (_totalCoins >= amount) {
      _totalCoins -= amount;
      save(); // Auto-save when coins change
      return true;
    }
    return false;
  }
  
  /// Get the cost to unlock the next grill slot
  int getSlotUnlockCost() {
    if (_unlockedSlots < 5) return 80;
    if (_unlockedSlots < 6) return 120;
    if (_unlockedSlots < 7) return 240;
    if (_unlockedSlots < 8) return 360;
    return 999999; // Max slots reached
  }
  
  /// Unlock a grill slot without spending coins (coins will be reconciled at level end)
  /// Returns true if successful
  bool unlockSlotWithoutSpending() {
    if (_unlockedSlots >= 8) return false; // Max slots
    _unlockedSlots++;
    save(); // Auto-save when slots change
    return true;
  }
  
  /// Unlock a grill slot and spend coins immediately (returns true if successful)
  bool unlockSlot() {
    if (_unlockedSlots >= 8) return false; // Max slots
    
    final cost = getSlotUnlockCost();
    if (spendCoins(cost)) {
      _unlockedSlots++;
      save(); // Auto-save when slots change
      return true;
    }
    return false;
  }
  
  /// Get the highest unlocked level for a specific difficulty
  int getUnlockedLevel(GameDifficulty difficulty) {
    return _unlockedLevels[difficulty] ?? 1;
  }
  
  /// Check if a level is unlocked for a specific difficulty
  bool isLevelUnlocked(GameDifficulty difficulty, int level) {
    return level <= getUnlockedLevel(difficulty);
  }
  
  /// Unlock the next level for a specific difficulty
  void unlockNextLevel(GameDifficulty difficulty) {
    final currentUnlocked = _unlockedLevels[difficulty] ?? 1;
    if (currentUnlocked < totalLevels) {
      _unlockedLevels[difficulty] = currentUnlocked + 1;
      save(); // Automatically save after unlocking
    }
  }
  
  /// Save progress to persistent storage
  Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyEasyProgress, _unlockedLevels[GameDifficulty.easy] ?? 1);
      await prefs.setInt(_keyMediumProgress, _unlockedLevels[GameDifficulty.medium] ?? 1);
      await prefs.setInt(_keyHardProgress, _unlockedLevels[GameDifficulty.hard] ?? 1);
      await prefs.setInt(_keyTotalCoins, _totalCoins);
      await prefs.setInt(_keyUnlockedSlots, _unlockedSlots);
    } catch (e) {
      print('Error saving level progress: $e');
    }
  }
  
  /// Load progress from persistent storage
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _unlockedLevels[GameDifficulty.easy] = prefs.getInt(_keyEasyProgress) ?? 1;
      _unlockedLevels[GameDifficulty.medium] = prefs.getInt(_keyMediumProgress) ?? 1;
      _unlockedLevels[GameDifficulty.hard] = prefs.getInt(_keyHardProgress) ?? 1;
      _totalCoins = prefs.getInt(_keyTotalCoins) ?? 0;
      _unlockedSlots = prefs.getInt(_keyUnlockedSlots) ?? 4;
    } catch (e) {
      print('Error loading level progress: $e');
      // Keep default values if loading fails
    }
  }
  
  /// Reset progress for a specific difficulty (useful for testing or reset feature)
  Future<void> resetDifficulty(GameDifficulty difficulty) async {
    _unlockedLevels[difficulty] = 1;
    await save();
  }
  
  /// Reset all progress (useful for testing or reset feature)
  Future<void> resetAll() async {
    _unlockedLevels = {
      GameDifficulty.easy: 1,
      GameDifficulty.medium: 1,
      GameDifficulty.hard: 1,
    };
    _totalCoins = 0;
    _unlockedSlots = 4;
    await save();
  }
}
