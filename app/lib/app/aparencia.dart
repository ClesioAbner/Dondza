/// Tema Material 3 da Dondza, construído a partir de `tokens.json`.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/cores_dondza.dart';
import 'theme/tipografia.dart';
import 'tokens.dart';

export 'theme/cores_dondza.dart';
export 'theme/tipografia.dart';
export 'tokens.dart';

/// Constrói o [ThemeData] da app (Android, Material 3, tema claro).
ThemeData buildDondzaTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: _colorScheme,
    fontFamily: Tipografia.family,
    textTheme: _textTheme,
    scaffoldBackgroundColor: Cores.surface,
    extensions: const [CoresDondza.light],
    navigationBarTheme: _navigationBarTheme,
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Cores.onSurface,
      contentTextStyle: TextStyle(
        fontFamily: Tipografia.family,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Cores.onPrimary,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Cores.surface,
      foregroundColor: Cores.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
  );
}

/// `tokens.json → color` mapeado para o esquema do Material (HANDOFF §5).
const _colorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Cores.primary,
  onPrimary: Cores.onPrimary,
  primaryContainer: Cores.secondaryContainer,
  onPrimaryContainer: Cores.onSecondaryContainer,
  secondary: Cores.primary,
  onSecondary: Cores.onPrimary,
  secondaryContainer: Cores.secondaryContainer,
  onSecondaryContainer: Cores.onSecondaryContainer,
  error: Cores.error,
  onError: Cores.onPrimary,
  errorContainer: Cores.errorContainer,
  onErrorContainer: Cores.error,
  surface: Cores.surface,
  onSurface: Cores.onSurface,
  onSurfaceVariant: Cores.onSurfaceVariant,
  surfaceContainerLowest: Cores.surface,
  surfaceContainerLow: Cores.surfaceContainerLow,
  surfaceContainer: Cores.surfaceContainer,
  surfaceContainerHigh: Cores.surfaceContainerHigh,
  surfaceContainerHighest: Cores.surfaceContainerHigh,
  outline: Cores.outline,
  outlineVariant: Cores.outlineVariant,
  scrim: Cores.scrim,
);

/// A escala de [Tipografia] nos papéis do Material.
final _textTheme = const TextTheme(
  displaySmall: Tipografia.display,
  headlineMedium: Tipografia.headline,
  titleLarge: Tipografia.title,
  titleMedium: Tipografia.question,
  bodyLarge: Tipografia.bodyLarge,
  bodyMedium: Tipografia.body,
  bodySmall: Tipografia.bodySmall,
  labelLarge: Tipografia.button,
  labelMedium: Tipografia.label,
).apply(bodyColor: Cores.onSurface, displayColor: Cores.onSurface);

/// Barra inferior: 80 dp, indicador em pílula 64 × 32 (HANDOFF §6).
final _navigationBarTheme = NavigationBarThemeData(
  height: Tamanhos.navBar,
  elevation: 0,
  backgroundColor: Cores.surfaceContainer,
  surfaceTintColor: Colors.transparent,
  indicatorColor: Cores.secondaryContainer,
  indicatorShape: const StadiumBorder(),
  labelTextStyle: WidgetStateProperty.resolveWith((states) {
    final selected = states.contains(WidgetState.selected);
    return TextStyle(
      fontFamily: Tipografia.family,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      color: selected ? Cores.onSurface : Cores.onSurfaceVariant,
    );
  }),
);
