import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  late AudioPlayer _audioPlayer;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isMuted = false;
  double _volume = 0.3; // 30% volume by default

  // Getters
  bool get isPlaying => _isPlaying;
  bool get isMuted => _isMuted;
  double get volume => _volume;
  bool get isInitialized => _isInitialized;

  /// Initialize the audio service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _audioPlayer = AudioPlayer();
      
      // Set up listeners
      _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
        _isPlaying = state == PlayerState.playing;
        if (kDebugMode) {
          print('🎵 Audio state changed: $state');
        }
      });

      _audioPlayer.onPlayerComplete.listen((event) {
        if (kDebugMode) {
          print('🎵 Audio completed, looping...');
        }
        // Auto-restart for loop
        playBackgroundMusic();
      });

      _isInitialized = true;
      if (kDebugMode) {
        print('🎵 Audio service initialized');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error initializing audio service: $e');
      }
    }
  }

  /// Play background music
  Future<void> playBackgroundMusic() async {
    if (!_isInitialized) await initialize();

    try {
      if (_isMuted) return;

      await _audioPlayer.setVolume(_volume);
      await _audioPlayer.setReleaseMode(ReleaseMode.loop); // Loop the music
      
      // Play from assets
      await _audioPlayer.play(AssetSource('audio/pokemon_music.mp3'));
      
      _isPlaying = true;
      if (kDebugMode) {
        print('🎵 Background music started');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error playing background music: $e');
      }
    }
  }

  /// Pause background music
  Future<void> pauseBackgroundMusic() async {
    if (!_isInitialized) return;

    try {
      await _audioPlayer.pause();
      _isPlaying = false;
      if (kDebugMode) {
        print('🎵 Background music paused');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error pausing background music: $e');
      }
    }
  }

  /// Resume background music
  Future<void> resumeBackgroundMusic() async {
    if (!_isInitialized) return;

    try {
      if (!_isMuted) {
        await _audioPlayer.resume();
        _isPlaying = true;
        if (kDebugMode) {
          print('🎵 Background music resumed');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error resuming background music: $e');
      }
    }
  }

  /// Stop background music
  Future<void> stopBackgroundMusic() async {
    if (!_isInitialized) return;

    try {
      await _audioPlayer.stop();
      _isPlaying = false;
      if (kDebugMode) {
        print('🎵 Background music stopped');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error stopping background music: $e');
      }
    }
  }

  /// Toggle mute/unmute
  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    
    if (_isMuted) {
      await pauseBackgroundMusic();
    } else {
      await resumeBackgroundMusic();
    }
    
    if (kDebugMode) {
      print('🎵 Audio ${_isMuted ? 'muted' : 'unmuted'}');
    }
  }

  /// Set volume (0.0 to 1.0)
  Future<void> setVolume(double volume) async {
    if (!_isInitialized) return;

    try {
      _volume = volume.clamp(0.0, 1.0);
      await _audioPlayer.setVolume(_volume);
      
      if (kDebugMode) {
        print('🎵 Volume set to: ${(_volume * 100).toInt()}%');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error setting volume: $e');
      }
    }
  }

  /// Play sound effect
  Future<void> playSoundEffect(String soundPath) async {
    try {
      final sfxPlayer = AudioPlayer();
      await sfxPlayer.setVolume(_volume * 0.7); // Sound effects slightly quieter
      await sfxPlayer.play(AssetSource(soundPath));
      
      // Dispose after playing
      sfxPlayer.onPlayerComplete.listen((event) {
        sfxPlayer.dispose();
      });
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error playing sound effect: $e');
      }
    }
  }

  /// Dispose resources
  Future<void> dispose() async {
    if (!_isInitialized) return;

    try {
      await _audioPlayer.stop();
      await _audioPlayer.dispose();
      _isInitialized = false;
      if (kDebugMode) {
        print('🎵 Audio service disposed');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error disposing audio service: $e');
      }
    }
  }
}