import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'metronome_sound.dart';

/// Basit, görsel + dokunsal geri bildirimli metronom.
class MetronomeService {
  final ValueNotifier<int> bpm = ValueNotifier(120);
  final ValueNotifier<int> beatsPerMeasure = ValueNotifier(4);
  final ValueNotifier<bool> isPlaying = ValueNotifier(false);

  /// Geçerli vuruş indeksi (0 = ölçünün ilk vuruşu / vurgulu).
  final ValueNotifier<int> currentBeat = ValueNotifier(-1);

  final MetronomeSound _sound = MetronomeSound();
  Timer? _timer;

  static const int minBpm = 40;
  static const int maxBpm = 240;

  void setBpm(int value) {
    final clamped = value.clamp(minBpm, maxBpm);
    bpm.value = clamped;
    if (isPlaying.value) {
      _restart();
    }
  }

  static const List<int> beatOptions = [2, 3, 4, 6, 8];

  void setBeatsPerMeasure(int value) {
    if (!beatOptions.contains(value)) return;
    if (beatsPerMeasure.value == value) return;
    beatsPerMeasure.value = value;
    currentBeat.value = -1;
  }

  Future<void> toggle() async {
    if (isPlaying.value) {
      stop();
    } else {
      await start();
    }
  }

  Future<void> start() async {
    if (isPlaying.value) return;

    final ok = await _sound.init();
    if (!ok) {
      debugPrint('MetronomeService: ses motoru başlatılamadı');
      return;
    }

    isPlaying.value = true;
    currentBeat.value = -1;
    _scheduleTimer();
    await _tick();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    isPlaying.value = false;
    currentBeat.value = -1;
  }

  void _restart() {
    _timer?.cancel();
    _scheduleTimer();
  }

  void _scheduleTimer() {
    final interval = Duration(milliseconds: (60000 / bpm.value).round());
    _timer = Timer.periodic(interval, (_) => unawaited(_tick()));
  }

  Future<void> _tick() async {
    final next = (currentBeat.value + 1) % beatsPerMeasure.value;
    currentBeat.value = next;

    HapticFeedback.lightImpact();
    await _sound.play();
  }

  void dispose() {
    _timer?.cancel();
    unawaited(_sound.dispose());
    bpm.dispose();
    beatsPerMeasure.dispose();
    isPlaying.dispose();
    currentBeat.dispose();
  }
}
