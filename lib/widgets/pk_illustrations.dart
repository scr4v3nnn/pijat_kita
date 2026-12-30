import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Latar peta ilustrasi (tanpa label) untuk layar Lokasi & Lacak.
class PkMapCanvas extends StatelessWidget {
  const PkMapCanvas({super.key, this.route = false});

  /// Gambar rute putus-putus dari titik jemput ke tujuan (layar Lacak).
  final bool route;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MapPainter(route: route),
      size: Size.infinite,
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({required this.route});

  final bool route;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.clipRect(rect);

    // Dasar peta.
    canvas.drawRect(rect, Paint()..color = const Color(0xFFDCE7FB));

    // Taman / blok hijau.
    final Paint park = Paint()..color = const Color(0xFFCDEBD8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-20, size.height * 0.62, size.width * 0.42, 90),
        const Radius.circular(26),
      ),
      park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.68, -18, size.width * 0.4, 76),
        const Radius.circular(24),
      ),
      park,
    );

    // Sungai melengkung.
    final Path river = Path()
      ..moveTo(-20, size.height * 0.30)
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.20,
        size.width * 0.55,
        size.height * 0.48,
        size.width + 20,
        size.height * 0.36,
      );
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFC3D9F8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round,
    );

    // Blok bangunan (kisi miring).
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.16);
    canvas.translate(-size.width, -size.height);

    final Paint block = Paint()..color = const Color(0xFFD2DFF8);
    const double cell = 54;
    for (int r = 0; r < 16; r++) {
      for (int c = 0; c < 16; c++) {
        final double x = c * cell - 40;
        final double y = r * cell - 40;
        if ((r + c) % 5 == 0) continue;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 8, y + 8, cell - 16, cell - 16),
            const Radius.circular(5),
          ),
          block,
        );
      }
    }

    // Jalan utama (lebih lebar, putih kebiruan).
    final Paint road = Paint()
      ..color = const Color(0xFFF4F8FF)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final double y in <double>[
      size.height * 0.55,
      size.height * 1.05,
      size.height * 1.55,
    ]) {
      canvas.drawLine(
        Offset(-40, y),
        Offset(size.width * 2, y),
        road..strokeWidth = 13,
      );
    }
    for (final double x in <double>[
      size.width * 0.30,
      size.width * 0.85,
      size.width * 1.40,
      size.width * 1.95,
    ]) {
      canvas.drawLine(
        Offset(x, -40),
        Offset(x, size.height * 2),
        road..strokeWidth = 10,
      );
    }
    canvas.restore();

    if (route) {
      // Rute putus-putus dari kanan bawah ke kiri atas.
      final Path path = Path()
        ..moveTo(size.width * 0.72, size.height * 0.72)
        ..cubicTo(
          size.width * 0.60,
          size.height * 0.40,
          size.width * 0.44,
          size.height * 0.58,
          size.width * 0.34,
          size.height * 0.34,
        );
      final Paint dash = Paint()
        ..color = PkColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;
      _drawDashed(canvas, path, dash, 10, 8);
    }
  }

  void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint,
    double dash,
    double gap,
  ) {
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) => old.route != route;
}

/// Ilustrasi ruang spa untuk kartu utama di Beranda (pengganti foto).
class SpaRoomImage extends StatelessWidget {
  const SpaRoomImage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _SpaPainter(), size: Size.infinite);
  }
}

class _SpaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect rect = Offset.zero & size;
    canvas.clipRect(rect);

    // Dinding hangat.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFF4E7D6), Color(0xFFE2CBAE)],
        ).createShader(rect),
    );

    // Panel kayu vertikal di sisi kanan.
    final Paint wood = Paint()..color = const Color(0xFFB98A5C);
    double x = w * 0.60;
    int i = 0;
    while (x < w) {
      wood.color = i.isEven ? const Color(0xFFC39264) : const Color(0xFFAD7C4E);
      canvas.drawRect(Rect.fromLTWH(x, 0, w * 0.055, h), wood);
      x += w * 0.066;
      i++;
    }

    // Jendela lengkung dengan cahaya lembut di kiri.
    final Path arch = Path()
      ..moveTo(w * 0.04, h * 0.86)
      ..lineTo(w * 0.04, h * 0.32)
      ..arcToPoint(
        Offset(w * 0.34, h * 0.32),
        radius: Radius.circular(w * 0.15),
      )
      ..lineTo(w * 0.34, h * 0.86)
      ..close();
    canvas.drawPath(
      arch,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFF8EC), Color(0xFFF7E3C4)],
        ).createShader(rect),
    );

    // Tirai tipis.
    final Paint curtain = Paint()..color = Colors.white.withValues(alpha: 0.55);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.0, 0, w * 0.09, h * 0.92),
        const Radius.circular(8),
      ),
      curtain,
    );

    // Lantai kayu.
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.78, w, h * 0.22),
      Paint()..color = const Color(0xFFC29A72),
    );

    // Ranjang pijat dengan seprai putih.
    final RRect bed = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.30, h * 0.60, w * 0.52, h * 0.26),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      bed.shift(const Offset(0, 6)),
      Paint()..color = const Color(0x33000000),
    );
    canvas.drawRRect(bed, Paint()..color = const Color(0xFFFDFBF7));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.30, h * 0.60, w * 0.52, h * 0.07),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFFF3EBDD),
    );

    // Handuk gulung di atas ranjang.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.64, h * 0.515, w * 0.12, h * 0.085),
        const Radius.circular(16),
      ),
      Paint()..color = const Color(0xFFF7F2E8),
    );

    // Tanaman hijau di kiri bawah.
    final Paint leaf = Paint()..color = const Color(0xFF6E9C79);
    final Paint leafDark = Paint()..color = const Color(0xFF4E7B5C);
    final Offset pot = Offset(w * 0.16, h * 0.82);
    for (final List<double> spec in <List<double>>[
      <double>[-0.9, 1.0, 0.10, 0.34, 0],
      <double>[-0.35, 1.0, 0.11, 0.40, 1],
      <double>[0.25, 1.0, 0.10, 0.36, 0],
      <double>[0.8, 0.9, 0.09, 0.30, 1],
    ]) {
      canvas.save();
      canvas.translate(pot.dx, pot.dy);
      canvas.rotate(spec[0]);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -h * spec[3] * 0.5),
          width: w * spec[2],
          height: h * spec[3],
        ),
        spec[4] == 1 ? leafDark : leaf,
      );
      canvas.restore();
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.80, w * 0.16, h * 0.16),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFD9C3A6),
    );

    // Meja samping gelap + lilin aromaterapi.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.84, h * 0.72, w * 0.14, h * 0.26),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF5A4433),
    );
    final Offset candle = Offset(w * 0.905, h * 0.655);
    canvas.drawCircle(
      candle,
      h * 0.11,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFD79A).withValues(alpha: 0.75),
            const Color(0x00FFD79A),
          ],
        ).createShader(Rect.fromCircle(center: candle, radius: h * 0.11)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: candle, width: w * 0.045, height: h * 0.07),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFFF4DE),
    );

    // Gradasi gelap di bawah agar chip putih terbaca.
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.66, w, h * 0.34),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0x001F2937), Color(0x991F2937)],
        ).createShader(Rect.fromLTWH(0, h * 0.66, w, h * 0.34)),
    );
  }

  @override
  bool shouldRepaint(covariant _SpaPainter old) => false;
}
