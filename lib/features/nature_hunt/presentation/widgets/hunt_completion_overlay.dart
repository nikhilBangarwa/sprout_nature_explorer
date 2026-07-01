import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Full-screen celebration shown when the 5-flower hunt is complete.
class HuntCompletionOverlay extends StatefulWidget {
  const HuntCompletionOverlay({
    super.key,
    required this.compactLayout,
    required this.onPlayAgain,
  });

  final bool compactLayout;
  final VoidCallback onPlayAgain;

  @override
  State<HuntCompletionOverlay> createState() => _HuntCompletionOverlayState();
}

class _HuntCompletionOverlayState extends State<HuntCompletionOverlay>
    with TickerProviderStateMixin {
  late final ConfettiController _confettiController;
  late final AnimationController _entranceController;
  late final AnimationController _trophyPulseController;
  late final Animation<double> _cardScale;
  late final Animation<double> _cardOpacity;
  late final Animation<double> _trophyBounce;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 4),
    )..play();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _trophyPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _cardScale = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.elasticOut,
    );
    _cardOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0, 0.6, curve: Curves.easeOut),
    );
    _trophyBounce = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(
        parent: _trophyPulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _entranceController.dispose();
    _trophyPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compactLayout = widget.compactLayout;

    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: [
                  for (final alignment in _emitterAlignments)
                    Align(
                      alignment: alignment,
                      child: ConfettiWidget(
                        confettiController: _confettiController,
                        blastDirectionality: BlastDirectionality.directional,
                        blastDirection: math.pi / 2,
                        shouldLoop: false,
                        emissionFrequency: 0.05,
                        numberOfParticles: 10,
                        gravity: 0.18,
                        minBlastForce: 2,
                        maxBlastForce: 8,
                        particleDrag: 0.04,
                        colors: const <Color>[
                          Color(0xFFFF6B6B),
                          Color(0xFFFFC857),
                          Color(0xFF4ECDC4),
                          Color(0xFF6C63FF),
                          AppTheme.meadowGreen,
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Container(
            color: Colors.white.withValues(alpha: 0.25),
            child: Center(
              child: FadeTransition(
                opacity: _cardOpacity,
                child: ScaleTransition(
                  scale: _cardScale,
                  child: Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: compactLayout ? 20 : 40,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: compactLayout ? 22 : 30,
                      vertical: compactLayout ? 24 : 32,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.98),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: AppTheme.sunshineYellow, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.meadowGreen.withValues(alpha: 0.2),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ScaleTransition(
                          scale: _trophyBounce,
                          child: const Text(
                            '🏆',
                            style: TextStyle(fontSize: 72),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Nature Champion!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontSize: compactLayout ? 28 : 34,
                                color: AppTheme.meadowGreen,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'You found all 5 flowers!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          '⭐⭐⭐⭐⭐',
                          style: TextStyle(fontSize: 32, height: 1.2),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: widget.onPlayAgain,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('Play Again'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.meadowGreen,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              textStyle: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const List<Alignment> _emitterAlignments = <Alignment>[
  Alignment(-0.95, -1),
  Alignment(-0.65, -1),
  Alignment(-0.35, -1),
  Alignment(-0.05, -1),
  Alignment(0.25, -1),
  Alignment(0.55, -1),
  Alignment(0.85, -1),
  Alignment(0.95, -1),
];
