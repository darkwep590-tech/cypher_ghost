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
        return Scaffold(
          appBar: AppBar(title: const Text('النتائج')),
          body: res.isEmpty
              ? Center(child: Text('لا توجد نتائج بعد', style: TextStyle(color: sub)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: res.length,
                  itemBuilder: (context, i) {
                    final r = Map<String, dynamic>.from(res[i] as Map);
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
                          Icon(Icons.quiz_outlined, color: percent >= 50 ? C.neon : C.purple),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title,
                                    style: TextStyle(
                                        color: fg, fontSize: 13, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text('${r['score']} / ${r['total']}',
                                    style: TextStyle(color: sub, fontSize: 11)),
                              ],
                            ),
                          ),
                          Text('$percent%',
                              style: mono(size: 14, color: percent >= 50 ? C.neon : C.purple)),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
