import 'package:audioplayers/audioplayers.dart';

/// جلوه‌های صوتی کوتاه (درست / غلط / پایان)
class Sfx {
  Sfx._();

  static bool enabled = true;
  static const _names = ['correct', 'wrong', 'finish'];
  static final Map<String, AudioPlayer> _players = {};

  static Future<void> init() async {
    for (final n in _names) {
      try {
        final p = AudioPlayer();
        await p.setReleaseMode(ReleaseMode.stop);
        await p.setSource(AssetSource('sounds/$n.wav'));
        _players[n] = p;
      } catch (_) {
        // اگر صدا در دسترس نبود، اپ بدون صدا ادامه می‌دهد
      }
    }
  }

  static Future<void> play(String name) async {
    if (!enabled) return;
    final p = _players[name];
    if (p == null) return;
    try {
      await p.stop();
      await p.play(AssetSource('sounds/$name.wav'));
    } catch (_) {}
  }
}
