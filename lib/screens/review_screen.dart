import 'package:flutter/material.dart';

import '../colors.dart';
import '../models.dart';
import '../persian.dart';

/// مرور سؤال‌ها پس از پایان آزمون
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    required this.questions,
    this.initialIndex = 0,
  });

  final List<Question> questions;
  final int initialIndex;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late final PageController _pc =
      PageController(initialPage: widget.initialIndex);
  late int _page = widget.initialIndex;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int i) => _pc.animateToPage(
        i,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );

  @override
  Widget build(BuildContext context) {
    final qs = widget.questions;
    return Scaffold(
      appBar: AppBar(
        title: Text('مرور سؤال ${fa(_page + 1)} از ${fa(qs.length)}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                itemCount: qs.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final c = qs[i].isCorrect ? kGreen : kRed;
                  final sel = i == _page;
                  return GestureDetector(
                    onTap: () => _go(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: sel ? c : c.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: c, width: 2),
                      ),
                      child: Text(
                        fa(i + 1),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: sel ? Colors.white : c,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pc,
                itemCount: qs.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _QuestionCard(q: qs[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: _page > 0 ? () => _go(_page - 1) : null,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('قبلی'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed:
                          _page < qs.length - 1 ? () => _go(_page + 1) : null,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('بعدی'),
                    ),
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

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.q});

  final Question q;

  @override
  Widget build(BuildContext context) {
    final c = q.isCorrect ? kGreen : kRed;
    const big = TextStyle(fontSize: 64, fontWeight: FontWeight.bold);
    final given = q.timedOut || q.given == null ? 'وقت تمام شد' : fa(q.given);

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: c.withValues(alpha: 0.6), width: 2),
      ),
      child: Stack(
        children: [
          // گوشه بالا: جواب بچه و درست/غلط
          PositionedDirectional(
            top: 14,
            start: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        q.isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        q.isCorrect ? 'درست' : 'غلط',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'جواب تو: $given',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 70, left: 12, right: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(fa(q.a), style: big),
                        const Text(' × ', style: big),
                        Text(fa(q.b), style: big),
                        const Text(' = ', style: big),
                        Text(fa(q.answer),
                            style: big.copyWith(color: kGreen)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'جواب درست: ${fa(q.answer)}',
                    style: TextStyle(fontSize: 20, color: Colors.grey.shade800),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
