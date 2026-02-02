import 'dart:async';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game/beach_bbq_game.dart';
import '../game/game_state.dart';
import '../menu/level_selection_screen.dart';
import '../models/game_difficulty.dart';
import '../models/level_progress.dart';

class GameUIOverlay extends StatelessWidget {
  final BeachBBQGame game;
  final GameDifficulty difficulty;
  final int levelNumber;
  final LevelProgress levelProgress;

  const GameUIOverlay({
    super.key,
    required this.game,
    required this.difficulty,
    required this.levelNumber,
    required this.levelProgress,
  });

  @override
  Widget build(BuildContext context) {
    return GameWidget<BeachBBQGame>.controlled(
      gameFactory: () => game,
      overlayBuilderMap: {
        'gameUI': (context, game) => _GameUI(
          game: game,
          difficulty: difficulty,
          levelProgress: levelProgress,
        ),
        'levelComplete': (context, game) => _LevelCompleteOverlay(
          game: game,
          difficulty: difficulty,
          levelNumber: levelNumber,
          levelProgress: levelProgress,
        ),
      },
    );
  }
}

class _GameUI extends StatefulWidget {
  final BeachBBQGame game;
  final GameDifficulty difficulty;
  final LevelProgress levelProgress;

  const _GameUI({
    required this.game,
    required this.difficulty,
    required this.levelProgress,
  });

  @override
  State<_GameUI> createState() => _GameUIState();
}

class _GameUIState extends State<_GameUI> {
  Timer? _uiUpdateTimer;

  @override
  void initState() {
    super.initState();
    // Update UI every 100ms to keep the timer display smooth
    _uiUpdateTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (mounted && widget.game.gameState.status == GameStatus.playing) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _uiUpdateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.game.gameState.status != GameStatus.playing) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: Column(
        children: [
          Container(
        padding: const EdgeInsets.all(8),
        color: Colors.brown.shade700.withOpacity(0.8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back button
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                _showExitDialog(context);
              },
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Level ${widget.game.gameState.level}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Time: ${widget.game.gameState.remainingTime.inSeconds}s',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Coins: ${widget.game.gameState.coins}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.game.gameState.unlockedSlots < 8)
                  TextButton(
                    onPressed: widget.game.gameState.coins >=
                            widget.levelProgress.getSlotUnlockCost()
                        ? () {
                            setState(() {
                              final cost = widget.levelProgress.getSlotUnlockCost();
                              
                              // Deduct from game state coins (visual feedback)
                              widget.game.gameState.coins -= cost;
                              
                              // Update slot count in levelProgress (saved immediately)
                              // Don't deduct coins here - will be reconciled at level end
                              widget.levelProgress.unlockSlotWithoutSpending();
                              
                              // Update game state to match levelProgress
                              widget.game.gameState.unlockedSlots = widget.levelProgress.unlockedSlots;
                              
                              // Reinitialize game state grill slots list
                              widget.game.gameState.reinitializeGrill();
                              
                              // Recreate the visual grill area with the new unlocked slots
                              widget.game.recreateGrillArea();
                            });
                          }
                        : null,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                    ),
                    child: Text(
                      'Unlock Slot (${widget.levelProgress.getSlotUnlockCost()})',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.brown.shade700.withOpacity(0.8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'Served: ${widget.game.gameState.servedOrders}/${widget.game.gameState.totalOrders}',
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  'Good Cooks: ${widget.game.gameState.goodCookOrders}',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit to Level Selection?'),
        content: const Text('Your progress in this level will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => LevelSelectionScreen(
                    difficulty: widget.difficulty,
                    levelProgress: widget.levelProgress,
                  ),
                ),
                (route) => false,
              );
            },
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }
}

class _LevelCompleteOverlay extends StatelessWidget {
  final BeachBBQGame game;
  final GameDifficulty difficulty;
  final int levelNumber;
  final LevelProgress levelProgress;

  const _LevelCompleteOverlay({
    required this.game,
    required this.difficulty,
    required this.levelNumber,
    required this.levelProgress,
  });

  @override
  Widget build(BuildContext context) {
    if (game.gameState.status != GameStatus.levelComplete) {
      return const SizedBox.shrink();
    }

    final stars = game.gameState.getStarRating();
    final isFailure = stars == 0;
    
    // Reconcile coins at level end (accounts for earned and spent coins)
    final currentCoins = game.gameState.coins;
    final startingCoins = game.startingCoins;
    final netCoins = currentCoins - startingCoins; // Can be positive or negative
    
    // Update total coins (add net change, which may be negative if player spent more than earned)
    if (netCoins != 0) {
      if (netCoins > 0) {
        levelProgress.addCoins(netCoins);
      } else {
        // Player spent more than they earned (e.g., unlocked slots)
        // We need to deduct from total
        levelProgress.spendCoins(-netCoins);
      }
    }
    
    // If player passed the level, unlock the next level
    if (!isFailure && levelNumber < levelProgress.totalLevels) {
      final nextLevel = levelNumber + 1;
      if (!levelProgress.isLevelUnlocked(difficulty, nextLevel)) {
        levelProgress.unlockNextLevel(difficulty);
      }
    }

    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isFailure ? 'Level Failed!' : 'Level Complete!',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  return Icon(
                    index < stars ? Icons.star : Icons.star_border,
                    size: 48,
                    color: index < stars ? Colors.amber : Colors.grey,
                  );
                }),
              ),
              const SizedBox(height: 16),
              Text(
                'Coins Earned: ${game.gameState.coins}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!isFailure && levelNumber < levelProgress.totalLevels) ...[
                    ElevatedButton(
                      onPressed: () {
                        game.nextLevel();
                        game.overlays.remove('levelComplete');
                        game.overlays.add('gameUI');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown.shade700,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Next Level'),
                    ),
                    const SizedBox(width: 10),
                  ],
                  if (isFailure) ...[
                    ElevatedButton(
                      onPressed: () {
                        game.gameState.startLevel();
                        game.overlays.remove('levelComplete');
                        game.overlays.add('gameUI');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade700,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Retry'),
                    ),
                    const SizedBox(width: 10),
                  ],
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => LevelSelectionScreen(
                            difficulty: difficulty,
                            levelProgress: levelProgress,
                          ),
                        ),
                        (route) => false,
                      );
                    },
                    child: const Text('Exit'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

