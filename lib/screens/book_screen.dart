import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';
import '../services/store.dart';
import '../widgets/cover_art.dart';
import 'lesson_screen.dart';
import 'quiz_screen.dart';

class BookScreen extends StatelessWidget {
  final Book book;
  const BookScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final light = store.lightReading;
        final fg = light ? const Color(0xFF1A1A1A) : C.text;
        final sub = light ? Colors.black54 : C.muted;
        return Scaffold(
          appBar: AppBar(title: Text(book.title)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(height: 120, width: double.infinity, child: CoverArt(code: book.code)),
              ),
              const SizedBox(height: 12),
              Text(book.subtitle, style: mono(size: 12, color: C.neon)),
              const SizedBox(height: 8),
              Text(book.desc, style: TextStyle(color: sub, fontSize: 13, height: 1.6)),
              const SizedBox(height: 16),
              ...book.lessons.map((l) {
                final done = store.isDone(book.id, l.id);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: light ? Colors.white : C.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: light ? const Color(0xFFE2E5EA) : C.line),
                  ),
                  child: ListTile(
                    leading: Icon(
                      done ? Icons.check_circle : Icons.play_circle_outline,
                      color: done ? C.neon : C.purple,
                    ),
                    title: Text(l.title, style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: Text('${l.pages.length} صفحات • ${l.questions.length} أسئلة',
                        style: TextStyle(color: sub, fontSize: 11)),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => LessonScreen(book: book, lesson: l))),
                  ),
                );
              }),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => QuizScreen(book: book))),
                icon: const Icon(Icons.quiz_outlined),
                label: const Text('اختبار شامل للكتاب'),
              ),
            ],
          ),
        );
      },
    );
  }
}
