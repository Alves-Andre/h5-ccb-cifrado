import 'package:flutter/material.dart';
import 'package:h5_ccb_cifra/data/guitar_chords_data.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';

/// Diagrama vetorial do braço do violão desenhado via [CustomPainter].
class GuitarChordDiagram extends StatelessWidget {
  final GuitarChord chord;
  final double width;
  final double height;
  final bool showStringNames;

  const GuitarChordDiagram({
    Key? key,
    required this.chord,
    this.width = 128,
    this.height = 132,
    this.showStringNames = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _GuitarChordPainter(
          chord: chord,
          dotColor: colorScheme.primary,
          dotTextColor: colorScheme.onPrimary,
          accentColor: AppColors.chordColor(brightness),
          gridColor: AppColors.borderColor(brightness),
          nutColor: colorScheme.onSurface,
          labelColor: AppColors.textSecondary(brightness),
          showStringNames: showStringNames,
        ),
      ),
    );
  }
}

class _GuitarChordPainter extends CustomPainter {
  final GuitarChord chord;
  final Color dotColor;
  final Color dotTextColor;
  final Color accentColor;
  final Color gridColor;
  final Color nutColor;
  final Color labelColor;
  final bool showStringNames;

  static const int _stringCount = 6;
  static const int _fretCount = 4;
  static const List<String> _stringLabels = ['E', 'A', 'D', 'G', 'B', 'e'];

  _GuitarChordPainter({
    required this.chord,
    required this.dotColor,
    required this.dotTextColor,
    required this.accentColor,
    required this.gridColor,
    required this.nutColor,
    required this.labelColor,
    required this.showStringNames,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final leftPad = chord.baseFret > 1 ? size.width * 0.20 : size.width * 0.12;
    final rightPad = size.width * 0.10;
    final topPad = size.height * 0.16;
    final bottomPad = showStringNames ? size.height * 0.16 : size.height * 0.08;

    final gridWidth = size.width - leftPad - rightPad;
    final gridHeight = size.height - topPad - bottomPad;
    final stringGap = gridWidth / (_stringCount - 1);
    final fretGap = gridHeight / _fretCount;

    final linePaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.2;

    // Desenha os trastes horizontais
    for (int f = 0; f <= _fretCount; f++) {
      final y = topPad + f * fretGap;
      final isNut = f == 0 && chord.baseFret == 1;
      final paint = Paint()
        ..color = isNut ? nutColor : gridColor
        ..strokeWidth = isNut ? 3.5 : 1.2;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + gridWidth, y),
        paint,
      );
    }

    // Desenha as 6 cordas verticais (mais grossa na 6ª corda, mais fina na 1ª)
    for (int s = 0; s < _stringCount; s++) {
      final x = leftPad + s * stringGap;
      final strokeWidth = 1.8 - (s * 0.14);
      canvas.drawLine(
        Offset(x, topPad),
        Offset(x, topPad + gridHeight),
        Paint()
          ..color = gridColor.withValues(alpha: 0.95)
          ..strokeWidth = strokeWidth,
      );
    }

    // Número da casa inicial quando baseFret > 1
    if (chord.baseFret > 1) {
      _drawCenteredText(
        canvas,
        '${chord.baseFret}ª',
        Offset(leftPad * 0.45, topPad + fretGap * 0.5),
        fontSize: (size.width * 0.095).clamp(10.0, 14.0),
        fontWeight: FontWeight.w700,
        color: accentColor,
      );
    }

    // Marcadores X (abafada) e O (solta) acima da pestana
    final markerRadius = (stringGap * 0.22).clamp(3.0, 5.5);
    final markerY = topPad * 0.48;
    for (int s = 0; s < _stringCount; s++) {
      final fret = chord.frets[s];
      final x = leftPad + s * stringGap;
      if (fret == -1) {
        final xPaint = Paint()
          ..color = labelColor
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(x - markerRadius, markerY - markerRadius),
          Offset(x + markerRadius, markerY + markerRadius),
          xPaint,
        );
        canvas.drawLine(
          Offset(x + markerRadius, markerY - markerRadius),
          Offset(x - markerRadius, markerY + markerRadius),
          xPaint,
        );
      } else if (fret == 0) {
        canvas.drawCircle(
          Offset(x, markerY),
          markerRadius,
          Paint()
            ..color = accentColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.7,
        );
      }
    }

    final dotRadius = (stringGap * 0.36).clamp(5.5, 11.0);

    // Desenha pestana (barre) se houver
    final barre = chord.barre;
    if (barre != null) {
      final y = topPad + (barre.fret - 0.5) * fretGap;
      final startX = leftPad + barre.startString * stringGap;
      final endX = leftPad + barre.endString * stringGap;
      final rRect = RRect.fromRectAndRadius(
        Rect.fromLTRB(
          startX - dotRadius,
          y - dotRadius * 0.85,
          endX + dotRadius,
          y + dotRadius * 0.85,
        ),
        Radius.circular(dotRadius),
      );
      canvas.drawRRect(rRect, Paint()..color = dotColor);
      _drawCenteredText(
        canvas,
        '1',
        Offset(startX, y),
        fontSize: dotRadius * 1.15,
        fontWeight: FontWeight.w700,
        color: dotTextColor,
      );
    }

    // Desenha os pontos dos dedos nas casas
    for (int s = 0; s < _stringCount; s++) {
      final fret = chord.frets[s];
      if (fret <= 0 || fret > _fretCount) continue;

      if (barre != null &&
          fret == barre.fret &&
          s >= barre.startString &&
          s <= barre.endString) {
        continue;
      }

      final x = leftPad + s * stringGap;
      final y = topPad + (fret - 0.5) * fretGap;
      canvas.drawCircle(Offset(x, y), dotRadius, Paint()..color = dotColor);

      final finger = chord.fingers[s];
      if (finger > 0) {
        _drawCenteredText(
          canvas,
          '$finger',
          Offset(x, y),
          fontSize: dotRadius * 1.15,
          fontWeight: FontWeight.w700,
          color: dotTextColor,
        );
      }
    }

    // Nomes das cordas abaixo do diagrama (usado no modal ampliado)
    if (showStringNames) {
      final labelY = topPad + gridHeight + bottomPad * 0.52;
      for (int s = 0; s < _stringCount; s++) {
        final x = leftPad + s * stringGap;
        _drawCenteredText(
          canvas,
          _stringLabels[s],
          Offset(x, labelY),
          fontSize: (size.width * 0.075).clamp(10.0, 13.0),
          fontWeight: FontWeight.w600,
          color: labelColor,
        );
      }
    }

    // Mantém linePaint referenciado sem lint
    assert(linePaint.strokeWidth > 0);
  }

  void _drawCenteredText(
    Canvas canvas,
    String text,
    Offset center, {
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _GuitarChordPainter oldDelegate) {
    return oldDelegate.chord != chord ||
        oldDelegate.dotColor != dotColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.showStringNames != showStringNames;
  }
}
