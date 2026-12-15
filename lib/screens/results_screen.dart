import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/store.dart';
import '../data/books.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final light = store.lightReading;
        final fg = light ? const Color(0xFF1A1A1A) : C.text;
        final sub = light ? Colors.black54 : C.muted;
        final res = store.results;
        final total = res.length;
        double avg = 0;
        int best = 0;
        for (final e in res) {
          final p = (e['percent'] as num?)?.toInt() ?? 0;
          avg += p;
          if (p > best) best = p;
        }
        if (total > 0) avg /= total;
        return Scaffold(
          appBar: AppBar(title: const Text('لوحة التقدم')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(child: _StatCard(label: 'محاولات', value: '$total', fg: fg, sub: sub, light: light)),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(label: 'المتوسط', value: '${avg.round()}%', fg: fg, sub: sub, light: light)),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(label: 'الأفضل', value: '$best%', fg: fg, sub: sub, light: light)),
                ],
              ),
              const SizedBox(height: 18),
              Text('تقدم الكتب', style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...kBooks.map((b) {
                final p = store.bookProgress(b);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(b.title, style: TextStyle(color: fg, fontSize: 12))),
                          Text('${(p * 100).round()}%', style: mono(size: 11, color: C.neon)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: p,
                          minHeight: 6,
                          backgroundColor: light ? const Color(0xFFE9ECF1) : C.card2,
                          color: C.neon,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
              Text('آخر النتائج', style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (res.isEmpty)
                Text('لا توجد نتائج بعد', style: TextStyle(color: sub))
              else
                ...res.map((e) {
                  final r = Map<String, dynamic>.from(e as Map);
                  final bookId = r['book']?.toString() ?? '';
                  String title = 'اختبار';
                  for (final b in kBooks) {
                    if (b.id == bookId) title = b.title;
                  }
                  final percent = (r['percent'] as num?)?.toInt() ?? 0;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: light ? Colors.white : C.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: light ? const Color(0xFFE2E5EA) : C.line),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.quiz_outlined, color: percent >= 70 ? C.neon : C.purple),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text('${r['score']} / ${r['total']}', style: TextStyle(color: sub, fontSize: 11)),
                            ],
                          ),
                        ),
                        Text('$percent%', style: mono(size: 14, color: percent >= 70 ? C.neon : C.purple)),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color fg;
  final Color sub;
  final bool light;
  const _StatCard({required this.label, required this.value, required this.fg, required this.sub, required this.light});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: light ? Colors.white : C.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: light ? const Color(0xFFE2E5EA) : C.line),
      ),
      child: Column(
        children: [
          Text(value, style: mono(size: 18, color: C.neon)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: sub, fontSize: 11)),
        ],
      ),
    );
  }
}
