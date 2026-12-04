import 'dart:math' as math;

class GuitarStringSpec {
  final int stringNumber; // 6 (grave) .. 1 (aguda)
  final String symbol; // E, A, D, G, B, e
  final String noteWithOctave; // E2, A2, D3, G3, B3, E4
  final String portugueseName;
  final double frequencyHz;

  const GuitarStringSpec({
    required this.stringNumber,
    required this.symbol,
    required this.noteWithOctave,
    required this.portugueseName,
    required this.frequencyHz,
  });
}

enum TuningStatus {
  idle,
  inTune,
  flat,
  sharp,
}

class PitchReading {
  final double frequencyHz;
  final String noteName;
  final int octave;
  final double cents; // -50 .. +50
  final GuitarStringSpec closestString;
  final TuningStatus status;

  const PitchReading({
    required this.frequencyHz,
    required this.noteName,
    required this.octave,
    required this.cents,
    required this.closestString,
    required this.status,
  });
}

/// Motor matemático do afinador:
/// - Conversão frequência (Hz) -> nota musical, oitava e desvio em cents
/// - Detecção de pitch pelo algoritmo YIN (evita erros de oitava no violão)
class TunerMath {
  TunerMath._();

  static const List<GuitarStringSpec> standardGuitarStrings = [
    GuitarStringSpec(
      stringNumber: 6,
      symbol: 'E',
      noteWithOctave: 'E2',
      portugueseName: 'Mi grave',
      frequencyHz: 82.41,
    ),
    GuitarStringSpec(
      stringNumber: 5,
      symbol: 'A',
      noteWithOctave: 'A2',
      portugueseName: 'Lá',
      frequencyHz: 110.00,
    ),
    GuitarStringSpec(
      stringNumber: 4,
      symbol: 'D',
      noteWithOctave: 'D3',
      portugueseName: 'Ré',
      frequencyHz: 146.83,
    ),
    GuitarStringSpec(
      stringNumber: 3,
      symbol: 'G',
      noteWithOctave: 'G3',
      portugueseName: 'Sol',
      frequencyHz: 196.00,
    ),
    GuitarStringSpec(
      stringNumber: 2,
      symbol: 'B',
      noteWithOctave: 'B3',
      portugueseName: 'Si',
      frequencyHz: 246.94,
    ),
    GuitarStringSpec(
      stringNumber: 1,
      symbol: 'e',
      noteWithOctave: 'E4',
      portugueseName: 'Mi agudo',
      frequencyHz: 329.63,
    ),
  ];

  static const List<String> _chromaticNotes = [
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

  /// Converte uma frequência em Hz para nota cromática mais próxima e desvio em cents.
  static PitchReading frequencyToPitch(
    double frequencyHz, {
    GuitarStringSpec? targetString,
  }) {
    final midiFloat = 69.0 + 12.0 * (math.log(frequencyHz / 440.0) / math.ln2);
    final nearestMidi = midiFloat.round();
    final noteName = _chromaticNotes[((nearestMidi % 12) + 12) % 12];
    final octave = (nearestMidi ~/ 12) - 1;

    final closest = targetString ?? findClosestString(frequencyHz);
    final double cents;
    if (targetString != null) {
      cents = (1200.0 * (math.log(frequencyHz / targetString.frequencyHz) / math.ln2))
          .clamp(-50.0, 50.0);
    } else {
      cents = ((midiFloat - nearestMidi) * 100.0).clamp(-50.0, 50.0);
    }

    final TuningStatus status;
    if (cents.abs() <= 5.0) {
      status = TuningStatus.inTune;
    } else if (cents < 0) {
      status = TuningStatus.flat;
    } else {
      status = TuningStatus.sharp;
    }

    return PitchReading(
      frequencyHz: frequencyHz,
      noteName: noteName,
      octave: octave,
      cents: cents,
      closestString: closest,
      status: status,
    );
  }

  /// Encontra a corda padrão de violão mais próxima da frequência detectada.
  static GuitarStringSpec findClosestString(double frequencyHz) {
    GuitarStringSpec best = standardGuitarStrings.first;
    double bestDiff = double.infinity;

    for (final s in standardGuitarStrings) {
      final diff = (math.log(frequencyHz / s.frequencyHz)).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        best = s;
      }
    }
    return best;
  }

  /// Detecta a frequência fundamental (Hz) usando o algoritmo YIN.
  /// Retorna `null` para silêncio/ruído ou sinal sem periodicidade clara.
  static double? detectPitchHz(
    List<double> samples,
    int sampleRate, {
    double minHz = 65.0,
    double maxHz = 1000.0,
    double rmsThreshold = 0.012,
    double yinThreshold = 0.15,
  }) {
    final n = samples.length;
    if (n < 512 || sampleRate <= 0) return null;

    // 1. Rejeita silêncio / ruído de fundo via RMS
    double sumSquares = 0.0;
    for (int i = 0; i < n; i++) {
      final v = samples[i];
      sumSquares += v * v;
    }
    final rms = math.sqrt(sumSquares / n);
    if (rms < rmsThreshold) return null;

    final minTau = math.max(2, (sampleRate / maxHz).floor());
    final maxTau = math.min(n ~/ 2 - 1, (sampleRate / minHz).ceil());
    if (maxTau <= minTau) return null;

    final half = n ~/ 2;
    final diff = List<double>.filled(maxTau + 1, 0.0);

    // 2. Função de diferença do YIN
    for (int tau = 1; tau <= maxTau; tau++) {
      double sum = 0.0;
      for (int j = 0; j < half; j++) {
        final d = samples[j] - samples[j + tau];
        sum += d * d;
      }
      diff[tau] = sum;
    }

    // 3. Média cumulativa normalizada (CMNDF)
    final cmndf = List<double>.filled(maxTau + 1, 1.0);
    double runningSum = 0.0;
    for (int tau = 1; tau <= maxTau; tau++) {
      runningSum += diff[tau];
      cmndf[tau] = runningSum == 0.0 ? 1.0 : (diff[tau] * tau) / runningSum;
    }

    // 4. Primeiro mínimo local abaixo do limiar YIN
    int? tauEstimate;
    for (int tau = minTau; tau <= maxTau; tau++) {
      if (cmndf[tau] < yinThreshold) {
        while (tau + 1 <= maxTau && cmndf[tau + 1] < cmndf[tau]) {
          tau++;
        }
        tauEstimate = tau;
        break;
      }
    }

    // Fallback: menor mínimo se for suficientemente confiável
    if (tauEstimate == null) {
      double minVal = 1.0;
      int minIdx = -1;
      for (int tau = minTau; tau <= maxTau; tau++) {
        if (cmndf[tau] < minVal) {
          minVal = cmndf[tau];
          minIdx = tau;
        }
      }
      if (minVal > 0.25 || minIdx < 0) return null;
      tauEstimate = minIdx;
    }

    // 5. Interpolação parabólica para precisão sub-amostra
    double betterTau = tauEstimate.toDouble();
    if (tauEstimate > 1 && tauEstimate < maxTau) {
      final s0 = cmndf[tauEstimate - 1];
      final s1 = cmndf[tauEstimate];
      final s2 = cmndf[tauEstimate + 1];
      final denom = 2.0 * (2.0 * s1 - s2 - s0);
      if (denom.abs() > 1e-9) {
        betterTau += (s2 - s0) / denom;
      }
    }

    final frequency = sampleRate / betterTau;
    if (frequency < minHz || frequency > maxHz) return null;
    return frequency;
  }
}
