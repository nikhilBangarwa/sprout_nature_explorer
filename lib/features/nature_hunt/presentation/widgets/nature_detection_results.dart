import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Shows only preschool-friendly detection results (never raw ML Kit labels).
class NatureDetectionResults extends StatelessWidget {
  const NatureDetectionResults({
    super.key,
    required this.foundMessages,
  });

  final List<String> foundMessages;

  @override
  Widget build(BuildContext context) {
    if (foundMessages.isEmpty) {
      return Text(
        'Keep looking! Point your camera at a flower, plant, tree, or leaf.',
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF7B61FF),
            ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final message in foundMessages)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.meadowGreen.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppTheme.meadowGreen.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: AppTheme.meadowGreen,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2E8B57),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
