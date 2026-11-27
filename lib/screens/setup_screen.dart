import 'package:flutter/material.dart';

import '../models.dart';
import '../persian.dart';
import '../sfx.dart';
import 'quiz_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final Set<int> _tables = {1, 2, 3, 4, 5, 6};
  int _count = 10;
  Difficulty _difficulty = Difficulty.easy;

  static const _quickCounts = [5, 10, 20, 30];

  void _toggle(int n) {
    setState(() {
      if (!_tables.remove(n)) _tables.add(n);
    });
  }

  void _selectUpTo(int n) {
    setState(() {
      _tables
        ..clear()
        ..addAll([for (var i = 1; i <= n; i++) i]);
    });
  }

  void _toggleAll() {
    if (_tables.length == 10) {
      setState(_tables.clear);
    } else {
      _selectUpTo(10);
    }
  }

  void _start() {
    final questions = generateQuiz(_tables, _count);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            QuizScreen(questions: questions, difficulty: _difficulty),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'تمرین ضرب ✖️',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'صدا',
            icon: Icon(
              Sfx.enabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            ),
            onPressed: () => setState(() => Sfx.enabled = !Sfx.enabled),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SectionCard(
              title: 'از کدام جدول‌ها سؤال بیاید؟',
              trailing: TextButton(
                onPressed: _toggleAll,
                child: Text(_tables.length == 10 ? 'پاک کردن' : 'همه'),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GridView.count(
                    crossAxisCount: 5,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    children: [
                      for (var n = 1; n <= 10; n++)
                        _NumberTile(
                          number: n,
                          selected: _tables.contains(n),
                          onTap: () => _toggle(n),
                          onLongPress: () => _selectUpTo(n),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'نکته: انگشتت را روی یک عدد نگه دار تا از ${fa(1)} تا همان عدد انتخاب شود.',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
                ],
              ),
            ),
            _SectionCard(
              title: 'تعداد سؤال‌ها',
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        iconSize: 30,
                        onPressed: _count < 100
                            ? () => setState(() => _count++)
                            : null,
                        icon: const Icon(Icons.add),
                      ),
                      SizedBox(
                        width: 100,
                        child: Text(
                          fa(_count),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 40, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton.filledTonal(
                        iconSize: 30,
                        onPressed:
                            _count > 1 ? () => setState(() => _count--) : null,
                        icon: const Icon(Icons.remove),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final c in _quickCounts)
                        ChoiceChip(
                          label: Text(fa(c), style: const TextStyle(fontSize: 18)),
                          selected: _count == c,
                          onSelected: (_) => setState(() => _count = c),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            _SectionCard(
              title: 'سطح سختی',
              child: Row(
                children: [
                  for (final d in Difficulty.values)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _DifficultyTile(
                          difficulty: d,
                          selected: d == _difficulty,
                          onTap: () => setState(() => _difficulty = d),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _tables.isEmpty ? null : _start,
              icon: const Icon(Icons.play_arrow_rounded, size: 32),
              label: const Text(
                'شروع آزمون',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.number,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final int number;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Center(
          child: Text(
            fa(number),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: selected ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _DifficultyTile extends StatelessWidget {
  const _DifficultyTile({
    required this.difficulty,
    required this.selected,
    required this.onTap,
  });

  final Difficulty difficulty;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? scheme.primary : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(difficulty.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              difficulty.label,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '${fa(difficulty.seconds)} ثانیه',
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }
}
