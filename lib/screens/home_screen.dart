import 'package:flutter/material.dart';
import '../data/books.dart';
import '../models.dart';
import '../theme.dart';
import '../services/store.dart';
import '../widgets/cover_art.dart';
import '../widgets/credits.dart';
import '../widgets/contact_card.dart';
import 'book_screen.dart';
import 'bookmarks_screen.dart';
import 'results_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final light = store.lightReading;
        return Scaffold(
          backgroundColor: light ? const Color(0xFFF4F5F7) : C.bg,
          appBar: AppBar(
            title: const Text('Cypher & Ghost'),
            actions: [
              IconButton(
                icon: const Icon(Icons.bookmark_outline),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const BookmarksScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.insights_outlined),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ResultsScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen())),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...kBooks.map((b) => _BookCard(book: b, light: light)),
              const SizedBox(height: 8),
              ContactCard(light: light),
              const SizedBox(height: 6),
              CreditsText(light: light),
            ],
          ),
        );
      },
    );
  }
}

class _BookCard extends StatelessWidget {
  final Book book;
  final bool light;
  const _BookCard({required this.book, this.light = false});

  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    final progress = store.bookProgress(book);
    final last = store.lastLesson(book);
    final fg = light ? const Color(0xFF1A1A1A) : C.text;
    final sub = light ? Colors.black54 : C.muted;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: light ? Colors.white : C.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: light ? const Color(0xFFE2E5EA) : C.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => BookScreen(book: book))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              child: SizedBox(height: 110, width: double.infinity, child: CoverArt(code: book.code)),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(book.subtitle, style: TextStyle(color: sub, fontSize: 12)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: light ? const Color(0xFFE9ECF1) : C.card2,
                            color: C.neon,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text('${(progress * 100).round()}%', style: mono(size: 12, color: C.neon)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.check_circle_outline, size: 14, color: sub),
                      const SizedBox(width: 4),
                      Text('${store.doneCount(book)} / ${book.lessons.length} دروس',
                          style: TextStyle(color: sub, fontSize: 11)),
                      const Spacer(),
                      Text(
                        last == null ? 'ابدأ الآن' : 'أكمل: ${last.title}',
                        style: mono(size: 11, color: C.neon),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
