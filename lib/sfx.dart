import 'package:audioplayers/audioplayers.dart';

enum Sound { whistle, kick, cheer, coin, aww }

/// Sound effects. Silent until [init] is called, so tests need no audio.
class Sfx {
  static final _players = <Sound, AudioPlayer>{};
  static bool muted = false;

  static Future<void> init() async {
    try {
      // Mix with any music already playing instead of stopping it.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
            .build(),
      );
      for (final sound in Sound.values) {
        final player = AudioPlayer();
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setSource(AssetSource('sounds/${sound.name}.wav'));
        _players[sound] = player;
      }
    } catch (_) {
      // The game works without sound.
    }
  }

  static Future<void> play(Sound sound) async {
    final player = _players[sound];
    if (muted || player == null) return;
    try {
      await player.stop();
      await player.resume();
    } catch (_) {}
  }
}
