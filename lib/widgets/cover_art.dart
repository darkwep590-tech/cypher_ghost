import 'package:flutter/material.dart';
import '../theme.dart';

class CoverArt extends StatelessWidget {
  final String code;
  final Color accent;

  const CoverArt({super.key, required this.code, this.accent = C.neon});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF05070D), Color(0xFF0E1626)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _GridPainter(accent))),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield_outlined, color: accent, size: 34),
                const SizedBox(height: 8),
                Text(code, style: mono(size: 13, color: accent, spacing: 2)),
                const SizedBox(height: 4),
                Text('CYPHER & GHOST', style: mono(size: 9, color: C.muted, spacing: 2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color accent;
  _GridPainter(this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = accent.withOpacity(0.12)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 22) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => oldDelegate.accent != accent;
}
