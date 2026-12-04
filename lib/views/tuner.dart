import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:h5_ccb_cifra/componets/custom_appbar.dart';
import 'package:h5_ccb_cifra/componets/menu_drawer.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';
import 'package:h5_ccb_cifra/utils/tuner_engine.dart';
import 'package:h5_ccb_cifra/utils/tuner_math.dart';

class TunerView extends StatefulWidget {
  const TunerView({Key? key}) : super(key: key);

  @override
  State<TunerView> createState() => _TunerViewState();
}

class _TunerViewState extends State<TunerView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _micActive = false;
  bool _startingMic = false;
  int _sampleRate = 44100;
  String? _micNotice;
  Timer? _pollTimer;

  PitchReading? _reading;
  double _smoothedCents = 0.0;
  int _silenceTicks = 0;

  GuitarStringSpec? _selectedString;
  bool _lockSelectedString = false;
  bool _repeatTone = false;
  Timer? _repeatTimer;

  @override
  void dispose() {
    _pollTimer?.cancel();
    _repeatTimer?.cancel();
    TunerEngine.stopMicrophone();
    super.dispose();
  }

  Future<void> _toggleMicrophone() async {
    if (_startingMic) return;

    if (_micActive) {
      _pollTimer?.cancel();
      _pollTimer = null;
      await TunerEngine.stopMicrophone();
      if (!mounted) return;
      setState(() {
        _micActive = false;
        _reading = null;
        _smoothedCents = 0.0;
      });
      return;
    }

    // Desliga repetição do som de referência para não interferir no microfone
    if (_repeatTone) {
      _stopRepeatTimer();
      setState(() => _repeatTone = false);
    }

    setState(() {
      _startingMic = true;
      _micNotice = null;
    });

    final result = await TunerEngine.startMicrophone();
    if (!mounted) return;

    if (!result.success) {
      setState(() {
        _startingMic = false;
        _micActive = false;
        _micNotice = result.errorMessage;
      });
      return;
    }

    _sampleRate = result.sampleRate;
    _silenceTicks = 0;
    setState(() {
      _startingMic = false;
      _micActive = true;
      _micNotice = null;
    });

    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(milliseconds: 85), (_) {
      if (!mounted || !_micActive) return;
      final samples = TunerEngine.readMicrophoneSamples();
      if (samples == null) return;

      final hz = TunerMath.detectPitchHz(samples, _sampleRate);
      if (hz == null) {
        _silenceTicks++;
        if (_silenceTicks >= 10 && _reading != null) {
          setState(() {
            _reading = null;
            _smoothedCents = 0.0;
          });
        }
        return;
      }

      _silenceTicks = 0;
      final reading = TunerMath.frequencyToPitch(
        hz,
        targetString: _lockSelectedString ? _selectedString : null,
      );
      setState(() {
        _reading = reading;
        _smoothedCents = _smoothedCents * 0.45 + reading.cents * 0.55;
      });
    });
  }

  void _stopRepeatTimer() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  Future<void> _playString(GuitarStringSpec guitarString) async {
    setState(() {
      _selectedString = guitarString;
    });
    await TunerEngine.playReferenceTone(guitarString.frequencyHz);

    _stopRepeatTimer();
    if (_repeatTone) {
      _repeatTimer = Timer.periodic(const Duration(milliseconds: 2400), (_) {
        if (!mounted || !_repeatTone || _selectedString == null) {
          _stopRepeatTimer();
          return;
        }
        TunerEngine.playReferenceTone(_selectedString!.frequencyHz);
      });
    }
  }

  void _toggleRepeat(bool value) {
    setState(() => _repeatTone = value);
    if (!value) {
      _stopRepeatTimer();
    } else if (_selectedString != null) {
      _playString(_selectedString!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    final status = _reading?.status ?? TuningStatus.idle;
    final successColor =
        isDark ? AppColors.successDark : AppColors.successLight;
    final chordColor = AppColors.chordColor(brightness);
    final errorColor = isDark ? AppColors.errorDark : AppColors.errorLight;

    final Color statusColor;
    final String statusText;
    final IconData statusIcon;

    switch (status) {
      case TuningStatus.inTune:
        statusColor = successColor;
        statusText = 'Afinado!';
        statusIcon = Icons.check_circle_rounded;
        break;
      case TuningStatus.flat:
        statusColor = chordColor;
        statusText = 'Muito grave — aperte a tarracha';
        statusIcon = Icons.arrow_upward_rounded;
        break;
      case TuningStatus.sharp:
        statusColor = errorColor;
        statusText = 'Muito agudo — solte a tarracha';
        statusIcon = Icons.arrow_downward_rounded;
        break;
      case TuningStatus.idle:
        statusColor = AppColors.textSecondary(brightness);
        statusText = _micActive
            ? 'Ouvindo... toque uma corda do violão'
            : _selectedString != null
                ? 'Som de referência: ${_selectedString!.stringNumber}ª corda (${_selectedString!.portugueseName})'
                : 'Ative o microfone ou toque uma corda abaixo';
        statusIcon = _micActive ? Icons.hearing_rounded : Icons.graphic_eq_rounded;
        break;
    }

    final displayNote = _reading != null
        ? _reading!.noteName
        : (_selectedString?.symbol.toUpperCase() ?? '—');
    final displayOctave = _reading != null
        ? '${_reading!.octave}'
        : (_selectedString != null
            ? _selectedString!.noteWithOctave.substring(1)
            : '');

    final centsRounded = _reading != null ? _reading!.cents.round() : 0;
    final centsFormatted =
        centsRounded > 0 ? '+$centsRounded cents' : '$centsRounded cents';

    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        title: 'Afinador',
        subtitle: 'Afinação padrão • E A D G B e',
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      drawer: MenuDrawer(
        scaffoldKey: _scaffoldKey,
        currentRoute: 'tuner',
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Card principal: Medidor cromático + microfone
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            ChoiceChip(
                              label: const Text('Automático'),
                              selected: !_lockSelectedString,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => _lockSelectedString = false),
                            ),
                            ChoiceChip(
                              label: Text(
                                _selectedString != null
                                    ? 'Fixar ${_selectedString!.stringNumber}ª (${_selectedString!.symbol})'
                                    : 'Corda fixa',
                              ),
                              selected: _lockSelectedString,
                              showCheckmark: false,
                              onSelected: (_) {
                                setState(() {
                                  _selectedString ??=
                                      TunerMath.standardGuitarStrings.first;
                                  _lockSelectedString = true;
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: _smoothedCents),
                          duration: const Duration(milliseconds: 110),
                          builder: (context, animatedCents, _) {
                            return SizedBox(
                              width: double.infinity,
                              height: 146,
                              child: CustomPaint(
                                painter: _TunerGaugePainter(
                                  cents: animatedCents,
                                  isActive: _reading != null,
                                  needleColor: status == TuningStatus.idle
                                      ? colorScheme.primary
                                      : statusColor,
                                  trackColor: AppColors.borderColor(brightness),
                                  sweetSpotColor: successColor,
                                  labelColor:
                                      AppColors.textSecondary(brightness),
                                ),
                              ),
                            );
                          },
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              displayNote,
                              style: TextStyle(
                                fontSize: 54,
                                height: 1.0,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1,
                                color: status == TuningStatus.idle
                                    ? colorScheme.onSurface
                                    : statusColor,
                              ),
                            ),
                            if (displayOctave.isNotEmpty) ...[
                              const SizedBox(width: 2),
                              Text(
                                displayOctave,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary(brightness),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _reading != null
                              ? '${_reading!.frequencyHz.toStringAsFixed(1)} Hz  •  $centsFormatted  •  ${_reading!.closestString.stringNumber}ª corda'
                              : _selectedString != null
                                  ? '${_selectedString!.frequencyHz.toStringAsFixed(2)} Hz  •  ${_selectedString!.stringNumber}ª corda (${_selectedString!.portugueseName})'
                                  : 'A4 = 440 Hz',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary(brightness),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: status == TuningStatus.idle
                                ? colorScheme.surfaceContainerHighest
                                : statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 17, color: statusColor),
                              const SizedBox(width: AppSpacing.xs),
                              Flexible(
                                child: Text(
                                  statusText,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _micActive
                                  ? errorColor
                                  : colorScheme.primary,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _startingMic ? null : _toggleMicrophone,
                            icon: _startingMic
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    _micActive
                                        ? Icons.mic_off_rounded
                                        : Icons.mic_rounded,
                                  ),
                            label: Text(
                              _startingMic
                                  ? 'Conectando microfone...'
                                  : _micActive
                                      ? 'Pausar Microfone'
                                      : 'Ativar Microfone',
                            ),
                          ),
                        ),
                        if (_micNotice != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: colorScheme.secondaryContainer
                                  .withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(AppRadii.md),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 18,
                                  color: colorScheme.onSecondaryContainer,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    _micNotice!,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: colorScheme.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Card inferior: Som de referência das 6 cordas (Diapasão)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cordas do Violão',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Toque para ouvir o som de referência',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary(brightness),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Repetir',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary(brightness),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Switch(
                                  value: _repeatTone,
                                  onChanged: _toggleRepeat,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final cols = constraints.maxWidth >= 560 ? 6 : 3;
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount:
                                  TunerMath.standardGuitarStrings.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                mainAxisSpacing: AppSpacing.sm,
                                crossAxisSpacing: AppSpacing.sm,
                                mainAxisExtent: 98,
                              ),
                              itemBuilder: (context, index) {
                                final spec =
                                    TunerMath.standardGuitarStrings[index];
                                final isSelected =
                                    _selectedString?.stringNumber ==
                                        spec.stringNumber;
                                final isDetected =
                                    _reading?.closestString.stringNumber ==
                                        spec.stringNumber;

                                return Material(
                                  color: isSelected
                                      ? colorScheme.primary
                                      : colorScheme.surfaceContainerHighest,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.md),
                                  child: InkWell(
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.md),
                                    onTap: () => _playString(spec),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.xs,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(AppRadii.md),
                                        border: Border.all(
                                          color: isSelected
                                              ? colorScheme.primary
                                              : isDetected
                                                  ? chordColor
                                                  : AppColors.borderColor(
                                                      brightness,
                                                    ),
                                          width: isSelected || isDetected
                                              ? 1.8
                                              : 1,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '${spec.stringNumber}ª corda',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: isSelected
                                                  ? colorScheme.onPrimary
                                                      .withValues(alpha: 0.82)
                                                  : AppColors.textSecondary(
                                                      brightness,
                                                    ),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            spec.symbol,
                                            style: TextStyle(
                                              fontSize: 22,
                                              height: 1.1,
                                              fontWeight: FontWeight.w800,
                                              color: isSelected
                                                  ? colorScheme.onPrimary
                                                  : chordColor,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${spec.frequencyHz.toStringAsFixed(0)} Hz',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w500,
                                              color: isSelected
                                                  ? colorScheme.onPrimary
                                                      .withValues(alpha: 0.85)
                                                  : AppColors.textSecondary(
                                                      brightness,
                                                    ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TunerGaugePainter extends CustomPainter {
  final double cents; // -50 .. +50
  final bool isActive;
  final Color needleColor;
  final Color trackColor;
  final Color sweetSpotColor;
  final Color labelColor;

  _TunerGaugePainter({
    required this.cents,
    required this.isActive,
    required this.needleColor,
    required this.trackColor,
    required this.sweetSpotColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 16);
    final radius = math.min(size.width * 0.42, size.height - 32).clamp(60.0, 125.0);

    // Arco de fundo (-70° até +70° em relação ao topo)
    const sweepTotal = math.pi * 0.78;
    const startAngle = -math.pi / 2 - sweepTotal / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepTotal,
      false,
      trackPaint,
    );

    // Zona verde central (±5 cents)
    const sweetSweep = sweepTotal * 0.10;
    final sweetPaint = Paint()
      ..color = sweetSpotColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2 - sweetSweep / 2,
      sweetSweep,
      false,
      sweetPaint,
    );

    // Marcações de escala (-50, -25, 0, +25, +50)
    for (int i = -2; i <= 2; i++) {
      final frac = i / 2.0;
      final angle = -math.pi / 2 + frac * (sweepTotal / 2);
      final inner = i == 0 ? radius - 16 : radius - 12;
      final outer = radius + 6;
      canvas.drawLine(
        Offset(
          center.dx + inner * math.cos(angle),
          center.dy + inner * math.sin(angle),
        ),
        Offset(
          center.dx + outer * math.cos(angle),
          center.dy + outer * math.sin(angle),
        ),
        Paint()
          ..color = i == 0 ? sweetSpotColor : labelColor.withValues(alpha: 0.65)
          ..strokeWidth = i == 0 ? 2.6 : 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Rótulos ♭ e ♯
    _drawLabel(
      canvas,
      '♭ Grave',
      Offset(center.dx - radius - 8, center.dy - 4),
      labelColor,
      alignRight: true,
    );
    _drawLabel(
      canvas,
      'Agudo ♯',
      Offset(center.dx + radius + 8, center.dy - 4),
      labelColor,
      alignRight: false,
    );

    // Ponteiro animado
    final clamped = cents.clamp(-50.0, 50.0);
    final needleAngle = -math.pi / 2 + (clamped / 50.0) * (sweepTotal / 2);
    final needleLen = radius - 14;
    final tip = Offset(
      center.dx + needleLen * math.cos(needleAngle),
      center.dy + needleLen * math.sin(needleAngle),
    );

    canvas.drawLine(
      center,
      tip,
      Paint()
        ..color = isActive ? needleColor : labelColor.withValues(alpha: 0.45)
        ..strokeWidth = 3.6
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      center,
      7,
      Paint()..color = isActive ? needleColor : labelColor.withValues(alpha: 0.5),
    );
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset anchor,
    Color color, {
    required bool alignRight,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final dx = alignRight
        ? math.max(0.0, anchor.dx - tp.width)
        : anchor.dx;
    tp.paint(canvas, Offset(dx, anchor.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _TunerGaugePainter oldDelegate) {
    return oldDelegate.cents != cents ||
        oldDelegate.isActive != isActive ||
        oldDelegate.needleColor != needleColor ||
        oldDelegate.trackColor != trackColor;
  }
}
