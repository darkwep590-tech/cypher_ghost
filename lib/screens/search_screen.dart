import 'package:flutter/material.dart';
import '../data/books.dart';
import '../theme.dart';
import '../services/store.dart';
import 'lesson_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final light = Store.I.lightReading;
    final fg = light ? const Color(0xFF1A1A1A) : C.text;
    final sub = light ? Colors.black54 : C.muted;
    final results = <Map<String, dynamic>>[];
    for (final b in kBooks) {
      for (final l in b.lessons) {
        if (_q.isEmpty || l.title.contains(_q) || b.title.contains(_q)) {
          results.add({'book': b, 'lesson': l});
        }
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('البحث')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _q = v.trim()),
              style: TextStyle(color: fg),
              decoration: InputDecoration(
                hintText: 'ابحث عن درس أو كتاب...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: light ? Colors.white : C.card2,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: results.length,
              itemBuilder: (context, i) {
                final r = results[i];
                final b = r['book'] as dynamic;
                final l = r['lesson'] as dynamic;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: light ? Colors.white : C.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: light ? const Color(0xFFE2E5EA) : C.line),
                  ),
                  child: ListTile(
                    title: Text(l.title, style: TextStyle(color: fg, fontSize: 13)),
                    subtitle: Text(b.title, style: TextStyle(color: sub, fontSize: 11)),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(book: b, lesson: l))),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
