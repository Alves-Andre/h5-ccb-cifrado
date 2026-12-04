import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';
import 'package:h5_ccb_cifra/views/about.dart';
import 'package:h5_ccb_cifra/views/chords.dart';
import 'package:h5_ccb_cifra/views/donate.dart';
import 'package:h5_ccb_cifra/views/favorite.dart';
import 'package:h5_ccb_cifra/views/home.dart';
import 'package:h5_ccb_cifra/views/rate.dart';
import 'package:h5_ccb_cifra/views/tuner.dart';

class MenuDrawer extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final String currentRoute;

  const MenuDrawer({
    Key? key,
    required this.scaffoldKey,
    this.currentRoute = 'home',
  }) : super(key: key);

  void _navigateTo(BuildContext context, String route, Widget page) {
    Navigator.pop(context);
    if (route == currentRoute) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              MediaQuery.of(context).padding.top + AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryDeep,
                  AppColors.primary,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(
                      color: AppColors.accentDarkMode.withValues(alpha: 0.65),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.queue_music_rounded,
                    color: AppColors.accentDarkMode,
                    size: 30,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'H5 CCB Cifra',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Hinário 5 • Cifras para violão',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              children: [
                _DrawerNavItem(
                  icon: Icons.library_music_rounded,
                  label: 'Hinário',
                  selected: currentRoute == 'home',
                  onTap: () => _navigateTo(context, 'home', const HomeView()),
                ),
                _DrawerNavItem(
                  icon: Icons.favorite_rounded,
                  label: 'Favoritos',
                  selected: currentRoute == 'favorites',
                  onTap: () =>
                      _navigateTo(context, 'favorites', const FavoriteView()),
                ),
                _DrawerNavItem(
                  icon: Icons.music_note_rounded,
                  label: 'Acordes',
                  selected: currentRoute == 'chords',
                  onTap: () =>
                      _navigateTo(context, 'chords', const ChordsView()),
                ),
                _DrawerNavItem(
                  icon: Icons.tune_rounded,
                  label: 'Afinador',
                  selected: currentRoute == 'tuner',
                  onTap: () =>
                      _navigateTo(context, 'tuner', const TunerView()),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Divider(),
                ),
                _DrawerNavItem(
                  icon: Icons.star_rounded,
                  label: 'Avaliar Aplicativo',
                  selected: currentRoute == 'rate',
                  onTap: () => _navigateTo(context, 'rate', const RateView()),
                ),
                _DrawerNavItem(
                  icon: Icons.volunteer_activism_rounded,
                  label: 'Apoiar / Doação',
                  selected: currentRoute == 'donate',
                  onTap: () =>
                      _navigateTo(context, 'donate', const DonateView()),
                ),
                _DrawerNavItem(
                  icon: Icons.info_outline_rounded,
                  label: 'Sobre o App',
                  selected: currentRoute == 'about',
                  onTap: () => _navigateTo(context, 'about', const AboutView()),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Divider(),
                ),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: ThemeController.instance,
                  builder: (context, mode, _) {
                    final isDark = mode == ThemeMode.dark;
                    return SwitchListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      secondary: Icon(
                        isDark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: colorScheme.primary,
                      ),
                      title: const Text(
                        'Modo Palco (Escuro)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      value: isDark,
                      onChanged: (_) => ThemeController.instance.toggleTheme(),
                    );
                  },
                ),
              ],
            ),
          ),
          if (!kIsWeb) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                leading: Icon(
                  Icons.exit_to_app_rounded,
                  color: brightness == Brightness.dark
                      ? AppColors.errorDark
                      : AppColors.errorLight,
                ),
                title: Text(
                  'Sair do aplicativo',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: brightness == Brightness.dark
                        ? AppColors.errorDark
                        : AppColors.errorLight,
                  ),
                ),
                onTap: () => exit(0),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DrawerNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        selected: selected,
        selectedTileColor: colorScheme.primaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        leading: Icon(
          icon,
          color: selected
              ? colorScheme.primary
              : AppColors.textSecondary(brightness),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurface,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
