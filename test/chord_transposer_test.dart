import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:h5_ccb_cifra/data/guitar_chords_data.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';
import 'package:h5_ccb_cifra/utils/chord_transposer.dart';
import 'package:h5_ccb_cifra/views/hino.dart';

void main() {
  setUp(() {
    rootBundle.clear();
  });

  group('ChordTransposer', () {
    test('transposes A major to B major following harmonic field', () {
      const sampleHtml = '''
<pre id="001">
Tom: <b>A</b>
<b>A</b>   <b>G</b>   <b>D</b>   <b>E7</b>   <b>F#m</b>   <b>Bm7(5-)</b>   <b>D/F#</b>   <b>C#°</b>
</pre>''';

      final transposed = ChordTransposer.transposeHtml(
        sampleHtml,
        fromKey: 'A',
        toKey: 'B',
      );

      expect(transposed, contains('Tom: <b>B</b>'));
      expect(transposed, contains('<b>B</b>'));
      expect(transposed, contains('<b>A</b>'));
      expect(transposed, contains('<b>E</b>'));
      expect(transposed, contains('<b>F#7</b>'));
      expect(transposed, contains('<b>G#m</b>'));
      expect(transposed, contains('<b>C#m7(5-)</b>'));
      expect(transposed, contains('<b>E/G#</b>'));
      expect(transposed, contains('<b>D#°</b>'));
    });

    test('uses flats when transposing into flat keys (E -> F and C -> Bb)', () {
      const sampleE = 'Tom: <b>E</b>\n<b>E</b>  <b>A</b>  <b>B7</b>  <b>F#7</b>';
      final inF = ChordTransposer.transposeHtml(
        sampleE,
        fromKey: 'E',
        toKey: 'F',
      );

      expect(inF, contains('Tom: <b>F</b>'));
      expect(inF, contains('<b>Bb</b>'));
      expect(inF, contains('<b>C7</b>'));
      expect(inF, contains('<b>G7</b>'));

      const sampleC = 'Tom: <b>C</b>\n<b>C</b>  <b>F</b>  <b>G/B</b>  <b>C/E</b>';
      final inBb = ChordTransposer.transposeHtml(
        sampleC,
        fromKey: 'C',
        toKey: 'Bb',
      );

      expect(inBb, contains('Tom: <b>Bb</b>'));
      expect(inBb, contains('<b>Eb</b>'));
      expect(inBb, contains('<b>F/A</b>'));
      expect(inBb, contains('<b>Bb/D</b>'));
    });

    test('preserves trailing ellipsis and blank bold tags', () {
      const sample = 'Tom: <b>E</b>\n<b>E</b><b> </b>  <b>C7...</b>';
      final inF = ChordTransposer.transposeHtml(
        sample,
        fromKey: 'E',
        toKey: 'F',
      );

      expect(inF, contains('<b>F</b><b> </b>'));
      expect(inF, contains('<b>Db7...</b>'));
    });
  });

  testWidgets('HinoView opens key picker and transposes hino 001 from E to F without overflow on narrow viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: HinoView(
          index: '001',
          numero: 1,
          titulo: '1 - Cristo, meu Mestre...',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tom: E'), findsOneWidget);

    await tester.tap(find.text('Tom: E'));
    await tester.pumpAndSettle();

    expect(find.text('Alterar tonalidade'), findsOneWidget);
    expect(find.text('Bb'), findsOneWidget);
    expect(find.text('F#'), findsOneWidget);
    expect(find.text('Padrão'), findsOneWidget);

    await tester.tap(find.text('F'));
    await tester.pumpAndSettle();

    expect(find.text('Tom: F (+1)'), findsOneWidget);
    expect(find.text('Original (E)'), findsOneWidget);
    expect(find.text('Acordes:'), findsOneWidget);
    expect(find.text('Bb'), findsOneWidget);
    expect(find.text('G7'), findsOneWidget);

    // Toca em um acorde transposto para abrir o popup compacto do diagrama
    await tester.tap(find.text('Bb'));
    await tester.pumpAndSettle();

    expect(find.text('Sib / Lá# Maior'), findsOneWidget);
    expect(find.text('Sib • Ré • Fá'), findsOneWidget);
  });

  test('GuitarChord.matchesSearch finds enharmonic spellings like E#, C#, Gb, D#m and Mi#', () {
    List<String> searchSymbols(String query) => mainGuitarChords
        .where((c) => c.matchesSearch(query))
        .map((c) => c.symbol)
        .toList();

    expect(searchSymbols('E#'), containsAll(['F', 'Fm', 'F7']));
    expect(searchSymbols('Mi#'), containsAll(['F', 'Fm', 'F7']));
    expect(searchSymbols('C#'), containsAll(['Db', 'C#m', 'C#7']));
    expect(searchSymbols('Gb'), containsAll(['F#', 'F#m', 'F#7']));
    expect(searchSymbols('D#m'), contains('Ebm'));
    expect(searchSymbols('Fb'), containsAll(['E', 'Em', 'E7']));
    expect(searchSymbols('B#'), containsAll(['C', 'Cm', 'C7']));
    expect(searchSymbols('Cb'), containsAll(['B', 'Bm', 'B7']));
  });

  testWidgets('HinoView persists font size across hymns and disables text selection',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      FontSizeController.instance.setFontSize(16.0);
    });
    addTearDown(() => FontSizeController.instance.setFontSize(16.0));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: HinoView(
          key: const ValueKey('hino1'),
          index: '001',
          numero: 1,
          titulo: '1 - Cristo',
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.byType(SelectableText), findsNothing);
    expect(find.text('16'), findsOneWidget);

    await tester.tap(find.byTooltip('Aumentar fonte'));
    await tester.pumpAndSettle();
    expect(find.text('18'), findsOneWidget);

    // Abre outro hino e verifica se o tamanho 18 foi mantido
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: HinoView(
          key: const ValueKey('hino2'),
          index: '002',
          numero: 2,
          titulo: '2 - Hino 2',
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('18'), findsOneWidget);
    expect(find.byType(SelectableText), findsNothing);
  });
}
