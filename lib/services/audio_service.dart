import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';

// ─────────────────────────────────────────────
// AUDIO SERVICE
// Handles all sound effects in the app.
// Sounds:
//  - correct   → short positive chime on right answer
//  - wrong     → short buzz on wrong answer
//  - levelup   → celebration on level up
//  - countdown → tick for 3-2-1 countdown
// Respects sound toggle in settings.
// All sounds are local assets — fully offline.
// ─────────────────────────────────────────────

class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();

  // Separate players per sound type
  // Prevents one sound cutting off another
  final AudioPlayer _correctPlayer = AudioPlayer();
  final AudioPlayer _wrongPlayer = AudioPlayer();
  final AudioPlayer _levelUpPlayer = AudioPlayer();
  final AudioPlayer _countdownPlayer = AudioPlayer();

  bool _isInitialized = false;
  bool _soundEnabled = true;

  // ── Asset paths ──────────────────────────────

  static const String _correctPath = 'sounds/correct.mp3';
  static const String _wrongPath = 'sounds/wrong.mp3';
  static const String _levelUpPath = 'sounds/levelup.mp3';
  static const String _countdownPath = 'sounds/countdown.mp3';

  // ─────────────────────────────────────────────
  // INITIALIZATION
  // ─────────────────────────────────────────────

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Load sound enabled setting
      _soundEnabled = StorageService.instance.soundEnabled;

      // Pre-cache all sounds for instant playback
      await AudioCache.instance.loadAll([
        _correctPath,
        _wrongPath,
        _levelUpPath,
        _countdownPath,
      ]);

      // Set low volume for game sounds
      await _correctPlayer.setVolume(0.7);
      await _wrongPlayer.setVolume(0.7);
      await _levelUpPlayer.setVolume(0.8);
      await _countdownPlayer.setVolume(0.5);

      _isInitialized = true;

      if (kDebugMode) debugPrint('AudioService: Initialized');
    } catch (e) {
      if (kDebugMode) debugPrint('AudioService: Init failed — $e');
      // Fail silently — sounds are not critical
    }
  }

  // ─────────────────────────────────────────────
  // SETTINGS SYNC
  // ─────────────────────────────────────────────

  void updateSoundSetting(bool enabled) {
    _soundEnabled = enabled;
  }

  // ─────────────────────────────────────────────
  // PLAY METHODS
  // ─────────────────────────────────────────────

  /// Play correct answer chime
  Future<void> playCorrect() async {
    if (!_soundEnabled) return;
    await _play(_correctPlayer, _correctPath);
  }

  /// Play wrong answer buzz
  Future<void> playWrong() async {
    if (!_soundEnabled) return;
    await _play(_wrongPlayer, _wrongPath);
  }

  /// Play level up celebration
  Future<void> playLevelUp() async {
    if (!_soundEnabled) return;
    await _play(_levelUpPlayer, _levelUpPath);
  }

  /// Play countdown tick (3-2-1)
  Future<void> playCountdownTick() async {
    if (!_soundEnabled) return;
    await _play(_countdownPlayer, _countdownPath);
  }

  // ─────────────────────────────────────────────
  // CORE PLAYER
  // ─────────────────────────────────────────────

  Future<void> _play(AudioPlayer player, String assetPath) async {
    try {
      await player.stop();
      await player.play(AssetSource(assetPath));
    } catch (e) {
      if (kDebugMode) debugPrint('AudioService: Play failed — $e');
      // Fail silently — never crash for audio
    }
  }

  // ─────────────────────────────────────────────
  // DISPOSE
  // ─────────────────────────────────────────────

  Future<void> dispose() async {
    await _correctPlayer.dispose();
    await _wrongPlayer.dispose();
    await _levelUpPlayer.dispose();
    await _countdownPlayer.dispose();
  }
} 