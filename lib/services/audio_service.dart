import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'storage_service.dart';

/// Musik latar & efek suara. Semua dibungkus try/catch supaya
/// aplikasi tetap jalan di platform/tes yang tidak mendukung audio.
class AudioService {
  static bool disabled = false; // true di unit test
  static bool sfxOn = true;
  static bool musicOn = true;
  static AudioPlayer? _bgm;

  static Future<void> init() async {
    sfxOn = await StorageService.getFxOn();
    musicOn = await StorageService.getMusicOn();
  }

  static Future<void> setSfx(bool on) async {
    sfxOn = on;
    await StorageService.setFxOn(on);
  }

  static Future<void> setMusic(bool on) async {
    musicOn = on;
    await StorageService.setMusicOn(on);
    if (on) {
      await playBgm();
    } else {
      await stopBgm();
    }
  }

  static Future<void> playBgm() async {
    if (disabled || !musicOn) return;
    try {
      final p = _bgm ??= AudioPlayer();
      if (p.state == PlayerState.playing) return;
      await p.setReleaseMode(ReleaseMode.loop);
      await p.setVolume(0.35);
      await p.play(AssetSource('audio/bgm.wav'));
    } catch (_) {}
  }

  static Future<void> stopBgm() async {
    if (disabled) return;
    try {
      await _bgm?.stop();
    } catch (_) {}
  }

  /// name: click | correct | wrong | coin | win
  static Future<void> sfx(String name) async {
    if (disabled || !sfxOn) return;
    try {
      final p = AudioPlayer();
      await p.setVolume(0.8);
      p.onPlayerComplete.listen((_) => p.dispose());
      await p.play(AssetSource('audio/$name.wav'));
    } catch (_) {}
  }

  static void haptic({bool heavy = false}) {
    if (disabled || !sfxOn) return;
    if (heavy) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }
}
