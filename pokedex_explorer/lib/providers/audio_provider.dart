import 'package:flutter/material.dart';
import '../services/audio_service.dart';

class AudioProvider with ChangeNotifier {
  final AudioService _audioService = AudioService();
  bool _isEnabled = true;
  bool _isInitialized = false;

  // Getters
  bool get isPlaying => _audioService.isPlaying;
  bool get isMuted => _audioService.isMuted;
  bool get isEnabled => _isEnabled;
  bool get isInitialized => _isInitialized;
  double get volume => _audioService.volume;

  /// Initialize audio service
  Future<void> initialize() async {
    if (_isInitialized) return;

    await _audioService.initialize();
    _isInitialized = true;
    notifyListeners();

    // Auto-start music if enabled
    if (_isEnabled) {
      await startBackgroundMusic();
    }
  }

  /// Start background music
  Future<void> startBackgroundMusic() async {
    if (!_isInitialized) await initialize();
    if (!_isEnabled) return;

    await _audioService.playBackgroundMusic();
    notifyListeners();
  }

  /// Pause background music
  Future<void> pauseBackgroundMusic() async {
    await _audioService.pauseBackgroundMusic();
    notifyListeners();
  }

  /// Resume background music
  Future<void> resumeBackgroundMusic() async {
    if (!_isEnabled) return;
    
    await _audioService.resumeBackgroundMusic();
    notifyListeners();
  }

  /// Stop background music
  Future<void> stopBackgroundMusic() async {
    await _audioService.stopBackgroundMusic();
    notifyListeners();
  }

  /// Toggle music on/off
  Future<void> toggleMusic() async {
    if (!_isInitialized) await initialize();

    await _audioService.toggleMute();
    notifyListeners();
  }

  /// Toggle music enabled/disabled
  Future<void> toggleEnabled() async {
    _isEnabled = !_isEnabled;
    
    if (_isEnabled) {
      await resumeBackgroundMusic();
    } else {
      await pauseBackgroundMusic();
    }
    
    notifyListeners();
  }

  /// Set volume
  Future<void> setVolume(double volume) async {
    await _audioService.setVolume(volume);
    notifyListeners();
  }

  /// Play sound effect for UI interactions
  Future<void> playClickSound() async {
    if (!_isEnabled) return;
    // You can add click sound effects later
    // await _audioService.playSoundEffect('audio/click.mp3');
  }

  /// Play sound for favoriting Pokemon
  Future<void> playFavoriteSound() async {
    if (!_isEnabled) return;
    // You can add favorite sound effects later
    // await _audioService.playSoundEffect('audio/favorite.mp3');
  }

  /// Handle app lifecycle changes
  void onAppPaused() {
    if (isPlaying) {
      pauseBackgroundMusic();
    }
  }

  void onAppResumed() {
    if (_isEnabled && !isPlaying) {
      resumeBackgroundMusic();
    }
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}