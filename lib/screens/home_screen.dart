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
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PageController _pc = PageController(viewportFraction: 0.78, initialPage: 0);
  int _idx = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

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
          backgroundColor: light ? const Color(0xFFF4F5F7) : C.bg,
          appBar: AppBar(
            title: const Text('Cypher & Ghost'),
            actions: [
              IconButton(icon: const Icon(Icons.search), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()))),
              IconButton(icon: const Icon(Icons.bookmark_outline), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookmarksScreen()))),
              IconButton(icon: const Icon(Icons.insights_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResultsScreen()))),
              IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
            ],
          ),
          body: Column(
            children: [
              const SizedBox(height: 8),
              Expanded(
                child: AnimatedBuilder(
                  animation: _pc,
                  builder: (context, __) {
                    final page = _pc.hasClients ? (_pc.page ?? 0) : 0.0;
                    return PageView.builder(
                      controller: _pc,
                      physics: const PageScrollPhysics(),
                      itemCount: kBooks.length,
                      onPageChanged: (i) => setState(() => _idx = i),
                      itemBuilder: (context, i) {
                        final b = kBooks[i];
                        final d = (page - i).abs().clamp(0.0, 1.0);
                        final scale = 0.84 + 0.16 * (1 - d);
                        final op = 0.55 + 0.45 * (1 - d);
                        return Transform.scale(
                          scale: scale,
                          child: Opacity(
                            opacity: op,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                              child: _CoverCard(book: b, light: light),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(kBooks.length, (i) {
                  final active = _idx == i;
                  return GestureDetector(
                    onTap: () => _pc.animateToPage(i, duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active ? C.neon : C.muted.withOpacity(.35),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  IconButton(
                    onPressed: _idx > 0 ? () => _pc.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut) : null,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(kBooks[_idx].title, style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                        const SizedBox(height: 2),
                        Text(kBooks[_idx].subtitle, style: TextStyle(color: sub, fontSize: 11), textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _idx < kBooks.length - 1 ? () => _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut) : null,
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookScreen(book: kBooks[_idx]))),
                    icon: const Icon(Icons.login),
                    label: Text('دخول: ${kBooks[_idx].title}'),
                  ),
                ),
              ),
              ContactCard(light: light),
              CreditsText(compact: true, light: light),
            ],
          ),
        );
      },
    );
  }
}

class _CoverCard extends StatelessWidget {
  final Book book;
  final bool light;
  const _CoverCard({required this.book, this.light = false});

  @override
  Widget build(BuildContext context) {
    final fg = light ? const Color(0xFF1A1A1A) : C.text;
    final sub = light ? Colors.black54 : C.muted;
    return Container(
      decoration: BoxDecoration(
        color: light ? Colors.white : C.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: light ? const Color(0xFFE2E5EA) : C.line),
        boxShadow: [
          BoxShadow(color: C.neon.withOpacity(light ? 0.08 : 0.12), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: CoverArt(code: book.code),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(book.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: sub, fontSize: 11)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.menu_book_outlined, size: 14, color: sub),
                    const SizedBox(width: 4),
                    Text('${book.lessons.length} دروس', style: TextStyle(color: sub, fontSize: 11)),
                    const Spacer(),
                    Text(book.code, style: mono(size: 10, color: C.neon)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
