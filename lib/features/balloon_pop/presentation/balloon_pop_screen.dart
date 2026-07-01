import 'dart:async';
import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/balloon_audio_service.dart';
import '../../../core/services/progress_service.dart';
import '../../../core/theme/app_theme.dart';

/// Balloon Pop Adventure — Activity screen.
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

  static const List<String> _balloonEmojis = [
    '😊', '⭐', '❤️', '🍃', '🐱', '🐻', '🌈', '🍭', '🦁', '🦉', '🎨', '🧩'
  ];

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
          emoji: _balloonEmojis[0 % _balloonEmojis.length],
        ),
        _BalloonData(
          id: _nextBalloonId++,
          alignment: const Alignment(-0.15, -0.65),
          color: colors[1],
          sizeFactor: 0.23,
          swayDurationMs: 3200,
          emoji: _balloonEmojis[1 % _balloonEmojis.length],
        ),
        _BalloonData(
          id: _nextBalloonId++,
          alignment: const Alignment(0.55, -0.42),
          color: colors[2],
          sizeFactor: 0.24,
          swayDurationMs: 3000,
          emoji: _balloonEmojis[2 % _balloonEmojis.length],
        ),
        _BalloonData(
          id: _nextBalloonId++,
          alignment: const Alignment(-0.6, 0.15),
          color: colors[3],
          sizeFactor: 0.26,
          swayDurationMs: 3400,
          emoji: _balloonEmojis[3 % _balloonEmojis.length],
        ),
        _BalloonData(
          id: _nextBalloonId++,
          alignment: const Alignment(0.1, 0.08),
          color: colors[4],
          sizeFactor: 0.25,
          swayDurationMs: 2900,
          emoji: _balloonEmojis[4 % _balloonEmojis.length],
        ),
        _BalloonData(
          id: _nextBalloonId++,
          alignment: const Alignment(0.72, 0.2),
          color: colors[5],
          sizeFactor: 0.24,
          swayDurationMs: 3100,
          emoji: _balloonEmojis[5 % _balloonEmojis.length],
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

    // Provide haptic pop feel
    unawaited(HapticFeedback.mediumImpact());
    unawaited(_audioService.playPop());
    
    // Save progress dynamically to global Star Bank
    ProgressService.instance.addStars(1);
    
    _removeStarLater(_nextStarId - 1);

    if (didCompleteChallenge) {
      ProgressService.instance.registerBalloonPopScore(nextScore);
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
    Future<void>.delayed(const Duration(milliseconds: 900), () {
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
          emoji: _balloonEmojis[_random.nextInt(_balloonEmojis.length)],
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
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Navigation Back Button
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.forestPurple, size: 28),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Balloon Pop',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _InfoChip(
                      icon: Icons.stars_rounded,
                      label: 'Stars: $score/$targetScore',
                      color: const Color(0xFFFFB703),
                    ),
                    _InfoChip(
                      icon: Icons.celebration_rounded,
                      label: challengeCompleted ? 'You Did It! 🎉' : 'Pop 10 Balloons!',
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
                  iconSize: 28,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8FAB),
                    minimumSize: const Size(54, 54),
                  ),
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ),
              const SizedBox(height: 4),
              const Text('Reset', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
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
                        math.sin(_floatController.value * math.pi) * 12;
                    final xOffset =
                        math.cos(_floatController.value * math.pi * 2) * 5;

                    return Transform.translate(
                      offset: Offset(xOffset, -yOffset),
                      child: child,
                    );
                  },
                  child: _BalloonWidget(
                    color: widget.balloon.color,
                    size: balloonSize,
                    emoji: widget.balloon.emoji,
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
    required this.emoji,
    required this.compactLayout,
  });

  final Color color;
  final double size;
  final String emoji;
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
          // Balloon Body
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
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Highlight Reflection
                Align(
                  alignment: const Alignment(-0.35, -0.35),
                  child: Container(
                    width: size * 0.2,
                    height: size * 0.2,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                // Emoji drawn on balloon
                Center(
                  child: Text(
                    emoji,
                    style: TextStyle(fontSize: size * 0.42),
                  ),
                ),
              ],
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
  late final Animation<double> _scaleAnimation;
  late final Animation<Alignment> _alignmentAnimation;
  late final String _encouragement;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();

    _fadeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.0), weight: 60),
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 0.0), weight: 40),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.5, end: 1.25).chain(CurveTween(curve: Curves.elasticOut)), weight: 40),
      TweenSequenceItem(tween: Tween<double>(begin: 1.25, end: 0.6), weight: 60),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Flies from pop site straight to the scoreboard top-left corner
    _alignmentAnimation = AlignmentTween(
      begin: widget.alignment,
      end: const Alignment(-0.75, -1.25),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack));

    final encouragements = ['Wow!', 'Super!', 'Yay!', 'Pop!', 'Awesome!', 'Great!', 'Hooray!', 'Excellent!'];
    _encouragement = encouragements[math.Random().nextInt(encouragements.length)];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = widget.compactLayout ? 20.0 : 24.0;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Align(
            alignment: _alignmentAnimation.value,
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFFFFB703),
              width: 2.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _encouragement,
                style: TextStyle(
                  fontSize: fontSize - 4,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.forestPurple,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '⭐',
                style: TextStyle(
                  fontSize: fontSize,
                ),
              ),
            ],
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
        color: Colors.black26,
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
                      color: Colors.white,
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
                                  Color(0xFFFFEA79),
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
                        const SizedBox(height: 6),
                        Text(
                          'You are a Balloon Pop Champion!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontSize: compactLayout ? 24 : 30,
                                color: const Color(0xFF3B2A64),
                              ),
                        ),
                        const SizedBox(height: 12),
                        // Badge Unlocked Celebration area
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE066).withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFFFB703), width: 1.5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                ),
                                alignment: Alignment.center,
                                child: const Text('🎈', style: TextStyle(fontSize: 20)),
                              ),
                              const SizedBox(width: 10),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'New Badge Earned!',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFC48D00),
                                    ),
                                  ),
                                  Text(
                                    'Balloon Champion',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF4C3A74),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: widget.onPlayAgain,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Play Again'),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFFF7B8A),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Back to Map Button
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.map_rounded, color: Color(0xFF6F5F9D)),
                          label: const Text(
                            'Back to Map 🎒',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF6F5F9D),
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
    required this.emoji,
  });

  final int id;
  final Alignment alignment;
  final Color color;
  final double sizeFactor;
  final int swayDurationMs;
  final String emoji;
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
