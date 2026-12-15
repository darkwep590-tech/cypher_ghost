import 'package:flutter/material.dart';
import '../data/books.dart';
import '../theme.dart';
import '../services/store.dart';
import 'lesson_screen.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Store.I;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final light = store.lightReading;
        final fg = light ? const Color(0xFF1A1A1A) : C.text;
        final items = <Widget>[];
        for (final b in kBooks) {
          for (final l in b.lessons) {
            if (store.isBookmarked(b.id, l.id)) {
              items.add(Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: light ? Colors.white : C.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: light ? const Color(0xFFE2E5EA) : C.line),
                ),
                child: ListTile(
                  leading: const Icon(Icons.bookmark, color: C.neon),
                  title: Text(l.title, style: TextStyle(color: fg, fontSize: 14)),
                  subtitle: Text(b.title,
                      style: TextStyle(fontSize: 11, color: light ? Colors.black54 : C.muted)),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => LessonScreen(book: b, lesson: l))),
                ),
              ));
            }
          }
        }
        return Scaffold(
          appBar: AppBar(title: const Text('المحفوظات')),
          body: items.isEmpty
              ? const Center(child: Text('لا توجد دروس محفوظة', style: TextStyle(color: C.muted)))
              : ListView(padding: const EdgeInsets.all(16), children: items),
        );
      },
    );
  }
}
