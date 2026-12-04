import 'package:flutter/material.dart';
import 'package:h5_ccb_cifra/data/local_storage.dart';

/// Tokens de cores da identidade visual "Acorde Índigo & Âmbar"
/// Contraste validado para WCAG AA+ (mínimo 4.5:1 para texto normal).
class AppColors {
  AppColors._();

  // Cor de referência musical (Índigo Acústico)
  static const Color primaryDeep = Color(0xFF2D2A6E);
  static const Color primary = Color(0xFF4338CA);
  static const Color primarySoft = Color(0xFFE8E6FF);
  static const Color primaryDarkMode = Color(0xFF8B85FF);
  static const Color primaryContainerDark = Color(0xFF2E2A63);

  // Cor de destaque para cifras/acordes e favoritos (Âmbar / Latão Dourado)
  static const Color accent = Color(0xFFB45309); // >= 5.0:1 no fundo claro
  static const Color accentSoft = Color(0xFFFEF3C7);
  static const Color accentDarkMode = Color(0xFFFBBF24); // >= 10:1 no fundo escuro
  static const Color accentContainerDark = Color(0xFF3E2D14);

  // Neutros — Modo Claro (Papel de Partitura)
  static const Color lightBackground = Color(0xFFF7F6F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEECE5);
  static const Color lightTextPrimary = Color(0xFF1A1829);
  static const Color lightTextSecondary = Color(0xFF57536B);
  static const Color lightBorder = Color(0xFFE3DFD5);

  // Neutros — Modo Escuro (Palco Noturno)
  static const Color darkBackground = Color(0xFF11101C);
  static const Color darkSurface = Color(0xFF1B192B);
  static const Color darkSurfaceVariant = Color(0xFF25223A);
  static const Color darkTextPrimary = Color(0xFFF4F3FA);
  static const Color darkTextSecondary = Color(0xFFB0ACCE);
  static const Color darkBorder = Color(0xFF302C4A);

  // Semânticas
  static const Color successLight = Color(0xFF15803D);
  static const Color successDark = Color(0xFF4ADE80);
  static const Color errorLight = Color(0xFFDC2626);
  static const Color errorDark = Color(0xFFF87171);

  static Color chordColor(Brightness brightness) =>
      brightness == Brightness.dark ? accentDarkMode : accent;

  static Color favoriteColor(Brightness brightness) =>
      brightness == Brightness.dark ? accentDarkMode : const Color(0xFFD97706);

  static Color borderColor(Brightness brightness) =>
      brightness == Brightness.dark ? darkBorder : lightBorder;

  static Color textSecondary(Brightness brightness) =>
      brightness == Brightness.dark ? darkTextSecondary : lightTextSecondary;
}

/// Escala matemática de espaçamento baseada em 4px.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;
}

/// Raios de borda consistentes em toda a interface.
class AppRadii {
  AppRadii._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double pill = 999.0;
}

/// Controlador global de tema (Modo Claro / Modo Escuro) com persistência local.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController._() : super(ThemeMode.light);

  static const String _storageKey = 'h5_theme_mode';
  static final ThemeController instance = ThemeController._();

  bool get isDark => value == ThemeMode.dark;

  Future<void> load() async {
    final saved = await LocalStorage.read(_storageKey);
    if (saved == 'dark') {
      value = ThemeMode.dark;
    } else if (saved == 'light') {
      value = ThemeMode.light;
    }
  }

  void toggleTheme() {
    final next = isDark ? ThemeMode.light : ThemeMode.dark;
    value = next;
    LocalStorage.write(_storageKey, next == ThemeMode.dark ? 'dark' : 'light');
  }
}

/// Controlador global do tamanho da fonte das cifras com persistência local.
class FontSizeController extends ValueNotifier<double> {
  FontSizeController._() : super(defaultFontSize);

  static const String _storageKey = 'h5_font_size';
  static const double defaultFontSize = 16.0;
  static const double minFontSize = 10.0;
  static const double maxFontSize = 30.0;
  static final FontSizeController instance = FontSizeController._();

  Future<void> load() async {
    final saved = await LocalStorage.read(_storageKey);
    final parsed = saved != null ? double.tryParse(saved) : null;
    if (parsed != null) {
      value = parsed.clamp(minFontSize, maxFontSize).toDouble();
    }
  }

  void setFontSize(double size) {
    final clamped = size.clamp(minFontSize, maxFontSize).toDouble();
    value = clamped;
    LocalStorage.write(_storageKey, clamped.toStringAsFixed(1));
  }

  void increase() => setFontSize(value + 2);

  void decrease() => setFontSize(value - 2);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primarySoft,
      onPrimaryContainer: AppColors.primaryDeep,
      secondary: AppColors.accent,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.accentSoft,
      onSecondaryContainer: Color(0xFF78350F),
      error: AppColors.errorLight,
      onError: Colors.white,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightTextPrimary,
      surfaceContainerHighest: AppColors.lightSurfaceVariant,
      onSurfaceVariant: AppColors.lightTextSecondary,
      outline: AppColors.lightBorder,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.lightBackground,
      appBarBackground: AppColors.primaryDeep,
      appBarForeground: Colors.white,
      cardColor: AppColors.lightSurface,
      borderColor: AppColors.lightBorder,
      textPrimary: AppColors.lightTextPrimary,
      textSecondary: AppColors.lightTextSecondary,
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primaryDarkMode,
      onPrimary: Color(0xFF141136),
      primaryContainer: AppColors.primaryContainerDark,
      onPrimaryContainer: Color(0xFFE8E6FF),
      secondary: AppColors.accentDarkMode,
      onSecondary: Color(0xFF2B1B03),
      secondaryContainer: AppColors.accentContainerDark,
      onSecondaryContainer: AppColors.accentDarkMode,
      error: AppColors.errorDark,
      onError: Color(0xFF3B0909),
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkTextPrimary,
      surfaceContainerHighest: AppColors.darkSurfaceVariant,
      onSurfaceVariant: AppColors.darkTextSecondary,
      outline: AppColors.darkBorder,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.darkBackground,
      appBarBackground: AppColors.darkSurface,
      appBarForeground: AppColors.darkTextPrimary,
      cardColor: AppColors.darkSurface,
      borderColor: AppColors.darkBorder,
      textPrimary: AppColors.darkTextPrimary,
      textSecondary: AppColors.darkTextSecondary,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color appBarBackground,
    required Color appBarForeground,
    required Color cardColor,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final isDark = colorScheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBackground,
        foregroundColor: appBarForeground,
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: appBarForeground,
        ),
        iconTheme: IconThemeData(color: appBarForeground),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: TextStyle(color: textSecondary, fontSize: 15),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          minimumSize: const Size(48, 44),
          side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.45)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colorScheme.primary : textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? colorScheme.primary : textSecondary,
          );
        }),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(
            right: Radius.circular(AppRadii.xl),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.darkSurfaceVariant : AppColors.primaryDeep,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 1.55,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.5,
          color: textSecondary,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),
    );
  }
}
