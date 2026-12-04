import 'package:flutter/material.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';

class CustomSnackBar {
  static void showSnackBar(
    BuildContext context,
    String message, {
    IconData icon = Icons.info_outline_rounded,
    Color? iconColor,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: iconColor ?? AppColors.accentDarkMode,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(message),
            ),
          ],
        ),
      ),
    );
  }

  static void showFavoriteSnackBar(BuildContext context, bool isFavorite) {
    final message = isFavorite
        ? 'Hino adicionado aos favoritos!'
        : 'Hino removido dos favoritos.';
    showSnackBar(
      context,
      message,
      icon: isFavorite
          ? Icons.favorite_rounded
          : Icons.favorite_border_rounded,
      iconColor: isFavorite ? AppColors.accentDarkMode : Colors.white70,
    );
  }
}
