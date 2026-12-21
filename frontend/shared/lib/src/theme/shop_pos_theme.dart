import 'package:flutter/material.dart';

/// Extra design tokens from the Figma "Design System" page not in Material 3's [ColorScheme].
@immutable
class ShopPosColors extends ThemeExtension<ShopPosColors> {
  const ShopPosColors({
    required this.sidebar,
    required this.onSidebar,
    required this.sidebarActive,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
  });

  final Color sidebar;
  final Color onSidebar;
  final Color sidebarActive;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;

  static const light = ShopPosColors(
    sidebar: Color(0xFF0F1B33),
    onSidebar: Color(0xFFE2E8F0),
    sidebarActive: Color(0xFF26365A),
    success: Color(0xFF15803D),
    successContainer: Color(0xFFDCFCE7),
    warning: Color(0xFFB45309),
    warningContainer: Color(0xFFFEF3C7),
  );

  static const dark = ShopPosColors(
    sidebar: Color(0xFF070D18),
    onSidebar: Color(0xFFCBD5E1),
    sidebarActive: Color(0xFF1B2640),
    success: Color(0xFF4ADE80),
    successContainer: Color(0xFF14532D),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF78350F),
  );

  @override
  ShopPosColors copyWith({
    Color? sidebar,
    Color? onSidebar,
    Color? sidebarActive,
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
  }) {
    return ShopPosColors(
      sidebar: sidebar ?? this.sidebar,
      onSidebar: onSidebar ?? this.onSidebar,
      sidebarActive: sidebarActive ?? this.sidebarActive,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
    );
  }

  @override
  ShopPosColors lerp(ThemeExtension<ShopPosColors>? other, double t) {
    if (other is! ShopPosColors) return this;
    return ShopPosColors(
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      onSidebar: Color.lerp(onSidebar, other.onSidebar, t)!,
      sidebarActive: Color.lerp(sidebarActive, other.sidebarActive, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
    );
  }
}

/// Reusable button styles including the 72dp kiosk action button.
abstract final class ShopPosButtonStyles {
  static ButtonStyle kiosk(ColorScheme scheme) {
    return FilledButton.styleFrom(
      minimumSize: const Size(0, 72),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      textStyle: const TextStyle(
        fontFamily: 'Roboto',
        fontFamilyFallback: ['NotoSansKannada'],
        fontSize: 20,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

abstract final class ShopPosTheme {
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF1D4ED8),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDBE4FF),
    onPrimaryContainer: Color(0xFF0A2A8A),
    secondary: Color(0xFF1D4ED8),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDBE4FF),
    onSecondaryContainer: Color(0xFF0A2A8A),
    surface: Color(0xFFF6F8FC),
    surfaceContainer: Color(0xFFFFFFFF),
    surfaceContainerHigh: Color(0xFFEEF2F8),
    onSurface: Color(0xFF0F172A),
    onSurfaceVariant: Color(0xFF64748B),
    outline: Color(0xFFD5DCE8),
    error: Color(0xFFB91C1C),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFEE2E2),
    onErrorContainer: Color(0xFFB91C1C),
  );

  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8FB0FF),
    onPrimary: Color(0xFF0A1A44),
    primaryContainer: Color(0xFF1E3A8A),
    onPrimaryContainer: Color(0xFFDBE4FF),
    secondary: Color(0xFF8FB0FF),
    onSecondary: Color(0xFF0A1A44),
    secondaryContainer: Color(0xFF1E3A8A),
    onSecondaryContainer: Color(0xFFDBE4FF),
    surface: Color(0xFF0B1220),
    surfaceContainer: Color(0xFF131C2E),
    surfaceContainerHigh: Color(0xFF1B2640),
    onSurface: Color(0xFFE6EDF7),
    onSurfaceVariant: Color(0xFF9AA7BD),
    outline: Color(0xFF2A3850),
    error: Color(0xFFF87171),
    onError: Color(0xFF0A1A44),
    errorContainer: Color(0xFF7F1D1D),
    onErrorContainer: Color(0xFFF87171),
  );

  static ThemeData light() => _buildTheme(lightColorScheme, ShopPosColors.light);

  static ThemeData dark() => _buildTheme(darkColorScheme, ShopPosColors.dark);

  static ThemeData _buildTheme(ColorScheme scheme, ShopPosColors extraColors) {
    final textTheme = _textTheme(scheme);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    );
    const buttonSize = Size(0, 40);

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: 'Roboto',
      fontFamilyFallback: const ['NotoSansKannada'],
      textTheme: textTheme,
      extensions: [extraColors],
      iconTheme: IconThemeData(
        color: scheme.onSurface,
        size: 24,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          side: BorderSide(color: scheme.outline),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        constraints: const BoxConstraints(minHeight: 56),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outline, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outline,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static TextTheme _textTheme(ColorScheme scheme) {
    const fallback = ['NotoSansKannada'];
    return TextTheme(
      headlineMedium: TextStyle(
        fontFamily: 'Roboto',
        fontFamilyFallback: fallback,
        fontSize: 28,
        fontWeight: FontWeight.w500,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Roboto',
        fontFamilyFallback: fallback,
        fontSize: 22,
        fontWeight: FontWeight.w500,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Roboto',
        fontFamilyFallback: fallback,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Roboto',
        fontFamilyFallback: fallback,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Roboto',
        fontFamilyFallback: fallback,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: scheme.onSurface,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Roboto',
        fontFamilyFallback: fallback,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: scheme.onSurface,
      ),
    );
  }
}

extension ShopPosThemeContext on BuildContext {
  ShopPosColors get shopColors =>
      Theme.of(this).extension<ShopPosColors>() ?? ShopPosColors.light;
}
