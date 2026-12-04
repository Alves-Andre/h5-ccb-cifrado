import 'tuner_engine_io.dart'
    if (dart.library.js_interop) 'tuner_engine_web.dart' as impl;

class MicStartResult {
  final bool success;
  final int sampleRate;
  final String? errorMessage;

  const MicStartResult({
    required this.success,
    this.sampleRate = 44100,
    this.errorMessage,
  });
}

/// Abstração multiplataforma para o afinador:
/// - Web / PWA: Web Audio API (microfone em tempo real + sintetizador de corda dedilhada)
/// - Desktop (Windows/macOS/Linux): síntese de áudio WAV nativa sem plugins extras
class TunerEngine {
  TunerEngine._();

  static bool get supportsMicrophone => impl.supportsMicrophone;

  static Future<void> playReferenceTone(double frequencyHz) =>
      impl.playReferenceTone(frequencyHz);

  static Future<MicStartResult> startMicrophone() => impl.startMicrophone();

  static List<double>? readMicrophoneSamples() => impl.readMicrophoneSamples();

  static Future<void> stopMicrophone() => impl.stopMicrophone();
}
