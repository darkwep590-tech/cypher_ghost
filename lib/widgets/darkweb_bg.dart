import 'dart:math';
import 'package:flutter/material.dart';

class DarkWebBg extends StatefulWidget {
  const DarkWebBg({super.key});
  @override
  State<DarkWebBg> createState() => _DarkWebBgState();
}

class _DarkWebBgState extends State<DarkWebBg> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  }
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => CustomPaint(painter: _P(_c.value), child: const SizedBox.expand()),
    );
  }
}

class _P extends CustomPainter {
  final double t;
  _P(this.t);
  @override
  void paint(Canvas c, Size s) {
    final bg = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF000000), Color(0xFF07010A), Color(0xFF0A0E1A)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, s.width, s.height));
    c.drawRect(Rect.fromLTWH(0, 0, s.width, s.height), bg);

    final web = Paint()..color = const Color(0x33FF2A4D)..strokeWidth = 0.7;
    for (int i = 0; i < 18; i++) {
      final y = s.height * (i / 18);
      c.drawLine(Offset(0, y + sin(t * 6.28 + i) * 8), Offset(s.width, y + sin(t * 6.28 + i + 1) * 8), web);
    }
    final web2 = Paint()..color = const Color(0x2200E5A0)..strokeWidth = 0.5;
    for (int i = 0; i < 12; i++) {
      final x = s.width * (i / 12);
      c.drawLine(Offset(x + sin(t * 6.28 + i) * 10, 0), Offset(x + cos(t * 6.28 + i) * 10, s.height), web2);
    }
    final rnd = Random(7);
    for (int i = 0; i < 10; i++) {
      final yy = rnd.nextDouble() * s.height;
      final h = 1 + rnd.nextDouble() * 2;
      final p = Paint()..color = (i % 2 == 0 ? const Color(0x22FF2A4D) : const Color(0x2200E5A0));
      c.drawRect(Rect.fromLTWH(0, yy, s.width * (0.2 + rnd.nextDouble() * 0.8), h), p);
    }
    final center = Offset(s.width / 2, s.height * 0.42);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x18FFFFFF)
      ..strokeWidth = 0.8;
    for (int i = 1; i <= 5; i++) {
      c.drawCircle(center, i * 38.0 + sin(t * 6.28) * 2, ring);
    }
    final drip = Paint()..color = const Color(0x55FF2A4D)..strokeWidth = 1.2;
    for (int i = 0; i < 8; i++) {
      final x = s.width * (i / 8) + 10;
      final len = 40 + rnd.nextDouble() * 80;
      c.drawLine(Offset(x, 0), Offset(x, len), drip);
    }
  }
  @override
  bool shouldRepaint(covariant _P old) => old.t != t;
}
