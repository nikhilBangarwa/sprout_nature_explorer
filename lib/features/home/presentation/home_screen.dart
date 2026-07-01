import 'package:flutter/material.dart';

import '../../balloon_pop/presentation/balloon_pop_screen.dart';
import '../../nature_hunt/presentation/nature_hunt_screen.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/activity_card.dart';
import '../../../core/widgets/gradient_scaffold.dart';

/// Landing screen with links to both Nature Explorer activities.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 700;

    return GradientScaffold(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 18 : 32,
          vertical: 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            Text(
              'Nature Explorer',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: isCompact ? 34 : 42,
                    color: AppTheme.forestPurple,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              'Pick an adventure to start learning!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 28),
            Expanded(
              child: ListView(
                children: [
                  ActivityCard(
                    title: 'Balloon Pop Adventure',
                    subtitle: 'Pop colorful balloons and collect stars!',
                    icon: Icons.celebration_rounded,
                    accentColor: AppTheme.blossomPink,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const BalloonPopAdventureScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  ActivityCard(
                    title: 'Nature Hunt Adventure',
                    subtitle: 'Use your camera to find flowers outside!',
                    icon: Icons.local_florist_rounded,
                    accentColor: AppTheme.meadowGreen,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const NatureHuntScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Made for curious little explorers',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
