import 'note_util.dart';

/// Tek bir tel (string) tanımı.
class GuitarString {
  final String name;
  final int midi;

  const GuitarString(this.name, this.midi);

  double get frequency => NoteUtil.midiToFrequency(midi);
  String get label => '$name${NoteUtil.midiToOctave(midi)}';
}

/// Bir akort düzeni (örn. Standard, Drop D).
class Tuning {
  final String id;
  final List<GuitarString> strings;

  const Tuning({
    required this.id,
    required this.strings,
  });

  GuitarString nearestString(double freq) {
    final midi = NoteUtil.frequencyToMidi(freq);
    GuitarString best = strings.first;
    double bestDiff = double.infinity;
    for (final s in strings) {
      final diff = (s.midi - midi).abs();
      if (diff < bestDiff) {
        bestDiff = diff.toDouble();
        best = s;
      }
    }
    return best;
  }
}

int _midi(String name, int octave) {
  const names = {
    'C': 0,
    'C#': 1,
    'D': 2,
    'D#': 3,
    'E': 4,
    'F': 5,
    'F#': 6,
    'G': 7,
    'G#': 8,
    'A': 9,
    'A#': 10,
    'B': 11,
  };
  return (octave + 1) * 12 + names[name]!;
}

class Tunings {
  Tunings._();

  static final Tuning standard = Tuning(
    id: 'standard',
    strings: [
      GuitarString('E', _midi('E', 2)),
      GuitarString('A', _midi('A', 2)),
      GuitarString('D', _midi('D', 3)),
      GuitarString('G', _midi('G', 3)),
      GuitarString('B', _midi('B', 3)),
      GuitarString('E', _midi('E', 4)),
    ],
  );

  static final Tuning dropD = Tuning(
    id: 'dropD',
    strings: [
      GuitarString('D', _midi('D', 2)),
      GuitarString('A', _midi('A', 2)),
      GuitarString('D', _midi('D', 3)),
      GuitarString('G', _midi('G', 3)),
      GuitarString('B', _midi('B', 3)),
      GuitarString('E', _midi('E', 4)),
    ],
  );

  static final Tuning halfStepDown = Tuning(
    id: 'halfStepDown',
    strings: [
      GuitarString('D#', _midi('D#', 2)),
      GuitarString('G#', _midi('G#', 2)),
      GuitarString('C#', _midi('C#', 3)),
      GuitarString('F#', _midi('F#', 3)),
      GuitarString('A#', _midi('A#', 3)),
      GuitarString('D#', _midi('D#', 4)),
    ],
  );

  static final Tuning openG = Tuning(
    id: 'openG',
    strings: [
      GuitarString('D', _midi('D', 2)),
      GuitarString('G', _midi('G', 2)),
      GuitarString('D', _midi('D', 3)),
      GuitarString('G', _midi('G', 3)),
      GuitarString('B', _midi('B', 3)),
      GuitarString('D', _midi('D', 4)),
    ],
  );

  static final List<Tuning> all = [standard, dropD, halfStepDown, openG];
}
