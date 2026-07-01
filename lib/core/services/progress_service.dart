import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

/// Manages and persists game progress, stars, and badges.
class ProgressService extends ChangeNotifier {
  ProgressService._internal() {
    unawaited(loadProgress());
  }

  static final ProgressService instance = ProgressService._internal();

  int _totalStars = 0;
  int _balloonPopHighScore = 0;
  int _natureHuntHighScore = 0;
  bool _balloonPopCompleted = false;
  bool _natureHuntCompleted = false;
  List<String> _unlockedBadges = [];

  int get totalStars => _totalStars;
  int get balloonPopHighScore => _balloonPopHighScore;
  int get natureHuntHighScore => _natureHuntHighScore;
  bool get balloonPopCompleted => _balloonPopCompleted;
  bool get natureHuntCompleted => _natureHuntCompleted;
  List<String> get unlockedBadges => List.unmodifiable(_unlockedBadges);

  /// Path to progress storage file.
  File get _file {
    final tempDir = Directory.systemTemp.path;
    return File('$tempDir/sprout_nature_progress_v2.json');
  }

  /// Adds a star to the total bank and evaluates badges.
  void addStars(int amount) {
    if (amount <= 0) return;
    _totalStars += amount;
    
    // Unlock plant finder badge if not already unlocked
    if (!_unlockedBadges.contains('plant_finder')) {
      _unlockedBadges.add('plant_finder');
    }
    
    _checkMasterExplorerBadge();
    notifyListeners();
    unawaited(saveProgress());
  }

  /// Registers balloon pop activity score.
  void registerBalloonPopScore(int score) {
    if (score > _balloonPopHighScore) {
      _balloonPopHighScore = score;
    }
    if (score >= 10 && !_balloonPopCompleted) {
      _balloonPopCompleted = true;
      if (!_unlockedBadges.contains('balloon_champion')) {
        _unlockedBadges.add('balloon_champion');
      }
    }
    _checkMasterExplorerBadge();
    notifyListeners();
    unawaited(saveProgress());
  }

  /// Registers nature hunt activity score.
  void registerNatureHuntScore(int score) {
    if (score > _natureHuntHighScore) {
      _natureHuntHighScore = score;
    }
    if (score >= 5 && !_natureHuntCompleted) {
      _natureHuntCompleted = true;
      if (!_unlockedBadges.contains('flower_expert')) {
        _unlockedBadges.add('flower_expert');
      }
    }
    _checkMasterExplorerBadge();
    notifyListeners();
    unawaited(saveProgress());
  }

  void _checkMasterExplorerBadge() {
    if (_balloonPopCompleted &&
        _natureHuntCompleted &&
        !_unlockedBadges.contains('nature_master')) {
      _unlockedBadges.add('nature_master');
    }
  }

  /// Reset all progress for testing/replayability.
  Future<void> resetAllProgress() async {
    _totalStars = 0;
    _balloonPopHighScore = 0;
    _natureHuntHighScore = 0;
    _balloonPopCompleted = false;
    _natureHuntCompleted = false;
    _unlockedBadges.clear();
    notifyListeners();
    await saveProgress();
  }

  /// Save data to local JSON file.
  Future<void> saveProgress() async {
    try {
      final data = {
        'totalStars': _totalStars,
        'balloonPopHighScore': _balloonPopHighScore,
        'natureHuntHighScore': _natureHuntHighScore,
        'balloonPopCompleted': _balloonPopCompleted,
        'natureHuntCompleted': _natureHuntCompleted,
        'unlockedBadges': _unlockedBadges,
      };
      await _file.writeAsString(jsonEncode(data));
      debugPrint('Progress Saved: $data to ${_file.path}');
    } catch (e) {
      debugPrint('Progress Save Error: $e');
    }
  }

  /// Load data from local JSON file.
  Future<void> loadProgress() async {
    try {
      if (await _file.exists()) {
        final content = await _file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;
        
        _totalStars = data['totalStars'] ?? 0;
        _balloonPopHighScore = data['balloonPopHighScore'] ?? 0;
        _natureHuntHighScore = data['natureHuntHighScore'] ?? 0;
        _balloonPopCompleted = data['balloonPopCompleted'] ?? false;
        _natureHuntCompleted = data['natureHuntCompleted'] ?? false;
        
        final badges = data['unlockedBadges'] as List<dynamic>?;
        _unlockedBadges = badges?.map((e) => e.toString()).toList() ?? [];
        
        notifyListeners();
        debugPrint('Progress Loaded successfully: $data');
      }
    } catch (e) {
      debugPrint('Progress Load Error: $e');
    }
  }
}
