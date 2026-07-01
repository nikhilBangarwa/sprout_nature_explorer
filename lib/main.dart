import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const BalloonPopAdventureApp());
}

class BalloonPopAdventureApp extends StatelessWidget {
  const BalloonPopAdventureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Balloon Pop Adventure',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF7B8A),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF8E8),
        useMaterial3: true,
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: Color(0xFF3B2A64),
          ),
          titleLarge: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFF3B2A64),
          ),
          bodyLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF5B4C87),
          ),
        ),
      ),
      home: const BalloonPopAdventureScreen(),
    );
  }
}

class BalloonPopAdventureScreen extends StatefulWidget {
  const BalloonPopAdventureScreen({super.key});

  @override
  State<BalloonPopAdventureScreen> createState() =>
      _BalloonPopAdventureScreenState();
}

class _BalloonPopAdventureScreenState extends State<BalloonPopAdventureScreen>
    with TickerProviderStateMixin {
  static const int _targetScore = 10;
  static const String _popAssetPath = 'assets/audio/pop.mp3';
  static const String _celebrationAssetPath = 'assets/audio/celebration.mp3';

  final AudioPlayer _popPlayer = AudioPlayer(playerId: 'pop-sfx');
  final AudioPlayer _celebrationPlayer = AudioPlayer(playerId: 'celebration-sfx');
  late final ConfettiController _confettiController;

  final List<_BalloonData> _balloons = [];
  final List<_StarBurst> _stars = [];
  final math.Random _random = math.Random();

  Uint8List? _popSoundBytes;
  Uint8List? _celebrationSoundBytes;
  int _score = 0;
  int _nextBalloonId = 0;
  int _nextStarId = 0;
  bool _challengeCompleted = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
    unawaited(_initializeAudio());
    _generateBalloons();
  }

  @override
  void dispose() {
    _popPlayer.dispose();
    _celebrationPlayer.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _initializeAudio() async {
    debugPrint('Audio: initializing Balloon Pop Adventure sound effects.');

    try {
      await _popPlayer.setPlayerMode(PlayerMode.lowLatency);
      await _popPlayer.setReleaseMode(ReleaseMode.stop);

      await _celebrationPlayer.setPlayerMode(PlayerMode.lowLatency);
      await _celebrationPlayer.setReleaseMode(ReleaseMode.stop);

      _popSoundBytes = await _loadAssetBytes(
        _popAssetPath,
        soundLabel: 'pop',
      );
      _celebrationSoundBytes = await _loadAssetBytes(
        _celebrationAssetPath,
        soundLabel: 'celebration',
        required: false,
      );
    } catch (error, stackTrace) {
      debugPrint('Audio: initialization failed: $error');
      debugPrint('$stackTrace');
    }
  }

  Future<Uint8List?> _loadAssetBytes(
    String assetPath, {
    required String soundLabel,
    bool required = true,
  }) async {
    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List();
      debugPrint(
        'Audio: loaded $soundLabel asset from $assetPath (${bytes.length} bytes).',
      );
      return bytes;
    } catch (error, stackTrace) {
      final severity = required ? 'ERROR' : 'WARN';
      debugPrint(
        'Audio $severity: could not load $soundLabel asset at $assetPath. '
        'Make sure the file exists and pubspec.yaml includes it.',
      );
      debugPrint('Audio details: $error');
      debugPrint('$stackTrace');
      return null;
    }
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

    unawaited(_playPopSound());
    _removeStarLater(_nextStarId - 1);

    if (didCompleteChallenge) {
      _confettiController.play();
      unawaited(_playCelebrationSound());
    } else {
      _respawnBalloonLater(balloon.id);
    }
  }

  Future<void> _playPopSound() async {
    await _playLoadedSound(
      player: _popPlayer,
      soundBytes: _popSoundBytes,
      assetPath: _popAssetPath,
      soundLabel: 'pop',
    );
  }

  Future<void> _playCelebrationSound() async {
    await _playLoadedSound(
      player: _celebrationPlayer,
      soundBytes: _celebrationSoundBytes,
      assetPath: _celebrationAssetPath,
      soundLabel: 'celebration',
    );
  }

  Future<void> _playLoadedSound({
    required AudioPlayer player,
    required Uint8List? soundBytes,
    required String assetPath,
    required String soundLabel,
  }) async {
    if (soundBytes == null) {
      debugPrint(
        'Audio ERROR: $soundLabel sound is unavailable. Missing or failed asset: $assetPath',
      );
      return;
    }

    try {
      await player.stop();
      await player.play(BytesSource(soundBytes), volume: 1.0);
      debugPrint('Audio: played $soundLabel sound from $assetPath.');
    } catch (error, stackTrace) {
      debugPrint('Audio ERROR: failed to play $soundLabel sound from $assetPath.');
      debugPrint('Audio details: $error');
      debugPrint('$stackTrace');
    }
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
      _stars.clear();
      _generateBalloons();
    });
    _confettiController.stop();
  }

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
                              Align(
                                alignment: Alignment.topCenter,
                                child: ConfettiWidget(
                                  confettiController: _confettiController,
                                  blastDirectionality:
                                      BlastDirectionality.explosive,
                                  shouldLoop: false,
                                  emissionFrequency: 0.03,
                                  numberOfParticles: 24,
                                  gravity: 0.2,
                                  minBlastForce: 8,
                                  maxBlastForce: 18,
                                  colors: const <Color>[
                                    Color(0xFFFF6B6B),
                                    Color(0xFFFFC857),
                                    Color(0xFF4ECDC4),
                                    Color(0xFF6C63FF),
                                    Color(0xFFFF8FAB),
                                  ],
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

class _CompletionOverlay extends StatelessWidget {
  const _CompletionOverlay({
    required this.compactLayout,
    required this.onPlayAgain,
  });

  final bool compactLayout;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.white.withValues(alpha: 0.25),
        child: Center(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: compactLayout ? 20 : 40),
            padding: EdgeInsets.symmetric(
              horizontal: compactLayout ? 20 : 28,
              vertical: compactLayout ? 22 : 28,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Amazing Explorer!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: compactLayout ? 28 : 34,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  'You popped all 10 balloons!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Challenge Completed ✅',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF19A35B),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onPlayAgain,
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
        ),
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
