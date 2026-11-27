import 'package:flutter/material.dart';

import '../colors.dart';

/// انیمیشن رنگی که از لبه‌های صفحه می‌آید + پیام وسط صفحه
class FeedbackOverlay extends StatefulWidget {
  const FeedbackOverlay({super.key, required this.correct, this.subtitle});

  final bool correct;
  final String? subtitle;

  @override
  State<FeedbackOverlay> createState() => _FeedbackOverlayState();
}

class _FeedbackOverlayState extends State<FeedbackOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.correct ? kGreen : kRed;
    final maxAlpha = widget.correct ? 0.38 : 0.55; // سبز ملایم‌تر
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final grow = Curves.easeOutCubic.transform((t / 0.4).clamp(0.0, 1.0));
          final fade = t < 0.75 ? 1.0 : 1.0 - (t - 0.75) / 0.25;
          final pop = Curves.elasticOut.transform((t / 0.55).clamp(0.0, 1.0));

          Widget edge(Alignment begin, Alignment end) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: begin,
                    end: end,
                    colors: [
                      color.withValues(alpha: maxAlpha),
                      color.withValues(alpha: 0),
                    ],
                  ),
                ),
              );

          return Opacity(
            opacity: fade.clamp(0.0, 1.0),
            child: LayoutBuilder(
              builder: (context, box) {
                final thick = box.biggest.shortestSide * 0.3 * grow;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: ColoredBox(
                        color: color.withValues(alpha: 0.08 * grow),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: thick,
                      child: edge(Alignment.topCenter, Alignment.bottomCenter),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: thick,
                      child: edge(Alignment.bottomCenter, Alignment.topCenter),
                    ),
                    Positioned(
                      top: 0,
                      bottom: 0,
                      left: 0,
                      width: thick,
                      child: edge(Alignment.centerLeft, Alignment.centerRight),
                    ),
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: 0,
                      width: thick,
                      child: edge(Alignment.centerRight, Alignment.centerLeft),
                    ),
                    Center(
                      child: Transform.scale(
                        scale: 0.5 + 0.5 * pop,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 36, vertical: 20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: color.withValues(alpha: 0.4),
                                blurRadius: 30,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.correct ? 'درسته!' : 'غلطه!',
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                              ),
                              if (widget.subtitle != null)
                                Text(
                                  widget.subtitle!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    color: Colors.black87,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
