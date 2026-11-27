import 'dart:math';

enum Difficulty {
  easy('ساده', 10, '🐢'),
  medium('متوسط', 7, '🐇'),
  hard('سخت', 4, '🚀');

  const Difficulty(this.label, this.seconds, this.emoji);
  final String label;
  final int seconds;
  final String emoji;
}

class Question {
  Question(this.a, this.b);

  /// عدد جدول ضرب
  final int a;

  /// عدد ۱ تا ۱۰
  final int b;

  int get answer => a * b;

  /// جوابی که بچه داده (null یعنی جوابی ثبت نشده)
  int? given;

  /// وقت تمام شده
  bool timedOut = false;

  bool get isCorrect => !timedOut && given == answer;
}

/// ساخت سؤال‌ها از جدول‌های انتخاب‌شده؛ تا جای ممکن بدون تکرار
List<Question> generateQuiz(Set<int> tables, int count, [Random? random]) {
  final r = random ?? Random();
  final pool = <List<int>>[
    for (final t in tables)
      for (var i = 1; i <= 10; i++) [t, i],
  ];
  final out = <Question>[];
  var bag = <List<int>>[];
  while (out.length < count && pool.isNotEmpty) {
    if (bag.isEmpty) bag = List.of(pool)..shuffle(r);
    final p = bag.removeLast();
    out.add(Question(p[0], p[1]));
  }
  return out;
}
