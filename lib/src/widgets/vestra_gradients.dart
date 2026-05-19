import 'dart:ui';

import 'package:flutter/material.dart';

class VestraGradients {
  static LinearGradient neon(int seed) {
    final palettes = <List<Color>>[
      [const Color(0xFF2FD7FF), const Color(0xFF7C5CFF), const Color(0xFFFF2E93)],
      [const Color(0xFF00E5FF), const Color(0xFF6C63FF), const Color(0xFFFF5FA8)],
      [const Color(0xFF32FFCE), const Color(0xFF2FD7FF), const Color(0xFF7C5CFF)],
      [const Color(0xFFFFD66B), const Color(0xFFFF5FA8), const Color(0xFF7C5CFF)],
    ];
    final colors = palettes[seed.abs() % palettes.length];
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
    );
  }

  static LinearGradient pastel(int seed) {
    final palettes = <List<Color>>[
      [const Color(0xFFFFD6F0), const Color(0xFFDDE7FF), const Color(0xFFD6FFF3)],
      [const Color(0xFFFFE6CC), const Color(0xFFFFD6F0), const Color(0xFFDDE7FF)],
      [const Color(0xFFD6FFF3), const Color(0xFFDDE7FF), const Color(0xFFFFE0F4)],
    ];
    final colors = palettes[seed.abs() % palettes.length];
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
    );
  }
}

class FrostedGlass extends StatelessWidget {
  const FrostedGlass({
    super.key,
    required this.child,
    this.radius = 18,
    this.opacity = 0.14,
  });

  final Widget child;
  final double radius;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface.withOpacity(opacity),
            border: Border.all(
              color: scheme.onSurface.withOpacity(0.10),
            ),
            borderRadius: BorderRadius.circular(radius),
          ),
          child: child,
        ),
      ),
    );
  }
}

