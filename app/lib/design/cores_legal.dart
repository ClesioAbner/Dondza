import 'package:flutter/widgets.dart';

import 'cores.dart';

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

/// As cores de «Privacidade e termos» e do leitor dos textos legais: no
/// claro as do pacote `menu-e-termos`; no escuro as de `actualizacoes-dondza`
/// (todas as capas em `#1B1F1C`). Um ecrã lê-as com `context.cores.legal`.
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
    required this.verde,
    required this.laranja,
    required this.letraCapa,
  });

  static const claro = CoresLegal._(
    marcador: Color(0xFFFBD3B4),
    numero: Color(0xFF336A4C),
    linha: Color(0xFFDFE7E0),
    explicacao: Color(0xFF38443C),
    menta: Color(0xFFD3E8D8),
    letraMenta: Color(0xFF1F2A22),
    escura: Color(0xFF1F2A22),
    verde: Cor.verdeEscuro,
    laranja: Color(0xFFC94B0A),
    letraCapa: CorExtra.branco,
  );

  static const escuro = CoresLegal._(
    marcador: Color(0xFF3F4741),
    numero: Color(0xFF7CC79E),
    linha: Color(0xFF2A302C),
    explicacao: Color(0xFFA3ABA5),
    menta: _capaEscura,
    letraMenta: _letraEscuro,
    escura: _capaEscura,
    verde: _capaEscura,
    laranja: _capaEscura,
    letraCapa: _letraEscuro,
  );

  static const _capaEscura = Color(0xFF1B1F1C);
  static const _letraEscuro = Color(0xFFF1F3F1);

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

  /// As capas verde e laranja.
  final Color verde;
  final Color laranja;

  /// A letra por cima das capas que não são menta.
  final Color letraCapa;

  /// O fundo de uma capa (e do cartão que a abre).
  Color fundo(CorCapa cor) => switch (cor) {
    CorCapa.verde => verde,
    CorCapa.menta => menta,
    CorCapa.laranja => laranja,
    CorCapa.escura => escura,
  };

  /// A letra por cima de uma capa.
  Color letra(CorCapa cor) => cor == CorCapa.menta ? letraMenta : letraCapa;

  /// Os espaços por preencher (`[[ASSIM]]`), em desenvolvimento: iguais
  /// nos dois temas, para se verem logo.
  static const porPreencherFundo = Color(0xFFFCE6D8);
  static const porPreencherLetra = Color(0xFF1F2A22);

  /// A linha que mostra quanto já se leu, e o trilho por baixo dela.
  static const progresso = Cor.laranja;
}
