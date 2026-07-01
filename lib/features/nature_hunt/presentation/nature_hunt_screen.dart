import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gradient_scaffold.dart';
import '../domain/nature_label_matcher.dart';
import '../services/camera_capture_service.dart';
import '../services/nature_label_service.dart';
import 'widgets/flower_found_celebration.dart';
import 'widgets/hunt_completion_overlay.dart';
import 'widgets/hunt_progress_card.dart';
import 'widgets/nature_detection_results.dart';

/// Nature Hunt Adventure — camera-based flower finding challenge (Task 4).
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
                        'Nature Hunt Adventure',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: isCompact ? 20 : 24,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                HuntProgressCard(
                  flowerCount: _flowerCount,
                  targetCount: _targetFlowerCount,
                  challengeCompleted: _challengeCompleted,
                ),
                const SizedBox(height: 14),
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
                Text(
                  _challengeCompleted
                      ? 'Great exploring! Tap Play Again for another hunt.'
                      : 'Point your camera at a flower, then tap Capture!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(controller),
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
    );
  }

  Widget _buildPreviewPanel(bool isCompact) {
    final match = _lastMatch;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(28),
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
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _challengeCompleted ? null : _retakePhoto,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retake'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _challengeCompleted || _isAnalyzing
                            ? null
                            : _captureAndAnalyze,
                        icon: const Icon(Icons.camera_rounded),
                        label: const Text('Capture'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.meadowGreen,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(56),
                        ),
                      ),
                    ),
                  ],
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
