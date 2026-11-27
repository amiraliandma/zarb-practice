import 'dart:async';

import 'package:flutter/material.dart';

import '../colors.dart';
import '../models.dart';
import '../persian.dart';
import '../sfx.dart';
import '../widgets/feedback_overlay.dart';
import '../widgets/keypad.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.questions,
    required this.difficulty,
  });

  final List<Question> questions;
  final Difficulty difficulty;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  String _input = '';
  Timer? _timer;
  DateTime _deadline = DateTime.now();
  double _remaining = 0;
  bool? _feedback;
  String? _feedbackSub;
  int _feedbackKey = 0;

  Question get _q => widget.questions[_index];
  int get _total => widget.difficulty.seconds;

  @override
  void initState() {
    super.initState();
    _startQuestion();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startQuestion() {
    _input = '';
    _feedback = null;
    _feedbackSub = null;
    _remaining = _total.toDouble();
    _deadline = DateTime.now().add(Duration(seconds: _total));
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final left =
          _deadline.difference(DateTime.now()).inMilliseconds / 1000.0;
      if (left <= 0) {
        _finishQuestion(timeout: true);
      } else {
        setState(() => _remaining = left);
      }
    });
  }

  bool get _locked => _feedback != null;

  void _onDigit(int d) {
    if (_locked || _input.length >= 3) return;
    setState(() => _input = _input == '0' ? '$d' : '$_input$d');
  }

  void _onBackspace() {
    if (_locked || _input.isEmpty) return;
    setState(() => _input = _input.substring(0, _input.length - 1));
  }

  void _onSubmit() {
    if (_locked || _input.isEmpty) return;
    _finishQuestion();
  }

  void _finishQuestion({bool timeout = false}) {
    _timer?.cancel();
    final q = _q;
    if (timeout) {
      q.timedOut = true;
      q.given = null;
    } else {
      q.given = int.parse(_input);
    }
    setState(() {
      if (timeout) _remaining = 0;
      _feedback = q.isCorrect;
      _feedbackSub = timeout
          ? 'وقت تمام شد ⏰\nجواب درست: ${fa(q.answer)}'
          : (q.isCorrect ? null : 'جواب درست: ${fa(q.answer)}');
      _feedbackKey++;
    });
    Sfx.play(q.isCorrect ? 'correct' : 'wrong');

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      if (_index + 1 >= widget.questions.length) {
        Sfx.play('finish');
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              questions: widget.questions,
              difficulty: widget.difficulty,
            ),
          ),
        );
      } else {
        setState(() {
          _index++;
          _startQuestion();
        });
      }
    });
  }

  Color _timerColor(double f) {
    if (f > 0.5) return kGreen;
    if (f > 0.25) return Colors.orange;
    return kRed;
  }

  @override
  Widget build(BuildContext context) {
    final frac = (_remaining / _total).clamp(0.0, 1.0);
    const bigStyle = TextStyle(fontSize: 76, fontWeight: FontWeight.bold);
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Text(
                        'سؤال ${fa(_index + 1)} از ${fa(widget.questions.length)}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Icon(Icons.timer_outlined, color: _timerColor(frac)),
                      const SizedBox(width: 4),
                      Text(
                        '${fa(_remaining.ceil())} ثانیه',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _timerColor(frac),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: frac,
                      minHeight: 10,
                      color: _timerColor(frac),
                      backgroundColor: Colors.grey.shade300,
                    ),
                  ),
                ),
                // نیمه بالا: سؤال
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(fa(_q.a), style: bigStyle),
                              const Text(' × ', style: bigStyle),
                              Text(fa(_q.b), style: bigStyle),
                              const Text(' = ', style: bigStyle),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          constraints: const BoxConstraints(minWidth: 170),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 3,
                            ),
                          ),
                          child: Text(
                            _input.isEmpty ? '؟' : fa(_input),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.bold,
                              color: _input.isEmpty
                                  ? Colors.grey.shade400
                                  : Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // نیمه پایین: صفحه‌کلید
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    child: NumberKeypad(
                      enabled: !_locked,
                      onDigit: _onDigit,
                      onBackspace: _onBackspace,
                      onSubmit: _onSubmit,
                    ),
                  ),
                ),
              ],
            ),
            if (_feedback != null)
              Positioned.fill(
                child: FeedbackOverlay(
                  key: ValueKey(_feedbackKey),
                  correct: _feedback!,
                  subtitle: _feedbackSub,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
