import 'package:flutter/material.dart';

import '../colors.dart';
import '../persian.dart';

/// صفحه‌کلید عددی فارسی با دکمه برگشت و تایید
class NumberKeypad extends StatelessWidget {
  const NumberKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.onSubmit,
    this.enabled = true,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onSubmit;
  final bool enabled;

  Widget _key({
    required Widget child,
    required VoidCallback onTap,
    Color color = Colors.white,
    Color foreground = Colors.black87,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Material(
          color: color,
          elevation: 2,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: enabled ? onTap : null,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(color: foreground, size: 28),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: foreground,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _digit(int d) =>
      _key(child: Text(fa(d)), onTap: () => onDigit(d));

  @override
  Widget build(BuildContext context) {
    const rows = [
      [1, 2, 3],
      [4, 5, 6],
      [7, 8, 9],
    ];
    return Column(
      children: [
        for (final r in rows)
          Expanded(
            child: Row(
              textDirection: TextDirection.ltr,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final d in r) _digit(d)],
            ),
          ),
        Expanded(
          child: Row(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _key(
                onTap: onBackspace,
                color: const Color(0xFFFFF3E0),
                foreground: const Color(0xFFE65100),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.backspace_outlined),
                    Text('برگشت', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
              _digit(0),
              _key(
                onTap: onSubmit,
                color: kGreen,
                foreground: Colors.white,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_rounded),
                    Text('تایید', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
