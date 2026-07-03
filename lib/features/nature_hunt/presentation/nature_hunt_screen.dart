import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_scaffold.dart';
import '../../../core/services/progress_service.dart';
import '../../balloon_pop/services/balloon_audio_service.dart';
import '../domain/nature_label_matcher.dart';
import '../services/camera_capture_service.dart';
import '../services/nature_label_service.dart';
import 'widgets/flower_found_celebration.dart';
import 'widgets/hunt_completion_overlay.dart';
import 'widgets/hunt_progress_card.dart';
import 'widgets/nature_detection_results.dart';

/// Nature Hunt Adventure — camera-based flower finding challenge.
class NatureHuntScreen extends StatefulWidget {
  const NatureHuntScreen({super.key});

  @override
  State<NatureHuntScreen> createState() => _NatureHuntScreenState();
}

class _NatureHuntScreenState extends State<NatureHuntScreen> {
  static const int _targetFlowerCount = 5;

  final CameraCaptureService _cameraService = CameraCaptureService();
  final NatureLabelService _labelService = NatureLabelService();
  final NatureLabelMatcher _matcher = const NatureLabelMatcher();
  final BalloonAudioService _audioService = BalloonAudioService();

  bool _isLoading = true;
  bool _isAnalyzing = false;
  bool _showStarBurst = false;
  bool _challengeCompleted = false;
  String? _errorMessage;
  String? _capturedImagePath;
  NatureMatchResult? _lastMatch;
  int _flowerCount = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    try {
      final granted = await _cameraService.requestPermission();
      if (!granted) {
        setState(() {
          _errorMessage = 'Camera permission is needed to hunt for flowers.';
          _isLoading = false;
        });
        return;
      }

      await _cameraService.initialize();
      await _labelService.initialize();
      await _audioService.initialize();

      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('NatureHunt: initialization failed: $error');
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Could not start the camera. Please try again.';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    unawaited(_cameraService.dispose());
    unawaited(_labelService.dispose());
    unawaited(_audioService.dispose());
    super.dispose();
  }

  Future<void> _captureAndAnalyze() async {
    if (_isAnalyzing || _challengeCompleted) {
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
      _lastMatch = null;
      _capturedImagePath = null;
      _showStarBurst = false;
    });

    try {
      final photo = await _cameraService.capturePhoto();
      final match = await _labelService.analyzeImage(photo.path);

      if (!mounted) {
        return;
      }

      var nextFlowerCount = _flowerCount;
      var completed = _challengeCompleted;
      var showBurst = false;

      if (match.foundFlower) {
        nextFlowerCount = (_flowerCount + 1).clamp(0, _targetFlowerCount);
        completed = nextFlowerCount >= _targetFlowerCount;
        showBurst = true;
        
        // Add 1 star persistently to the global bank
        ProgressService.instance.addStars(1);
        unawaited(_audioService.playPop());
      }

      setState(() {
        _capturedImagePath = photo.path;
        _lastMatch = match;
        _flowerCount = nextFlowerCount;
        _challengeCompleted = completed;
        _showStarBurst = showBurst;
        _isAnalyzing = false;
      });

      if (showBurst) {
        Future<void>.delayed(const Duration(milliseconds: 1200), () {
          if (mounted) {
            setState(() => _showStarBurst = false);
          }
        });
      }

      if (completed) {
        // Complete the Nature Hunt high score (Unlocks Nature Ranger Badge)
        ProgressService.instance.registerNatureHuntScore(nextFlowerCount);
        unawaited(_audioService.playCelebration());
      }
    } catch (error) {
      debugPrint('NatureHunt: capture/analyze failed: $error');
      if (!mounted) {
        return;
      }
      setState(() {
        _isAnalyzing = false;
        _errorMessage = 'Something went wrong. Please try again.';
      });
    }
  }

  void _resetChallenge() {
    setState(() {
      _flowerCount = 0;
      _challengeCompleted = false;
      _capturedImagePath = null;
      _lastMatch = null;
      _showStarBurst = false;
      _errorMessage = null;
    });
  }

  void _retakePhoto() {
    setState(() {
      _capturedImagePath = null;
      _lastMatch = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 700;

    return GradientScaffold(
      colors: const <Color>[
        Color(0xFFB8F0C8),
        Color(0xFFE8FFF0),
        AppTheme.softCream,
      ],
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 16 : 28,
              vertical: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header Row
                Row(
                  children: [
                    IconButton.filled(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.9),
                        foregroundColor: AppTheme.forestPurple,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Nature Hunt',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: isCompact ? 22 : 26,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Progress notebook card
                HuntProgressCard(
                  flowerCount: _flowerCount,
                  targetCount: _targetFlowerCount,
                  challengeCompleted: _challengeCompleted,
                ),
                const SizedBox(height: 10),

                // Pip the Seedling Instruction Card
                _buildPipGuide(),

                // Live Camera / Photo Preview Area
                Expanded(
                  child: _buildCameraArea(isCompact),
                ),
                const SizedBox(height: 12),

                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFC0392B),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
              ],
            ),
          ),
          if (_showStarBurst)
            const Align(
              alignment: Alignment(0, -0.05),
              child: FlowerFoundCelebration(),
            ),
          if (_challengeCompleted)
            HuntCompletionOverlay(
              compactLayout: isCompact,
              onPlayAgain: _resetChallenge,
            ),
        ],
      ),
    );
  }

  Widget _buildPipGuide() {
    String pipSpeech;
    if (_isAnalyzing) {
      pipSpeech = "Pip: Hmm... let me look closely at this photo! 🔍";
    } else if (_challengeCompleted) {
      pipSpeech = "Pip: Hurray! You've completed your Field Guide collection! 👑";
    } else if (_capturedImagePath != null) {
      if (_lastMatch?.foundFlower == true) {
        pipSpeech = switch (_flowerCount) {
          1 => "Pip: Wow! A beautiful flower! Let's add it to your collection! 🌸",
          2 => "Pip: Amazing discovery, Explorer! 🌼",
          3 => "Pip: Great job! Another flower added to your field guide! 🌺",
          4 => "Pip: Incredible! Only one more flower to go! 🌻",
          _ => "Pip: Hurray! You've completed your Field Guide collection! 👑",
        };
      } else {
        pipSpeech = "Pip: I didn't see a flower there. Let's try again! 🔄";
      }
    } else {
      pipSpeech = "Pip: Can you find a colorful flower? Tap Capture to show me! 🌱";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.meadowGreen.withValues(alpha: 0.35), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text('🌱', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              pipSpeech,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.forestPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraArea(bool isCompact) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.meadowGreen),
      );
    }

    if (_errorMessage != null && !_cameraService.isInitialized) {
      return _buildMessageCard(
        icon: Icons.videocam_off_rounded,
        title: 'Camera Unavailable',
        message: _errorMessage!,
      );
    }

    if (_capturedImagePath != null) {
      return _buildPreviewPanel(isCompact);
    }

    return _buildLiveCameraPanel(isCompact);
  }

  Widget _buildLiveCameraPanel(bool isCompact) {
    final controller = _cameraService.controller;
    if (controller == null || !controller.value.isInitialized) {
      return _buildMessageCard(
        icon: Icons.camera_alt_rounded,
        title: 'Getting Camera Ready',
        message: 'Please wait a moment...',
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.meadowGreen, width: 6),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CameraPreview(controller),
            // Leafy corner decorations
            const Positioned(
              left: 10,
              top: 10,
              child: Text('🌿', style: TextStyle(fontSize: 24)),
            ),
            const Positioned(
              right: 10,
              top: 10,
              child: Text('🌿', style: TextStyle(fontSize: 24)),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 18,
              child: FilledButton.icon(
                onPressed: _isAnalyzing ? null : _captureAndAnalyze,
                icon: _isAnalyzing
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.camera_rounded, size: 28),
                label: Text(_isAnalyzing ? 'Looking...' : 'Capture Flower'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.meadowGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(64),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewPanel(bool isCompact) {
    final match = _lastMatch;
    final foundFlower = match?.foundFlower ?? false;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              child: Image.file(
                File(_capturedImagePath!),
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Photo Preview',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if (match != null)
                  NatureDetectionResults(
                    foundMessages: _matcher.foundMessages(match),
                  ),
                const SizedBox(height: 14),
                
                // Kid-friendly action button
                if (!_challengeCompleted)
                  if (foundFlower)
                    FilledButton.icon(
                      onPressed: _retakePhoto,
                      icon: const Icon(Icons.directions_run_rounded, size: 26),
                      label: const Text('Find Next! 🏃‍♂️'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.actionGreen,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(58),
                      ),
                    )
                  else
                    FilledButton.icon(
                      onPressed: _retakePhoto,
                      icon: const Icon(Icons.refresh_rounded, size: 26),
                      label: const Text('Try Again! 🔄'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFB703),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(58),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageCard({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 56, color: AppTheme.meadowGreen),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
