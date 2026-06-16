import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Metronom tik sesi — tüm vuruşlarda aynı ses, yüksek ses seviyesi.
class MetronomeSound {
  static final _tickSource = AssetSource('sounds/tick.wav');
  static const _volume = 1.0;

  static bool _contextConfigured = false;

  AudioPlayer? _playerA;
  AudioPlayer? _playerB;
  bool _useA = true;
  bool _ready = false;
  bool _initializing = false;

  static Future<void> configureAudioContext() async {
    if (_contextConfigured) return;

    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: {AVAudioSessionOptions.mixWithOthers},
          ),
          android: AudioContextAndroid(
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
            isSpeakerphoneOn: true,
            stayAwake: false,
          ),
        ),
      );
      _contextConfigured = true;
    } catch (e) {
      debugPrint('MetronomeSound: AudioContext ayarlanamadı — $e');
    }
  }

  Future<bool> init() async {
    if (_ready && _playerA != null && _playerB != null) return true;
    if (_initializing) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return _ready && _playerA != null && _playerB != null;
    }

    _initializing = true;
    _ready = false;

    try {
      await configureAudioContext();

      final a = AudioPlayer();
      final b = AudioPlayer();

      for (final p in [a, b]) {
        await p.setReleaseMode(ReleaseMode.stop);
        await p.setVolume(_volume);
        await p.setSource(_tickSource);
      }

      _playerA = a;
      _playerB = b;
      _ready = true;
      return true;
    } catch (e, st) {
      debugPrint('MetronomeSound init error: $e\n$st');
      await _releasePlayers();
      return false;
    } finally {
      _initializing = false;
    }
  }

  Future<void> play() async {
    if (!_ready || _playerA == null || _playerB == null) {
      if (!await init()) return;
    }

    final playerA = _playerA;
    final playerB = _playerB;
    if (playerA == null || playerB == null) return;

    try {
      final player = _useA ? playerA : playerB;
      _useA = !_useA;
      await player.seek(Duration.zero);
      await player.resume();
    } catch (e, st) {
      debugPrint('MetronomeSound play error: $e\n$st');
      _ready = false;
      await _releasePlayers();
      if (await init()) {
        await play();
      }
    }
  }

  Future<void> dispose() async {
    _ready = false;
    await _releasePlayers();
  }

  Future<void> _releasePlayers() async {
    final players = [_playerA, _playerB];
    _playerA = _playerB = null;
    for (final p in players) {
      if (p != null) {
        try {
          await p.dispose();
        } catch (_) {}
      }
    }
  }
}
