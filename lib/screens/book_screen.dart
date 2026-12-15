import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';
import '../services/store.dart';
import '../widgets/cover_art.dart';
import 'lesson_screen.dart';
import 'quiz_screen.dart';

class BookScreen extends StatefulWidget {
  final Book book;
  const BookScreen({super.key, required this.book});
  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final light = store.lightReading;
        final fg = light ? const Color(0xFF1A1A1A) : C.text;
        final sub = light ? Colors.black54 : C.muted;
        final book = widget.book;
        final lessons = book.lessons.where((l) => _q.isEmpty || l.title.contains(_q)).toList();
        final last = store.lastLesson(book);
        return Scaffold(
          appBar: AppBar(title: Text(book.title)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(height: 130, width: double.infinity, child: CoverArt(code: book.code)),
              ),
              const SizedBox(height: 12),
              Text(book.subtitle, style: mono(size: 12, color: C.neon)),
              const SizedBox(height: 8),
              Text(book.desc, style: TextStyle(color: sub, fontSize: 13, height: 1.6)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: store.bookProgress(book),
                        minHeight: 7,
                        backgroundColor: light ? const Color(0xFFE9ECF1) : C.card2,
                        color: C.neon,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('${(store.bookProgress(book) * 100).round()}%', style: mono(size: 12, color: C.neon)),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  final target = last ?? (book.lessons.isNotEmpty ? book.lessons.first : null);
                  if (target != null) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(book: book, lesson: target)));
                  }
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(last != null ? 'متابعة القراءة: ${last.title}' : 'ابدأ القراءة'),
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => _q = v.trim()),
                style: TextStyle(color: fg, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'ابحث في الفهرس...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: light ? Colors.white : C.card2,
                ),
              ),
              const SizedBox(height: 14),
              Text('فهرس الكتاب', style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...lessons.map((l) {
                final idx = book.lessons.indexOf(l) + 1;
                final done = store.isDone(book.id, l.id);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: light ? Colors.white : C.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: light ? const Color(0xFFE2E5EA) : C.line),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: done ? C.neon.withOpacity(.18) : C.purple.withOpacity(.18),
                      child: Text('$idx', style: mono(size: 11, color: done ? C.neon : C.purple)),
                    ),
                    title: Text(l.title, style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: Text('${l.pages.length} صفحات • ${l.questions.length} أسئلة', style: TextStyle(color: sub, fontSize: 11)),
                    trailing: Icon(done ? Icons.check_circle : Icons.chevron_left, color: done ? C.neon : sub),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(book: book, lesson: l))),
                  ),
                );
              }),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(book: book))),
                icon: const Icon(Icons.quiz_outlined),
                label: const Text('اختبار الكتاب الشامل (30 سؤال)'),
              ),
              const SizedBox(height: 6),
              Center(child: Text('النجاح يتطلب 70% أو أكثر', style: TextStyle(color: sub, fontSize: 11))),
            ],
          ),
        );
      },
    );
  }
}
