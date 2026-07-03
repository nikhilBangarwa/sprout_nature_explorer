import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Redesigned Progress card styled as a Scout Field Guide Notebook with flower stamps.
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

  static const List<String> _flowerStamps = ['🌸', '🌼', '🌺', '🌻', '🌷'];
  static const List<String> _flowerNames = [
    'Flower #1',
    'Flower #2',
    'Flower #3',
    'Flower #4',
    'Flower #5'
  ];

  @override
  Widget build(BuildContext context) {
    final progressLabel = challengeCompleted
        ? 'Field Guide Complete!'
        : 'Flower $flowerCount of $targetCount Found';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppTheme.meadowGreen.withValues(alpha: 0.4),
          width: 3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.meadowGreen.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: AppTheme.leafGreen,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scout Field Guide',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 18,
                            color: AppTheme.forestPurple,
                          ),
                    ),
                    Text(
                      progressLabel,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.leafGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Progressive Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: flowerCount / targetCount,
              minHeight: 12,
              backgroundColor: const Color(0xFFE8F8EE),
              color: AppTheme.meadowGreen,
            ),
          ),
          const SizedBox(height: 16),

          // Stamp Collection Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List<Widget>.generate(targetCount, (index) {
              final isStamped = index < flowerCount;

              return Column(
                children: [
                  AnimatedScale(
                    scale: isStamped ? 1.0 : 0.88,
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isStamped ? Colors.white : Colors.grey[100],
                        border: Border.all(
                          color: isStamped ? const Color(0xFFFFB703) : Colors.grey[300]!,
                          width: 2.5,
                        ),
                        boxShadow: isStamped
                            ? [
                                BoxShadow(
                                  color: const Color(0xFFFFB703).withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        isStamped ? _flowerStamps[index] : '❓',
                        style: TextStyle(
                          fontSize: isStamped ? 26 : 18,
                          color: isStamped ? null : Colors.grey[400],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isStamped ? _flowerNames[index] : 'Locked',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: isStamped ? AppTheme.leafGreen : Colors.grey[500],
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
