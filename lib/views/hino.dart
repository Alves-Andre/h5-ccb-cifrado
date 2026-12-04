import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:h5_ccb_cifra/componets/custom_snackbar.dart';
import 'package:h5_ccb_cifra/componets/guitar_chord_diagram.dart';
import 'package:h5_ccb_cifra/data/database_operations.dart';
import 'package:h5_ccb_cifra/data/guitar_chords_data.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';
import 'package:h5_ccb_cifra/utils/chord_transposer.dart';

class HinoView extends StatefulWidget {
  final String index;
  final String indice;
  final String titulo;
  final int? numero;
  final bool isFavorite;

  HinoView({
    Key? key,
    required this.index,
    this.titulo = 'Hino',
    this.numero,
    this.isFavorite = false,
  })  : indice = index.padLeft(3, '0'),
        super(key: key);

  @override
  State<HinoView> createState() => _HinoViewState();
}

class _HinoViewState extends State<HinoView>
    with SingleTickerProviderStateMixin {
  static const double _baseScrollPxPerSec = 22.0;
  static const double _minScrollSpeed = 0.5;
  static const double _maxScrollSpeed = 4.0;
  static const double _scrollSpeedStep = 0.5;

  late bool _isFavorite;
  late final Future<String> _cifraFuture;
  String? _selectedKey;
  late final TapGestureRecognizer _tomTapRecognizer;
  late final ScrollController _scrollController;
  late final Ticker _autoScrollTicker;
  bool _showAutoScrollBar = false;
  bool _isAutoScrolling = false;
  double _scrollSpeed = 1.0;
  Duration _lastTickElapsed = Duration.zero;

  int? get _hinoNumber => widget.numero ?? int.tryParse(widget.index);

  String get _cleanTitle {
    final num = _hinoNumber;
    if (num == null) return widget.titulo;
    final stripped =
        widget.titulo.replaceFirst(RegExp('^$num\\s*-\\s*'), '').trim();
    return stripped.isEmpty ? widget.titulo : stripped;
  }

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
    _cifraFuture = _loadHtmlFromAssets(widget.indice);
    _tomTapRecognizer = TapGestureRecognizer();
    _scrollController = ScrollController();
    _autoScrollTicker = createTicker(_onAutoScrollTick);
  }

  @override
  void dispose() {
    _autoScrollTicker.dispose();
    _scrollController.dispose();
    _tomTapRecognizer.dispose();
    super.dispose();
  }

  void _onAutoScrollTick(Duration elapsed) {
    final dt = (elapsed - _lastTickElapsed).inMicroseconds / 1e6;
    _lastTickElapsed = elapsed;
    if (!_isAutoScrolling || !_scrollController.hasClients || dt <= 0) return;

    final maxExtent = _scrollController.position.maxScrollExtent;
    final nextOffset =
        _scrollController.offset + (_baseScrollPxPerSec * _scrollSpeed * dt);
    if (nextOffset >= maxExtent) {
      _scrollController.jumpTo(maxExtent);
      _pauseAutoScroll();
    } else {
      _scrollController.jumpTo(nextOffset);
    }
  }

  void _toggleAutoScroll() {
    if (_isAutoScrolling) {
      _pauseAutoScroll();
      return;
    }
    if (_scrollController.hasClients &&
        _scrollController.position.maxScrollExtent > 0 &&
        _scrollController.offset >=
            _scrollController.position.maxScrollExtent) {
      _scrollController.jumpTo(0);
    }
    setState(() {
      _showAutoScrollBar = true;
      _isAutoScrolling = true;
    });
    _lastTickElapsed = Duration.zero;
    if (!_autoScrollTicker.isActive) {
      _autoScrollTicker.start();
    }
  }

  void _pauseAutoScroll() {
    if (_autoScrollTicker.isActive) {
      _autoScrollTicker.stop();
    }
    if (mounted) {
      setState(() => _isAutoScrolling = false);
    }
  }

  void _closeAutoScroll() {
    if (_autoScrollTicker.isActive) {
      _autoScrollTicker.stop();
    }
    setState(() {
      _isAutoScrolling = false;
      _showAutoScrollBar = false;
    });
  }

  void _adjustScrollSpeed(double delta) {
    setState(() {
      _scrollSpeed = (_scrollSpeed + delta)
          .clamp(_minScrollSpeed, _maxScrollSpeed)
          .toDouble();
    });
  }

  Future<void> _toggleFavorite() async {
    final num = _hinoNumber;
    if (num == null) return;
    final nextValue = !_isFavorite;
    setState(() => _isFavorite = nextValue);
    CustomSnackBar.showFavoriteSnackBar(context, nextValue);
    await DatabaseHelper.instance.toggleFavorite(num, nextValue);
  }

  void _showChordPopup(String chordSymbol) {
    final resolved = resolveGuitarChord(chordSymbol);
    if (resolved == null) {
      CustomSnackBar.showSnackBar(
        context,
        'Diagrama indisponível para o acorde $chordSymbol.',
        icon: Icons.music_note_rounded,
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final colorScheme = Theme.of(dialogContext).colorScheme;
        final brightness = Theme.of(dialogContext).brightness;

        return Dialog(
          backgroundColor: colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xl,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            side: BorderSide(color: AppColors.borderColor(brightness)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(AppRadii.sm),
                        ),
                        child: Text(
                          resolved.chord.symbol,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          resolved.chord.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(dialogContext).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Fechar',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.pop(dialogContext),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(
                        color: AppColors.borderColor(brightness),
                      ),
                    ),
                    child: Center(
                      child: GuitarChordDiagram(
                        chord: resolved.chord,
                        width: 176,
                        height: 176,
                        showStringNames: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    resolved.chord.notes,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
                  ),
                  if (resolved.hint != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      resolved.hint!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary(brightness),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '1 Ind • 2 Méd • 3 Ane • 4 Mín\nO Solta • X Abafada',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.4,
                      color: AppColors.textSecondary(brightness),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showKeyPicker({
    required String originalKey,
    required String currentKey,
  }) {
    final originalMusicalKey = ChordTransposer.findKey(originalKey);
    final originalLabel = originalMusicalKey != null
        ? '${originalMusicalKey.symbol} (${originalMusicalKey.portugueseName})'
        : originalKey;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final colorScheme = Theme.of(sheetContext).colorScheme;
        final brightness = Theme.of(sheetContext).brightness;
        final isTransposed = currentKey != originalKey;

        return SafeArea(
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Container(
                margin: const EdgeInsets.all(AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(
                    color: AppColors.borderColor(brightness),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                          child: Icon(
                            Icons.music_note_rounded,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Alterar tonalidade',
                                style:
                                    Theme.of(sheetContext).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Tonalidade padrão: $originalLabel',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary(brightness),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Fechar',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(sheetContext),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: ChordTransposer.allKeys.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: AppSpacing.sm,
                        crossAxisSpacing: AppSpacing.sm,
                        mainAxisExtent: 84,
                      ),
                      itemBuilder: (gridContext, index) {
                        final musicalKey = ChordTransposer.allKeys[index];
                        final isSelected =
                            ChordTransposer.semitoneDelta(
                              currentKey,
                              musicalKey.symbol,
                            ) ==
                            0;
                        final isOriginal =
                            ChordTransposer.semitoneDelta(
                              originalKey,
                              musicalKey.symbol,
                            ) ==
                            0;

                        return Material(
                          color: isSelected
                              ? colorScheme.primary
                              : colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            onTap: () {
                              setState(() {
                                _selectedKey =
                                    isOriginal ? null : musicalKey.symbol;
                              });
                              Navigator.pop(sheetContext);
                              CustomSnackBar.showSnackBar(
                                context,
                                isOriginal
                                    ? 'Tonalidade restaurada para $originalLabel'
                                    : 'Tonalidade alterada para ${musicalKey.symbol} (${musicalKey.portugueseName})',
                                icon: Icons.music_note_rounded,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                                border: Border.all(
                                  color: isSelected
                                      ? colorScheme.primary
                                      : isOriginal
                                          ? AppColors.chordColor(brightness)
                                              .withValues(alpha: 0.7)
                                          : AppColors.borderColor(brightness),
                                  width: isSelected || isOriginal ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    musicalKey.symbol,
                                    style: TextStyle(
                                      fontSize: 17,
                                      height: 1.15,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected
                                          ? colorScheme.onPrimary
                                          : colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    musicalKey.portugueseName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      height: 1.15,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? colorScheme.onPrimary
                                              .withValues(alpha: 0.85)
                                          : AppColors.textSecondary(brightness),
                                    ),
                                  ),
                                  if (isOriginal) ...[
                                    const SizedBox(height: 3),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Colors.white
                                                .withValues(alpha: 0.18)
                                            : colorScheme.secondaryContainer,
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.pill,
                                        ),
                                      ),
                                      child: Text(
                                        'Padrão',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          height: 1.15,
                                          fontWeight: FontWeight.w700,
                                          color: isSelected
                                              ? AppColors.accentDarkMode
                                              : AppColors.chordColor(
                                                  brightness,
                                                ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    if (isTransposed) ...[
                      const SizedBox(height: AppSpacing.lg),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() => _selectedKey = null);
                          Navigator.pop(sheetContext);
                          CustomSnackBar.showSnackBar(
                            context,
                            'Tonalidade restaurada para $originalLabel',
                            icon: Icons.restart_alt_rounded,
                          );
                        },
                        icon: const Icon(Icons.restart_alt_rounded, size: 18),
                        label: Text('Restaurar tonalidade padrão ($originalKey)'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final chordColor = AppColors.chordColor(brightness);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.xs,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: brightness == Brightness.dark
                    ? AppColors.accentDarkMode.withValues(alpha: 0.2)
                    : Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Text(
                widget.indice,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.accentDarkMode,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                _cleanTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          if (_hinoNumber != null)
            IconButton(
              tooltip: _isFavorite
                  ? 'Remover dos favoritos'
                  : 'Adicionar aos favoritos',
              onPressed: _toggleFavorite,
              icon: Icon(
                _isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: _isFavorite ? AppColors.accentDarkMode : null,
              ),
            ),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.instance,
            builder: (context, mode, _) {
              final dark = mode == ThemeMode.dark;
              return IconButton(
                tooltip: dark ? 'Modo claro' : 'Modo palco (escuro)',
                icon: Icon(
                  dark ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
                ),
                onPressed: ThemeController.instance.toggleTheme,
              );
            },
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: FutureBuilder<String>(
        future: _cifraFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.music_off_rounded,
                        size: 32,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Cifra indisponível',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Não foi possível localizar o arquivo de cifra para o hino ${widget.indice}.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary(brightness),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final rawHtml = snapshot.data ?? '';
          final originalKey = ChordTransposer.extractOriginalKey(rawHtml);
          final currentKey = _selectedKey ?? originalKey;
          final isTransposed = originalKey != null &&
              currentKey != null &&
              ChordTransposer.semitoneDelta(originalKey, currentKey) != 0;
          final delta = (originalKey != null && currentKey != null)
              ? ChordTransposer.semitoneDelta(originalKey, currentKey)
              : 0;

          final displayedHtml = (originalKey != null && currentKey != null)
              ? ChordTransposer.transposeHtml(
                  rawHtml,
                  fromKey: originalKey,
                  toKey: currentKey,
                )
              : rawHtml;

          if (originalKey != null && currentKey != null) {
            _tomTapRecognizer.onTap = () => _showKeyPicker(
                  originalKey: originalKey,
                  currentKey: currentKey,
                );
          } else {
            _tomTapRecognizer.onTap = null;
          }

          final hinoChords = ChordTransposer.extractUniqueChords(displayedHtml);

          final deltaLabel = delta > 0 ? '+$delta' : '$delta';

          return ValueListenableBuilder<double>(
            valueListenable: FontSizeController.instance,
            builder: (context, fontSize, _) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: [
                                if (originalKey != null &&
                                    currentKey != null) ...[
                                  Tooltip(
                                    message: 'Clique para alterar a tonalidade',
                                    child: Material(
                                      color: isTransposed
                                          ? colorScheme.primary
                                          : colorScheme.secondaryContainer,
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.pill,
                                      ),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.pill,
                                        ),
                                        onTap: () => _showKeyPicker(
                                          originalKey: originalKey,
                                          currentKey: currentKey,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.md,
                                            vertical: 7,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.music_note_rounded,
                                                size: 16,
                                                color: isTransposed
                                                    ? colorScheme.onPrimary
                                                    : colorScheme
                                                        .onSecondaryContainer,
                                              ),
                                              const SizedBox(
                                                width: AppSpacing.xs,
                                              ),
                                              Text(
                                                isTransposed
                                                    ? 'Tom: $currentKey ($deltaLabel)'
                                                    : 'Tom: $currentKey',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: isTransposed
                                                      ? colorScheme.onPrimary
                                                      : colorScheme
                                                          .onSecondaryContainer,
                                                ),
                                              ),
                                              const SizedBox(width: 2),
                                              Icon(
                                                Icons
                                                    .keyboard_arrow_down_rounded,
                                                size: 18,
                                                color: isTransposed
                                                    ? colorScheme.onPrimary
                                                    : colorScheme
                                                        .onSecondaryContainer,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (isTransposed)
                                    TextButton.icon(
                                      style: TextButton.styleFrom(
                                        visualDensity: VisualDensity.compact,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm,
                                        ),
                                      ),
                                      onPressed: () {
                                        setState(() => _selectedKey = null);
                                      },
                                      icon: const Icon(
                                        Icons.restart_alt_rounded,
                                        size: 16,
                                      ),
                                      label: Text('Original ($originalKey)'),
                                    ),
                                ] else
                                  Text(
                                    'Cifra',
                                    style:
                                        Theme.of(context).textTheme.labelLarge,
                                  ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Fonte',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            AppColors.textSecondary(brightness),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Container(
                                      decoration: BoxDecoration(
                                        color:
                                            colorScheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.md,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            tooltip: 'Diminuir fonte',
                                            visualDensity:
                                                VisualDensity.compact,
                                            icon: const Icon(
                                              Icons.remove_rounded,
                                              size: 18,
                                            ),
                                            onPressed: fontSize >
                                                    FontSizeController
                                                        .minFontSize
                                                ? FontSizeController
                                                    .instance.decrease
                                                : null,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.xs,
                                            ),
                                            child: Text(
                                              '${fontSize.round()}',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Aumentar fonte',
                                            visualDensity:
                                                VisualDensity.compact,
                                            icon: const Icon(
                                              Icons.add_rounded,
                                              size: 18,
                                            ),
                                            onPressed: fontSize <
                                                    FontSizeController
                                                        .maxFontSize
                                                ? FontSizeController
                                                    .instance.increase
                                                : null,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Tooltip(
                                      message: _isAutoScrolling
                                          ? 'Pausar rolagem automática'
                                          : 'Iniciar rolagem automática',
                                      child: Material(
                                        color: _isAutoScrolling
                                            ? colorScheme.primary
                                            : colorScheme
                                                .surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.md,
                                        ),
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(
                                            AppRadii.md,
                                          ),
                                          onTap: _toggleAutoScroll,
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.sm + 2,
                                              vertical: 7,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  _isAutoScrolling
                                                      ? Icons.pause_rounded
                                                      : Icons
                                                          .play_arrow_rounded,
                                                  size: 16,
                                                  color: _isAutoScrolling
                                                      ? colorScheme.onPrimary
                                                      : colorScheme.onSurface,
                                                ),
                                                const SizedBox(width: 2),
                                                Text(
                                                  'Rolagem',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: _isAutoScrolling
                                                        ? colorScheme.onPrimary
                                                        : colorScheme.onSurface,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (hinoChords.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  Text(
                                    'Acordes:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          AppColors.textSecondary(brightness),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: hinoChords.map((chordSymbol) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              right: AppSpacing.xs + 2,
                                            ),
                                            child: Tooltip(
                                              message:
                                                  'Ver diagrama de $chordSymbol',
                                              child: Material(
                                                color: colorScheme
                                                    .surfaceContainerHighest,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppRadii.sm,
                                                ),
                                                child: InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    AppRadii.sm,
                                                  ),
                                                  onTap: () => _showChordPopup(
                                                    chordSymbol,
                                                  ),
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 5,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        AppRadii.sm,
                                                      ),
                                                      border: Border.all(
                                                        color: AppColors
                                                            .borderColor(
                                                          brightness,
                                                        ),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      chordSymbol,
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: chordColor,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: Stack(
                          children: [
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final textStyle = TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: fontSize,
                                  height: 1.5,
                                  color: colorScheme.onSurface,
                                );
                                final samplePainter = TextPainter(
                                  text: TextSpan(
                                    text: '0' * 40,
                                    style: textStyle,
                                  ),
                                  textDirection: TextDirection.ltr,
                                  textScaler: MediaQuery.textScalerOf(context),
                                )..layout();
                                final charWidth = samplePainter.width > 0
                                    ? samplePainter.width / 40.0
                                    : fontSize * 0.6;
                                final availableWidth = (constraints.maxWidth -
                                        (AppSpacing.md * 2))
                                    .clamp(100.0, double.infinity);
                                final maxCols = (availableWidth / charWidth)
                                    .floor()
                                    .clamp(16, 200);

                                final spans = _parseCifraHtml(
                                  displayedHtml,
                                  chordColor: chordColor,
                                  enableTomTap: originalKey != null,
                                  maxCols: maxCols,
                                );

                                return SingleChildScrollView(
                                  controller: _scrollController,
                                  padding: EdgeInsets.fromLTRB(
                                    AppSpacing.md,
                                    AppSpacing.md,
                                    AppSpacing.md,
                                    _showAutoScrollBar ? 84 : AppSpacing.xl,
                                  ),
                                  child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Text.rich(
                                      TextSpan(
                                        style: textStyle,
                                        children: spans,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            if (_showAutoScrollBar)
                              Positioned(
                                right: AppSpacing.md,
                                bottom: AppSpacing.md,
                                child: Material(
                                  elevation: 4,
                                  color: colorScheme.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.pill,
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.pill,
                                      ),
                                      border: Border.all(
                                        color:
                                            AppColors.borderColor(brightness),
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.xs,
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: _isAutoScrolling
                                              ? 'Pausar rolagem'
                                              : 'Continuar rolagem',
                                          visualDensity: VisualDensity.compact,
                                          icon: Icon(
                                            _isAutoScrolling
                                                ? Icons.pause_rounded
                                                : Icons.play_arrow_rounded,
                                            color: colorScheme.primary,
                                          ),
                                          onPressed: _toggleAutoScroll,
                                        ),
                                        IconButton(
                                          tooltip: 'Diminuir velocidade',
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.remove_rounded,
                                            size: 18,
                                          ),
                                          onPressed:
                                              _scrollSpeed > _minScrollSpeed
                                                  ? () => _adjustScrollSpeed(
                                                        -_scrollSpeedStep,
                                                      )
                                                  : null,
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.xs,
                                          ),
                                          child: Text(
                                            '${_scrollSpeed.toStringAsFixed(1)}x',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Aumentar velocidade',
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.add_rounded,
                                            size: 18,
                                          ),
                                          onPressed:
                                              _scrollSpeed < _maxScrollSpeed
                                                  ? () => _adjustScrollSpeed(
                                                        _scrollSpeedStep,
                                                      )
                                                  : null,
                                        ),
                                        IconButton(
                                          tooltip: 'Fechar rolagem automática',
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            size: 18,
                                          ),
                                          onPressed: _closeAutoScroll,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<String> _loadHtmlFromAssets(String indice) async {
    try {
      return await rootBundle.loadString('assets/data/cifras/hino$indice.html');
    } catch (_) {
      final parsed = int.tryParse(indice);
      if (parsed != null) {
        return await rootBundle
            .loadString('assets/data/cifras/hino$parsed.html');
      }
      rethrow;
    }
  }

  List<TextSpan> _parseCifraHtml(
    String htmlContent, {
    required Color chordColor,
    required bool enableTomTap,
    required int maxCols,
  }) {
    final cleaned = htmlContent
        .replaceAll(
          RegExp(r'<div[^>]*>.*?</div>', caseSensitive: false, dotAll: true),
          '',
        )
        .replaceAll(RegExp(r'</?pre[^>]*>', caseSensitive: false), '')
        .replaceAll('\r\n', '\n');

    final rawLines = cleaned.split('\n');
    while (rawLines.isNotEmpty && rawLines.first.trim().isEmpty) {
      rawLines.removeAt(0);
    }
    while (rawLines.isNotEmpty && rawLines.last.trim().isEmpty) {
      rawLines.removeLast();
    }

    int? commonIndent;
    for (final rawLine in rawLines) {
      if (rawLine.trim().isEmpty) continue;
      final leading = RegExp(r'^ +').firstMatch(rawLine)?.group(0)?.length ?? 0;
      commonIndent =
          commonIndent == null ? leading : (leading < commonIndent ? leading : commonIndent);
    }
    final dedent = commonIndent ?? 0;

    final tagRegex = RegExp(r'<(/?)(b|strong)>', caseSensitive: false);
    bool inChord = false;
    bool inStrong = false;
    bool tomLinked = false;
    final parsedLines = <_CifraLine>[];

    for (final rawLine in rawLines) {
      final lineStr =
          dedent > 0 && rawLine.length >= dedent ? rawLine.substring(dedent) : rawLine;
      final chars = <_StyledChar>[];
      int lastIndex = 0;

      for (final match in tagRegex.allMatches(lineStr)) {
        if (match.start > lastIndex) {
          final segment = lineStr.substring(lastIndex, match.start);
          final isFirstTomChord = enableTomTap &&
              inChord &&
              !tomLinked &&
              RegExp(r'tom:\s*<b>$', caseSensitive: false)
                  .hasMatch(lineStr.substring(0, lastIndex));
          if (isFirstTomChord) {
            tomLinked = true;
          }
          for (int i = 0; i < segment.length; i++) {
            chars.add(
              _StyledChar(
                char: segment[i],
                inChord: inChord,
                inStrong: inStrong,
                isClickableTom: isFirstTomChord,
              ),
            );
          }
        }

        final isClosing = match.group(1) == '/';
        final tagName = match.group(2)!.toLowerCase();
        if (tagName == 'b') {
          inChord = !isClosing;
        } else if (tagName == 'strong') {
          inStrong = !isClosing;
        }
        lastIndex = match.end;
      }

      if (lastIndex < lineStr.length) {
        final segment = lineStr.substring(lastIndex);
        for (int i = 0; i < segment.length; i++) {
          chars.add(
            _StyledChar(
              char: segment[i],
              inChord: inChord,
              inStrong: inStrong,
              isClickableTom: false,
            ),
          );
        }
      }

      parsedLines.add(_CifraLine(chars));
    }

    final wrappedLines = <_CifraLine>[];
    for (int i = 0; i < parsedLines.length; i++) {
      final current = parsedLines[i];
      if (current.isChordLine &&
          i + 1 < parsedLines.length &&
          !parsedLines[i + 1].isBlank &&
          !parsedLines[i + 1].isChordLine) {
        final lyric = parsedLines[i + 1];
        i++;
        _wrapPairedLines(current, lyric, maxCols, wrappedLines);
      } else {
        _wrapSingleLine(current, maxCols, wrappedLines);
      }
    }

    final spans = <TextSpan>[];
    for (int lineIdx = 0; lineIdx < wrappedLines.length; lineIdx++) {
      final line = wrappedLines[lineIdx];
      if (line.chars.isNotEmpty) {
        int start = 0;
        while (start < line.chars.length) {
          final first = line.chars[start];
          int end = start + 1;
          while (end < line.chars.length && line.chars[end].sameStyle(first)) {
            end++;
          }
          final text = line.chars.sublist(start, end).map((c) => c.char).join();
          spans.add(
            _buildSpan(
              text,
              inChord: first.inChord,
              inStrong: first.inStrong,
              chordColor: chordColor,
              isClickableTom: first.isClickableTom,
            ),
          );
          start = end;
        }
      }
      if (lineIdx < wrappedLines.length - 1) {
        spans.add(const TextSpan(text: '\n'));
      }
    }

    return spans;
  }

  void _wrapSingleLine(
    _CifraLine line,
    int maxCols,
    List<_CifraLine> out,
  ) {
    if (line.length <= maxCols) {
      out.add(line);
      return;
    }

    var remaining = line;
    while (remaining.length > maxCols) {
      final breakAt = _findSingleBreak(remaining, maxCols);
      out.add(remaining.slice(0, breakAt).trimEnd());
      int nextStart = breakAt;
      while (nextStart < remaining.length && remaining.charAt(nextStart) == ' ') {
        nextStart++;
      }
      remaining = remaining.slice(nextStart, remaining.length);
    }
    if (!remaining.isBlank) {
      out.add(remaining);
    }
  }

  void _wrapPairedLines(
    _CifraLine chordLine,
    _CifraLine lyricLine,
    int maxCols,
    List<_CifraLine> out,
  ) {
    if (chordLine.length <= maxCols && lyricLine.length <= maxCols) {
      out.add(chordLine);
      out.add(lyricLine);
      return;
    }

    var remChord = chordLine;
    var remLyric = lyricLine;
    while (remChord.length > maxCols || remLyric.length > maxCols) {
      final breakAt = _findPairedBreak(remChord, remLyric, maxCols);
      final chordSlice = remChord.slice(0, breakAt).trimEnd();
      final lyricSlice = remLyric.slice(0, breakAt).trimEnd();
      if (!chordSlice.isBlank) {
        out.add(chordSlice);
      }
      if (!lyricSlice.isBlank) {
        out.add(lyricSlice);
      }

      int nextStart = breakAt;
      if (nextStart < remLyric.length &&
          remLyric.charAt(nextStart) == ' ' &&
          (nextStart >= remChord.length || remChord.charAt(nextStart) == ' ')) {
        nextStart++;
      }
      remChord = remChord.slice(nextStart, remChord.length);
      remLyric = remLyric.slice(nextStart, remLyric.length);
    }

    if (!remChord.isBlank) {
      out.add(remChord);
    }
    if (!remLyric.isBlank) {
      out.add(remLyric);
    }
  }

  int _findSingleBreak(_CifraLine line, int maxCols) {
    final minBreak = (maxCols * 0.4).floor().clamp(1, maxCols);
    for (int k = maxCols; k >= minBreak; k--) {
      final prev = line.charAt(k - 1);
      final curr = k < line.length ? line.charAt(k) : ' ';
      if ((prev == ' ' || curr == ' ') && !line.splitsChordAt(k)) {
        return k;
      }
    }
    for (int k = maxCols; k >= minBreak; k--) {
      if (!line.splitsChordAt(k)) return k;
    }
    return maxCols;
  }

  int _findPairedBreak(_CifraLine chord, _CifraLine lyric, int maxCols) {
    final minBreak = (maxCols * 0.4).floor().clamp(1, maxCols);
    for (int k = maxCols; k >= minBreak; k--) {
      final lyricOk = k >= lyric.length ||
          lyric.charAt(k - 1) == ' ' ||
          lyric.charAt(k) == ' ';
      final chordOk = !chord.splitsChordAt(k);
      if (lyricOk && chordOk) {
        return k;
      }
    }
    for (int k = maxCols; k >= minBreak; k--) {
      if (!chord.splitsChordAt(k)) return k;
    }
    return maxCols;
  }

  TextSpan _buildSpan(
    String text, {
    required bool inChord,
    required bool inStrong,
    required Color chordColor,
    required bool isClickableTom,
  }) {
    if (inChord) {
      return TextSpan(
        text: text,
        recognizer: isClickableTom ? _tomTapRecognizer : null,
        style: TextStyle(
          color: chordColor,
          fontWeight: FontWeight.w800,
          decoration: isClickableTom ? TextDecoration.underline : null,
          decorationColor: isClickableTom ? chordColor : null,
        ),
      );
    }
    if (inStrong) {
      return TextSpan(
        text: text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
        ),
      );
    }
    return TextSpan(text: text);
  }
}

class _StyledChar {
  final String char;
  final bool inChord;
  final bool inStrong;
  final bool isClickableTom;

  const _StyledChar({
    required this.char,
    required this.inChord,
    required this.inStrong,
    required this.isClickableTom,
  });

  bool sameStyle(_StyledChar other) =>
      inChord == other.inChord &&
      inStrong == other.inStrong &&
      isClickableTom == other.isClickableTom;
}

class _CifraLine {
  final List<_StyledChar> chars;

  const _CifraLine(this.chars);

  int get length => chars.length;

  bool get isBlank => chars.every((c) => c.char.trim().isEmpty);

  bool get isChordLine {
    bool hasChord = false;
    for (final c in chars) {
      if (c.char.trim().isEmpty) continue;
      if (!c.inChord) return false;
      hasChord = true;
    }
    return hasChord;
  }

  String charAt(int index) =>
      (index >= 0 && index < chars.length) ? chars[index].char : ' ';

  bool splitsChordAt(int index) {
    if (index <= 0 || index >= chars.length) return false;
    return chars[index - 1].inChord &&
        chars[index].inChord &&
        chars[index - 1].char.trim().isNotEmpty &&
        chars[index].char.trim().isNotEmpty;
  }

  _CifraLine slice(int start, int end) {
    if (start >= chars.length || start >= end) {
      return const _CifraLine([]);
    }
    final safeEnd = end > chars.length ? chars.length : end;
    return _CifraLine(chars.sublist(start, safeEnd));
  }

  _CifraLine trimEnd() {
    int end = chars.length;
    while (end > 0 && chars[end - 1].char == ' ') {
      end--;
    }
    return end == chars.length ? this : _CifraLine(chars.sublist(0, end));
  }
}
