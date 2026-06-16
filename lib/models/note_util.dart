import 'dart:math' as math;

/// Frekans <-> nota dönüşümleri için yardımcılar.
class NoteUtil {
  NoteUtil._();

  static const List<String> _names = [
    'C',
    'C#',
    'D',
    'D#',
    'E',
    'F',
    'F#',
    'G',
    'G#',
    'A',
    'A#',
    'B',
  ];

  static const double a4 = 440.0;
  static const int a4Midi = 69;

  /// Frekanstan en yakın MIDI nota numarasını (kesirli) verir.
  static double frequencyToMidi(double freq) {
    return a4Midi + 12 * _log2(freq / a4);
  }

  /// MIDI numarasından frekans.
  static double midiToFrequency(int midi) {
    return a4 * math.pow(2, (midi - a4Midi) / 12).toDouble();
  }

  /// Nota adı (örn. "A", "E") - oktav numarası olmadan.
  static String midiToName(int midi) {
    return _names[midi % 12];
  }

  /// Oktav numarası (bilimsel notasyon: A4 = 440Hz).
  static int midiToOctave(int midi) {
    return (midi ~/ 12) - 1;
  }

  static double _log2(double x) => math.log(x) / math.ln2;
}

/// Tespit edilen sesin analiz sonucu.
class PitchReading {
  /// Tespit edilen frekans (Hz).
  final double frequency;

  /// En yakın notaya göre cent farkı (-50..+50).
  final double cents;

  /// En yakın notanın adı (örn. "A").
  final String noteName;

  /// Oktav numarası.
  final int octave;

  /// En yakın notanın hedef frekansı.
  final double targetFrequency;

  const PitchReading({
    required this.frequency,
    required this.cents,
    required this.noteName,
    required this.octave,
    required this.targetFrequency,
  });

  /// Bir frekanstan en yakın notayı ve cent sapmasını hesaplar.
  factory PitchReading.fromFrequency(double freq) {
    final midiExact = NoteUtil.frequencyToMidi(freq);
    final nearestMidi = midiExact.round();
    final cents = (midiExact - nearestMidi) * 100.0;
    return PitchReading(
      frequency: freq,
      cents: cents,
      noteName: NoteUtil.midiToName(nearestMidi),
      octave: NoteUtil.midiToOctave(nearestMidi),
      targetFrequency: NoteUtil.midiToFrequency(nearestMidi),
    );
  }

  bool get isInTune => cents.abs() <= 5.0;
}
