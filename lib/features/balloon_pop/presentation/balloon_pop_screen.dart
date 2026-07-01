import 'dart:async';
import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../services/balloon_audio_service.dart';

/// Balloon Pop Adventure — Task 2 activity screen.
class BalloonPopAdventureScreen extends StatefulWidget {
  const BalloonPopAdventureScreen({super.key});

  @override
  State<BalloonPopAdventureScreen> createState() =>
      _BalloonPopAdventureScreenState();
}

class _BalloonPopAdventureScreenState extends State<BalloonPopAdventureScreen>
    with TickerProviderStateMixin {
  static const int _targetScore = 10;
  static const Duration _celebrationDuration = Duration(seconds: 4);

  final BalloonAudioService _audioService = BalloonAudioService();
  late final ConfettiController _confettiController;

  final List<_BalloonData> _balloons = [];
  final List<_StarBurst> _stars = [];
  final math.Random _random = math.Random();

  int _score = 0;
  int _nextBalloonId = 0;
  int _nextStarId = 0;
  bool _challengeCompleted = false;
  bool _showCelebrationMessage = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: _celebrationDuration);
    unawaited(_audioService.initialize());
    _generateBalloons();
  }

  @override
  void dispose() {
    unawaited(_audioService.dispose());
    _confettiController.dispose();
    super.dispose();
  }

  // Builds a fresh set of balloons with large touch targets and responsive
  // normalized positions so the layout adapts across phones and tablets.
  void _generateBalloons() {
    final colors = <Color>[
      const Color(0xFFFF6B6B),
      const Color(0xFFFFC857),
      const Color(0xFF4ECDC4),
      const Color(0xFF6C63FF),
      const Color(0xFFFF8FAB),
      const Color(0xFF7BD389),
    ];

    _balloons
      ..clear()
      ..addAll([
        _BalloonData(
          id: _nextBalloonId++,
          alignment: const Alignment(-0.75, -0.45),
          color: colors[0],
          sizeFactor: 0.25,
          swayDurationMs: 2800,
        ),
        _BalloonData(
          id: _nextBalloonId++,
          alignment: const Alignment(-0.15, -0.65),
          color: colors[1],
          sizeFactor: 0.23,
          swayDurationMs: 3200,
        ),
        _BalloonData(
          id: _nextBalloonId++,
          alignment: const Alignment(0.55, -0.42),
          color: colors[2],
          sizeFactor: 0.24,
          swayDurationMs: 3000,
        ),
        _BalloonData(
          id: _nextBalloonId++,
          alignment: const Alignment(-0.6, 0.15),
          color: colors[3],
          sizeFactor: 0.26,
          swayDurationMs: 3400,
        ),
        _BalloonData(
          id: _nextBalloonId++,
          alignment: const Alignment(0.1, 0.08),
          color: colors[4],
          sizeFactor: 0.25,
          swayDurationMs: 2900,
        ),
        _BalloonData(
          id: _nextBalloonId++,
          alignment: const Alignment(0.72, 0.2),
          color: colors[5],
          sizeFactor: 0.24,
          swayDurationMs: 3100,
        ),
      ]);
  }

  Future<void> _handleBalloonTap(_BalloonData balloon) async {
    if (balloon.isPopped || _challengeCompleted) {
      return;
    }

    final nextScore = math.min(_score + 1, _targetScore);
    final didCompleteChallenge = nextScore >= _targetScore;

    setState(() {
      balloon.isPopped = true;
      _score = nextScore;
      _challengeCompleted = didCompleteChallenge;
      _stars.add(_StarBurst(id: _nextStarId++, alignment: balloon.alignment));
    });

    unawaited(_audioService.playPop());
    _removeStarLater(_nextStarId - 1);

    if (didCompleteChallenge) {
      _startCelebration();
    } else {
      _respawnBalloonLater(balloon.id);
    }
  }

  void _startCelebration() {
    setState(() {
      _showCelebrationMessage = true;
    });
    _confettiController.play();
    unawaited(_audioService.playCelebration());

    Future<void>.delayed(_celebrationDuration, () {
      if (!mounted) {
        return;
      }

      setState(() {
        _showCelebrationMessage = false;
      });
    });
  }

  void _removeStarLater(int starId) {
    Future<void>.delayed(const Duration(milliseconds: 750), () {
      if (!mounted) {
        return;
      }

      setState(() {
        _stars.removeWhere((star) => star.id == starId);
      });
    });
  }

  void _respawnBalloonLater(int balloonId) {
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (!mounted || _challengeCompleted) {
        return;
      }

      final existingIndex = _balloons.indexWhere((balloon) => balloon.id == balloonId);
      if (existingIndex == -1) {
        return;
      }

      final alignment = Alignment(
        (_random.nextDouble() * 1.6) - 0.8,
        (_random.nextDouble() * 1.3) - 0.65,
      );

      final colors = <Color>[
        const Color(0xFFFF6B6B),
        const Color(0xFFFFC857),
        const Color(0xFF4ECDC4),
        const Color(0xFF6C63FF),
        const Color(0xFFFF8FAB),
        const Color(0xFF7BD389),
      ];

      setState(() {
        _balloons[existingIndex] = _BalloonData(
          id: balloonId,
          alignment: alignment,
          color: colors[_random.nextInt(colors.length)],
          sizeFactor: 0.22 + _random.nextDouble() * 0.06,
          swayDurationMs: 2600 + _random.nextInt(1000),
        );
      });
    });
  }

  void _resetGame() {
    setState(() {
      _score = 0;
      _challengeCompleted = false;
      _showCelebrationMessage = false;
      _stars.clear();
      _generateBalloons();
    });
    _confettiController.stop();
  }

  static const List<Alignment> _confettiEmitterAlignments = <Alignment>[
    Alignment(-0.95, -1),
    Alignment(-0.65, -1),
    Alignment(-0.35, -1),
    Alignment(-0.05, -1),
    Alignment(0.25, -1),
    Alignment(0.55, -1),
    Alignment(0.85, -1),
    Alignment(0.95, -1),
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 700;
    final playgroundHeight = isCompact ? size.height * 0.62 : size.height * 0.7;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFF87D9FF),
              Color(0xFFC7F2FF),
              Color(0xFFFFF7D6),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 16 : 28,
              vertical: 16,
            ),
            child: Column(
              children: [
                _ScoreBoard(
                  score: _score,
                  targetScore: _targetScore,
                  challengeCompleted: _challengeCompleted,
                  onReset: _resetGame,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Stack(
                    children: [
                      _PlaygroundBackdrop(isCompact: isCompact),
                      Align(
                        child: SizedBox(
                          width: double.infinity,
                          height: playgroundHeight,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              for (final balloon in _balloons)
                                if (!_challengeCompleted)
                                  _AnimatedBalloon(
                                    key: ValueKey<String>('balloon-${balloon.id}'),
                                    balloon: balloon,
                                    onTap: () => _handleBalloonTap(balloon),
                                    compactLayout: isCompact,
                                  ),
                              for (final star in _stars)
                                _RewardBurst(
                                  key: ValueKey<String>('star-${star.id}'),
                                  alignment: star.alignment,
                                  compactLayout: isCompact,
                                ),
                              if (_showCelebrationMessage)
                                const _CelebrationBanner(),
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: Stack(
                                    children: [
                                      for (final alignment in _confettiEmitterAlignments)
                                        Align(
                                          alignment: alignment,
                                          child: _TopConfettiEmitter(
                                            confettiController: _confettiController,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              if (_challengeCompleted)
                                _CompletionOverlay(
                                  compactLayout: isCompact,
                                  onPlayAgain: _resetGame,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _challengeCompleted
                      ? 'Fantastic job! Tap Play Again for another balloon adventure.'
                      : 'Tap the balloons to pop them and collect stars!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreBoard extends StatelessWidget {
  const _ScoreBoard({
    required this.score,
    required this.targetScore,
    required this.challengeCompleted,
    required this.onReset,
  });

  final int score;
  final int targetScore;
  final bool challengeCompleted;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Balloon Pop Adventure',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _InfoChip(
                      icon: Icons.stars_rounded,
                      label: 'Score: $score/$targetScore',
                      color: const Color(0xFFFFB703),
                    ),
                    _InfoChip(
                      icon: Icons.celebration_rounded,
                      label: challengeCompleted
                          ? 'Challenge Completed'
                          : 'Pop $targetScore balloons',
                      color: const Color(0xFF7B61FF),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: challengeCompleted ? 1.05 : 1,
                duration: const Duration(milliseconds: 250),
                child: IconButton.filled(
                  onPressed: onReset,
                  iconSize: 32,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8FAB),
                    minimumSize: const Size(64, 64),
                  ),
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ),
              const SizedBox(height: 4),
              const Text('Reset'),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4C3A74),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaygroundBackdrop extends StatelessWidget {
  const _PlaygroundBackdrop({required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: 18,
            left: 12,
            child: _Cloud(width: isCompact ? 82 : 110),
          ),
          Positioned(
            top: 44,
            right: 28,
            child: Container(
              width: isCompact ? 68 : 84,
              height: isCompact ? 68 : 84,
              decoration: const BoxDecoration(
                color: Color(0xFFFFE066),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: isCompact ? 96 : 120,
              decoration: const BoxDecoration(
                color: Color(0xFF83D483),
                borderRadius: BorderRadius.vertical(top: Radius.circular(48)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cloud extends StatelessWidget {
  const _Cloud({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.55,
      child: Stack(
        children: [
          Positioned(
            left: width * 0.12,
            bottom: 0,
            child: _cloudCircle(width * 0.36),
          ),
          Positioned(
            left: width * 0.32,
            top: 0,
            child: _cloudCircle(width * 0.38),
          ),
          Positioned(
            right: width * 0.1,
            bottom: width * 0.02,
            child: _cloudCircle(width * 0.3),
          ),
        ],
      ),
    );
  }

  Widget _cloudCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _AnimatedBalloon extends StatefulWidget {
  const _AnimatedBalloon({
    super.key,
    required this.balloon,
    required this.onTap,
    required this.compactLayout,
  });

  final _BalloonData balloon;
  final VoidCallback onTap;
  final bool compactLayout;

  @override
  State<_AnimatedBalloon> createState() => _AnimatedBalloonState();
}

class _AnimatedBalloonState extends State<_AnimatedBalloon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.balloon.swayDurationMs),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final balloonSize =
        (widget.compactLayout ? 84.0 : 110.0) * widget.balloon.sizeFactor / 0.24;
    final tapAreaHeight = balloonSize * 1.42;

    return AnimatedAlign(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      alignment: widget.balloon.alignment,
      child: AnimatedOpacity(
        opacity: widget.balloon.isPopped ? 0 : 1,
        duration: const Duration(milliseconds: 220),
        child: AnimatedScale(
          scale: widget.balloon.isPopped ? 1.35 : 1,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          child: IgnorePointer(
            ignoring: widget.balloon.isPopped,
            child: GestureDetector(
              onTap: widget.onTap,
              child: SizedBox(
                width: balloonSize,
                height: tapAreaHeight,
                child: AnimatedBuilder(
                  animation: _floatController,
                  builder: (context, child) {
                    final yOffset =
                        math.sin(_floatController.value * math.pi) * 10;
                    final xOffset =
                        math.cos(_floatController.value * math.pi * 2) * 4;

                    return Transform.translate(
                      offset: Offset(xOffset, -yOffset),
                      child: child,
                    );
                  },
                  // The child is isolated so the heavy paint work is not rebuilt
                  // every frame of the floating animation.
                  child: _BalloonWidget(
                    color: widget.balloon.color,
                    size: balloonSize,
                    compactLayout: widget.compactLayout,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BalloonWidget extends StatelessWidget {
  const _BalloonWidget({
    required this.color,
    required this.size,
    required this.compactLayout,
  });

  final Color color;
  final double size;
  final bool compactLayout;

  @override
  Widget build(BuildContext context) {
    final knotSize = compactLayout ? 9.0 : 12.0;
    final stringHeight = size * 0.18;

    return SizedBox(
      width: size,
      height: size * 1.42,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Align(
              alignment: const Alignment(-0.2, -0.2),
              child: Container(
                width: size * 0.22,
                height: size * 0.3,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
          Positioned(
            top: size - 2,
            child: Container(
              width: knotSize,
              height: knotSize,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Positioned(
            top: size + knotSize - 2,
            child: Container(
              width: 2.5,
              height: stringHeight,
              color: const Color(0xFF7A5A50),
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardBurst extends StatefulWidget {
  const _RewardBurst({
    super.key,
    required this.alignment,
    required this.compactLayout,
  });

  final Alignment alignment;
  final bool compactLayout;

  @override
  State<_RewardBurst> createState() => _RewardBurstState();
}

class _RewardBurstState extends State<_RewardBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _riseAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _fadeAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _riseAnimation = Tween<double>(begin: 0, end: -38).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = widget.compactLayout ? 24.0 : 28.0;

    return IgnorePointer(
      child: Align(
        alignment: widget.alignment,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _riseAnimation.value),
              child: Opacity(
                opacity: _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: child,
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(
              '+1 ⭐',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFEF8E00),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CelebrationBanner extends StatelessWidget {
  const _CelebrationBanner();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 28),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFB703).withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                child: Text(
                  'Amazing Explorer!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: 30,
                        color: const Color(0xFFFF7B8A),
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopConfettiEmitter extends StatelessWidget {
  const _TopConfettiEmitter({
    required this.confettiController,
  });

  final ConfettiController confettiController;

  @override
  Widget build(BuildContext context) {
    return ConfettiWidget(
      confettiController: confettiController,
      blastDirectionality: BlastDirectionality.directional,
      blastDirection: math.pi / 2,
      shouldLoop: false,
      emissionFrequency: 0.045,
      numberOfParticles: 8,
      gravity: 0.18,
      minBlastForce: 2,
      maxBlastForce: 8,
      particleDrag: 0.04,
      colors: const <Color>[
        Color(0xFFFF6B6B),
        Color(0xFFFFC857),
        Color(0xFF4ECDC4),
        Color(0xFF6C63FF),
        Color(0xFFFF8FAB),
        Color(0xFF7BD389),
      ],
    );
  }
}

class _CompletionOverlay extends StatefulWidget {
  const _CompletionOverlay({
    required this.compactLayout,
    required this.onPlayAgain,
  });

  final bool compactLayout;
  final VoidCallback onPlayAgain;

  @override
  State<_CompletionOverlay> createState() => _CompletionOverlayState();
}

class _CompletionOverlayState extends State<_CompletionOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _trophyPulseController;
  late final Animation<double> _cardScale;
  late final Animation<double> _cardOpacity;
  late final Animation<double> _trophyBounce;

  @override
  void initState() {
    super.initState();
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
    _entranceController.dispose();
    _trophyPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compactLayout = widget.compactLayout;

    return Positioned.fill(
      child: Container(
        color: Colors.white.withValues(alpha: 0.25),
        child: Center(
          child: FadeTransition(
            opacity: _cardOpacity,
            child: ScaleTransition(
              scale: _cardScale,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  for (final offset in _starOffsetsForLayout(compactLayout))
                    Positioned(
                      left: offset.dx,
                      top: offset.dy,
                      child: _FloatingStar(delayMs: offset.delayMs),
                    ),
                  Container(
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
                      border: Border.all(
                        color: const Color(0xFFFFE066),
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7B61FF).withValues(alpha: 0.18),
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
                          child: Container(
                            width: compactLayout ? 88 : 104,
                            height: compactLayout ? 88 : 104,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: <Color>[
                                  Color(0xFFFFE066),
                                  Color(0xFFFFB703),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFB703)
                                      .withValues(alpha: 0.45),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              color: Colors.white,
                              size: 52,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Challenge Completed!',
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: const Color(0xFF19A35B),
                                  ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'You are a Balloon Pop Champion!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontSize: compactLayout ? 26 : 32,
                                color: const Color(0xFF3B2A64),
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'You popped all 10 balloons!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: widget.onPlayAgain,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('Play Again'),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFFF7B8A),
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardStarOffset {
  const _CardStarOffset(this.dx, this.dy, {this.delayMs = 0});

  final double dx;
  final double dy;
  final int delayMs;
}

const List<_CardStarOffset> _cardStarOffsetsCompact = <_CardStarOffset>[
  _CardStarOffset(-22, -24, delayMs: 0),
  _CardStarOffset(188, -20, delayMs: 120),
  _CardStarOffset(-12, 176, delayMs: 220),
  _CardStarOffset(176, 166, delayMs: 80),
  _CardStarOffset(84, -34, delayMs: 160),
];

const List<_CardStarOffset> _cardStarOffsetsRegular = <_CardStarOffset>[
  _CardStarOffset(-34, -28, delayMs: 0),
  _CardStarOffset(250, -24, delayMs: 120),
  _CardStarOffset(-18, 210, delayMs: 220),
  _CardStarOffset(238, 198, delayMs: 80),
  _CardStarOffset(110, -42, delayMs: 160),
];

List<_CardStarOffset> _starOffsetsForLayout(bool compactLayout) {
  return compactLayout ? _cardStarOffsetsCompact : _cardStarOffsetsRegular;
}

class _FloatingStar extends StatefulWidget {
  const _FloatingStar({required this.delayMs});

  final int delayMs;

  @override
  State<_FloatingStar> createState() => _FloatingStarState();
}

class _FloatingStarState extends State<_FloatingStar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _twinkle;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _twinkle = Tween<double>(begin: 0.55, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    Future<void>.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) {
        _controller.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _twinkle,
      child: const Icon(
        Icons.star_rounded,
        color: Color(0xFFFFB703),
        size: 28,
      ),
    );
  }
}

class _BalloonData {
  _BalloonData({
    required this.id,
    required this.alignment,
    required this.color,
    required this.sizeFactor,
    required this.swayDurationMs,
  });

  final int id;
  final Alignment alignment;
  final Color color;
  final double sizeFactor;
  final int swayDurationMs;
  bool isPopped = false;
}

class _StarBurst {
  _StarBurst({
    required this.id,
    required this.alignment,
  });

  final int id;
  final Alignment alignment;
}
