import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Manages all sound effects in the game with random playback from inventory
class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  final Random _random = Random();
  bool _isInitialized = false;
  bool _audioEnabled = true; // Track if audio is working
  
  // Use separate audio players for better control
  final List<AudioPlayer> _playerPool = [];

  // SFX inventories for each trigger event
  final List<String> _grillSizzleSounds = [
    'SFX/grill/Grill_Sizzle_1769046485232.wav',
    'SFX/grill/Grill_Sizzle_1769050958422.wav',
    'SFX/grill/Grill_Sizzle_1769050962926.wav',
    'SFX/grill/Grill_Sizzle_1769050967775.wav',
    'SFX/grill/Grill_Sizzle_1769050976962.wav',
  ];

  final List<String> _saucePourSounds = [
    'SFX/sauce/Sauce_Dippping_1769046091760.wav',
    'SFX/sauce/Sauce_Dippping_1769050742719.wav',
    'SFX/sauce/Sauce_Dippping_1769050749365.wav',
    'SFX/sauce/Sauce_Dippping_1769050757151.wav',
    'SFX/sauce/Sauce_Dippping_1769050765728.wav',
  ];

  final List<String> _plateSettleSounds = [
    'SFX/serving/Plate_Settle_1769046172328.wav',
    'SFX/serving/Plate_Settle_1769047023178.wav',
    'SFX/serving/Plate_Settle_1769047039987.wav',
    'SFX/serving/Plate_Settle_1769047048375.wav',
    'SFX/serving/Plate_Settle_1769047057385.wav',
    'SFX/serving/Plate_Settle_1769047060716.wav',
  ];

  final List<String> _cashRegisterSounds = [
    'SFX/cashier/Cash_Register_Cha-Ching_1769046351126.wav',
  ];

  /// Initialize and preload all audio files
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // DISABLE WEB AUDIO: Audio errors on web trigger FormatException that crashes the game
      if (kIsWeb) {
        print('AudioManager: Running on web - audio disabled to prevent crashes');
        print('AudioManager: For full audio support, run: flutter run -d windows');
        _audioEnabled = false;
        _isInitialized = true;
        return;
      }
      
      // Create audio player pool for native platforms only
      for (int i = 0; i < 4; i++) {
        _playerPool.add(AudioPlayer());
      }
      
      print('AudioManager: Initialized audio system for native platform');
      _audioEnabled = true;
      _isInitialized = true;
    } catch (e) {
      print('AudioManager: Critical error during initialization - $e');
      _audioEnabled = false;
      _isInitialized = true;
    }
  }

  /// Play a random grill sizzle sound (when placing or flipping meat)
  Future<void> playGrillSizzle() async {
    if (!_isInitialized || !_audioEnabled) return;
    
    final sound = _grillSizzleSounds[_random.nextInt(_grillSizzleSounds.length)];
    await _playSound(sound, 0.7);
  }

  /// Play a random sauce pour sound (when applying sauce to meat)
  Future<void> playSaucePour() async {
    if (!_isInitialized || !_audioEnabled) return;
    
    final sound = _saucePourSounds[_random.nextInt(_saucePourSounds.length)];
    await _playSound(sound, 0.7);
  }

  /// Play a random plate settle sound (when placing meat on plate)
  Future<void> playPlateSettle() async {
    if (!_isInitialized || !_audioEnabled) return;
    
    final sound = _plateSettleSounds[_random.nextInt(_plateSettleSounds.length)];
    await _playSound(sound, 0.7);
  }

  /// Play cash register sound (when serving successfully - good or perfect)
  Future<void> playCashRegister() async {
    if (!_isInitialized || !_audioEnabled) return;
    
    final sound = _cashRegisterSounds[_random.nextInt(_cashRegisterSounds.length)];
    await _playSound(sound, 0.8);
  }
  
  /// Play order failed sound (when order expires)
  /// TODO: Add dedicated fail sound assets
  Future<void> playOrderFailed() async {
    if (!_isInitialized || !_audioEnabled) return;
    
    // For now, use a different sound or skip
    // Could add a buzzer or negative sound effect here
  }
  
  /// Internal method to play a sound using available player from pool
  Future<void> _playSound(String assetPath, double volume) async {
    if (_playerPool.isEmpty) return;
    
    try {
      // Find an available player or use the first one
      AudioPlayer? availablePlayer;
      for (final player in _playerPool) {
        if (player.state != PlayerState.playing) {
          availablePlayer = player;
          break;
        }
      }
      
      // If all busy, use first one anyway
      availablePlayer ??= _playerPool[0];
      
      await availablePlayer.stop();
      await availablePlayer.setVolume(volume);
      await availablePlayer.play(AssetSource(assetPath));
    } catch (e) {
      // Silently handle all audio errors to prevent them from propagating
      // Don't print to avoid triggering Flutter's error reporting which causes FormatException
      // Audio errors should not crash the game
      return;
    }
  }

  /// Dispose all audio resources
  void dispose() {
    for (final player in _playerPool) {
      player.dispose();
    }
    _playerPool.clear();
    _isInitialized = false;
  }
}

