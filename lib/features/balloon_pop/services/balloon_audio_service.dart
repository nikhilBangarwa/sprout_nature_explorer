import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Loads and plays Balloon Pop Adventure sound effects.
///
/// Uses [AssetSource] with [PlayerMode.mediaPlayer] because Android's
/// low-latency mode does not reliably play bundled assets.
class BalloonAudioService {
  BalloonAudioService();

  static const String popBundlePath = 'assets/audio/pop.mp3';
  static const String celebrationBundlePath = 'assets/audio/celebration.mp3';
  static const String popSourcePath = 'audio/pop.mp3';
  static const String celebrationSourcePath = 'audio/celebration.mp3';

  static const int _popPlayerPoolSize = 4;

  final List<AudioPlayer> _popPlayers = [];
  final AudioPlayer _celebrationPlayer = AudioPlayer(
    playerId: 'celebration-sfx',
  );

  int _nextPopPlayerIndex = 0;
  bool _initialized = false;
  bool _popReady = false;
  bool _celebrationReady = false;

  bool get isPopReady => _popReady;
  bool get isCelebrationReady => _celebrationReady;
  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) {
      debugPrint('Audio: BalloonAudioService already initialized.');
      return;
    }

    debugPrint('Audio: initializing Balloon Pop Adventure sound effects.');

    try {
      _popReady = await _verifyAsset(
        bundlePath: popBundlePath,
        soundLabel: 'pop',
        required: true,
      );
      _celebrationReady = await _verifyAsset(
        bundlePath: celebrationBundlePath,
        soundLabel: 'celebration',
        required: false,
      );

      for (var index = 0; index < _popPlayerPoolSize; index++) {
        final player = AudioPlayer(playerId: 'pop-sfx-$index');
        await _configurePlayer(player);
        if (_popReady) {
          await player.setSource(AssetSource(popSourcePath));
          debugPrint('Audio: preloaded pop player $index from $popSourcePath.');
        }
        _popPlayers.add(player);
      }

      await _configurePlayer(_celebrationPlayer);
      if (_celebrationReady) {
        await _celebrationPlayer.setSource(
          AssetSource(celebrationSourcePath),
        );
        debugPrint(
          'Audio: preloaded celebration player from $celebrationSourcePath.',
        );
      }

      _initialized = true;
      debugPrint(
        'Audio: initialization complete. popReady=$_popReady, '
        'celebrationReady=$_celebrationReady.',
      );
    } catch (error, stackTrace) {
      debugPrint('Audio ERROR: initialization failed: $error');
      debugPrint('$stackTrace');
    }
  }

  Future<void> _configurePlayer(AudioPlayer player) async {
    await player.setPlayerMode(PlayerMode.mediaPlayer);
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setVolume(1.0);
  }

  Future<bool> _verifyAsset({
    required String bundlePath,
    required String soundLabel,
    required bool required,
  }) async {
    try {
      final data = await rootBundle.load(bundlePath);
      final bytes = data.buffer.asUint8List();
      debugPrint(
        'Audio: loaded $soundLabel asset from $bundlePath (${bytes.length} bytes).',
      );
      return true;
    } catch (error, stackTrace) {
      final severity = required ? 'ERROR' : 'WARN';
      debugPrint(
        'Audio $severity: could not load $soundLabel asset at $bundlePath. '
        'Make sure the file exists and pubspec.yaml includes assets/audio/.',
      );
      debugPrint('Audio details: $error');
      debugPrint('$stackTrace');
      return false;
    }
  }

  Future<void> playPop() async {
    if (!_popReady || _popPlayers.isEmpty) {
      debugPrint(
        'Audio ERROR: pop sound is unavailable. Missing or failed asset: $popBundlePath',
      );
      return;
    }

    final player = _popPlayers[_nextPopPlayerIndex];
    _nextPopPlayerIndex = (_nextPopPlayerIndex + 1) % _popPlayers.length;

    try {
      await player.stop();
      await player.play(
        AssetSource(popSourcePath),
        volume: 1.0,
        mode: PlayerMode.mediaPlayer,
      );
      debugPrint('Audio: played pop sound from $popBundlePath.');
    } catch (error, stackTrace) {
      debugPrint('Audio ERROR: failed to play pop sound from $popBundlePath.');
      debugPrint('Audio details: $error');
      debugPrint('$stackTrace');
    }
  }

  Future<void> playCelebration() async {
    if (!_celebrationReady) {
      debugPrint(
        'Audio WARN: celebration sound is unavailable. Missing or failed asset: '
        '$celebrationBundlePath',
      );
      return;
    }

    try {
      await _celebrationPlayer.stop();
      await _celebrationPlayer.play(
        AssetSource(celebrationSourcePath),
        volume: 1.0,
        mode: PlayerMode.mediaPlayer,
      );
      debugPrint('Audio: played celebration sound from $celebrationBundlePath.');
    } catch (error, stackTrace) {
      debugPrint(
        'Audio ERROR: failed to play celebration sound from $celebrationBundlePath.',
      );
      debugPrint('Audio details: $error');
      debugPrint('$stackTrace');
    }
  }

  Future<void> dispose() async {
    for (final player in _popPlayers) {
      await player.dispose();
    }
    _popPlayers.clear();
    await _celebrationPlayer.dispose();
    _initialized = false;
    debugPrint('Audio: BalloonAudioService disposed.');
  }
}
