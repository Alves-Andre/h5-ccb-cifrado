import 'dart:js_interop';

import 'tuner_engine.dart';

@JS('window.H5Tuner')
external _JSTuner? get _jsTuner;

extension type _JSTuner(JSObject _) implements JSObject {
  external void playTone(double frequencyHz);
  external JSPromise<JSNumber> startMic();
  external JSFloat32Array? getSamples();
  external void stopMic();
  external JSString? getLastError();
}

bool get supportsMicrophone => true;

Future<void> playReferenceTone(double frequencyHz) async {
  try {
    _jsTuner?.playTone(frequencyHz);
  } catch (_) {
    // Ignora falha caso áudio não esteja desbloqueado
  }
}

Future<MicStartResult> startMicrophone() async {
  final tuner = _jsTuner;
  if (tuner == null) {
    return const MicStartResult(
      success: false,
      errorMessage: 'Motor de áudio Web não inicializado. Recarregue a página.',
    );
  }

  try {
    final sampleRateJs = await tuner.startMic().toDart;
    final rate = sampleRateJs.toDartInt;
    if (rate > 0) {
      return MicStartResult(success: true, sampleRate: rate);
    }
    final err = tuner.getLastError()?.toDart;
    return MicStartResult(
      success: false,
      errorMessage: err ??
          'Não foi possível acessar o microfone. Verifique a permissão no navegador.',
    );
  } catch (_) {
    final err = tuner.getLastError()?.toDart;
    return MicStartResult(
      success: false,
      errorMessage: err ??
          'Microfone indisponível. No Safari/iOS, o microfone exige acesso via HTTPS (ou localhost).',
    );
  }
}

List<double>? readMicrophoneSamples() {
  try {
    final jsArr = _jsTuner?.getSamples();
    if (jsArr == null) return null;
    final list = jsArr.toDart;
    return List<double>.generate(list.length, (i) => list[i], growable: false);
  } catch (_) {
    return null;
  }
}

Future<void> stopMicrophone() async {
  try {
    _jsTuner?.stopMic();
  } catch (_) {
    // Ignora erro ao encerrar stream
  }
}
