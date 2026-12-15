class Question {
  final String text;
  final bool tf;
  final List<String> options;
  final int answer;
  final String explain;

  const Question(
    this.text, {
    this.tf = false,
    required this.options,
    required this.answer,
    required this.explain,
  });

  Question randomized() {
    if (tf) return this;
    final opts = List<String>.from(options);
    final correct = options[answer];
    opts.shuffle();
    return Question(
      text,
      options: opts,
      answer: opts.indexOf(correct),
      explain: explain,
    );
  }
}

class Lesson {
  final String id;
  final String title;
  final List<String> pages;
  final List<Question> questions;

  const Lesson({
    required this.id,
    required this.title,
    required this.pages,
    required this.questions,
  });
}

class Book {
  final String id;
  final String title;
  final String subtitle;
  final String desc;
  final String code;
  final List<Lesson> lessons;

  const Book({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.desc,
    required this.code,
    required this.lessons,
  });
}
