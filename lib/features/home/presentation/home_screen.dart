import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../balloon_pop/presentation/balloon_pop_screen.dart';
import '../../nature_hunt/presentation/nature_hunt_screen.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/progress_service.dart';
import '../../../core/widgets/gradient_scaffold.dart';

/// Redesigned premium Home Screen dashboard.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 700;

    return ListenableBuilder(
      listenable: ProgressService.instance,
      builder: (context, _) {
        final progress = ProgressService.instance;
        final completedAdventures = (progress.balloonPopCompleted ? 1 : 0) +
            (progress.natureHuntCompleted ? 1 : 0);

        return GradientScaffold(
          colors: const [
            Color(0xFFE8F5FF), // Soft sky blue
            Color(0xFFFFFDF0), // Warm sunlight cream
            Color(0xFFEAF9EE), // Fresh grass green
          ],
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 16 : 32,
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Premium HERO SECTION
                  _buildHeroSection(context, isCompact),
                  const SizedBox(height: 18),

                  // 2. Journey Progression Card
                  _buildJourneyCard(context, progress.totalStars, isCompact),
                  const SizedBox(height: 18),

                  // 3. ACHIEVEMENT CARD (Game Dashboard)
                  _buildAchievementDashboard(
                    context,
                    stars: progress.totalStars,
                    badgesCount: progress.unlockedBadges.length,
                    completedAdventures: completedAdventures,
                    isCompact: isCompact,
                  ),
                  const SizedBox(height: 22),

                  // Section Header for Games
                  Padding(
                    padding: const EdgeInsets.only(left: 6, bottom: 12),
                    child: Text(
                      'Pick An Adventure! 🎒',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: isCompact ? 22 : 26,
                            color: AppTheme.forestPurple,
                          ),
                    ),
                  ),

                  // 4. BALLOON POP CARD
                  _buildBalloonPopCard(context, progress, isCompact),
                  const SizedBox(height: 18),

                  // 5. NATURE HUNT CARD
                  _buildNatureHuntCard(context, progress, isCompact),
                  const SizedBox(height: 24),

                  // 6. EXPLORER TROPHY SHELF
                  _buildExplorerTrophyShelf(context, progress, isCompact),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- 1. HERO SECTION ---
  Widget _buildHeroSection(BuildContext context, bool isCompact) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8CCDFD), Color(0xFFCBE6FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8CCDFD).withValues(alpha: 0.35),
            offset: const Offset(0, 10),
            blurRadius: 20,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background decorations (Tree silhouette & Butterfly only, cleaner premium design)
          Positioned(
            right: -20,
            bottom: -30,
            child: Opacity(
              opacity: 0.15,
              child: Icon(Icons.park_rounded, size: isCompact ? 140 : 200, color: Colors.green),
            ),
          ),
          Positioned(
            right: 40,
            top: 25,
            child: Text('🦋', style: TextStyle(fontSize: isCompact ? 24 : 32)),
          ),
          
          Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Subtitle tag
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'Discover • Learn • Grow',
                          style: TextStyle(
                            color: AppTheme.forestPurple,
                            fontSize: isCompact ? 12 : 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Title
                      Text(
                        '🌿 Nature Explorer',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontSize: isCompact ? 30 : 38,
                              color: AppTheme.forestPurple,
                              height: 1.1,
                            ),
                      ),
                      const SizedBox(height: 8),
                      // Description
                      Text(
                        'Explore fun adventures, earn stars, unlock badges, and become a Nature Champion!',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF3B2A64).withValues(alpha: 0.8),
                              fontSize: isCompact ? 13 : 15,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                // Mascot column
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: isCompact ? 74 : 96,
                      height: isCompact ? 74 : 96,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text('👦🎒', style: TextStyle(fontSize: isCompact ? 40 : 54)),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.forestPurple,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        '🌿 Guide Pip',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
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

  // --- 2. JOURNEY PROGRESS CARD ---
  Widget _buildJourneyCard(BuildContext context, int stars, bool isCompact) {
    final level = _calculateLevel(stars);
    final levelProgress = _calculateLevelProgress(stars);
    final progressFraction = levelProgress / 100.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFFFE066), width: 3),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Text('🧭', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 8),
                  Text(
                    'Your Explorer Journey',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.forestPurple,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE066).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Level $level Explorer',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFC48D00),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Modern rounded progress bar with smooth gradient fill
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF9EE),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.meadowGreen.withValues(alpha: 0.25)),
                  ),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: progressFraction,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF83D483), // meadow green
                            Color(0xFF2E7D32), // leaf green
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2E7D32).withValues(alpha: 0.25),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$levelProgress%',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.forestPurple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- 3. ACHIEVEMENT CARD (Game Dashboard) ---
  Widget _buildAchievementDashboard(
    BuildContext context, {
    required int stars,
    required int badgesCount,
    required int completedAdventures,
    required bool isCompact,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppTheme.forestPurple.withValues(alpha: 0.15),
          width: 3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Explorer Dashboard 🎮',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: AppTheme.forestPurple,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildDashboardItem(
                  icon: '⭐',
                  label: 'Total Stars',
                  value: '$stars',
                  color: const Color(0xFFFFB703),
                  isCompact: isCompact,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDashboardItem(
                  icon: '🏆',
                  label: 'Current Level',
                  value: 'Lv. ${_calculateLevel(stars)}',
                  color: const Color(0xFFFF8FAB),
                  isCompact: isCompact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildDashboardItem(
                  icon: '🎖',
                  label: 'Badges',
                  value: '$badgesCount / 4',
                  color: const Color(0xFF7B61FF),
                  isCompact: isCompact,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDashboardItem(
                  icon: '🌸',
                  label: 'Adventures',
                  value: '$completedAdventures / 2',
                  color: AppTheme.meadowGreen,
                  isCompact: isCompact,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardItem({
    required String icon,
    required String label,
    required String value,
    required Color color,
    required bool isCompact,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: isCompact ? 34 : 44,
            height: isCompact ? 34 : 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.15),
            ),
            alignment: Alignment.center,
            child: Text(icon, style: TextStyle(fontSize: isCompact ? 18 : 24)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppTheme.forestPurple.withValues(alpha: 0.6),
                    fontSize: isCompact ? 11 : 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: AppTheme.forestPurple,
                    fontSize: isCompact ? 16 : 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 4. BALLOON POP CARD ---
  Widget _buildBalloonPopCard(BuildContext context, ProgressService progress, bool isCompact) {
    return _InteractiveCard(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const BalloonPopAdventureScreen(),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardPinkBg,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppTheme.blossomPink.withValues(alpha: 0.35), width: 3),
          boxShadow: [
            BoxShadow(
              color: AppTheme.blossomPink.withValues(alpha: 0.14),
              offset: const Offset(0, 8),
              blurRadius: 16,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Illustration Area (Made width more compact to increase text space)
              Container(
                width: isCompact ? 115 : 180,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.actionPink.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Fun & Play',
                        style: TextStyle(
                          color: AppTheme.actionPink,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Glossy Balloon Stack
                    Expanded(
                      child: Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Text('🎈', style: TextStyle(fontSize: isCompact ? 56 : 74)),
                            Positioned(
                              left: -10,
                              top: -4,
                              child: Text('✨', style: TextStyle(fontSize: isCompact ? 14 : 20)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // CTA Button
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.actionPink,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.actionPink.withValues(alpha: 0.35),
                            offset: const Offset(0, 3),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Text(
                        'Let\'s Pop! 🎈',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Right Card details
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(isCompact ? 12 : 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              'Balloon Pop Adventure', // Removed hardcoded \n, let text wrap naturally
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontSize: isCompact ? 17 : 24, // Smaller responsive font size to fit viewport
                                    height: 1.1,
                                  ),
                            ),
                          ),
                          if (progress.balloonPopCompleted)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber[100],
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.amber[700]!, width: 1.5),
                              ),
                              child: const Text(
                                '🏆 Done',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFC48D00),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Pop colorful balloons and collect stars!',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: isCompact ? 13 : 15,
                            ),
                      ),
                      const SizedBox(height: 12),
                      // Rewards Chip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          '⭐ Reward: +10 Stars',
                          style: TextStyle(
                            color: Color(0xFFB37400),
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Navigate Arrow
              Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.only(right: 18),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppTheme.actionPink,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 5. NATURE HUNT CARD ---
  Widget _buildNatureHuntCard(BuildContext context, ProgressService progress, bool isCompact) {
    return _InteractiveCard(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const NatureHuntScreen(),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardGreenBg,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppTheme.meadowGreen.withValues(alpha: 0.35), width: 3),
          boxShadow: [
            BoxShadow(
              color: AppTheme.meadowGreen.withValues(alpha: 0.14),
              offset: const Offset(0, 8),
              blurRadius: 16,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Illustration Box (Made width more compact to increase text space)
              Container(
                width: isCompact ? 115 : 180,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.actionGreen.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Explore & Learn',
                        style: TextStyle(
                          color: AppTheme.actionGreen,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Camera & Flowers Illustration
                    Expanded(
                      child: Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Text('🌼', style: TextStyle(fontSize: isCompact ? 56 : 74)),
                            Positioned(
                              right: -10,
                              bottom: -4,
                              child: Text('📷', style: TextStyle(fontSize: isCompact ? 28 : 36)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // CTA Button
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.actionGreen,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.actionGreen.withValues(alpha: 0.35),
                            offset: const Offset(0, 3),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Text(
                        'Let\'s Hunt! 🌿',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Right Card details
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(isCompact ? 12 : 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              'Nature Hunt Adventure', // Removed hardcoded \n, let text wrap naturally
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontSize: isCompact ? 17 : 24, // Smaller responsive font size to fit viewport
                                    height: 1.1,
                                  ),
                            ),
                          ),
                          if (progress.natureHuntCompleted)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber[100],
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.amber[700]!, width: 1.5),
                              ),
                              child: const Text(
                                '🏆 Done',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFC48D00),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Use your camera to find flowers outside!',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: isCompact ? 13 : 15,
                            ),
                      ),
                      const SizedBox(height: 8),
                      // Flower Count Progress
                      if (progress.natureHuntHighScore > 0 && !progress.natureHuntCompleted)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            'Progress: ${progress.natureHuntHighScore}/5 Flowers Found 🌸',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.leafGreen,
                            ),
                          ),
                        ),
                      // Goals and Reward Chips
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppTheme.actionGreen.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '🌸 Goal: Find 5 Flowers',
                              style: TextStyle(
                                color: AppTheme.leafGreen,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '⭐ Reward: +20 Stars',
                              style: TextStyle(
                                color: Color(0xFFB37400),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Navigate Arrow
              Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.only(right: 18),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppTheme.actionGreen,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 6. EXPLORER TROPHY SHELF ---
  Widget _buildExplorerTrophyShelf(BuildContext context, ProgressService progress, bool isCompact) {
    // Upgraded badge list to match exact badges request
    final badges = [
      _BadgeData(
        id: 'plant_finder',
        icon: '🌱',
        title: 'Plant Finder',
        description: 'Earned by collecting your very first star!',
        unlocked: progress.unlockedBadges.contains('plant_finder'),
      ),
      _BadgeData(
        id: 'balloon_champion',
        icon: '🎈',
        title: 'Balloon Champion',
        description: 'Earned by popping 10 balloons in the Balloon Pop adventure!',
        unlocked: progress.unlockedBadges.contains('balloon_champion'),
      ),
      _BadgeData(
        id: 'flower_expert',
        icon: '🌸',
        title: 'Flower Expert',
        description: 'Earned by finding 5 flowers in Nature Hunt!',
        unlocked: progress.unlockedBadges.contains('flower_expert'),
      ),
      _BadgeData(
        id: 'nature_master',
        icon: '👑',
        title: 'Nature Master',
        description: 'The ultimate achievement! Earned by completing both adventures.',
        unlocked: progress.unlockedBadges.contains('nature_master'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Explorer Trophy Shelf 🎖',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: isCompact ? 20 : 24,
                      color: AppTheme.forestPurple,
                    ),
              ),
              Text(
                '${progress.unlockedBadges.length} / 4 Badges',
                style: const TextStyle(
                  color: Color(0xFF6F5F9D),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Stylized Wooden Shelf Base
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white, width: 3),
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
              // Row of Badges
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 22),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: badges.map((badge) {
                    return _buildBadgeWidget(context, badge, isCompact);
                  }).toList(),
                ),
              ),
              // Wooden Plank Base Layout
              Container(
                height: 18,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF8E5A2A), Color(0xFF6D3C10)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      offset: Offset(0, 4),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBadgeWidget(BuildContext context, _BadgeData badge, bool isCompact) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _showBadgeDialog(context, badge);
      },
      child: Column(
        children: [
          AnimatedScale(
            scale: badge.unlocked ? 1.0 : 0.88,
            duration: const Duration(milliseconds: 300),
            child: Container(
              width: isCompact ? 54 : 70,
              height: isCompact ? 54 : 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: badge.unlocked
                    ? const LinearGradient(
                        colors: [Color(0xFFFFEA79), Color(0xFFFFB703)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : LinearGradient(
                        colors: [Colors.grey[300]!, Colors.grey[400]!],
                      ),
                border: Border.all(
                  color: badge.unlocked ? const Color(0xFFEF8E00) : Colors.grey[500]!,
                  width: 2.5,
                ),
                boxShadow: badge.unlocked
                    ? [
                        BoxShadow(
                          color: const Color(0xFFFFB703).withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Opacity(
                opacity: badge.unlocked ? 1.0 : 0.45,
                child: Text(
                  badge.icon,
                  style: TextStyle(fontSize: isCompact ? 28 : 36),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Locked / Unlocked badge pill tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: badge.unlocked ? Colors.green[100] : Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              badge.unlocked ? 'Unlocked' : 'Locked 🔒',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: badge.unlocked ? Colors.green[800] : Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showBadgeDialog(BuildContext context, _BadgeData badge) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: Text(
            badge.unlocked ? '🎉 Badge Unlocked!' : '🔒 Locked Badge',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: badge.unlocked
                      ? const LinearGradient(colors: [Color(0xFFFFEA79), Color(0xFFFFB703)])
                      : LinearGradient(colors: [Colors.grey[300]!, Colors.grey[400]!]),
                  border: Border.all(
                    color: badge.unlocked ? const Color(0xFFEF8E00) : Colors.grey[500]!,
                    width: 3,
                  ),
                ),
                alignment: Alignment.center,
                child: Opacity(
                  opacity: badge.unlocked ? 1.0 : 0.45,
                  child: Text(badge.icon, style: const TextStyle(fontSize: 44)),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                badge.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                badge.description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.statsPurpleStart,
              ),
              child: const Text('Awesome!'),
            ),
          ],
        );
      },
    );
  }

  // --- PROGRESS CALCULATIONS ---
  int _calculateLevel(int stars) {
    if (stars < 5) return 1;
    if (stars < 10) return 2;
    if (stars < 15) return 3;
    return 4;
  }

  int _calculateLevelProgress(int stars) {
    if (stars < 5) return ((stars / 5) * 100).toInt();
    if (stars < 10) return (((stars - 5) / 5) * 100).toInt();
    if (stars < 15) return (((stars - 10) / 5) * 100).toInt();
    return 100;
  }
}

class _BadgeData {
  _BadgeData({
    required this.id,
    required this.icon,
    required this.title,
    required this.description,
    required this.unlocked,
  });

  final String id;
  final String icon;
  final String title;
  final String description;
  final bool unlocked;
}

class _InteractiveCard extends StatefulWidget {
  const _InteractiveCard({
    required this.child,
    required this.onTap,
  });

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_InteractiveCard> createState() => _InteractiveCardState();
}

class _InteractiveCardState extends State<_InteractiveCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}
