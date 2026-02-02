import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'game/beach_bbq_game.dart';
import 'ui/game_ui_overlay.dart';
import 'menu/main_menu_screen.dart';
import 'models/game_settings.dart';
import 'models/level_progress.dart';
import 'models/game_difficulty.dart';

void main() {
  // CRITICAL: Prevent Flutter's error reporting from crashing on Windows path URI format issues
  // This is a workaround for Flame engine on Windows where file paths cause FormatException
  
  // Override the error presentation to prevent crash on FormatException
  FlutterError.onError = (FlutterErrorDetails details) {
    // Check if it's the problematic FormatException from URI parsing
    if (details.exception is FormatException) {
      final formatError = details.exception as FormatException;
      if (formatError.toString().contains('Unsupported URI form') || 
          formatError.toString().contains('rectangle_component.dart')) {
        // This is the Windows path URI error - ignore it completely
        // Don't even try to present it as it will cause another exception
        if (kDebugMode) {
          print('Suppressed FormatException (Windows path URI issue): ${formatError.message}');
        }
        return; // Don't process this error further
      }
    }
    
    // For all other errors, present them normally but don't crash
    try {
      FlutterError.presentError(details);
      if (kDebugMode) {
        print('Flutter Error caught: ${details.exception}');
      }
    } catch (e) {
      // If presenting the error itself fails, just log and continue
      if (kDebugMode) {
        print('Error while presenting error: $e');
      }
    }
  };
  
  // Catch async errors with aggressive filtering
  runZonedGuarded(() {
    runApp(const MyApp());
  }, (error, stack) {
    // Filter out FormatException related to URI parsing
    if (error is FormatException) {
      if (error.toString().contains('Unsupported URI form') || 
          error.toString().contains('rectangle_component.dart')) {
        if (kDebugMode) {
          print('Suppressed async FormatException (Windows path URI issue)');
        }
        return; // Don't process this error
      }
    }
    
    if (kDebugMode) {
      print('Async error caught: $error');
    }
    // Don't crash the app, just log the error
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late LevelProgress levelProgress;
  late GameSettings settings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    levelProgress = LevelProgress();
    settings = GameSettings();
    
    // Load saved progress
    await levelProgress.load();
    
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BBQ Master',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        useMaterial3: true,
      ),
      home: _isLoading
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            )
          : MainMenuScreen(
              settings: settings,
              levelProgress: levelProgress,
            ),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GameScreen extends StatefulWidget {
  final GameDifficulty difficulty;
  final int levelNumber;
  final LevelProgress levelProgress;
  
  const GameScreen({
    super.key,
    required this.difficulty,
    required this.levelNumber,
    required this.levelProgress,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final BeachBBQGame game;

  @override
  void initState() {
    super.initState();
    game = BeachBBQGame(
      startingLevel: widget.levelNumber,
      startingCoins: widget.levelProgress.totalCoins,
      startingSlots: widget.levelProgress.unlockedSlots,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameUIOverlay(
        game: game,
        difficulty: widget.difficulty,
        levelNumber: widget.levelNumber,
        levelProgress: widget.levelProgress,
      ),
    );
  }

  @override
  void dispose() {
    game.removeFromParent();
    super.dispose();
  }
}
