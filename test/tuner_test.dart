import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:h5_ccb_cifra/main.dart';
import 'package:h5_ccb_cifra/utils/tuner_math.dart';

List<double> _generateSine(double freqHz, {int sampleRate = 44100, int length = 2048}) {
  return List<double>.generate(
    length,
    (i) => 0.5 * math.sin(2 * math.pi * freqHz * i / sampleRate),
  );
}

void main() {
  group('TunerMath (YIN pitch detection)', () {
    test('detects all 6 standard guitar string frequencies accurately', () {
      for (final spec in TunerMath.standardGuitarStrings) {
        final samples = _generateSine(spec.frequencyHz);
        final detected = TunerMath.detectPitchHz(samples, 44100);
        expect(detected, isNotNull, reason: 'Failed on ${spec.noteWithOctave}');
        expect(
          (detected! - spec.frequencyHz).abs(),
          lessThan(1.5),
          reason: 'Expected ~${spec.frequencyHz} Hz, got $detected Hz',
        );

        final reading = TunerMath.frequencyToPitch(detected);
        expect(reading.status, TuningStatus.inTune);
        expect(reading.closestString.stringNumber, spec.stringNumber);
      }
    });

    test('detects flat, inTune, and sharp deviations correctly', () {
      final flat = TunerMath.frequencyToPitch(
        106.0,
        targetString: TunerMath.standardGuitarStrings[1], // A2 = 110Hz
      );
      expect(flat.status, TuningStatus.flat);
      expect(flat.cents, lessThan(-5));

      final sharp = TunerMath.frequencyToPitch(
        114.0,
        targetString: TunerMath.standardGuitarStrings[1],
      );
      expect(sharp.status, TuningStatus.sharp);
      expect(sharp.cents, greaterThan(5));

      final silence = List<double>.filled(2048, 0.0);
      expect(TunerMath.detectPitchHz(silence, 44100), isNull);
    });
  });

  testWidgets('Opens Afinador from MenuDrawer without overflow on narrow viewport',
      (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const H5CcbCifraApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Abre o menu lateral e navega para Afinador
    await tester.tap(find.byTooltip('Abrir menu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Afinador'), findsOneWidget);
    await tester.tap(find.text('Afinador'));
    await tester.pumpAndSettle();

    expect(find.text('Afinação padrão • E A D G B e'), findsOneWidget);
    expect(find.text('Ativar Microfone'), findsOneWidget);
    expect(find.text('Cordas do Violão'), findsOneWidget);
    expect(find.text('6ª corda'), findsOneWidget);
    expect(find.text('1ª corda'), findsOneWidget);
  });
}
