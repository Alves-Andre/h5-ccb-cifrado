import 'package:flutter/material.dart';
import 'package:h5_ccb_cifra/componets/bottom_navigation_bar.dart';
import 'package:h5_ccb_cifra/componets/custom_appbar.dart';
import 'package:h5_ccb_cifra/componets/guitar_chord_diagram.dart';
import 'package:h5_ccb_cifra/componets/menu_drawer.dart';
import 'package:h5_ccb_cifra/componets/search_input.dart';
import 'package:h5_ccb_cifra/data/guitar_chords_data.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';
import 'package:h5_ccb_cifra/views/favorite.dart';
import 'package:h5_ccb_cifra/views/home.dart';

class ChordsView extends StatefulWidget {
  const ChordsView({Key? key}) : super(key: key);

  @override
  State<ChordsView> createState() => _ChordsViewState();
}

class _ChordsViewState extends State<ChordsView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';
  ChordCategory? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GuitarChord> get _filteredChords {
    return mainGuitarChords.where((chord) {
      if (_selectedCategory != null && chord.category != _selectedCategory) {
        return false;
      }
      return chord.matchesSearch(_searchText);
    }).toList();
  }

  void _showChordDetail(GuitarChord chord) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final colorScheme = Theme.of(sheetContext).colorScheme;
        final brightness = Theme.of(sheetContext).brightness;

        return SafeArea(
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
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
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(AppRadii.md),
                            ),
                            child: Text(
                              chord.displaySymbol,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  chord.name,
                                  style: Theme.of(sheetContext)
                                      .textTheme
                                      .titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  chord.category.label,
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
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          border: Border.all(
                            color: AppColors.borderColor(brightness),
                          ),
                        ),
                        child: Center(
                          child: GuitarChordDiagram(
                            chord: chord,
                            width: 220,
                            height: 220,
                            showStringNames: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer
                              .withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Notas do acorde',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary(brightness),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              chord.notes,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Dedos: 1 Indicador • 2 Médio • 3 Anelar • 4 Mínimo\nO = Corda solta   •   X = Corda abafada',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: AppColors.textSecondary(brightness),
                        ),
                      ),
                    ],
                  ),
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
    final chords = _filteredChords;
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        title: 'Acordes',
        subtitle: 'Principais acordes para violão',
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      drawer: MenuDrawer(
        scaffoldKey: _scaffoldKey,
        currentRoute: 'chords',
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            children: [
              SearchInput(
                controller: _searchController,
                hintText: 'Buscar acorde (ex.: G, Bm, F#7, Sol)...',
                onChanged: (value) => setState(() => _searchText = value),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  children: [
                    _CategoryFilterChip(
                      label: 'Todos (${mainGuitarChords.length})',
                      selected: _selectedCategory == null,
                      onTap: () => setState(() => _selectedCategory = null),
                    ),
                    ...ChordCategory.values.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.sm),
                        child: _CategoryFilterChip(
                          label: category.label,
                          selected: _selectedCategory == category,
                          onTap: () =>
                              setState(() => _selectedCategory = category),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: chords.isEmpty
                    ? Center(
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
                                  Icons.search_off_rounded,
                                  size: 32,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                'Nenhum acorde encontrado',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'Tente buscar outra cifra ou limpe o filtro.',
                                style: TextStyle(
                                  color: AppColors.textSecondary(brightness),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              OutlinedButton.icon(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchText = '';
                                    _selectedCategory = null;
                                  });
                                },
                                icon: const Icon(Icons.close_rounded, size: 18),
                                label: const Text('Limpar filtros'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final crossAxisCount = constraints.maxWidth >= 760
                              ? 4
                              : constraints.maxWidth >= 520
                                  ? 3
                                  : 2;

                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.xs,
                              AppSpacing.lg,
                              AppSpacing.xl,
                            ),
                            itemCount: chords.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              mainAxisSpacing: AppSpacing.md,
                              crossAxisSpacing: AppSpacing.md,
                              mainAxisExtent: 220,
                            ),
                            itemBuilder: (context, index) {
                              final chord = chords[index];
                              return _ChordCard(
                                chord: chord,
                                onTap: () => _showChordDetail(chord),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigation(
        selectedIndex: 2,
        onTabTapped: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeView()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const FavoriteView()),
            );
          }
        },
      ),
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return FilterChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      selectedColor: colorScheme.primary,
      backgroundColor: colorScheme.surface,
      side: BorderSide(
        color: selected
            ? colorScheme.primary
            : AppColors.borderColor(brightness),
      ),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
    );
  }
}

class _ChordCard extends StatelessWidget {
  final GuitarChord chord;
  final VoidCallback onTap;

  const _ChordCard({
    required this.chord,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final chordColor = AppColors.chordColor(brightness);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                chord.displaySymbol,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: chordColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                chord.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary(brightness),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: Center(
                  child: GuitarChordDiagram(
                    chord: chord,
                    width: 122,
                    height: 122,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
