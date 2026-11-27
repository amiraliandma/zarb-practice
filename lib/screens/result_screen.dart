import 'package:flutter/material.dart';

import '../colors.dart';
import '../models.dart';
import '../persian.dart';
import 'quiz_screen.dart';
import 'review_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.questions,
    required this.difficulty,
  });

  final List<Question> questions;
  final Difficulty difficulty;

  void _review(BuildContext context, int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReviewScreen(questions: questions, initialIndex: index),
      ),
    );
  }

  void _retry(BuildContext context) {
    final again = [for (final q in questions) Question(q.a, q.b)]..shuffle();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => QuizScreen(questions: again, difficulty: difficulty),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final correct = questions.where((q) => q.isCorrect).length;
    final wrong = questions.length - correct;
    final pct = questions.isEmpty ? 0 : correct * 100 ~/ questions.length;
    final message = pct >= 90
        ? '🌟 عالی بود!'
        : pct >= 70
            ? '👏 آفرین!'
            : '💪 بیشتر تمرین کن!';

    return Scaffold(
      appBar: AppBar(
        title: const Text('نتیجه آزمون',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'سطح ${difficulty.label} • ${fa(questions.length)} سؤال',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 16),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _StatCard('درست', correct, kGreen)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard('غلط', wrong, kRed)),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'روی هر سؤال بزن تا مرورش کنی:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < questions.length; i++)
                  InkWell(
                    onTap: () => _review(context, i),
                    customBorder: const CircleBorder(),
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor:
                          questions[i].isCorrect ? kGreen : kRed,
                      child: Text(
                        fa(i + 1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () => _review(context, 0),
              icon: const Icon(Icons.visibility_rounded),
              label: const Text('مرور همه سؤال‌ها',
                  style: TextStyle(fontSize: 18)),
              style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _retry(context),
              icon: const Icon(Icons.replay_rounded),
              label: const Text('تکرار همین آزمون',
                  style: TextStyle(fontSize: 18)),
              style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () =>
                  Navigator.of(context).popUntil((r) => r.isFirst),
              icon: const Icon(Icons.home_rounded),
              label: const Text('آزمون جدید', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.value, this.color);

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Text(
            fa(value),
            style: TextStyle(
                fontSize: 52, fontWeight: FontWeight.bold, color: color),
          ),
          Text(label,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
