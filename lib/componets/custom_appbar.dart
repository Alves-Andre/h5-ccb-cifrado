import 'package:flutter/material.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onMenuPressed;
  final List<Widget>? actions;
  final bool showThemeToggle;

  const CustomAppBar({
    Key? key,
    required this.title,
    this.subtitle,
    this.onMenuPressed,
    this.actions,
    this.showThemeToggle = true,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 4);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      leading: onMenuPressed != null
          ? IconButton(
              tooltip: 'Abrir menu',
              icon: const Icon(Icons.menu_rounded),
              onPressed: onMenuPressed,
            )
          : null,
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.accentDarkMode.withValues(alpha: 0.18)
                  : Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Icon(
              Icons.music_note_rounded,
              size: 20,
              color: isDark ? AppColors.accentDarkMode : AppColors.accentDarkMode,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (actions != null) ...actions!,
        if (showThemeToggle)
          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.instance,
            builder: (context, mode, _) {
              final dark = mode == ThemeMode.dark;
              return IconButton(
                tooltip: dark ? 'Ativar modo claro' : 'Ativar modo escuro',
                icon: Icon(
                  dark ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
                ),
                onPressed: ThemeController.instance.toggleTheme,
              );
            },
          ),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }
}
