import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Minimal geometric UI accents replacing photographic/watercolor banners.
/// Keeps a crisp, calm, editorial aesthetic with zero raster bloat.

/// Subtle segmented onboarding progress indicator (e.g. step 2 of 3).
class OnboardingStepDots extends StatelessWidget {
  const OnboardingStepDots({
    super.key,
    required this.currentStep,
    this.totalSteps = 3,
    this.color,
  });

  final int currentStep;
  final int totalSteps;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= totalSteps; i++) ...[
            if (i > 1) const SizedBox(width: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: i == currentStep ? 22 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: i <= currentStep
                    ? activeColor
                    : activeColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Editorial dark-forest hero surface with subtle architectural arc accent.
class BuyerHeroSurface extends StatelessWidget {
  const BuyerHeroSurface({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primaryDark,
            ],
          ),
        ),
        child: CustomPaint(painter: _HeroArcPainter(accent: AppColors.brandGreenOnDark)),
      ),
    );
  }
}

/// Editorial deep-navy hero surface with subtle cobalt arc accent.
class StudentHeroSurface extends StatelessWidget {
  const StudentHeroSurface({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF143666),
              Color(0xFF0A1E3B),
            ],
          ),
        ),
        child: const CustomPaint(painter: _HeroArcPainter(accent: Color(0xFF4DA3FF))),
      ),
    );
  }
}

class _HeroArcPainter extends CustomPainter {
  const _HeroArcPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final ring = Paint()
      ..color = accent.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 36;
    canvas.drawCircle(Offset(w * 0.96, h * 0.08), h * 0.72, ring);

    final glow = Paint()
      ..color = accent.withValues(alpha: 0.08);
    canvas.drawCircle(Offset(w * 0.88, h * 1.15), h * 0.65, glow);
  }

  @override
  bool shouldRepaint(covariant _HeroArcPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

/// Clean circular initial monogram used in the Student header (no clip-art).
class StudentMonogramAvatar extends StatelessWidget {
  const StudentMonogramAvatar({
    super.key,
    required this.name,
    this.size = 44,
  });

  final String name;
  final double size;

  String get _initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'S';
    return trimmed.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary,
          border: Border.all(
            color: AppColors.primaryLight.withValues(alpha: 0.35),
            width: 2,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          _initial,
          style: TextStyle(
            color: AppColors.textOnPrimary,
            fontSize: size * 0.42,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
