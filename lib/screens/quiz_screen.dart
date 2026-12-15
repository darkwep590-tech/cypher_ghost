import 'dart:async';
import 'package:flutter/material.dart';
import '../data/books.dart';
import '../models.dart';
import '../theme.dart';
import '../services/store.dart';
import '../services/secure_screen.dart';

class QuizScreen extends StatefulWidget {
  final Book book;
  final Lesson? lesson;
  const QuizScreen({super.key, required this.book, this.lesson});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<Question> _questions;
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _answered = false;
  bool _finished = false;
  Timer? _timer;
  int _secs = 30;

  @override
  void initState() {
    super.initState();
    SecureScreen.set(true);
    _newQuiz();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _newQuiz() {
    final raw = widget.lesson != null ? widget.lesson!.questions : finalQuestions(widget.book);
    _questions = raw.map((q) => q.randomized()).toList();
    _index = 0;
    _score = 0;
    _selected = null;
    _answered = false;
    _finished = false;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (!Store.I.timerEnabled) return;
    _secs = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _answered) return;
      setState(() => _secs--);
      if (_secs <= 0) {
        t.cancel();
        _pick(-1, timeout: true);
      }
    });
  }

  void _pick(int i, {bool timeout = false}) {
    if (_answered) return;
    _timer?.cancel();
    setState(() {
      _selected = timeout ? null : i;
      _answered = true;
      if (!timeout && i == _questions[_index].answer) _score++;
    });
  }

  void _next() {
    if (_index == _questions.length - 1) {
      _finish();
    } else {
      setState(() {
        _index++;
        _selected = null;
        _answered = false;
      });
      _startTimer();
    }
  }

  void _finish() {
    _timer?.cancel();
    final percent = _questions.isEmpty ? 0 : ((_score / _questions.length) * 100).round();
    Store.I.addResult(widget.book.id, widget.lesson?.id, _score, _questions.length);
    if (widget.lesson != null && percent >= 70) {
      Store.I.markDone(widget.book.id, widget.lesson!.id);
    }
    setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    final light = Store.I.lightReading;
    final fg = light ? const Color(0xFF1A1A1A) : C.text;
    final sub = light ? Colors.black54 : C.muted;

    if (_finished) {
      final percent = _questions.isEmpty ? 0 : ((_score / _questions.length) * 100).round();
      final pass = percent >= 70;
      return Scaffold(
        appBar: AppBar(title: const Text('النتيجة')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(pass ? Icons.emoji_events_outlined : Icons.refresh, color: pass ? C.neon : C.purple, size: 64),
                const SizedBox(height: 14),
                Text('$percent%', style: mono(size: 36, color: pass ? C.neon : C.purple)),
                const SizedBox(height: 8),
                Text('نتيجتك: $_score من ${_questions.length}', style: TextStyle(color: fg, fontSize: 15)),
                const SizedBox(height: 6),
                Text(pass ? 'ناجح — أحسنت!' : 'لم تتجاوز 70%، أعد المحاولة', style: TextStyle(color: pass ? C.neon : C.danger, fontSize: 13)),
                const SizedBox(height: 22),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('رجوع'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () => setState(_newQuiz),
                      child: const Text('إعادة الاختبار'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final q = _questions[_index];
    final timerOn = Store.I.timerEnabled;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson == null ? 'اختبار الكتاب' : 'اختبار الدرس', style: const TextStyle(fontSize: 15)),
        actions: [
          if (timerOn)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text('$_secs ث', style: mono(size: 13, color: _secs <= 10 ? C.danger : C.neon)),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Text('${_index + 1} / ${_questions.length}', style: mono(size: 12, color: sub)),
              const Spacer(),
              Text('النتيجة: $_score', style: mono(size: 12, color: C.neon)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (_index + 1) / _questions.length,
              minHeight: 6,
              backgroundColor: light ? const Color(0xFFE9ECF1) : C.card2,
              color: C.neon,
            ),
          ),
          const SizedBox(height: 20),
          Text(q.text, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.bold, height: 1.6)),
          const SizedBox(height: 16),
          ...List.generate(q.options.length, (i) {
            Color border = light ? const Color(0xFFE2E5EA) : C.line;
            Color? bg = light ? Colors.white : C.card;
            IconData? ic;
            Color? icColor;
            if (_answered) {
              if (i == q.answer) {
                border = C.neon;
                bg = C.neon.withOpacity(0.12);
                ic = Icons.check_circle;
                icColor = C.neon;
              } else if (i == _selected) {
                border = C.danger;
                bg = C.danger.withOpacity(0.12);
                ic = Icons.cancel;
                icColor = C.danger;
              }
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _pick(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border, width: _answered && (i == q.answer || i == _selected) ? 1.5 : 1),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(q.options[i], style: TextStyle(color: fg, fontSize: 14))),
                      if (ic != null) Icon(ic, color: icColor, size: 20),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (_answered) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: light ? Colors.white : C.card2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: C.purple.withOpacity(0.4)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline, color: C.purple, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_selected == q.answer ? 'إجابة صحيحة. ' : 'الإجابة الصحيحة: ${q.options[q.answer]}. '}${q.explain}',
                      style: TextStyle(color: sub, fontSize: 12.5, height: 1.6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _next,
              child: Text(_index == _questions.length - 1 ? 'عرض النتيجة' : 'التالي'),
            ),
          ],
        ],
      ),
    );
  }
}
