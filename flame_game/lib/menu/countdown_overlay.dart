import 'package:flutter/material.dart';
import 'dart:async';
import '../models/game_difficulty.dart';
import '../models/level_progress.dart';
import '../main.dart';

class CountdownOverlay extends StatefulWidget {
  final GameDifficulty difficulty;
  final int levelNumber;
  final LevelProgress levelProgress;

  const CountdownOverlay({
    super.key,
    required this.difficulty,
    required this.levelNumber,
    required this.levelProgress,
  });

  @override
  State<CountdownOverlay> createState() => _CountdownOverlayState();
}

class _CountdownOverlayState extends State<CountdownOverlay>
    with SingleTickerProviderStateMixin {
  int _countdownNumber = 3;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.5).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

    _startCountdown();
  }

  void _startCountdown() {
    _animationController.forward();
    
    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_countdownNumber > 1) {
        setState(() {
          _countdownNumber--;
        });
        _animationController.reset();
        _animationController.forward();
      } else if (_countdownNumber == 1) {
        setState(() {
          _countdownNumber = 0;
        });
        _animationController.reset();
        _animationController.forward();
        
        // Wait a bit before starting the game
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            _startGame();
          }
        });
        timer.cancel();
      }
    });
  }

  void _startGame() {
    // Navigate to game screen
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => GameScreen(
          difficulty: widget.difficulty,
          levelNumber: widget.levelNumber,
          levelProgress: widget.levelProgress,
        ),
      ),
      (route) => false, // Remove all previous routes
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black87,
      insetPadding: EdgeInsets.zero,
      child: SizedBox.expand(
        child: Center(
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Text(
                    _countdownNumber == 0 ? 'GO!' : '$_countdownNumber',
                    style: TextStyle(
                      fontSize: 120,
                      fontWeight: FontWeight.bold,
                      color: _countdownNumber == 0 ? Colors.green : Colors.white,
                      shadows: const [
                        Shadow(
                          offset: Offset(4, 4),
                          blurRadius: 15,
                          color: Colors.black87,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

