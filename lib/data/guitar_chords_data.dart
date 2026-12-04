enum ChordCategory {
  major('Maiores'),
  minor('Menores'),
  seventh('Com 7ª'),
  diminished('Diminutos'),
  special('Outros');

  final String label;
  const ChordCategory(this.label);
}

class ChordBarre {
  final int fret; // Casa relativa (1..4)
  final int startString; // 0 = 6ª corda (E grave) .. 5 = 1ª corda (e aguda)
  final int endString;

  const ChordBarre({
    required this.fret,
    required this.startString,
    required this.endString,
  });
}

class GuitarChord {
  final String symbol;
  final String name;
  final ChordCategory category;
  final String notes;
  final int baseFret;

  /// Casas relativas para as 6 cordas (da 6ª corda E grave até a 1ª corda e aguda).
  /// `-1` = corda abafada (X), `0` = corda solta (O), `1..4` = casa relativa ao [baseFret].
  final List<int> frets;

  /// Dedo em cada corda (`0` = solta/abafada, `1` = indicador, `2` = médio, `3` = anelar, `4` = mínimo).
  final List<int> fingers;

  final ChordBarre? barre;

  const GuitarChord({
    required this.symbol,
    required this.name,
    required this.category,
    required this.notes,
    this.baseFret = 1,
    required this.frets,
    required this.fingers,
    this.barre,
  });

  /// Rótulo amigável exibindo grafia enarmônica comum nos acidentes (ex.: `Db / C#`).
  String get displaySymbol {
    final match = RegExp(r'^([A-G][#b])([^/]*)$').firstMatch(symbol);
    if (match == null) return symbol;
    final root = match.group(1)!;
    final suffix = match.group(2)!;
    final altRoot = _enharmonicToCanonical[root] ??
        _enharmonicToCanonical.entries
            .where((e) => e.value == root)
            .map((e) => e.key)
            .firstOrNull;
    if (altRoot == null) return symbol;
    return '$symbol / $altRoot$suffix';
  }

  /// Verifica se o acorde corresponde à busca, incluindo grafias enarmônicas
  /// (`C#` <-> `Db`, `E#` <-> `F`, `Fb` <-> `E`, `B#` <-> `C`, `Cb` <-> `B`, etc.)
  /// e nomes em português com ou sem acento (`Mi#`, `Do#`, `Solb`).
  bool matchesSearch(String rawQuery) {
    final q = _normalizeSearch(rawQuery);
    if (q.isEmpty) return true;

    if (_normalizeSearch(symbol).contains(q) ||
        _normalizeSearch(displaySymbol).contains(q) ||
        _normalizeSearch(name).contains(q) ||
        _normalizeSearch(notes).contains(q)) {
      return true;
    }

    for (final alias in _buildEnharmonicAliases(symbol)) {
      if (_normalizeSearch(alias).contains(q)) {
        return true;
      }
    }

    return false;
  }
}

const List<GuitarChord> mainGuitarChords = [
  // === MAIORES ===
  GuitarChord(
    symbol: 'C',
    name: 'Dó Maior',
    category: ChordCategory.major,
    notes: 'Dó • Mi • Sol',
    frets: [-1, 3, 2, 0, 1, 0],
    fingers: [0, 3, 2, 0, 1, 0],
  ),
  GuitarChord(
    symbol: 'Db',
    name: 'Réb / Dó# Maior',
    category: ChordCategory.major,
    notes: 'Réb • Fá • Láb',
    baseFret: 4,
    frets: [-1, 1, 3, 3, 3, 1],
    fingers: [0, 1, 2, 3, 4, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'D',
    name: 'Ré Maior',
    category: ChordCategory.major,
    notes: 'Ré • Fá# • Lá',
    frets: [-1, -1, 0, 2, 3, 2],
    fingers: [0, 0, 0, 1, 3, 2],
  ),
  GuitarChord(
    symbol: 'Eb',
    name: 'Mib / Ré# Maior',
    category: ChordCategory.major,
    notes: 'Mib • Sol • Sib',
    baseFret: 6,
    frets: [-1, 1, 3, 3, 3, 1],
    fingers: [0, 1, 2, 3, 4, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'E',
    name: 'Mi Maior',
    category: ChordCategory.major,
    notes: 'Mi • Sol# • Si',
    frets: [0, 2, 2, 1, 0, 0],
    fingers: [0, 2, 3, 1, 0, 0],
  ),
  GuitarChord(
    symbol: 'F',
    name: 'Fá Maior',
    category: ChordCategory.major,
    notes: 'Fá • Lá • Dó',
    frets: [1, 3, 3, 2, 1, 1],
    fingers: [1, 3, 4, 2, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'F#',
    name: 'Fá# / Solb Maior',
    category: ChordCategory.major,
    notes: 'Fá# • Lá# • Dó#',
    baseFret: 2,
    frets: [1, 3, 3, 2, 1, 1],
    fingers: [1, 3, 4, 2, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'G',
    name: 'Sol Maior',
    category: ChordCategory.major,
    notes: 'Sol • Si • Ré',
    frets: [3, 2, 0, 0, 0, 3],
    fingers: [2, 1, 0, 0, 0, 3],
  ),
  GuitarChord(
    symbol: 'Ab',
    name: 'Láb / Sol# Maior',
    category: ChordCategory.major,
    notes: 'Láb • Dó • Mib',
    baseFret: 4,
    frets: [1, 3, 3, 2, 1, 1],
    fingers: [1, 3, 4, 2, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'A',
    name: 'Lá Maior',
    category: ChordCategory.major,
    notes: 'Lá • Dó# • Mi',
    frets: [-1, 0, 2, 2, 2, 0],
    fingers: [0, 0, 1, 2, 3, 0],
  ),
  GuitarChord(
    symbol: 'Bb',
    name: 'Sib / Lá# Maior',
    category: ChordCategory.major,
    notes: 'Sib • Ré • Fá',
    frets: [-1, 1, 3, 3, 3, 1],
    fingers: [0, 1, 2, 3, 4, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'B',
    name: 'Si Maior',
    category: ChordCategory.major,
    notes: 'Si • Ré# • Fá#',
    baseFret: 2,
    frets: [-1, 1, 3, 3, 3, 1],
    fingers: [0, 1, 2, 3, 4, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),

  // === MENORES ===
  GuitarChord(
    symbol: 'Cm',
    name: 'Dó Menor',
    category: ChordCategory.minor,
    notes: 'Dó • Mib • Sol',
    baseFret: 3,
    frets: [-1, 1, 3, 3, 2, 1],
    fingers: [0, 1, 3, 4, 2, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'C#m',
    name: 'Dó# Menor',
    category: ChordCategory.minor,
    notes: 'Dó# • Mi • Sol#',
    baseFret: 4,
    frets: [-1, 1, 3, 3, 2, 1],
    fingers: [0, 1, 3, 4, 2, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'Dm',
    name: 'Ré Menor',
    category: ChordCategory.minor,
    notes: 'Ré • Fá • Lá',
    frets: [-1, -1, 0, 2, 3, 1],
    fingers: [0, 0, 0, 2, 3, 1],
  ),
  GuitarChord(
    symbol: 'Ebm',
    name: 'Mib / Ré# Menor',
    category: ChordCategory.minor,
    notes: 'Mib • Solb • Sib',
    baseFret: 6,
    frets: [-1, 1, 3, 3, 2, 1],
    fingers: [0, 1, 3, 4, 2, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'Em',
    name: 'Mi Menor',
    category: ChordCategory.minor,
    notes: 'Mi • Sol • Si',
    frets: [0, 2, 2, 0, 0, 0],
    fingers: [0, 2, 3, 0, 0, 0],
  ),
  GuitarChord(
    symbol: 'Fm',
    name: 'Fá Menor',
    category: ChordCategory.minor,
    notes: 'Fá • Láb • Dó',
    frets: [1, 3, 3, 1, 1, 1],
    fingers: [1, 3, 4, 1, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'F#m',
    name: 'Fá# Menor',
    category: ChordCategory.minor,
    notes: 'Fá# • Lá • Dó#',
    baseFret: 2,
    frets: [1, 3, 3, 1, 1, 1],
    fingers: [1, 3, 4, 1, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'Gm',
    name: 'Sol Menor',
    category: ChordCategory.minor,
    notes: 'Sol • Sib • Ré',
    baseFret: 3,
    frets: [1, 3, 3, 1, 1, 1],
    fingers: [1, 3, 4, 1, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'G#m',
    name: 'Sol# Menor',
    category: ChordCategory.minor,
    notes: 'Sol# • Si • Ré#',
    baseFret: 4,
    frets: [1, 3, 3, 1, 1, 1],
    fingers: [1, 3, 4, 1, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'Am',
    name: 'Lá Menor',
    category: ChordCategory.minor,
    notes: 'Lá • Dó • Mi',
    frets: [-1, 0, 2, 2, 1, 0],
    fingers: [0, 0, 2, 3, 1, 0],
  ),
  GuitarChord(
    symbol: 'Bbm',
    name: 'Sib Menor',
    category: ChordCategory.minor,
    notes: 'Sib • Réb • Fá',
    frets: [-1, 1, 3, 3, 2, 1],
    fingers: [0, 1, 3, 4, 2, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'Bm',
    name: 'Si Menor',
    category: ChordCategory.minor,
    notes: 'Si • Ré • Fá#',
    baseFret: 2,
    frets: [-1, 1, 3, 3, 2, 1],
    fingers: [0, 1, 3, 4, 2, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),

  // === COM SÉTIMA ===
  GuitarChord(
    symbol: 'C7',
    name: 'Dó com 7ª',
    category: ChordCategory.seventh,
    notes: 'Dó • Mi • Sol • Sib',
    frets: [-1, 3, 2, 3, 1, 0],
    fingers: [0, 3, 2, 4, 1, 0],
  ),
  GuitarChord(
    symbol: 'C#7',
    name: 'Dó# com 7ª',
    category: ChordCategory.seventh,
    notes: 'Dó# • Fá • Sol# • Si',
    baseFret: 4,
    frets: [-1, 1, 3, 1, 3, 1],
    fingers: [0, 1, 3, 1, 4, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'D7',
    name: 'Ré com 7ª',
    category: ChordCategory.seventh,
    notes: 'Ré • Fá# • Lá • Dó',
    frets: [-1, -1, 0, 2, 1, 2],
    fingers: [0, 0, 0, 2, 1, 3],
  ),
  GuitarChord(
    symbol: 'Eb7',
    name: 'Mib com 7ª',
    category: ChordCategory.seventh,
    notes: 'Mib • Sol • Sib • Réb',
    baseFret: 6,
    frets: [-1, 1, 3, 1, 3, 1],
    fingers: [0, 1, 3, 1, 4, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'E7',
    name: 'Mi com 7ª',
    category: ChordCategory.seventh,
    notes: 'Mi • Sol# • Si • Ré',
    frets: [0, 2, 0, 1, 0, 0],
    fingers: [0, 2, 0, 1, 0, 0],
  ),
  GuitarChord(
    symbol: 'F7',
    name: 'Fá com 7ª',
    category: ChordCategory.seventh,
    notes: 'Fá • Lá • Dó • Mib',
    frets: [1, 3, 1, 2, 1, 1],
    fingers: [1, 3, 1, 2, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'F#7',
    name: 'Fá# com 7ª',
    category: ChordCategory.seventh,
    notes: 'Fá# • Lá# • Dó# • Mi',
    baseFret: 2,
    frets: [1, 3, 1, 2, 1, 1],
    fingers: [1, 3, 1, 2, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'G7',
    name: 'Sol com 7ª',
    category: ChordCategory.seventh,
    notes: 'Sol • Si • Ré • Fá',
    frets: [3, 2, 0, 0, 0, 1],
    fingers: [3, 2, 0, 0, 0, 1],
  ),
  GuitarChord(
    symbol: 'Ab7',
    name: 'Láb com 7ª',
    category: ChordCategory.seventh,
    notes: 'Láb • Dó • Mib • Solb',
    baseFret: 4,
    frets: [1, 3, 1, 2, 1, 1],
    fingers: [1, 3, 1, 2, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'A7',
    name: 'Lá com 7ª',
    category: ChordCategory.seventh,
    notes: 'Lá • Dó# • Mi • Sol',
    frets: [-1, 0, 2, 0, 2, 0],
    fingers: [0, 0, 2, 0, 3, 0],
  ),
  GuitarChord(
    symbol: 'Bb7',
    name: 'Sib com 7ª',
    category: ChordCategory.seventh,
    notes: 'Sib • Ré • Fá • Láb',
    frets: [-1, 1, 3, 1, 3, 1],
    fingers: [0, 1, 3, 1, 4, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'B7',
    name: 'Si com 7ª',
    category: ChordCategory.seventh,
    notes: 'Si • Ré# • Fá# • Lá',
    frets: [-1, 2, 1, 2, 0, 2],
    fingers: [0, 2, 1, 3, 0, 4],
  ),

  // === DIMINUTOS (12) ===
  GuitarChord(
    symbol: 'C°',
    name: 'Dó Diminuto',
    category: ChordCategory.diminished,
    notes: 'Dó • Mib • Solb • Lá',
    baseFret: 1,
    frets: [-1, -1, 1, 2, 1, 2],
    fingers: [0, 0, 1, 3, 2, 4],
  ),
  GuitarChord(
    symbol: 'C#°',
    name: 'Dó# Diminuto',
    category: ChordCategory.diminished,
    notes: 'Dó# • Mi • Sol • Sib',
    baseFret: 2,
    frets: [-1, -1, 1, 2, 1, 2],
    fingers: [0, 0, 1, 3, 2, 4],
  ),
  GuitarChord(
    symbol: 'D°',
    name: 'Ré Diminuto',
    category: ChordCategory.diminished,
    notes: 'Ré • Fá • Láb • Si',
    baseFret: 1,
    frets: [-1, -1, 0, 1, 0, 1],
    fingers: [0, 0, 0, 1, 0, 2],
  ),
  GuitarChord(
    symbol: 'D#°',
    name: 'Ré# Diminuto',
    category: ChordCategory.diminished,
    notes: 'Ré# • Fá# • Lá • Dó',
    baseFret: 1,
    frets: [-1, -1, 1, 2, 1, 2],
    fingers: [0, 0, 1, 3, 2, 4],
  ),
  GuitarChord(
    symbol: 'E°',
    name: 'Mi Diminuto',
    category: ChordCategory.diminished,
    notes: 'Mi • Sol • Sib • Réb',
    baseFret: 2,
    frets: [-1, -1, 1, 2, 1, 2],
    fingers: [0, 0, 1, 3, 2, 4],
  ),
  GuitarChord(
    symbol: 'F°',
    name: 'Fá Diminuto',
    category: ChordCategory.diminished,
    notes: 'Fá • Láb • Si • Ré',
    baseFret: 3,
    frets: [-1, -1, 1, 2, 1, 2],
    fingers: [0, 0, 1, 3, 2, 4],
  ),
  GuitarChord(
    symbol: 'F#°',
    name: 'Fá# Diminuto',
    category: ChordCategory.diminished,
    notes: 'Fá# • Lá • Dó • Mib',
    baseFret: 1,
    frets: [-1, -1, 1, 2, 1, 2],
    fingers: [0, 0, 1, 3, 2, 4],
  ),
  GuitarChord(
    symbol: 'G°',
    name: 'Sol Diminuto',
    category: ChordCategory.diminished,
    notes: 'Sol • Sib • Réb • Mi',
    baseFret: 2,
    frets: [-1, -1, 1, 2, 1, 2],
    fingers: [0, 0, 1, 3, 2, 4],
  ),
  GuitarChord(
    symbol: 'G#°',
    name: 'Sol# Diminuto',
    category: ChordCategory.diminished,
    notes: 'Sol# • Si • Ré • Fá',
    baseFret: 3,
    frets: [-1, -1, 1, 2, 1, 2],
    fingers: [0, 0, 1, 3, 2, 4],
  ),
  GuitarChord(
    symbol: 'A°',
    name: 'Lá Diminuto',
    category: ChordCategory.diminished,
    notes: 'Lá • Dó • Mib • Solb',
    baseFret: 1,
    frets: [-1, -1, 1, 2, 1, 2],
    fingers: [0, 0, 1, 3, 2, 4],
  ),
  GuitarChord(
    symbol: 'A#°',
    name: 'Lá# / Sib Diminuto',
    category: ChordCategory.diminished,
    notes: 'Lá# • Dó# • Mi • Sol',
    baseFret: 2,
    frets: [-1, -1, 1, 2, 1, 2],
    fingers: [0, 0, 1, 3, 2, 4],
  ),
  GuitarChord(
    symbol: 'B°',
    name: 'Si Diminuto',
    category: ChordCategory.diminished,
    notes: 'Si • Ré • Fá • Láb',
    baseFret: 3,
    frets: [-1, -1, 1, 2, 1, 2],
    fingers: [0, 0, 1, 3, 2, 4],
  ),

  // === OUTROS ESSENCIAIS DO HINÁRIO ===
  GuitarChord(
    symbol: 'Am7',
    name: 'Lá Menor c/ 7ª',
    category: ChordCategory.special,
    notes: 'Lá • Dó • Mi • Sol',
    frets: [-1, 0, 2, 0, 1, 0],
    fingers: [0, 0, 2, 0, 1, 0],
  ),
  GuitarChord(
    symbol: 'Dm7',
    name: 'Ré Menor c/ 7ª',
    category: ChordCategory.special,
    notes: 'Ré • Fá • Lá • Dó',
    frets: [-1, -1, 0, 2, 1, 1],
    fingers: [0, 0, 0, 2, 1, 1],
    barre: ChordBarre(fret: 1, startString: 4, endString: 5),
  ),
  GuitarChord(
    symbol: 'Em7',
    name: 'Mi Menor c/ 7ª',
    category: ChordCategory.special,
    notes: 'Mi • Sol • Si • Ré',
    frets: [0, 2, 0, 0, 0, 0],
    fingers: [0, 2, 0, 0, 0, 0],
  ),
  GuitarChord(
    symbol: 'Bm7',
    name: 'Si Menor c/ 7ª',
    category: ChordCategory.special,
    notes: 'Si • Ré • Fá# • Lá',
    baseFret: 2,
    frets: [-1, 1, 3, 1, 2, 1],
    fingers: [0, 1, 3, 1, 2, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'F#m7',
    name: 'Fá# Menor c/ 7ª',
    category: ChordCategory.special,
    notes: 'Fá# • Lá • Dó# • Mi',
    baseFret: 2,
    frets: [1, 3, 1, 1, 1, 1],
    fingers: [1, 3, 1, 1, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'C#m7',
    name: 'Dó# Menor c/ 7ª',
    category: ChordCategory.special,
    notes: 'Dó# • Mi • Sol# • Si',
    baseFret: 4,
    frets: [-1, 1, 3, 1, 2, 1],
    fingers: [0, 1, 3, 1, 2, 1],
    barre: ChordBarre(fret: 1, startString: 1, endString: 5),
  ),
  GuitarChord(
    symbol: 'Bm7(5-)',
    name: 'Si Meio-Diminuto',
    category: ChordCategory.special,
    notes: 'Si • Ré • Fá • Lá',
    frets: [-1, 2, 3, 2, 3, -1],
    fingers: [0, 1, 3, 2, 4, 0],
  ),
  GuitarChord(
    symbol: 'C9',
    name: 'Dó com 9ª',
    category: ChordCategory.special,
    notes: 'Dó • Mi • Sol • Sib • Ré',
    baseFret: 2,
    frets: [-1, 2, 1, 2, 2, 2],
    fingers: [0, 2, 1, 3, 3, 3],
  ),
  GuitarChord(
    symbol: 'A9',
    name: 'Lá com 9ª',
    category: ChordCategory.special,
    notes: 'Lá • Dó# • Mi • Sol • Si',
    frets: [-1, 0, 2, 4, 2, 3],
    fingers: [0, 0, 1, 4, 2, 3],
  ),
  GuitarChord(
    symbol: 'Bb9',
    name: 'Sib com 9ª',
    category: ChordCategory.special,
    notes: 'Sib • Ré • Fá • Láb • Dó',
    frets: [-1, 1, 0, 1, 1, 1],
    fingers: [0, 1, 0, 2, 3, 4],
  ),
  GuitarChord(
    symbol: 'E4',
    name: 'Mi com 4ª (Esus4)',
    category: ChordCategory.special,
    notes: 'Mi • Lá • Si',
    frets: [0, 2, 2, 2, 0, 0],
    fingers: [0, 1, 2, 3, 0, 0],
  ),
  GuitarChord(
    symbol: 'F4',
    name: 'Fá com 4ª (Fsus4)',
    category: ChordCategory.special,
    notes: 'Fá • Sib • Dó',
    frets: [1, 3, 3, 3, 1, 1],
    fingers: [1, 2, 3, 4, 1, 1],
    barre: ChordBarre(fret: 1, startString: 0, endString: 5),
  ),
  GuitarChord(
    symbol: 'G4',
    name: 'Sol com 4ª (Gsus4)',
    category: ChordCategory.special,
    notes: 'Sol • Dó • Ré',
    frets: [3, 3, 0, 0, 1, 3],
    fingers: [2, 3, 0, 0, 1, 4],
  ),
  GuitarChord(
    symbol: 'D/F#',
    name: 'Ré c/ baixo em Fá#',
    category: ChordCategory.special,
    notes: 'Fá# • Ré • Lá',
    frets: [2, 0, 0, 2, 3, 2],
    fingers: [1, 0, 0, 2, 4, 3],
  ),
  GuitarChord(
    symbol: 'G/B',
    name: 'Sol c/ baixo em Si',
    category: ChordCategory.special,
    notes: 'Si • Sol • Ré',
    frets: [-1, 2, 0, 0, 3, 3],
    fingers: [0, 1, 0, 0, 3, 4],
  ),
  GuitarChord(
    symbol: 'C/E',
    name: 'Dó c/ baixo em Mi',
    category: ChordCategory.special,
    notes: 'Mi • Dó • Sol',
    frets: [0, 3, 2, 0, 1, 0],
    fingers: [0, 3, 2, 0, 1, 0],
  ),
  GuitarChord(
    symbol: 'D/A',
    name: 'Ré c/ baixo em Lá',
    category: ChordCategory.special,
    notes: 'Lá • Ré • Fá#',
    frets: [-1, 0, 0, 2, 3, 2],
    fingers: [0, 0, 0, 1, 3, 2],
  ),
  GuitarChord(
    symbol: 'C/A#',
    name: 'Dó c/ baixo em Sib',
    category: ChordCategory.special,
    notes: 'Sib • Dó • Mi • Sol',
    frets: [-1, 1, 2, 0, 1, 0],
    fingers: [0, 1, 3, 0, 2, 0],
  ),
  GuitarChord(
    symbol: 'C5+',
    name: 'Dó Aumentado',
    category: ChordCategory.special,
    notes: 'Dó • Mi • Sol#',
    frets: [-1, 3, 2, 1, 1, 0],
    fingers: [0, 4, 3, 1, 2, 0],
  ),
  GuitarChord(
    symbol: 'D5+',
    name: 'Ré Aumentado',
    category: ChordCategory.special,
    notes: 'Ré • Fá# • Lá#',
    frets: [-1, -1, 0, 3, 3, 2],
    fingers: [0, 0, 0, 2, 3, 1],
  ),
];

/// Resultado da busca de um acorde, permitindo exibir observação extra (ex.: baixo invertido).
class ResolvedGuitarChord {
  final GuitarChord chord;
  final String? hint;

  const ResolvedGuitarChord({required this.chord, this.hint});
}

const Map<String, String> _enharmonicToCanonical = {
  'C#': 'Db',
  'D#': 'Eb',
  'Gb': 'F#',
  'G#': 'Ab',
  'A#': 'Bb',
  'E#': 'F',
  'Fb': 'E',
  'B#': 'C',
  'Cb': 'B',
};

const Map<String, List<String>> _allEnharmonicRoots = {
  'C': ['C', 'B#', 'Dó', 'Si#'],
  'Db': ['Db', 'C#', 'Réb', 'Dó#'],
  'C#': ['C#', 'Db', 'Dó#', 'Réb'],
  'D': ['D', 'Ré'],
  'Eb': ['Eb', 'D#', 'Mib', 'Ré#'],
  'D#': ['D#', 'Eb', 'Ré#', 'Mib'],
  'E': ['E', 'Fb', 'Mi', 'Fáb'],
  'F': ['F', 'E#', 'Fá', 'Mi#'],
  'F#': ['F#', 'Gb', 'Fá#', 'Solb'],
  'Gb': ['Gb', 'F#', 'Solb', 'Fá#'],
  'G': ['G', 'Sol'],
  'Ab': ['Ab', 'G#', 'Láb', 'Sol#'],
  'G#': ['G#', 'Ab', 'Sol#', 'Láb'],
  'A': ['A', 'Lá'],
  'Bb': ['Bb', 'A#', 'Sib', 'Lá#'],
  'A#': ['A#', 'Bb', 'Lá#', 'Sib'],
  'B': ['B', 'Cb', 'Si', 'Dób'],
};

String _normalizeSearch(String input) {
  return input
      .trim()
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('à', 'a')
      .replaceAll('â', 'a')
      .replaceAll('ã', 'a')
      .replaceAll('é', 'e')
      .replaceAll('ê', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ô', 'o')
      .replaceAll('õ', 'o')
      .replaceAll('ú', 'u');
}

List<String> _buildEnharmonicAliases(String symbol) {
  final match = RegExp(r'^([A-G][#b]?)([^/]*)(?:/([A-G][#b]?))?$').firstMatch(symbol);
  if (match == null) return const [];
  final root = match.group(1)!;
  final suffix = match.group(2)!;
  final bass = match.group(3);

  final rootAliases = _allEnharmonicRoots[root] ?? [root];
  final bassAliases = bass != null ? (_allEnharmonicRoots[bass] ?? [bass]) : const <String>[];

  final result = <String>[];
  for (final r in rootAliases) {
    if (bass == null) {
      result.add('$r$suffix');
    } else {
      for (final b in bassAliases) {
        result.add('$r$suffix/$b');
      }
    }
  }
  return result;
}

const Map<String, int> _rootSemitone = {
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

const Map<String, String> _rootPtNames = {
  'C': 'Dó',
  'B#': 'Si#',
  'C#': 'Dó#',
  'Db': 'Réb',
  'D': 'Ré',
  'D#': 'Ré#',
  'Eb': 'Mib',
  'E': 'Mi',
  'Fb': 'Fáb',
  'F': 'Fá',
  'E#': 'Mi#',
  'F#': 'Fá#',
  'Gb': 'Solb',
  'G': 'Sol',
  'G#': 'Sol#',
  'Ab': 'Láb',
  'A': 'Lá',
  'A#': 'Lá#',
  'Bb': 'Sib',
  'B': 'Si',
  'Cb': 'Dób',
};

/// Encontra o diagrama de violão para qualquer cifra (incluindo enarmônicos e tons transpostos).
ResolvedGuitarChord? resolveGuitarChord(String rawSymbol) {
  final clean = rawSymbol.trim().replaceAll(RegExp(r'\.+$'), '').trim();
  if (clean.isEmpty) return null;

  // 1. Busca exata no catálogo principal
  for (final chord in mainGuitarChords) {
    if (chord.symbol == clean) {
      return ResolvedGuitarChord(chord: chord);
    }
  }

  // Separa raiz, qualidade e eventual baixo invertido (/X)
  final match = RegExp(r'^([A-G][#b]?)([^/]*)(?:/([A-G][#b]?))?$').firstMatch(clean);
  if (match == null) return null;

  final root = match.group(1)!;
  final quality = match.group(2)!.trim();
  final bass = match.group(3);

  // 2. Busca por enarmônico exato (ex.: Gb -> F#, D#m -> Ebm, G#7 -> Ab7, C# -> Db)
  final altRoot = _enharmonicToCanonical[root] ??
      _enharmonicToCanonical.entries
          .where((e) => e.value == root)
          .map((e) => e.key)
          .firstOrNull;

  if (altRoot != null) {
    final altSymbol = bass != null ? '$altRoot$quality/$bass' : '$altRoot$quality';
    for (final chord in mainGuitarChords) {
      if (chord.symbol == altSymbol) {
        return ResolvedGuitarChord(
          chord: GuitarChord(
            symbol: clean,
            name: chord.name,
            category: chord.category,
            notes: chord.notes,
            baseFret: chord.baseFret,
            frets: chord.frets,
            fingers: chord.fingers,
            barre: chord.barre,
          ),
        );
      }
    }
  }

  final semitone = _rootSemitone[root];
  final ptRoot = _rootPtNames[root] ?? root;

  if (semitone != null) {
    // 3. Formas móveis exatas para qualidades usadas no hinário em qualquer tonalidade
    if (bass == null) {
      // Menor com 7ª (m7)
      if (quality == 'm7') {
        if (semitone >= 5 && semitone <= 8) {
          final base = semitone - 4;
          return ResolvedGuitarChord(
            chord: GuitarChord(
              symbol: clean,
              name: '$ptRoot Menor c/ 7ª',
              category: ChordCategory.special,
              notes: 'Acorde menor com 7ª menor',
              baseFret: base,
              frets: const [1, 3, 1, 1, 1, 1],
              fingers: const [1, 3, 1, 1, 1, 1],
              barre: const ChordBarre(fret: 1, startString: 0, endString: 5),
            ),
          );
        } else {
          final base = ((semitone - 9) % 12 + 12) % 12;
          return ResolvedGuitarChord(
            chord: GuitarChord(
              symbol: clean,
              name: '$ptRoot Menor c/ 7ª',
              category: ChordCategory.special,
              notes: 'Acorde menor com 7ª menor',
              baseFret: base == 0 ? 1 : base,
              frets: const [-1, 1, 3, 1, 2, 1],
              fingers: const [0, 1, 3, 1, 2, 1],
              barre: const ChordBarre(fret: 1, startString: 1, endString: 5),
            ),
          );
        }
      }

      // Diminuto (° ou º ou dim)
      if (quality == '°' || quality == 'º' || quality == 'dim') {
        final baseFret = (semitone % 3) + 1;
        return ResolvedGuitarChord(
          chord: GuitarChord(
            symbol: clean,
            name: '$ptRoot Diminuto',
            category: ChordCategory.special,
            notes: 'Tétrade diminuta simétrica',
            baseFret: baseFret,
            frets: const [-1, -1, 1, 2, 1, 2],
            fingers: const [0, 0, 1, 3, 2, 4],
          ),
        );
      }

      // Meio-diminuto m7(5-)
      if (quality == 'm7(5-)') {
        final base = ((semitone - 9) % 12 + 12) % 12;
        return ResolvedGuitarChord(
          chord: GuitarChord(
            symbol: clean,
            name: '$ptRoot Meio-Diminuto',
            category: ChordCategory.special,
            notes: 'Menor c/ 7ª e 5ª diminuta',
            baseFret: base == 0 ? 1 : base,
            frets: const [-1, 1, 2, 1, 2, -1],
            fingers: const [0, 1, 3, 2, 4, 0],
          ),
        );
      }

      // Suspenso 4 (4 / sus4)
      if (quality == '4' || quality == 'sus4') {
        if (root == 'D') {
          return const ResolvedGuitarChord(
            chord: GuitarChord(
              symbol: 'D4',
              name: 'Ré com 4ª (Dsus4)',
              category: ChordCategory.special,
              notes: 'Ré • Sol • Lá',
              frets: [-1, -1, 0, 2, 3, 3],
              fingers: [0, 0, 0, 1, 2, 3],
            ),
          );
        }
        if (root == 'A') {
          return const ResolvedGuitarChord(
            chord: GuitarChord(
              symbol: 'A4',
              name: 'Lá com 4ª (Asus4)',
              category: ChordCategory.special,
              notes: 'Lá • Ré • Mi',
              frets: [-1, 0, 2, 2, 3, 0],
              fingers: [0, 0, 1, 2, 3, 0],
            ),
          );
        }
        final base = ((semitone - 4) % 12 + 12) % 12;
        return ResolvedGuitarChord(
          chord: GuitarChord(
            symbol: clean,
            name: '$ptRoot com 4ª (${root}sus4)',
            category: ChordCategory.special,
            notes: 'Tríade suspensa com 4ª justa',
            baseFret: base == 0 ? 1 : base,
            frets: const [1, 3, 3, 3, 1, 1],
            fingers: const [1, 2, 3, 4, 1, 1],
            barre: const ChordBarre(fret: 1, startString: 0, endString: 5),
          ),
        );
      }

      // Acorde com 9ª (ex.: C9, D9, A9, Bb9)
      if (quality == '9') {
        if (root == 'Bb' || root == 'A#') {
          return ResolvedGuitarChord(
            chord: GuitarChord(
              symbol: clean,
              name: '$ptRoot com 9ª',
              category: ChordCategory.special,
              notes: 'Acorde maior com 7ª e 9ª',
              frets: const [-1, 1, 0, 1, 1, 1],
              fingers: const [0, 1, 0, 2, 3, 4],
            ),
          );
        }
        final rootFretOnA = ((semitone - 9) % 12 + 12) % 12;
        final base = rootFretOnA <= 1 ? rootFretOnA + 11 : rootFretOnA - 1;
        return ResolvedGuitarChord(
          chord: GuitarChord(
            symbol: clean,
            name: '$ptRoot com 9ª',
            category: ChordCategory.special,
            notes: 'Acorde maior com 7ª e 9ª',
            baseFret: base,
            frets: const [-1, 2, 1, 2, 2, 2],
            fingers: const [0, 2, 1, 3, 3, 3],
          ),
        );
      }

      // Acorde aumentado (5+)
      if (quality == '5+') {
        final base = ((semitone - 2) % 12 + 12) % 12;
        return ResolvedGuitarChord(
          chord: GuitarChord(
            symbol: clean,
            name: '$ptRoot Aumentado',
            category: ChordCategory.special,
            notes: 'Tríade com 5ª aumentada',
            baseFret: base == 0 ? 1 : base,
            frets: const [-1, -1, 3, 2, 2, 1],
            fingers: const [0, 0, 4, 2, 3, 1],
          ),
        );
      }
    }

    // 4. Acorde com baixo invertido (ex.: E/G#, F/A, Bb/D): usa a forma base + aviso do baixo
    if (bass != null) {
      final baseResolved = resolveGuitarChord('$root$quality');
      if (baseResolved != null) {
        final ptBass = _rootPtNames[bass] ?? bass;
        return ResolvedGuitarChord(
          chord: GuitarChord(
            symbol: clean,
            name: '${baseResolved.chord.name} c/ baixo em $ptBass',
            category: ChordCategory.special,
            notes: baseResolved.chord.notes,
            baseFret: baseResolved.chord.baseFret,
            frets: baseResolved.chord.frets,
            fingers: baseResolved.chord.fingers,
            barre: baseResolved.chord.barre,
          ),
          hint: 'Toque a forma de $root$quality enfatizando a nota $bass ($ptBass) no baixo.',
        );
      }
    }
  }

  return null;
}

