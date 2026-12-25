import 'package:flutter/material.dart';

/// Design tokens of the web's stitch v3 theme (frontend/src/styles/_tokens.scss).
/// The names are the web's legacy names re-pointed at the v3 palette. These are
/// raw light-mode brand colours: on cards use the colour scheme or [AppTones],
/// which follow dark mode.
class AppColors {
  const AppColors._();

  static const emerald600 = Color(0xFF164A32);
  static const emerald700 = Color(0xFF00331E);
  static const emerald900 = Color(0xFF001F11);
  static const emerald50 = Color(0xFFCFE5D5);
  static const gold = Color(0xFF8A6D2B);
  static const goldStrong = Color(0xFF765A0A);
  static const amber50 = Color(0xFFFEF3C7);
  static const amber200 = Color(0xFFE8C97A);
  static const gray50 = Color(0xFFF9FAF6);
  static const gray200 = Color(0xFFC0C9C1);
  static const gray500 = Color(0xFF717972);
  static const gray700 = Color(0xFF414943);
  static const gray800 = Color(0xFF191C1A);
  static const red600 = Color(0xFFBA1A1A);
  static const surface = Color(0xFFFFFFFF);
  static const surface2 = Color(0xFFF3F4F0);
  static const surface3 = Color(0xFFEDEEEA);

  static const darkBg = Color(0xFF111412);
  static const darkSurface = Color(0xFF191C1A);
  static const darkSurface2 = Color(0xFF1D201E);
  static const darkSurface3 = Color(0xFF282B28);
  static const darkText = Color(0xFFE1E3DF);
  static const darkMuted = Color(0xFFC0C9C1);
  static const darkOutline = Color(0xFF414943);
  static const darkPrimary = Color(0xFF9DD2B2);
}

/// One status colour with its filled-pill pair.
class AppTone {
  const AppTone(this.color, {required this.container, required this.onContainer});

  final Color color;
  final Color container;
  final Color onContainer;
}

/// Status colours the Material scheme has no role for, per brightness.
class AppTones extends ThemeExtension<AppTones> {
  const AppTones({
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.gold,
  });

  final AppTone success;
  final AppTone warning;
  final AppTone danger;
  final AppTone info;
  final Color gold;

  static const light = AppTones(
    success: AppTone(Color(0xFF1D6B44), container: Color(0xFFD2F4DF), onContainer: Color(0xFF0B3D24)),
    warning: AppTone(Color(0xFF9A4A05), container: Color(0xFFFEF3C7), onContainer: Color(0xFF6B3100)),
    danger: AppTone(Color(0xFFBA1A1A), container: Color(0xFFFFDAD6), onContainer: Color(0xFF93000A)),
    info: AppTone(Color(0xFF00331E), container: Color(0xFFCFE5D5), onContainer: Color(0xFF0B2E1C)),
    gold: AppColors.gold,
  );

  static const dark = AppTones(
    success: AppTone(Color(0xFF8FD8AA), container: Color(0xFF0B3D24), onContainer: Color(0xFFD2F4DF)),
    warning: AppTone(Color(0xFFFFB77A), container: Color(0xFF3D2A0C), onContainer: Color(0xFFFFDCBF)),
    danger: AppTone(Color(0xFFFFB4AB), container: Color(0xFF93000A), onContainer: Color(0xFFFFDAD6)),
    info: AppTone(Color(0xFF9DD2B2), container: Color(0xFF164A32), onContainer: Color(0xFFD2E8D8)),
    gold: Color(0xFFE7C26B),
  );

  static AppTones of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppTones>() ?? (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  AppTones copyWith() => this;

  @override
  AppTones lerp(AppTones? other, double t) => t < 0.5 || other == null ? this : other;
}

class AppRadius {
  const AppRadius._();
  static const sm = 6.0;
  static const md = 12.0;
  static const lg = 16.0;
}

class AppTheme {
  const AppTheme._();

  /// Bundled (assets/fonts): the web's single typeface, with Bengali glyphs.
  static const _fontFamily = 'HindSiliguri';

  /// [a11yV2] (ui_a11y_v2): 48 px targets, 16 px body text, 14 px minimum.
  static ThemeData light({bool a11yV2 = false}) => _base(
        a11yV2: a11yV2,
        brightness: Brightness.light,
        scaffold: AppColors.gray50,
        surface: AppColors.surface,
        surface2: AppColors.surface2,
        surface3: AppColors.surface3,
        onSurface: AppColors.gray800,
        muted: AppColors.gray700,
        primary: AppColors.emerald700,
        onPrimary: Colors.white,
        primaryContainer: AppColors.emerald50,
        onPrimaryContainer: const Color(0xFF0B2E1C),
        secondary: AppColors.goldStrong,
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFFFD87F),
        onSecondaryContainer: const Color(0xFF3F2E00),
        outline: AppColors.gray200,
        error: AppColors.red600,
        onError: Colors.white,
        tones: AppTones.light,
      );

  static ThemeData dark({bool a11yV2 = false}) => _base(
        a11yV2: a11yV2,
        brightness: Brightness.dark,
        scaffold: AppColors.darkBg,
        surface: AppColors.darkSurface,
        surface2: AppColors.darkSurface2,
        surface3: AppColors.darkSurface3,
        onSurface: AppColors.darkText,
        muted: AppColors.darkMuted,
        primary: AppColors.darkPrimary,
        onPrimary: const Color(0xFF003822),
        primaryContainer: AppColors.emerald600,
        onPrimaryContainer: const Color(0xFFD2E8D8),
        secondary: const Color(0xFFE7C26B),
        onSecondary: const Color(0xFF3F2E00),
        secondaryContainer: const Color(0xFF5A4300),
        onSecondaryContainer: const Color(0xFFFFDF9A),
        outline: AppColors.darkOutline,
        error: const Color(0xFFFFB4AB),
        onError: const Color(0xFF690005),
        tones: AppTones.dark,
      );

  static ThemeData _base({
    required bool a11yV2,
    required Brightness brightness,
    required Color scaffold,
    required Color surface,
    required Color surface2,
    required Color surface3,
    required Color onSurface,
    required Color muted,
    required Color primary,
    required Color onPrimary,
    required Color primaryContainer,
    required Color onPrimaryContainer,
    required Color secondary,
    required Color onSecondary,
    required Color secondaryContainer,
    required Color onSecondaryContainer,
    required Color outline,
    required Color error,
    required Color onError,
    required AppTones tones,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: onSecondary,
      error: error,
      onError: onError,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: muted,
      surfaceContainerLowest: surface,
      surfaceContainerLow: surface,
      surfaceContainer: scaffold,
      surfaceContainerHigh: surface2,
      surfaceContainerHighest: surface3,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      outline: outline,
      outlineVariant: outline,
      surfaceTint: Colors.transparent,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffold,
      fontFamily: _fontFamily,
      extensions: [tones],
    );

    final text = base.textTheme.apply(bodyColor: onSurface, displayColor: onSurface);
    final textTheme = text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.3),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600, height: 1.35),
      titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: text.bodyLarge?.copyWith(height: 1.5),
      bodyMedium: text.bodyMedium?.copyWith(height: 1.5),
      bodySmall: text.bodySmall?.copyWith(color: muted, height: 1.45),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.2),
    );
    final navIndicator = primaryContainer;

    final themed = base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: outline)),
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: primary,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: outline),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
          disabledBackgroundColor: surface2,
          disabledForegroundColor: muted,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(64, 48),
          side: BorderSide(color: primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primary, minimumSize: const Size(48, 48)),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) {
          if (!s.contains(WidgetState.selected)) return Colors.transparent;
          return s.contains(WidgetState.disabled) ? muted : primary;
        }),
        side: BorderSide(color: muted, width: 1.5),
        checkColor: WidgetStatePropertyAll(onPrimary),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) && !s.contains(WidgetState.disabled) ? primary : muted,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: onSurface,
        contentTextStyle: TextStyle(fontFamily: _fontFamily, color: scaffold, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      dividerTheme: DividerThemeData(color: outline, thickness: 1),
      chipTheme: ChipThemeData(
        backgroundColor: surface2,
        labelStyle: TextStyle(fontFamily: _fontFamily, color: onSurface, fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primary,
        unselectedLabelColor: muted,
        indicatorColor: secondary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: primary),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: navIndicator,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? primary : muted),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontFamily: _fontFamily,
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? primary : muted,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: navIndicator,
        selectedIconTheme: IconThemeData(color: primary),
        unselectedIconTheme: IconThemeData(color: muted),
        selectedLabelTextStyle:
            TextStyle(fontFamily: _fontFamily, color: primary, fontWeight: FontWeight.w700, fontSize: 13),
        unselectedLabelTextStyle: TextStyle(fontFamily: _fontFamily, color: muted, fontSize: 13),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(AppRadius.lg)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: muted,
        selectedColor: primary,
        selectedTileColor: navIndicator,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: secondary,
        foregroundColor: onSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 640),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: navIndicator,
          selectedForegroundColor: primary,
          side: BorderSide(color: outline),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: onSurface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: TextStyle(fontFamily: _fontFamily, color: scaffold, fontSize: 12),
      ),
    );
    return a11yV2 ? _a11y(themed) : themed;
  }

  /// ui_a11y_v2: bigger body text (16 px, meta at least 14 px) and 48 px
  /// targets everywhere.
  static ThemeData _a11y(ThemeData t) {
    final text = t.textTheme;
    return t.copyWith(
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      textTheme: text.copyWith(
        bodyLarge: text.bodyLarge?.copyWith(fontSize: 16),
        bodyMedium: text.bodyMedium?.copyWith(fontSize: 16),
        bodySmall: text.bodySmall?.copyWith(fontSize: 14),
        labelMedium: text.labelMedium?.copyWith(fontSize: 14),
        labelSmall: text.labelSmall?.copyWith(fontSize: 14),
      ),
    );
  }
}
