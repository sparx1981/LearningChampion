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

/// A looping tune for the menus. It stops during questions and when the app
/// is out of sight.
class Music {
  static AudioPlayer? _player;
  static bool off = false;
  static bool _inRound = false;
  static bool _hidden = false;

  static Future<void> init() async {
    try {
      final player = AudioPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(.35);
      await player.setSource(AssetSource('sounds/menu.wav'));
      _player = player;
      await _apply();
    } catch (_) {}
  }

  static bool get shouldPlay => !off && !_inRound && !_hidden;

  static set inRound(bool value) {
    _inRound = value;
    _apply();
  }

  static set hidden(bool value) {
    _hidden = value;
    _apply();
  }

  static Future<void> setOff(bool value) {
    off = value;
    return _apply();
  }

  static Future<void> _apply() async {
    try {
      await (shouldPlay ? _player?.resume() : _player?.pause());
    } catch (_) {}
  }
}
