import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Smooth orange line chart used in Today's Overview (Mon-Sun).
class WeeklyRevenueChart extends StatelessWidget {
  const WeeklyRevenueChart({
    super.key,
    required this.values,
    required this.labels,
    required this.activeIndex,
  });

  final List<double> values;
  final List<String> labels;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: CustomPaint(
            painter: _LinePainter(values: values),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(labels.length, (i) {
            final active = i == activeIndex;
            return Expanded(
              child: Center(
                child: active
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: const BoxDecoration(
                              color: Color(0xFFFA771C),
                              borderRadius: BorderRadius.all(Radius.circular(20)),
                            ),
                            child: Text(
                              labels[i],
                              maxLines: 1,
                              softWrap: false,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        : Text(
                            labels[i],
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({required this.values});

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final n = values.length;
    if (n < 2) return;
    const topPad = 8.0;
    const bottomPad = 6.0;
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final minV = values.reduce((a, b) => a < b ? a : b);
    final range = (maxV - minV).abs() < 0.001 ? 1.0 : maxV - minV;

    double xAt(int i) => size.width * (i / (n - 1));
    double yAt(double v) =>
        topPad + (1 - (v - minV) / range) * (size.height - topPad - bottomPad);

    final gridPaint = Paint()
      ..color = const Color(0x1F9AA5B1)
      ..strokeWidth = 1;
    for (var i = 0; i < n; i++) {
      final x = xAt(i);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    final pts = [for (var i = 0; i < n; i++) Offset(xAt(i), yAt(values[i]))];

    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (var i = 0; i < n - 1; i++) {
      final p0 = pts[i == 0 ? 0 : i - 1];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = pts[i + 2 > n - 1 ? n - 1 : i + 2];
      final c1 = Offset(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
      );
      final c2 = Offset(
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
      );
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }

    final linePaint = Paint()
      ..color = const Color(0xFFFF7A1A)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, linePaint);

    final dotFill = Paint()..color = const Color(0xFFFF7A1A);
    final dotStroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (final p in pts) {
      canvas.drawCircle(p, 4.2, dotFill);
      canvas.drawCircle(p, 4.2, dotStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) =>
      oldDelegate.values != values;
}

/// Mini ascending bars used in the Your Performance card.
class PerformanceBars extends StatelessWidget {
  const PerformanceBars({super.key, required this.bars});

  final List<double> bars;

  @override
  Widget build(BuildContext context) {
    const colors = [
      Color(0xFFFFB020),
      Color(0xFFFFC53D),
      Color(0xFFFF9E1B),
      Color(0xFFFF8A00),
      Color(0xFFFFD60A),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(bars.length, (i) {
        final h = 14.0 + 34.0 * bars[i].clamp(0.1, 1.0);
        return Padding(
          padding: const EdgeInsets.only(right: 3),
          child: Container(
            width: 6,
            height: h,
            decoration: BoxDecoration(
              color: colors[i % colors.length],
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );
      }),
    );
  }
}

/// Faint mandala-style decoration painted on the navy header.
class HeaderPatternPainter extends CustomPainter {
  const HeaderPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x14FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    void mandala(Offset c, double r) {
      canvas.drawCircle(c, r, paint);
      canvas.drawCircle(c, r * 0.62, paint);
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        final inner = Offset(
          c.dx + r * 0.62 * math.cos(a),
          c.dy + r * 0.62 * math.sin(a),
        );
        final outer = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
        canvas.drawLine(inner, outer, paint);
      }
    }

    mandala(Offset(size.width * 0.62, size.height * 0.18), 34);
    mandala(Offset(size.width * 0.86, size.height * 0.52), 22);
    mandala(Offset(size.width * 0.30, size.height * 0.10), 16);
  }

  @override
  bool shouldRepaint(covariant HeaderPatternPainter oldDelegate) => false;
}
