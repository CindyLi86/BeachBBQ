import 'package:flutter/material.dart';
import '../models/game_difficulty.dart';
import '../models/level_progress.dart';
import 'level_selection_screen.dart';

class DifficultySelectionOverlay extends StatelessWidget {
  final LevelProgress levelProgress;
  
  const DifficultySelectionOverlay({
    super.key,
    required this.levelProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.brown.shade800.withOpacity(0.95),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Text(
                    'Select Difficulty',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 48), // Balance for back button
              ],
            ),
            const SizedBox(height: 30),
            // Difficulty Buttons
            _DifficultyButton(
              difficulty: GameDifficulty.easy,
              icon: Icons.sentiment_satisfied,
              color: Colors.green,
              isLocked: false,
              onPressed: () {
                _selectDifficulty(context, GameDifficulty.easy);
              },
            ),
            const SizedBox(height: 20),
            _DifficultyButton(
              difficulty: GameDifficulty.medium,
              icon: Icons.sentiment_neutral,
              color: Colors.orange,
              isLocked: true,
              onPressed: null,
            ),
            const SizedBox(height: 20),
            _DifficultyButton(
              difficulty: GameDifficulty.hard,
              icon: Icons.sentiment_dissatisfied,
              color: Colors.red,
              isLocked: true,
              onPressed: null,
            ),
          ],
        ),
      ),
    );
  }

  void _selectDifficulty(BuildContext context, GameDifficulty difficulty) {
    Navigator.pop(context); // Close difficulty selection
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LevelSelectionScreen(
          difficulty: difficulty,
          levelProgress: levelProgress,
        ),
      ),
    );
  }
}

class _DifficultyButton extends StatelessWidget {
  final GameDifficulty difficulty;
  final IconData icon;
  final Color color;
  final bool isLocked;
  final VoidCallback? onPressed;

  const _DifficultyButton({
    required this.difficulty,
    required this.icon,
    required this.color,
    required this.isLocked,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 80,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isLocked ? Colors.grey.shade400 : color,
          foregroundColor: isLocked ? Colors.grey.shade700 : Colors.white,
          elevation: isLocked ? 2 : 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLocked) ...[
              const Icon(Icons.lock, size: 40),
              const SizedBox(width: 20),
            ] else ...[
              Icon(icon, size: 40),
              const SizedBox(width: 20),
            ],
            Text(
              difficulty.displayName,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (isLocked) ...[
              const SizedBox(width: 10),
              Text(
                '(Locked)',
                style: TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

