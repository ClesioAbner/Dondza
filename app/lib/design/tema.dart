/// Os temas Material 3 da Dondza, claro e escuro. Os componentes de
/// `design/componentes` usam `context.cores` e `context.letra`, que vêm
/// daqui; o resto do tema serve para o que vem do Material (texto por
/// omissão, seleção, avisos).
library;

import 'package:material_ui/material_ui.dart';

import 'cores.dart';
import 'cores_tema.dart';
import 'letra.dart';

ThemeData temaDondza([CoresDondza cores = CoresDondza.claro]) {
  final escuro = cores.brilho == Brightness.dark;
  final base = escuro ? const ColorScheme.dark() : const ColorScheme.light();
  return ThemeData(
    useMaterial3: true,
    brightness: cores.brilho,
    fontFamily: Letra.familia,
    scaffoldBackgroundColor: cores.fundo,
    extensions: [cores],
    colorScheme: base.copyWith(
      primary: escuro ? cores.verde : Cor.verde,
      onPrimary: escuro ? CorExtra.noite : CorExtra.branco,
      primaryContainer: escuro ? cores.mentaForte : CorExtra.verdeClaro,
      onPrimaryContainer: cores.texto,
      secondary: Cor.laranja,
      onSecondary: CoresDondza.claro.texto,
      surface: cores.cartao,
      onSurface: cores.texto,
      onSurfaceVariant: cores.textoSecundario,
      surfaceContainerLow: cores.superficie,
      outline: cores.linha,
      outlineVariant: cores.linha,
      error: escuro ? cores.erro : null,
    ),
    // O texto por omissão do Material traz altura 1,43 e espaçamento 0,25:
    // aqui fica como nos HTML (16 dp, altura normal, sem espaçamento).
    textTheme: TextTheme(
      bodyMedium: TextStyle(
        fontSize: 16,
        height: Letra.alturaNormal,
        letterSpacing: 0,
        color: cores.texto,
      ),
      bodySmall: Letra.apoio.copyWith(color: cores.textoSecundario),
    ),
  );
}
