import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Full-screen gradient background used across Nature Explorer screens.
class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    super.key,
    required this.child,
    this.colors = const <Color>[
      AppTheme.skyBlue,
      Color(0xFFC7F2FF),
      AppTheme.softCream,
    ],
  });

  final Widget child;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
        ),
        child: SafeArea(child: child),
      ),
    );
  }
}
