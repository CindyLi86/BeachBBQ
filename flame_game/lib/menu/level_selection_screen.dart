import 'package:flutter/material.dart';
import '../models/game_difficulty.dart';
import '../models/level_progress.dart';
import 'countdown_overlay.dart';

class LevelSelectionScreen extends StatelessWidget {
  final GameDifficulty difficulty;
  final LevelProgress levelProgress;

  const LevelSelectionScreen({
    super.key,
    required this.difficulty,
    required this.levelProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade300,
              Colors.blue.shade600,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Select Level',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Difficulty: ${difficulty.displayName}',
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Level Grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 1.2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                    ),
                    itemCount: levelProgress.totalLevels,
                    itemBuilder: (context, index) {
                      final levelNumber = index + 1;
                      final isUnlocked = levelProgress.isLevelUnlocked(difficulty, levelNumber);
                      
                      return _LevelCard(
                        levelNumber: levelNumber,
                        isUnlocked: isUnlocked,
                        onPressed: isUnlocked
                            ? () => _startLevel(context, levelNumber)
                            : null,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startLevel(BuildContext context, int levelNumber) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CountdownOverlay(
        difficulty: difficulty,
        levelNumber: levelNumber,
        levelProgress: levelProgress,
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final int levelNumber;
  final bool isUnlocked;
  final VoidCallback? onPressed;

  const _LevelCard({
    required this.levelNumber,
    required this.isUnlocked,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          decoration: BoxDecoration(
            color: isUnlocked ? Colors.white : Colors.grey.shade400,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isUnlocked ? Colors.yellow.shade700 : Colors.grey.shade600,
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isUnlocked)
                Text(
                  'Level',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                  ),
                ),
              const SizedBox(height: 5),
              isUnlocked
                  ? Text(
                      '$levelNumber',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.brown.shade800,
                      ),
                    )
                  : Icon(
                      Icons.lock,
                      size: 40,
                      color: Colors.grey.shade600,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

