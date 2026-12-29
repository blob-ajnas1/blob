import 'package:flutter/material.dart';

/// Generated mockup artwork bundled under `assets/images/`.
/// Every widget keeps the same public API used across the restyled screens.

/// Top-right watercolor farm hills and red-roofed farmhouse used on onboarding screens.
class AgriHillsHeaderArt extends StatelessWidget {
  const AgriHillsHeaderArt({
    super.key,
    this.width = 160,
    this.height = 56,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: Image.asset(
          'assets/images/agri_hills_top.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.centerRight,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Wide rolling farm landscape behind the onboarding Continue button.
class AgriHillsFooterArt extends StatelessWidget {
  const AgriHillsFooterArt({super.key, this.height = 112});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Image.asset(
          'assets/images/agri_hills_bottom.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Circular sunrise-over-green-fields badge used in Agri Market headers.
class AgriMarketBadge extends StatelessWidget {
  const AgriMarketBadge({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: ClipOval(
          child: Transform.scale(
            scale: 1.56,
            child: Image.asset(
              'assets/images/agri_badge.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular graduation-cap-on-book badge used in the Student header.
class StudentCapBadge extends StatelessWidget {
  const StudentCapBadge({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: ClipOval(
          child: Transform.scale(
            scale: 1.32,
            child: Image.asset(
              'assets/images/student_badge.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sunlit farmland background image for the Buyer home hero card.
class BuyerHeroArt extends StatelessWidget {
  const BuyerHeroArt({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Image.asset(
        'assets/images/buyer_hero_bg.jpg',
        fit: BoxFit.cover,
        alignment: Alignment.centerRight,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }
}

/// Blue gradient + 3D graduation cap on books background for the Student hero banner.
class StudentHeroBgArt extends StatelessWidget {
  const StudentHeroBgArt({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Image.asset(
        'assets/images/student_hero_bg.jpg',
        fit: BoxFit.cover,
        alignment: Alignment.centerRight,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }
}
