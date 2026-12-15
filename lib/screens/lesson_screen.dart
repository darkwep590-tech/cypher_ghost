import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';
import '../services/store.dart';
import '../widgets/contact_card.dart';
import '../widgets/credits.dart';
import 'quiz_screen.dart';

class LessonScreen extends StatefulWidget {
  final Book book;
  final Lesson lesson;
  const LessonScreen({super.key, required this.book, required this.lesson});
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final PageController _pc;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _page = Store.I.pageOf(widget.book.id, widget.lesson.id);
    if (_page >= widget.lesson.pages.length) _page = widget.lesson.pages.length - 1;
    if (_page < 0) _page = 0;
    _pc = PageController(initialPage: _page);
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int p) {
    if (p < 0 || p >= widget.lesson.pages.length) return;
    _pc.animateToPage(p, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    final l = widget.lesson;
    final light = store.lightReading;
    final fg = light ? const Color(0xFF1A1A1A) : C.text;
    final sub = light ? Colors.black54 : C.muted;
    final last = _page == l.pages.length - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.title, style: const TextStyle(fontSize: 14)),
        actions: [
          IconButton(
            icon: Icon(store.isBookmarked(widget.book.id, l.id) ? Icons.bookmark : Icons.bookmark_outline, color: C.neon),
            onPressed: () => store.toggleBookmark(widget.book.id, l.id),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_page + 1) / l.pages.length,
            minHeight: 3,
            backgroundColor: light ? const Color(0xFFE9ECF1) : C.card2,
            color: C.neon,
          ),
          Expanded(
            child: PageView.builder(
              controller: _pc,
              itemCount: l.pages.length,
              onPageChanged: (p) {
                setState(() => _page = p);
                store.savePage(widget.book.id, l.id, p);
              },
              itemBuilder: (context, i) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.pages[i], style: TextStyle(color: fg, fontSize: 15, height: 1.9)),
                      if (i == l.pages.length - 1) ...[
                        const SizedBox(height: 24),
                        ContactCard(light: light),
                        const SizedBox(height: 8),
                        CreditsText(compact: true, light: light),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: light ? Colors.white : C.card2,
              border: Border(top: BorderSide(color: light ? const Color(0xFFE2E5EA) : C.line)),
            ),
            child: Row(
              children: [
                IconButton(onPressed: _page > 0 ? () => _go(_page - 1) : null, icon: const Icon(Icons.arrow_forward)),
                Expanded(child: Center(child: Text('${_page + 1} / ${l.pages.length}', style: mono(size: 12, color: sub)))),
                last
                    ? FilledButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(
                            builder: (_) => QuizScreen(book: widget.book, lesson: l),
                          ));
                        },
                        child: const Text('الدخول إلى اختبار الدرس'),
                      )
                    : IconButton(onPressed: () => _go(_page + 1), icon: const Icon(Icons.arrow_back)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
