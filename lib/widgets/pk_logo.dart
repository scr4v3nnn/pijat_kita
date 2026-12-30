import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Logo PijatKita versi baru:
/// sekuntum teratai (3 kelopak) yang "ditadah" lengkung telapak tangan,
/// plus satu kilau kecil di kanan atas — mewakili kehangatan sentuhan,
/// ketenangan, dan kepekaan taktil terapis netra.
///
/// Digambar sebagai vektor (CustomPainter) supaya tajam di semua ukuran.
class PkLogoGlyph extends StatelessWidget {
  const PkLogoGlyph({
    super.key,
    this.size = 48,
    this.topColor = const Color(0xFF8FF0E2),
    this.bottomColor = PkColors.tealBright,
    this.accentColor = Colors.white,
  });

  final double size;
  final Color topColor;
  final Color bottomColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _PkLogoGlyphPainter(
          topColor: topColor,
          bottomColor: bottomColor,
          accentColor: accentColor,
        ),
      ),
    );
  }
}

class _PkLogoGlyphPainter extends CustomPainter {
  const _PkLogoGlyphPainter({
    required this.topColor,
    required this.bottomColor,
    required this.accentColor,
  });

  final Color topColor;
  final Color bottomColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;

    // ---- Kelopak tengah ----
    final Path centerPetal = Path()
      ..moveTo(0.50 * s, 0.90 * s)
      ..cubicTo(0.39 * s, 0.73 * s, 0.35 * s, 0.50 * s, 0.50 * s, 0.22 * s)
      ..cubicTo(0.65 * s, 0.50 * s, 0.61 * s, 0.73 * s, 0.50 * s, 0.90 * s)
      ..close();

    // ---- Kelopak kiri ----
    final Path leftPetal = Path()
      ..moveTo(0.50 * s, 0.86 * s)
      ..cubicTo(0.34 * s, 0.82 * s, 0.18 * s, 0.70 * s, 0.14 * s, 0.44 * s)
      ..cubicTo(0.32 * s, 0.47 * s, 0.45 * s, 0.58 * s, 0.50 * s, 0.78 * s)
      ..close();

    // ---- Kelopak kanan (cermin kelopak kiri) ----
    final Path rightPetal = Path()
      ..moveTo(0.50 * s, 0.86 * s)
      ..cubicTo(0.66 * s, 0.82 * s, 0.82 * s, 0.70 * s, 0.86 * s, 0.44 * s)
      ..cubicTo(0.68 * s, 0.47 * s, 0.55 * s, 0.58 * s, 0.50 * s, 0.78 * s)
      ..close();

    final Paint petalPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[topColor, bottomColor],
      ).createShader(Rect.fromLTWH(0, 0.2 * s, s, 0.72 * s));

    // Kelopak samping lebih lembut (opasitas 82%) agar fokus ke kelopak tengah.
    final Paint sidePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Color.lerp(
        topColor,
        bottomColor,
        0.35,
      )!.withValues(alpha: 0.82);

    canvas.drawPath(leftPetal, sidePaint);
    canvas.drawPath(rightPetal, sidePaint);
    canvas.drawPath(centerPetal, petalPaint);

    // ---- Lengkung telapak tangan (menggendong teratai) ----
    final Paint palmPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.055 * s, 1.4)
      ..strokeCap = StrokeCap.round
      ..color = accentColor.withValues(alpha: 0.92);
    final Path palm = Path()
      ..moveTo(0.20 * s, 0.82 * s)
      ..quadraticBezierTo(0.50 * s, 1.03 * s, 0.80 * s, 0.82 * s);
    canvas.drawPath(palm, palmPaint);

    // ---- Kilau (sparkle) ----
    final double cx = 0.80 * s, cy = 0.20 * s, r = 0.085 * s;
    final Path sparkle = Path()
      ..moveTo(cx, cy - r)
      ..quadraticBezierTo(cx, cy, cx + r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy + r)
      ..quadraticBezierTo(cx, cy, cx - r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy - r)
      ..close();
    canvas.drawPath(sparkle, Paint()..color = accentColor);
  }

  @override
  bool shouldRepaint(covariant _PkLogoGlyphPainter old) {
    return old.topColor != topColor ||
        old.bottomColor != bottomColor ||
        old.accentColor != accentColor;
  }
}

/// Ubin logo (squircle bergradasi) — dipakai di splash & app bar.
class PkLogoTile extends StatelessWidget {
  const PkLogoTile({
    super.key,
    this.size = 96,
    this.glow = false,
    this.radiusFactor = 0.27,
  });

  final double size;
  final bool glow;
  final double radiusFactor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * radiusFactor),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF1E6169), Color(0xFF0B3138)],
        ),
        border: Border.all(
          color: PkColors.mint.withValues(alpha: 0.22),
          width: 1,
        ),
        boxShadow: glow
            ? <BoxShadow>[
                BoxShadow(
                  color: PkColors.tealBright.withValues(alpha: 0.38),
                  blurRadius: size * 0.55,
                  spreadRadius: size * 0.04,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: size * 0.25,
                  offset: Offset(0, size * 0.08),
                ),
              ]
            : null,
      ),
      child: PkLogoGlyph(size: size * 0.64),
    );
  }
}

/// Logo + wordmark "PijatKita" untuk latar terang.
class PkWordmark extends StatelessWidget {
  const PkWordmark({
    super.key,
    this.size = 40,
    this.showTile = true,
    this.textSize,
  });

  final double size;
  final bool showTile;
  final double? textSize;

  @override
  Widget build(BuildContext context) {
    final double fs = textSize ?? size * 0.48;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showTile) PkLogoTile(size: size) else PkLogoGlyph(size: size),
        SizedBox(width: size * 0.28),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontFamily: PkTheme.fontFamily,
              fontSize: fs,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: PkColors.ink,
            ),
            children: const <InlineSpan>[
              TextSpan(text: 'Pijat'),
              TextSpan(
                text: 'Kita',
                style: TextStyle(color: PkColors.teal),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
