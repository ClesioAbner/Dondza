/// Tema Material 3 da Dondza, construído a partir de `tokens.json`.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/dondza_colors.dart';
import 'theme/dz_text.dart';
import 'tokens.dart';

export 'theme/dondza_colors.dart';
export 'theme/dz_text.dart';
export 'tokens.dart';

/// Constrói o [ThemeData] da app (Android, Material 3, tema claro).
ThemeData buildDondzaTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: _colorScheme,
    fontFamily: DzText.family,
    textTheme: _textTheme,
    scaffoldBackgroundColor: DzColors.surface,
    extensions: const [DondzaColors.light],
    navigationBarTheme: _navigationBarTheme,
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: DzColors.onSurface,
      contentTextStyle: TextStyle(
        fontFamily: DzText.family,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: DzColors.onPrimary,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: DzColors.surface,
      foregroundColor: DzColors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
  );
}

/// `tokens.json → color` mapeado para o esquema do Material (HANDOFF §5).
const _colorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: DzColors.primary,
  onPrimary: DzColors.onPrimary,
  primaryContainer: DzColors.secondaryContainer,
  onPrimaryContainer: DzColors.onSecondaryContainer,
  secondary: DzColors.primary,
  onSecondary: DzColors.onPrimary,
  secondaryContainer: DzColors.secondaryContainer,
  onSecondaryContainer: DzColors.onSecondaryContainer,
  error: DzColors.error,
  onError: DzColors.onPrimary,
  errorContainer: DzColors.errorContainer,
  onErrorContainer: DzColors.error,
  surface: DzColors.surface,
  onSurface: DzColors.onSurface,
  onSurfaceVariant: DzColors.onSurfaceVariant,
  surfaceContainerLowest: DzColors.surface,
  surfaceContainerLow: DzColors.surfaceContainerLow,
  surfaceContainer: DzColors.surfaceContainer,
  surfaceContainerHigh: DzColors.surfaceContainerHigh,
  surfaceContainerHighest: DzColors.surfaceContainerHigh,
  outline: DzColors.outline,
  outlineVariant: DzColors.outlineVariant,
  scrim: DzColors.scrim,
);

/// A escala de [DzText] nos papéis do Material.
final _textTheme = const TextTheme(
  displaySmall: DzText.display,
  headlineMedium: DzText.headline,
  titleLarge: DzText.title,
  titleMedium: DzText.question,
  bodyLarge: DzText.bodyLarge,
  bodyMedium: DzText.body,
  bodySmall: DzText.bodySmall,
  labelLarge: DzText.button,
  labelMedium: DzText.label,
).apply(bodyColor: DzColors.onSurface, displayColor: DzColors.onSurface);

/// Barra inferior: 80 dp, indicador em pílula 64 × 32 (HANDOFF §6).
final _navigationBarTheme = NavigationBarThemeData(
  height: DzSizes.navBar,
  elevation: 0,
  backgroundColor: DzColors.surfaceContainer,
  surfaceTintColor: Colors.transparent,
  indicatorColor: DzColors.secondaryContainer,
  indicatorShape: const StadiumBorder(),
  labelTextStyle: WidgetStateProperty.resolveWith((states) {
    final selected = states.contains(WidgetState.selected);
    return TextStyle(
      fontFamily: DzText.family,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      color: selected ? DzColors.onSurface : DzColors.onSurfaceVariant,
    );
  }),
);
