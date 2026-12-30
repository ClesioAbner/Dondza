import 'package:flutter/widgets.dart';

import 'cores.dart';
import 'cores_tema.dart';

/// As quatro cores das capas dos textos legais (`cor` em
/// `assets/legal/textos.json`).
enum CorCapa {
  verde,
  menta,
  laranja,
  escura;

  /// A cor de um texto do JSON; menta se não se conhece.
  static CorCapa doNome(String? nome) =>
      values.where((c) => c.name == nome).firstOrNull ?? menta;
}

/// As cores de «Privacidade e termos» e do leitor dos textos legais, no
/// tema claro e no escuro, como estão no pacote `menu-e-termos`.
@immutable
class CoresLegal {
  const CoresLegal._({
    required this.marcador,
    required this.numero,
    required this.linha,
    required this.explicacao,
    required this.menta,
    required this.letraMenta,
    required this.escura,
  });

  static const claro = CoresLegal._(
    marcador: Color(0xFFFBD3B4),
    numero: Color(0xFF336A4C),
    linha: Color(0xFFDFE7E0),
    explicacao: Color(0xFF38443C),
    menta: Color(0xFFD3E8D8),
    letraMenta: Color(0xFF1F2A22),
    escura: Color(0xFF1F2A22),
  );

  static const escuro = CoresLegal._(
    marcador: Color(0xFF8A4A1E),
    numero: Color(0xFFA9D3B8),
    linha: Color(0xFF2B3D32),
    explicacao: Color(0xFFC3CEC6),
    menta: Color(0xFF2C4437),
    letraMenta: Color(0xFFEDF4EF),
    escura: Color(0xFF1E2A23),
  );

  static CoresLegal de(BuildContext context) => context.escuro ? escuro : claro;

  /// O traço de caneta por trás da metade de baixo das letras.
  final Color marcador;

  /// O número grande de cada ponto, «O que mais importa» e o índice.
  final Color numero;

  /// A linha fina entre as linhas de «linhas», de «lista» e do índice.
  final Color linha;

  /// A explicação, na segunda coluna de «linhas».
  final Color explicacao;

  /// A capa dos Termos e dos Créditos, e a letra por cima dela.
  final Color menta;
  final Color letraMenta;

  /// A capa do texto para o encarregado.
  final Color escura;

  /// O fundo de uma capa (e do cartão que a abre).
  Color fundo(CorCapa cor) => switch (cor) {
    CorCapa.verde => Cor.verdeEscuro,
    CorCapa.menta => menta,
    CorCapa.laranja => laranjaCapa,
    CorCapa.escura => escura,
  };

  /// A letra por cima de uma capa.
  Color letra(CorCapa cor) =>
      cor == CorCapa.menta ? letraMenta : CorExtra.branco;

  /// Os espaços por preencher (`[[ASSIM]]`), em desenvolvimento: iguais
  /// nos dois temas, para se verem logo.
  static const porPreencherFundo = Color(0xFFFCE6D8);
  static const porPreencherLetra = Color(0xFF1F2A22);

  /// A capa de «Jogar com os outros», a mesma nos dois temas.
  static const laranjaCapa = Color(0xFFC94B0A);

  /// A linha que mostra quanto já se leu, e o trilho por baixo dela.
  static const progresso = Cor.laranja;
}
