import 'package:flutter/widgets.dart';

/// As cores do menu, no claro (`menu-e-termos`, secção 1) e no escuro
/// (`actualizacoes-dondza`, secção 3). Um ecrã lê-as com `context.cores.menu`.
class CoresMenu {
  const CoresMenu._({
    required this.barra,
    required this.contorno,
    required this.activoFundo,
    required this.activo,
    required this.outros,
    required this.jogar,
    required this.jogarActivo,
    required this.iconeJogarActivo,
    required this.sombra,
    this.trocarBranco = false,
  });

  final Color barra;
  final Color contorno;
  final Color activoFundo;

  /// O ícone e o nome do separador activo.
  final Color activo;
  final Color outros;
  final Color jogar;
  final Color jogarActivo;
  final Color iconeJogarActivo;
  final List<BoxShadow> sombra;

  /// O branco de dentro dos ícones cheios fica da cor do fundo activo (no
  /// escuro, o branco não se usa).
  final bool trocarBranco;

  static const branco = Color(0xFFFFFFFF);

  static const claro = CoresMenu._(
    barra: branco,
    contorno: Color(0xFFE1E8E1),
    activoFundo: Color(0xFFE1EFE5),
    activo: Color(0xFF245C3F),
    outros: Color(0xFF4F5B53),
    jogar: Color(0xFF245C3F),
    jogarActivo: Color(0xFF245C3F),
    iconeJogarActivo: branco,
    sombra: [
      BoxShadow(
        color: Color(0x2E1F2A22),
        offset: Offset(0, 12),
        blurRadius: 28,
      ),
      BoxShadow(color: Color(0x2E1F2A22), offset: Offset(0, 2), blurRadius: 6),
    ],
  );

  static const escuro = CoresMenu._(
    barra: Color(0xFF1B1F1C),
    contorno: Color(0xFF2A302C),
    activoFundo: Color(0xFF282E2A),
    activo: Color(0xFF7CC79E),
    outros: Color(0xFFA3ABA5),
    jogar: Color(0xFF2F7A55),
    jogarActivo: Color(0xFF2F7A55),
    iconeJogarActivo: branco,
    trocarBranco: true,
    sombra: [
      BoxShadow(
        color: Color(0x66000000),
        offset: Offset(0, 12),
        blurRadius: 28,
      ),
      BoxShadow(color: Color(0x66000000), offset: Offset(0, 2), blurRadius: 6),
    ],
  );
}
