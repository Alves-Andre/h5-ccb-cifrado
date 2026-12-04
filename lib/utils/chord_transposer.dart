/// Representa uma tonalidade musical disponível no seletor.
class MusicalKey {
  final String symbol;
  final String portugueseName;
  final int semitone;
  final bool preferFlats;

  const MusicalKey({
    required this.symbol,
    required this.portugueseName,
    required this.semitone,
    required this.preferFlats,
  });
}

/// Motor de transposição de cifras respeitando o campo harmônico
/// (escolha correta de sustenidos # ou bemóis b conforme a tonalidade alvo),
/// acordes compostos/invertidos (ex.: D/F#, G/B) e alinhamento visual.
class ChordTransposer {
  ChordTransposer._();

  static const List<MusicalKey> allKeys = [
    MusicalKey(symbol: 'C', portugueseName: 'Dó', semitone: 0, preferFlats: false),
    MusicalKey(symbol: 'Db', portugueseName: 'Réb / Dó#', semitone: 1, preferFlats: true),
    MusicalKey(symbol: 'D', portugueseName: 'Ré', semitone: 2, preferFlats: false),
    MusicalKey(symbol: 'Eb', portugueseName: 'Mib / Ré#', semitone: 3, preferFlats: true),
    MusicalKey(symbol: 'E', portugueseName: 'Mi', semitone: 4, preferFlats: false),
    MusicalKey(symbol: 'F', portugueseName: 'Fá', semitone: 5, preferFlats: true),
    MusicalKey(symbol: 'F#', portugueseName: 'Fá# / Solb', semitone: 6, preferFlats: false),
    MusicalKey(symbol: 'G', portugueseName: 'Sol', semitone: 7, preferFlats: false),
    MusicalKey(symbol: 'Ab', portugueseName: 'Láb / Sol#', semitone: 8, preferFlats: true),
    MusicalKey(symbol: 'A', portugueseName: 'Lá', semitone: 9, preferFlats: false),
    MusicalKey(symbol: 'Bb', portugueseName: 'Sib / Lá#', semitone: 10, preferFlats: true),
    MusicalKey(symbol: 'B', portugueseName: 'Si', semitone: 11, preferFlats: false),
  ];

  static const List<String> _sharpScale = [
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

  static const List<String> _flatScale = [
    'C',
    'Db',
    'D',
    'Eb',
    'E',
    'F',
    'Gb',
    'G',
    'Ab',
    'A',
    'Bb',
    'B',
  ];

  static const Map<String, int> _noteToSemitone = {
    'C': 0,
    'B#': 0,
    'C#': 1,
    'Db': 1,
    'D': 2,
    'D#': 3,
    'Eb': 3,
    'E': 4,
    'Fb': 4,
    'F': 5,
    'E#': 5,
    'F#': 6,
    'Gb': 6,
    'G': 7,
    'G#': 8,
    'Ab': 8,
    'A': 9,
    'A#': 10,
    'Bb': 10,
    'B': 11,
    'Cb': 11,
  };

  /// Extrai a tonalidade padrão do HTML da cifra (ex.: `Tom: <b>E</b>` -> `E`).
  static String? extractOriginalKey(String htmlContent) {
    final match = RegExp(
      r'Tom:\s*<b>([^<]+)</b>',
      caseSensitive: false,
    ).firstMatch(htmlContent);
    final raw = match?.group(1)?.trim();
    if (raw == null || raw.isEmpty) return null;
    final noteMatch = RegExp(r'^([A-G][#b]?)').firstMatch(raw);
    return noteMatch?.group(1);
  }

  /// Retorna o [MusicalKey] correspondente a uma nota (ex.: `A`, `C#`, `Bb`).
  static MusicalKey? findKey(String? note) {
    if (note == null) return null;
    final clean = note.trim();
    final semitone = _noteToSemitone[clean];
    if (semitone == null) return null;
    for (final key in allKeys) {
      if (key.semitone == semitone) return key;
    }
    return null;
  }

  /// Calcula a diferença em semitons de [fromKey] para [toKey] no intervalo [-5, +6].
  static int semitoneDelta(String fromKey, String toKey) {
    final from = _noteToSemitone[fromKey.trim()];
    final to = _noteToSemitone[toKey.trim()];
    if (from == null || to == null) return 0;
    int delta = (to - from) % 12;
    if (delta > 6) delta -= 12;
    if (delta <= -6) delta += 12;
    return delta;
  }

  /// Transpõe uma nota isolada (ex.: `A` +2 semitons -> `B`).
  static String transposeNote(
    String note,
    int semitones, {
    required bool preferFlats,
  }) {
    final base = _noteToSemitone[note];
    if (base == null) return note;
    final targetIndex = ((base + semitones) % 12 + 12) % 12;
    return preferFlats ? _flatScale[targetIndex] : _sharpScale[targetIndex];
  }

  /// Transpõe um acorde completo, preservando qualidade, extensões e baixo invertido.
  /// Exemplos: `A` -> `B`, `F#7` -> `G#7`, `D/F#` -> `E/G#`, `Bm7(5-)` -> `C#m7(5-)`.
  static String transposeChord(
    String chord,
    int semitones, {
    required bool preferFlats,
  }) {
    if (semitones == 0) return chord;

    final match = RegExp(r'^(\s*)([A-G][#b]?)(.*)$').firstMatch(chord);
    if (match == null) return chord;

    final leadingSpace = match.group(1)!;
    final rootNote = match.group(2)!;
    final rest = match.group(3)!;

    final transposedRoot = transposeNote(
      rootNote,
      semitones,
      preferFlats: preferFlats,
    );

    // Transpõe também o baixo de acordes invertidos (ex.: /F#, /B, /A#)
    final transposedRest = rest.replaceAllMapped(
      RegExp(r'/([A-G][#b]?)'),
      (slashMatch) {
        final bassNote = slashMatch.group(1)!;
        final transposedBass = transposeNote(
          bassNote,
          semitones,
          preferFlats: preferFlats,
        );
        return '/$transposedBass';
      },
    );

    return '$leadingSpace$transposedRoot$transposedRest';
  }

  /// Transpõe todas as tags `<b>...</b>` no HTML da cifra de [fromKey] para [toKey],
  /// ajustando espaços adjacentes para preservar o alinhamento sobre a letra.
  static String transposeHtml(
    String htmlContent, {
    required String fromKey,
    required String toKey,
  }) {
    final delta = semitoneDelta(fromKey, toKey);
    if (delta == 0) return htmlContent;

    final targetKey = findKey(toKey);
    final preferFlats = targetKey?.preferFlats ?? toKey.contains('b');

    final lines = htmlContent.replaceAll('\r\n', '\n').split('\n');
    final transposedLines = lines.map((line) {
      if (!line.contains('<b>') && !line.contains('<B>')) {
        return line;
      }
      return _transposeLinePreservingAlignment(
        line,
        delta,
        preferFlats: preferFlats,
      );
    });

    return transposedLines.join('\n');
  }

  /// Extrai os acordes únicos presentes no HTML da cifra (em ordem de aparição),
  /// removendo reticências (`C7...` -> `C7`) e tags vazias (`<b> </b>`).
  static List<String> extractUniqueChords(String htmlContent) {
    final cleaned = htmlContent.replaceAll(
      RegExp(r'Tom:\s*<b>[^<]*</b>', caseSensitive: false),
      '',
    );
    final regex = RegExp(r'<b>([^<]+)</b>', caseSensitive: false);
    final seen = <String>{};
    final result = <String>[];

    for (final match in regex.allMatches(cleaned)) {
      var token = match.group(1)!.trim();
      if (token.isEmpty) continue;
      token = token.replaceAll(RegExp(r'\.+$'), '').trim();
      if (token.isEmpty) continue;
      if (!RegExp(r'^[A-G][#b]?').hasMatch(token)) continue;
      if (seen.add(token)) {
        result.add(token);
      }
    }

    return result;
  }

  static String _transposeLinePreservingAlignment(
    String line,
    int semitones, {
    required bool preferFlats,
  }) {
    final regex = RegExp(r'<b>([^<]*)</b>', caseSensitive: false);
    final matches = regex.allMatches(line).toList();
    if (matches.isEmpty) return line;

    final buffer = StringBuffer();
    int lastEnd = 0;
    int pendingShift = 0;

    for (final match in matches) {
      var gap = line.substring(lastEnd, match.start);

      // Compensa pequenas variações de largura de acorde (ex.: E -> F#) nos espaços entre acordes
      if (pendingShift != 0 && RegExp(r'^ +$').hasMatch(gap)) {
        if (pendingShift > 0) {
          final removable = (gap.length - 1).clamp(0, pendingShift);
          gap = gap.substring(removable);
          pendingShift -= removable;
        } else {
          gap = gap + (' ' * (-pendingShift));
          pendingShift = 0;
        }
      } else {
        pendingShift = 0;
      }

      buffer.write(gap);

      final originalChord = match.group(1)!;
      final transposedChord = transposeChord(
        originalChord,
        semitones,
        preferFlats: preferFlats,
      );

      buffer.write('<b>$transposedChord</b>');
      pendingShift += transposedChord.length - originalChord.length;
      lastEnd = match.end;
    }

    buffer.write(line.substring(lastEnd));
    return buffer.toString();
  }
}
