import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:path/path.dart';

import 'tuner_engine.dart';

Process? _activeSoundProcess;

bool get supportsMicrophone => false;

/// Gera e reproduz um timbre sintetizado de corda de violão (WAV PCM 16-bit)
/// sem depender de nenhum plugin nativo no Windows.
Future<void> playReferenceTone(double frequencyHz) async {
  try {
    _activeSoundProcess?.kill();
    _activeSoundProcess = null;

    final file = await _ensureToneWavFile(frequencyHz);
    if (Platform.isWindows) {
      final safePath = file.path.replaceAll("'", "''");
      _activeSoundProcess = await Process.start(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-WindowStyle',
          'Hidden',
          '-Command',
          "(New-Object System.Media.SoundPlayer '$safePath').PlaySync()",
        ],
      );
    } else if (Platform.isMacOS) {
      _activeSoundProcess = await Process.start('afplay', [file.path]);
    } else if (Platform.isLinux) {
      _activeSoundProcess = await Process.start('aplay', ['-q', file.path]);
    }
  } catch (_) {
    // Ignora erro caso o sistema não tenha reprodutor padrão disponível
  }
}

Future<MicStartResult> startMicrophone() async {
  return const MicStartResult(
    success: false,
    errorMessage:
        'A captação por microfone ao vivo está disponível na versão Web/PWA (Safari/Chrome). '
        'No Windows você pode usar o Som de Referência das 6 cordas abaixo!',
  );
}

List<double>? readMicrophoneSamples() => null;

Future<void> stopMicrophone() async {
  _activeSoundProcess?.kill();
  _activeSoundProcess = null;
}

Future<File> _ensureToneWavFile(double frequencyHz) async {
  final cacheDir = Directory(join(Directory.systemTemp.path, 'h5_ccb_tuner'));
  if (!await cacheDir.exists()) {
    await cacheDir.create(recursive: true);
  }
  final key = (frequencyHz * 100).round();
  final file = File(join(cacheDir.path, 'tone_$key.wav'));
  if (await file.exists()) return file;

  final bytes = _synthesizePluckedGuitarWav(frequencyHz);
  await file.writeAsBytes(bytes, flush: true);
  return file;
}

Uint8List _synthesizePluckedGuitarWav(
  double frequencyHz, {
  int sampleRate = 22050,
  double durationSeconds = 1.6,
}) {
  final numSamples = (sampleRate * durationSeconds).round();
  final dataSize = numSamples * 2;
  final byteData = ByteData(44 + dataSize);

  void writeAscii(int offset, String text) {
    for (int i = 0; i < text.length; i++) {
      byteData.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  // Cabeçalho WAV PCM mono 16-bit
  writeAscii(0, 'RIFF');
  byteData.setUint32(4, 36 + dataSize, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  byteData.setUint32(16, 16, Endian.little);
  byteData.setUint16(20, 1, Endian.little); // PCM
  byteData.setUint16(22, 1, Endian.little); // Mono
  byteData.setUint32(24, sampleRate, Endian.little);
  byteData.setUint32(28, sampleRate * 2, Endian.little);
  byteData.setUint16(32, 2, Endian.little);
  byteData.setUint16(34, 16, Endian.little);
  writeAscii(36, 'data');
  byteData.setUint32(40, dataSize, Endian.little);

  for (int i = 0; i < numSamples; i++) {
    final t = i / sampleRate;
    final attack = (t / 0.012).clamp(0.0, 1.0);
    final decay = math.exp(-2.6 * t);
    final harmonicDecay = math.exp(-5.0 * t);

    final wave = 0.62 * math.sin(2 * math.pi * frequencyHz * t) +
        0.25 * harmonicDecay * math.sin(2 * math.pi * frequencyHz * 2 * t) +
        0.13 * harmonicDecay * math.sin(2 * math.pi * frequencyHz * 3 * t);

    final sample = (wave * attack * decay * 0.72 * 32767.0)
        .round()
        .clamp(-32768, 32767);
    byteData.setInt16(44 + i * 2, sample, Endian.little);
  }

  return byteData.buffer.asUint8List();
}
