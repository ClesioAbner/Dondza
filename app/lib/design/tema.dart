/// Tema Material 3 do design novo. Os componentes de `design/componentes`
/// usam [Cor] e [Letra] diretamente; o tema serve para o que vem do
/// Material (texto por omissão, seleção, avisos).
library;

import 'package:material_ui/material_ui.dart';

import 'cores.dart';
import 'letra.dart';

ThemeData temaDondza() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: Letra.familia,
    scaffoldBackgroundColor: Cor.fundo,
    colorScheme: const ColorScheme.light(
      primary: Cor.verde,
      onPrimary: CorExtra.branco,
      primaryContainer: CorExtra.verdeClaro,
      onPrimaryContainer: Cor.texto,
      secondary: Cor.laranja,
      onSecondary: Cor.texto,
      surface: CorExtra.branco,
      onSurface: Cor.texto,
      onSurfaceVariant: Cor.textoSecundario,
      surfaceContainerLow: Cor.superficie,
      outline: Cor.linha,
      outlineVariant: Cor.linha,
    ),
    // O texto por omissão do Material traz altura 1,43 e espaçamento 0,25:
    // aqui fica como nos HTML (16 dp, altura normal, sem espaçamento).
    textTheme: const TextTheme(
      bodyMedium: TextStyle(
        fontSize: 16,
        height: Letra.alturaNormal,
        letterSpacing: 0,
        color: Cor.texto,
      ),
      bodySmall: Letra.apoio,
    ),
  );
}
