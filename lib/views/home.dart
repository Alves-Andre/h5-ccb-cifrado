import 'package:flutter/material.dart';
import 'package:h5_ccb_cifra/componets/bottom_navigation_bar.dart';
import 'package:h5_ccb_cifra/componets/custom_appbar.dart';
import 'package:h5_ccb_cifra/componets/custom_snackbar.dart';
import 'package:h5_ccb_cifra/componets/hino_list_tile.dart';
import 'package:h5_ccb_cifra/componets/menu_drawer.dart';
import 'package:h5_ccb_cifra/componets/search_input.dart';
import 'package:h5_ccb_cifra/data/database_operations.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';
import 'package:h5_ccb_cifra/views/chords.dart';
import 'package:h5_ccb_cifra/views/hino.dart';

Future<List<Map<String, dynamic>>> getHinos() async {
  final dbHelper = DatabaseHelper.instance;
  return await dbHelper.queryAllHinos();
}

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedIndex = 0;
  bool _showFavoritesOnly = false;
  bool _isLoading = true;
  String _searchText = '';
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<Map<String, dynamic>> _hinos = [];

  @override
  void initState() {
    super.initState();
    _initializeHinos();
  }

  Future<void> _initializeHinos() async {
    final hinos = await getHinos();
    if (mounted) {
      setState(() {
        _hinos = hinos;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredHinos {
    final query = _searchText.trim().toLowerCase();
    return _hinos.where((hino) {
      if (_showFavoritesOnly && hino['favorito'] != 1) return false;
      if (query.isEmpty) return true;
      final titulo = (hino['titulo'] as String).toLowerCase();
      final numero = hino['numero'].toString();
      final padded = numero.padLeft(3, '0');
      return titulo.contains(query) ||
          numero.contains(query) ||
          padded.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final hinosExibidos = _filteredHinos;
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;
    final totalFavorites = _hinos.where((h) => h['favorito'] == 1).length;

    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        title: _showFavoritesOnly ? 'Favoritos' : 'H5 CCB Cifra',
        subtitle: _showFavoritesOnly
            ? '$totalFavorites ${totalFavorites == 1 ? 'hino salvo' : 'hinos salvos'}'
            : 'Hinário 5 • Cifras para violão',
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      drawer: MenuDrawer(
        scaffoldKey: _scaffoldKey,
        currentRoute: _showFavoritesOnly ? 'favorites' : 'home',
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            children: [
              SearchInput(
                controller: _searchController,
                hintText: _showFavoritesOnly
                    ? 'Buscar nos favoritos...'
                    : 'Buscar por número ou título...',
                onChanged: (value) {
                  setState(() {
                    _searchText = value;
                  });
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    Icon(
                      _showFavoritesOnly
                          ? Icons.favorite_rounded
                          : Icons.queue_music_rounded,
                      size: 16,
                      color: _showFavoritesOnly
                          ? AppColors.favoriteColor(brightness)
                          : colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      _searchText.trim().isNotEmpty
                          ? '${hinosExibidos.length} resultado(s) encontrado(s)'
                          : _showFavoritesOnly
                              ? '${hinosExibidos.length} favorito(s)'
                              : '${hinosExibidos.length} hinos disponíveis',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary(brightness),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : hinosExibidos.isEmpty
                        ? _EmptyHinosState(
                            isFavorites: _showFavoritesOnly,
                            hasQuery: _searchText.trim().isNotEmpty,
                            onAction: () {
                              if (_searchText.trim().isNotEmpty) {
                                _searchController.clear();
                                setState(() => _searchText = '');
                              } else if (_showFavoritesOnly) {
                                setState(() {
                                  _selectedIndex = 0;
                                  _showFavoritesOnly = false;
                                });
                              }
                            },
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.xs,
                              bottom: AppSpacing.xl,
                            ),
                            itemCount: hinosExibidos.length,
                            itemBuilder: (context, index) {
                              final hino = hinosExibidos[index];
                              final numero = hino['numero'] as int;
                              final titulo = hino['titulo'] as String;
                              final isFavorite = hino['favorito'] == 1;

                              return HinoListTile(
                                numero: numero,
                                titulo: titulo,
                                isFavorite: isFavorite,
                                onToggleFavorite: () async {
                                  final nextValue = !isFavorite;
                                  CustomSnackBar.showFavoriteSnackBar(
                                    context,
                                    nextValue,
                                  );
                                  await DatabaseHelper.instance
                                      .toggleFavorite(numero, nextValue);
                                  await _initializeHinos();
                                },
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => HinoView(
                                        index: numero.toString().padLeft(3, '0'),
                                        numero: numero,
                                        titulo: titulo,
                                        isFavorite: isFavorite,
                                      ),
                                    ),
                                  );
                                  await _initializeHinos();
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
        selectedIndex: _selectedIndex,
        onTabTapped: (index) {
          if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ChordsView()),
            );
            return;
          }
          setState(() {
            _selectedIndex = index;
            _showFavoritesOnly = _selectedIndex == 1;
          });
          _initializeHinos();
        },
      ),
    );
  }
}

class _EmptyHinosState extends StatelessWidget {
  final bool isFavorites;
  final bool hasQuery;
  final VoidCallback onAction;

  const _EmptyHinosState({
    required this.isFavorites,
    required this.hasQuery,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    final icon = hasQuery
        ? Icons.search_off_rounded
        : isFavorites
            ? Icons.favorite_border_rounded
            : Icons.music_off_rounded;

    final title = hasQuery
        ? 'Nenhum hino encontrado'
        : isFavorites
            ? 'Nenhum favorito ainda'
            : 'Nenhum hino carregado';

    final description = hasQuery
        ? 'Tente buscar por outro número ou palavra-chave do título.'
        : isFavorites
            ? 'Toque no ícone de coração em qualquer hino para salvá-lo aqui.'
            : 'Os hinos do hinário aparecerão nesta lista.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 34,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary(brightness),
              ),
              textAlign: TextAlign.center,
            ),
            if (hasQuery || isFavorites) ...[
              const SizedBox(height: AppSpacing.xl),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: Icon(
                  hasQuery ? Icons.close_rounded : Icons.library_music_rounded,
                  size: 18,
                ),
                label: Text(
                  hasQuery ? 'Limpar busca' : 'Explorar hinário',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
