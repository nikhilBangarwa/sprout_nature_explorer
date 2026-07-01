import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Shows the Find 5 Flowers challenge progress.
class HuntProgressCard extends StatelessWidget {
  const HuntProgressCard({
    super.key,
    required this.flowerCount,
    required this.targetCount,
    required this.challengeCompleted,
  });

  final int flowerCount;
  final int targetCount;
  final bool challengeCompleted;

  @override
  Widget build(BuildContext context) {
    final progressLabel = challengeCompleted
        ? 'Challenge Complete!'
        : 'Flower $flowerCount/$targetCount';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_florist_rounded, color: AppTheme.meadowGreen),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Find 5 Flowers Challenge',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            progressLabel,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2E8B57),
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: flowerCount / targetCount,
              minHeight: 14,
              backgroundColor: const Color(0xFFE8F8EE),
              color: AppTheme.meadowGreen,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: List<Widget>.generate(targetCount, (index) {
              final filled = index < flowerCount;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(
                  filled ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: filled ? const Color(0xFFFFB703) : const Color(0xFFD7D0E8),
                  size: 28,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
