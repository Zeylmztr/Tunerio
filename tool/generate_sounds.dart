import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Metronom tik sesini assets/sounds/ altına yazar.
void main() {
  final dir = Directory('assets/sounds');
  if (!dir.existsSync()) dir.createSync(recursive: true);

  File('assets/sounds/tick.wav').writeAsBytesSync(
    _generateClickWav(frequency: 880, volume: 0.75),
  );

  stdout.writeln('Generated assets/sounds/tick.wav');
}

Uint8List _generateClickWav({
  required double frequency,
  required double volume,
  double durationSec = 0.06,
  int sampleRate = 44100,
}) {
  final sampleCount = (sampleRate * durationSec).round();
  final dataSize = sampleCount * 2;
  final buffer = ByteData(44 + dataSize);

  void writeAscii(int offset, String value) {
    for (int i = 0; i < value.length; i++) {
      buffer.setUint8(offset + i, value.codeUnitAt(i));
    }
  }

  writeAscii(0, 'RIFF');
  buffer.setUint32(4, 36 + dataSize, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  buffer.setUint32(16, 16, Endian.little);
  buffer.setUint16(20, 1, Endian.little);
  buffer.setUint16(22, 1, Endian.little);
  buffer.setUint32(24, sampleRate, Endian.little);
  buffer.setUint32(28, sampleRate * 2, Endian.little);
  buffer.setUint16(32, 2, Endian.little);
  buffer.setUint16(34, 16, Endian.little);
  writeAscii(36, 'data');
  buffer.setUint32(40, dataSize, Endian.little);

  for (int i = 0; i < sampleCount; i++) {
    final t = i / sampleRate;
    final envelope = math.exp(-t * 55);
    final wave = math.sin(2 * math.pi * frequency * t) * envelope * volume;
    final sample = (wave * 32767).clamp(-32768, 32767).round();
    buffer.setInt16(44 + i * 2, sample, Endian.little);
  }

  return buffer.buffer.asUint8List();
}
