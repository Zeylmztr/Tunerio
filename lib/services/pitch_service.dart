import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_audio_capture/flutter_audio_capture.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pitch_detector_dart/pitch_detector.dart';
import 'package:pitch_detector_dart/pitch_detector_result.dart';

import '../models/note_util.dart';

enum MicStatus { idle, listening, denied, unavailable }

/// Mikrofondan ses yakalayıp pitch (frekans) tespiti yapan servis.
///
/// [reading] gerçek zamanlı analiz sonucunu, [status] mikrofon durumunu tutar.
class PitchService {
  static const int _sampleRate = 44100;
  static const int _bufferSize = 4096;

  final FlutterAudioCapture _capture = FlutterAudioCapture();
  PitchDetector _detector = PitchDetector(
    audioSampleRate: _sampleRate.toDouble(),
    bufferSize: _bufferSize,
  );

  /// Son geçerli okuma. Ses kaybolduğunda eski değer korunur (UI yumuşaklığı).
  final ValueNotifier<PitchReading?> reading = ValueNotifier(null);

  /// Şu an aktif sinyal var mı (tel çalınıyor mu).
  final ValueNotifier<bool> active = ValueNotifier(false);
  final ValueNotifier<MicStatus> status = ValueNotifier(MicStatus.idle);

  bool _isRunning = false;
  Timer? _silenceTimer;
  final List<double> _sampleBuffer = [];

  // Frekans yumuşatma için basit hareketli ortalama.
  final List<double> _freqWindow = [];
  static const int _windowSize = 5;

  bool get isRunning => _isRunning;

  Future<void> start() async {
    if (_isRunning) return;

    final granted = await _ensurePermission();
    if (!granted) {
      status.value = MicStatus.denied;
      return;
    }

    try {
      final initialized = await _capture.init();
      if (initialized != true) {
        status.value = MicStatus.unavailable;
        return;
      }

      await _capture.start(
        _onAudio,
        _onError,
        sampleRate: _sampleRate,
        bufferSize: _bufferSize,
        androidAudioSource: ANDROID_AUDIOSRC_MIC,
        firstDataTimeout: const Duration(seconds: 3),
      );

      _syncDetectorSampleRate();
      _sampleBuffer.clear();
      _freqWindow.clear();
      _isRunning = true;
      status.value = MicStatus.listening;
    } catch (e) {
      debugPrint('PitchService start error: $e');
      _isRunning = false;
      status.value = MicStatus.unavailable;
    }
  }

  Future<void> stop() async {
    _silenceTimer?.cancel();
    _silenceTimer = null;
    _sampleBuffer.clear();

    if (!_isRunning) {
      status.value = MicStatus.idle;
      return;
    }

    try {
      await _capture.stop();
    } catch (_) {}
    _isRunning = false;
    active.value = false;
    status.value = MicStatus.idle;
  }

  /// İzin reddedildiyse ayarlara yönlendirir; aksi halde dinlemeyi yeniden dener.
  Future<void> retry() async {
    await stop();
    final current = await Permission.microphone.status;
    if (current.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }
    await start();
  }

  Future<bool> _ensurePermission() async {
    final current = await Permission.microphone.status;
    if (current.isGranted) return true;
    final result = await Permission.microphone.request();
    return result.isGranted;
  }

  void _syncDetectorSampleRate() {
    final actual = _capture.actualSampleRate;
    if (actual == null || actual <= 0) return;

    final rate = actual.toDouble();
    if ((rate - _detector.audioSampleRate).abs() < 1) return;

    _detector = PitchDetector(
      audioSampleRate: rate,
      bufferSize: _bufferSize,
    );
    debugPrint('PitchService: sample rate $rate Hz');
  }

  void _onAudio(Float32List chunk) {
    _sampleBuffer.addAll(chunk);

    while (_sampleBuffer.length >= _bufferSize) {
      final window = Float32List.fromList(_sampleBuffer.sublist(0, _bufferSize));
      _sampleBuffer.removeRange(0, _bufferSize);
      _processBuffer(window);
    }

    if (_sampleBuffer.length > _bufferSize * 3) {
      _sampleBuffer.removeRange(0, _sampleBuffer.length - _bufferSize);
    }
  }

  void _processBuffer(Float32List buffer) {
    try {
      final result = _detector.getPitchFromFloatBuffer(buffer);
      // getPitchFromFloatBuffer returns Future — handle synchronously via then
      // to avoid stacking async callbacks on the audio thread.
      result.then(_handleResult).catchError((_) {});
    } catch (_) {
      // Geçersiz buffer; yoksay.
    }
  }

  void _handleResult(PitchDetectorResult result) {
    final pitched = result.pitched &&
        result.probability > 0.5 &&
        result.pitch >= 55.0 &&
        result.pitch <= 1300.0;

    if (!pitched) {
      _silenceTimer ??= Timer(const Duration(milliseconds: 350), () {
        active.value = false;
        _freqWindow.clear();
        _silenceTimer = null;
      });
      return;
    }

    _silenceTimer?.cancel();
    _silenceTimer = null;

    _freqWindow.add(result.pitch);
    if (_freqWindow.length > _windowSize) {
      _freqWindow.removeAt(0);
    }

    final sorted = List<double>.from(_freqWindow)..sort();
    final smooth = sorted[sorted.length ~/ 2];

    reading.value = PitchReading.fromFrequency(smooth);
    active.value = true;
  }

  void _onError(Object e) {
    debugPrint('PitchService stream error: $e');
    if (_isRunning) {
      status.value = MicStatus.unavailable;
    }
  }

  void dispose() {
    stop();
    reading.dispose();
    active.dispose();
    status.dispose();
  }
}
