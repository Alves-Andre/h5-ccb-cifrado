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
import 'package:h5_ccb_cifra/views/home.dart';

class FavoriteView extends StatefulWidget {
  const FavoriteView({Key? key}) : super(key: key);

  @override
  State<FavoriteView> createState() => _FavoriteViewState();
}

class _FavoriteViewState extends State<FavoriteView> {
  String _searchText = '';
  bool _isLoading = true;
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

  @override
  Widget build(BuildContext context) {
    final query = _searchText.trim().toLowerCase();
    final hinosExibidos = _hinos.where((hino) {
      if (hino['favorito'] != 1) return false;
      if (query.isEmpty) return true;
      final titulo = (hino['titulo'] as String).toLowerCase();
      final numero = hino['numero'].toString();
      return titulo.contains(query) ||
          numero.contains(query) ||
          numero.padLeft(3, '0').contains(query);
    }).toList();

    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        title: 'Favoritos',
        subtitle:
            '${hinosExibidos.length} ${hinosExibidos.length == 1 ? 'hino salvo' : 'hinos salvos'}',
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      drawer: MenuDrawer(
        scaffoldKey: _scaffoldKey,
        currentRoute: 'favorites',
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            children: [
              SearchInput(
                controller: _searchController,
                hintText: 'Buscar nos favoritos...',
                onChanged: (value) {
                  setState(() {
                    _searchText = value;
                  });
                },
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : hinosExibidos.isEmpty
                        ? Center(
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
                                      query.isNotEmpty
                                          ? Icons.search_off_rounded
                                          : Icons.favorite_border_rounded,
                                      size: 34,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Text(
                                    query.isNotEmpty
                                        ? 'Nenhum favorito encontrado'
                                        : 'Nenhum favorito ainda',
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    query.isNotEmpty
                                        ? 'Tente outro termo na busca.'
                                        : 'Favorite seus hinos preferidos para acessá-los rapidamente durante os ensaios.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.textSecondary(brightness),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xl),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      if (query.isNotEmpty) {
                                        _searchController.clear();
                                        setState(() => _searchText = '');
                                      } else {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const HomeView(),
                                          ),
                                        );
                                      }
                                    },
                                    icon: Icon(
                                      query.isNotEmpty
                                          ? Icons.close_rounded
                                          : Icons.library_music_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      query.isNotEmpty
                                          ? 'Limpar busca'
                                          : 'Ver todos os hinos',
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
                                        index:
                                            numero.toString().padLeft(3, '0'),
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
        selectedIndex: 1,
        onTabTapped: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeView()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ChordsView()),
            );
          }
        },
      ),
    );
  }
}
