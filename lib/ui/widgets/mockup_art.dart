import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Layered vector illustrations recreating the planned BLOB mockup artwork
/// without inflating APK size or risking blurry raster scaling.

/// Top-right farm hills and red-roofed farmhouse used on onboarding screens.
class AgriHillsHeaderArt extends StatelessWidget {
  const AgriHillsHeaderArt({
    super.key,
    this.width = 148,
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
        child: CustomPaint(painter: _AgriHillsHeaderPainter()),
      ),
    );
  }
}

class _AgriHillsHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft sky glow fading into cream on the left
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.topRight,
        colors: [
          Color(0x00FBF8ED),
          Color(0x88DFF0F5),
          Color(0xFFD5ECDE),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    // Distant hazy hill
    final farHill = Path()
      ..moveTo(w * 0.14, h)
      ..quadraticBezierTo(w * 0.42, h * 0.34, w * 0.72, h * 0.56)
      ..quadraticBezierTo(w * 0.9, h * 0.36, w, h * 0.48)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(farHill, Paint()..color = const Color(0xFFB5DBA8));

    // Mid rolling hill
    final midHill = Path()
      ..moveTo(w * 0.24, h)
      ..quadraticBezierTo(w * 0.58, h * 0.48, w, h * 0.66)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(midHill, Paint()..color = const Color(0xFF83C26E));

    // Cozy white farmhouse with red roof
    final fx = w * 0.72;
    final fy = h * 0.46;
    canvas.drawRect(
      Rect.fromLTWH(fx, fy, w * 0.11, h * 0.18),
      Paint()..color = const Color(0xFFFFFCF2),
    );
    final roof = Path()
      ..moveTo(fx - w * 0.015, fy + 1)
      ..lineTo(fx + w * 0.055, fy - h * 0.14)
      ..lineTo(fx + w * 0.125, fy + 1)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFC25236));
    canvas.drawRect(
      Rect.fromLTWH(fx + w * 0.042, fy + h * 0.07, w * 0.026, h * 0.11),
      Paint()..color = const Color(0xFF6B4226),
    );

    // Little trees flanking farmhouse
    for (final tx in [fx - w * 0.045, fx + w * 0.155]) {
      canvas.drawCircle(
        Offset(tx, fy + h * 0.06),
        h * 0.12,
        Paint()..color = const Color(0xFF3A7D39),
      );
      canvas.drawCircle(
        Offset(tx + 2, fy + h * 0.02),
        h * 0.08,
        Paint()..color = const Color(0xFF569E4B),
      );
    }

    // Foreground bright green ridge
    final nearHill = Path()
      ..moveTo(w * 0.06, h)
      ..quadraticBezierTo(w * 0.42, h * 0.72, w * 0.75, h * 0.8)
      ..quadraticBezierTo(w * 0.9, h * 0.72, w, h * 0.78)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(nearHill, Paint()..color = const Color(0xFF4F9D4A));

    // Left fade mask so it melts seamlessly into AppColors.agriCream
    final fadePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [AppColors.agriCream, Color(0x00FBF8ED)],
        stops: [0.0, 0.42],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), fadePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Wide rolling farm landscape behind the onboarding Continue button.
class AgriHillsFooterArt extends StatelessWidget {
  const AgriHillsFooterArt({super.key, this.height = 104});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: CustomPaint(painter: _AgriHillsFooterPainter()),
      ),
    );
  }
}

class _AgriHillsFooterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Cream top transitioning to misty horizon
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.agriCream, Color(0xFFEAF4DF)],
        stops: [0.0, 0.55],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bg);

    // Distant hill
    final far = Path()
      ..moveTo(0, h * 0.52)
      ..quadraticBezierTo(w * 0.25, h * 0.28, w * 0.52, h * 0.46)
      ..quadraticBezierTo(w * 0.78, h * 0.24, w, h * 0.36)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(far, Paint()..color = const Color(0xFFC2E1AE));

    // Mid hill
    final mid = Path()
      ..moveTo(0, h * 0.64)
      ..quadraticBezierTo(w * 0.34, h * 0.42, w * 0.68, h * 0.6)
      ..quadraticBezierTo(w * 0.88, h * 0.46, w, h * 0.54)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(mid, Paint()..color = const Color(0xFF88C46E));

    // Small green tractor silhouette on the right hill
    _drawMiniTractor(canvas, Offset(w * 0.82, h * 0.43), scale: 0.72);

    // Near lush field
    final near = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.28, h * 0.58, w * 0.62, h * 0.76)
      ..quadraticBezierTo(w * 0.85, h * 0.66, w, h * 0.7)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(near, Paint()..color = const Color(0xFF569E4B));

    // Subtle furrow stripes
    final stripePaint = Paint()
      ..color = const Color(0x332E7D32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i < 3; i++) {
      final y = h * (0.76 + i * 0.08);
      final stripe = Path()
        ..moveTo(0, y)
        ..quadraticBezierTo(w * 0.5, y - 6, w, y + 4);
      canvas.drawPath(stripe, stripePaint);
    }

    // Corner leaves for organic frame
    _drawLeaf(canvas, Offset(w * 0.03, h * 0.5), -0.6, 18, const Color(0xFF3E8E41));
    _drawLeaf(canvas, Offset(w * 0.06, h * 0.62), 0.2, 15, const Color(0xFF66BB6A));
    _drawLeaf(canvas, Offset(w * 0.96, h * 0.58), 0.7, 17, const Color(0xFF3E8E41));
  }

  void _drawMiniTractor(Canvas canvas, Offset origin, {double scale = 1}) {
    final p = Paint()..color = const Color(0xFF2B6F33);
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
    // Body + cab
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-14, -8, 22, 10), const Radius.circular(2)),
      p,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, -16, 10, 10), const Radius.circular(2)),
      p,
    );
    // Exhaust pipe
    canvas.drawRect(const Rect.fromLTWH(-10, -15, 2.4, 8), p);
    // Wheels
    canvas.drawCircle(const Offset(5, 3), 6.5, p);
    canvas.drawCircle(const Offset(-10, 5), 4, p);
    canvas.drawCircle(const Offset(5, 3), 2.5, Paint()..color = const Color(0xFFC2E1AE));
    canvas.restore();
  }

  void _drawLeaf(Canvas canvas, Offset base, double angle, double len, Color color) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);
    final leaf = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.5, -len * 0.45, len, 0)
      ..quadraticBezierTo(len * 0.5, len * 0.45, 0, 0)
      ..close();
    canvas.drawPath(leaf, Paint()..color = color.withValues(alpha: 0.75));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Circular sunrise-over-green-fields badge used in Agri Market headers.
class AgriMarketBadge extends StatelessWidget {
  const AgriMarketBadge({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: const Color(0xFF1B5E20), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B5E20).withValues(alpha: 0.12),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipOval(
          child: CustomPaint(painter: _AgriMarketBadgePainter()),
        ),
      ),
    );
  }
}

class _AgriMarketBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Warm sunrise sky
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF8E1), Color(0xFFE8F5E9)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), sky);

    // Rising sun + rays
    final sunCenter = Offset(w * 0.52, h * 0.42);
    final rayPaint = Paint()
      ..color = const Color(0xFFFFB300).withValues(alpha: 0.45)
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 7; i++) {
      final a = math.pi + (i / 6) * math.pi;
      canvas.drawLine(
        sunCenter + Offset(math.cos(a) * w * 0.2, math.sin(a) * w * 0.2),
        sunCenter + Offset(math.cos(a) * w * 0.34, math.sin(a) * w * 0.34),
        rayPaint,
      );
    }
    canvas.drawCircle(sunCenter, w * 0.15, Paint()..color = const Color(0xFFF5A623));

    // Rolling striped green fields
    final leftHill = Path()
      ..moveTo(0, h * 0.52)
      ..quadraticBezierTo(w * 0.42, h * 0.58, w * 0.65, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(leftHill, Paint()..color = const Color(0xFF4CAF50));

    final rightHill = Path()
      ..moveTo(w * 0.28, h)
      ..quadraticBezierTo(w * 0.62, h * 0.52, w, h * 0.54)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(rightHill, Paint()..color = const Color(0xFF1B5E20));

    // Crisp crop rows
    final rowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032;
    for (final shift in [0.16, 0.3]) {
      final p = Path()
        ..moveTo(w * (0.1 + shift), h)
        ..quadraticBezierTo(w * (0.52 + shift * 0.5), h * 0.68, w, h * (0.64 + shift * 0.3));
      canvas.drawPath(p, rowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Circular graduation-cap-on-book badge used in the Student header.
class StudentCapBadge extends StatelessWidget {
  const StudentCapBadge({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFF0F6FF),
          border: Border.all(color: const Color(0xFFBBD3F7), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF12468F).withValues(alpha: 0.1),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: CustomPaint(painter: _StudentCapBadgePainter()),
      ),
    );
  }
}

class _StudentCapBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Open book base
    final bookLeft = Path()
      ..moveTo(w * 0.5, h * 0.58)
      ..quadraticBezierTo(w * 0.34, h * 0.52, w * 0.2, h * 0.58)
      ..lineTo(w * 0.2, h * 0.72)
      ..quadraticBezierTo(w * 0.36, h * 0.68, w * 0.5, h * 0.76)
      ..close();
    final bookRight = Path()
      ..moveTo(w * 0.5, h * 0.58)
      ..quadraticBezierTo(w * 0.66, h * 0.52, w * 0.8, h * 0.58)
      ..lineTo(w * 0.8, h * 0.72)
      ..quadraticBezierTo(w * 0.64, h * 0.68, w * 0.5, h * 0.76)
      ..close();
    canvas.drawPath(bookLeft, Paint()..color = const Color(0xFF1E6BC8));
    canvas.drawPath(bookRight, Paint()..color = const Color(0xFF12468F));

    // Graduation cap diamond
    final cap = Path()
      ..moveTo(w * 0.5, h * 0.24)
      ..lineTo(w * 0.8, h * 0.39)
      ..lineTo(w * 0.5, h * 0.53)
      ..lineTo(w * 0.2, h * 0.39)
      ..close();
    canvas.drawPath(cap, Paint()..color = const Color(0xFF0A2C5C));

    // Cap band
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.36, h * 0.45, w * 0.28, h * 0.1),
        Radius.circular(w * 0.04),
      ),
      Paint()..color = const Color(0xFF1E6BC8),
    );

    // Tassel
    canvas.drawLine(
      Offset(w * 0.76, h * 0.41),
      Offset(w * 0.76, h * 0.57),
      Paint()
        ..color = const Color(0xFFF2B705)
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Scenic sunlit farmland background painter for the Buyer home hero card.
class BuyerHeroArt extends StatelessWidget {
  const BuyerHeroArt({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: CustomPaint(painter: _BuyerHeroPainter()),
    );
  }
}

class _BuyerHeroPainter extends CustomPainter {
  const _BuyerHeroPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Airy pale morning sky (keeps dark green greeting crisp and readable)
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFE7F0EA),
          Color(0xFFF2F5E8),
          Color(0xFFCDE2CB),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), sky);

    // Distant hazy hills
    final far = Path()
      ..moveTo(0, h * 0.58)
      ..quadraticBezierTo(w * 0.28, h * 0.4, w * 0.58, h * 0.54)
      ..quadraticBezierTo(w * 0.82, h * 0.36, w, h * 0.48)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(far, Paint()..color = const Color(0xFFA9CF97));

    // Sunlit green field
    final mid = Path()
      ..moveTo(0, h * 0.68)
      ..quadraticBezierTo(w * 0.35, h * 0.54, w * 0.72, h * 0.68)
      ..quadraticBezierTo(w * 0.9, h * 0.6, w, h * 0.64)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(mid, Paint()..color = const Color(0xFF66AC54));

    // Little tractor silhouette in the field center-right
    final tx = w * 0.53;
    final ty = h * 0.66;
    final tp = Paint()..color = const Color(0xFF1E5B24);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(tx - 16, ty - 10, 24, 12), const Radius.circular(3)),
      tp,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(tx - 2, ty - 20, 12, 12), const Radius.circular(2)),
      tp,
    );
    canvas.drawCircle(Offset(tx + 5, ty + 4), 8, tp);
    canvas.drawCircle(Offset(tx - 12, ty + 6), 5, tp);
    canvas.drawCircle(Offset(tx + 5, ty + 4), 3.2, Paint()..color = const Color(0xFFF2C94C));

    // Deep lush foreground crops
    final near = Path()
      ..moveTo(0, h * 0.8)
      ..quadraticBezierTo(w * 0.36, h * 0.7, w * 0.7, h * 0.84)
      ..quadraticBezierTo(w * 0.88, h * 0.76, w, h * 0.8)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      near,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3E8E41), Color(0xFF1B5E20)],
        ).createShader(Rect.fromLTWH(0, h * 0.7, w, h * 0.3)),
    );

    // Subtle soft glow under the top-left greeting so dark text stays high contrast
    final readability = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.7, -0.5),
        radius: 0.95,
        colors: [Color(0xCCEEF5EB), Color(0x00EEF5EB)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), readability);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Graduation cap resting on stacked books for the Student home hero banner.
class StudentHeroArt extends StatelessWidget {
  const StudentHeroArt({super.key, this.size = 112});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size * 0.88,
        child: CustomPaint(painter: _StudentHeroArtPainter()),
      ),
    );
  }
}

class _StudentHeroArtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft glow behind the books
    canvas.drawCircle(
      Offset(w * 0.56, h * 0.54),
      w * 0.42,
      Paint()..color = const Color(0xFF4DA3FF).withValues(alpha: 0.2),
    );

    // Bottom hardcover book
    final b1 = Path()
      ..moveTo(w * 0.14, h * 0.72)
      ..lineTo(w * 0.74, h * 0.62)
      ..lineTo(w * 0.9, h * 0.74)
      ..lineTo(w * 0.3, h * 0.86)
      ..close();
    canvas.drawPath(b1, Paint()..color = const Color(0xFFDCEBFF));
    final b1Spine = Path()
      ..moveTo(w * 0.14, h * 0.72)
      ..lineTo(w * 0.3, h * 0.86)
      ..lineTo(w * 0.3, h * 0.94)
      ..lineTo(w * 0.14, h * 0.8)
      ..close();
    canvas.drawPath(b1Spine, Paint()..color = const Color(0xFF2B6FD0));
    final b1Pages = Path()
      ..moveTo(w * 0.3, h * 0.86)
      ..lineTo(w * 0.9, h * 0.74)
      ..lineTo(w * 0.9, h * 0.82)
      ..lineTo(w * 0.3, h * 0.94)
      ..close();
    canvas.drawPath(b1Pages, Paint()..color = Colors.white);

    // Top hardcover book
    final b2 = Path()
      ..moveTo(w * 0.2, h * 0.56)
      ..lineTo(w * 0.72, h * 0.48)
      ..lineTo(w * 0.86, h * 0.59)
      ..lineTo(w * 0.34, h * 0.68)
      ..close();
    canvas.drawPath(b2, Paint()..color = const Color(0xFFF3F8FF));
    final b2Spine = Path()
      ..moveTo(w * 0.2, h * 0.56)
      ..lineTo(w * 0.34, h * 0.68)
      ..lineTo(w * 0.34, h * 0.76)
      ..lineTo(w * 0.2, h * 0.64)
      ..close();
    canvas.drawPath(b2Spine, Paint()..color = const Color(0xFF144B9E));
    final b2Pages = Path()
      ..moveTo(w * 0.34, h * 0.68)
      ..lineTo(w * 0.86, h * 0.59)
      ..lineTo(w * 0.86, h * 0.66)
      ..lineTo(w * 0.34, h * 0.76)
      ..close();
    canvas.drawPath(b2Pages, Paint()..color = const Color(0xFFEAF2FF));

    // Graduation cap crown
    final crown = Path()
      ..moveTo(w * 0.34, h * 0.35)
      ..lineTo(w * 0.34, h * 0.49)
      ..quadraticBezierTo(w * 0.54, h * 0.56, w * 0.74, h * 0.47)
      ..lineTo(w * 0.74, h * 0.33)
      ..close();
    canvas.drawPath(crown, Paint()..color = const Color(0xFF0A244D));

    // Graduation cap mortarboard diamond
    final board = Path()
      ..moveTo(w * 0.54, h * 0.14)
      ..lineTo(w * 0.9, h * 0.29)
      ..lineTo(w * 0.54, h * 0.43)
      ..lineTo(w * 0.18, h * 0.29)
      ..close();
    canvas.drawPath(
      board,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1F4E8C), Color(0xFF092147)],
        ).createShader(Rect.fromLTWH(w * 0.18, h * 0.14, w * 0.72, h * 0.3)),
    );

    // Golden tassel button + hanging string
    canvas.drawCircle(Offset(w * 0.54, h * 0.28), 3.2, Paint()..color = const Color(0xFFF2B705));
    final tasselLine = Path()
      ..moveTo(w * 0.54, h * 0.28)
      ..lineTo(w * 0.78, h * 0.35)
      ..lineTo(w * 0.78, h * 0.52);
    canvas.drawPath(
      tasselLine,
      Paint()
        ..color = const Color(0xFFF2B705)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.75, h * 0.51, w * 0.06, h * 0.11),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFF2B705),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
