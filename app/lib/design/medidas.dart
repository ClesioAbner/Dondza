/// Medidas do design, tiradas dos protótipos HTML dos ecrãs
/// (1 px = 1 dp).
library;

import 'package:flutter/painting.dart';

import 'cores.dart';

/// Margens laterais dos ecrãs.
abstract final class Margem {
  /// Ecrãs com abas (Home).
  static const abas = 20.0;

  /// Ecrãs sem abas: entrada, registo, jogo.
  static const ecra = 24.0;
}

/// Raios dos cantos.
abstract final class Raio {
  static const botaoPequeno = 12.0;
  static const botaoCartao = 14.0;
  static const casaCodigo = 14.0;
  static const aba = 15.0;
  static const campo = 16.0;
  static const botao = 18.0;
  static const opcao = 18.0;
  static const cartao = 20.0;
  static const cartaoEscuro = 22.0;
  static const cartaoFoto = 24.0;
  static const cartaoGrande = 28.0;
  static const folha = 28.0;
  static const pilula = 99.0;

  /// `ListaDondza` e `Respostas`: um só bloco branco.
  static const lista = 22.0;

  /// `CartaoFoco` (Jogar) e o cartão do código da sala.
  static const foco = 26.0;
}

/// Alturas fixas.
abstract final class Altura {
  /// Alvo mínimo de toque (regra de acessibilidade do projeto).
  static const toque = 48.0;

  /// Topo dos ecrãs sem abas (seta e título).
  static const topo = 52.0;
  static const campo = 52.0;
  static const botao = 56.0;
  static const opcao = 62.0;

  /// O menu de baixo, sem a área segura do sistema.
  static const menu = 70.0;

  /// As linhas da `ListaDondza` (Disciplinas, Jogar, sala) e das `Respostas`.
  static const linha = 60.0;

  /// O título grande dos ecrãs com seta (Disciplinas, caminho).
  static const topoGrande = 60.0;
}

/// A aba do separador activo do menu, que sobe como a de um caderno.
abstract final class AbaMenu {
  static const largura = 98.0;
  static const altura = 13.0;
}

/// Sombras.
abstract final class Sombra {
  /// Cartões brancos da Home: `0 6px 18px #1F2A220F`.
  static const cartao = [
    BoxShadow(color: Color(0x0F1F2A22), offset: Offset(0, 6), blurRadius: 18),
  ];

  /// Cartões de linha e de escolha: `0 1px 2px #1F2A2210, 0 6px 18px
  /// #1F2A220A`.
  static const suave = [
    BoxShadow(color: Color(0x101F2A22), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x0A1F2A22), offset: Offset(0, 6), blurRadius: 18),
  ];

  /// Cartões que flutuam sobre um desenho (Aquecimento): `0 18px 44px #06140C40`.
  static const flutuante = [
    BoxShadow(color: Color(0x4006140C), offset: Offset(0, 18), blurRadius: 44),
  ];

  /// A base dos botões verdes: `0 4px 0 #1F4632`.
  static const relevo = [
    BoxShadow(color: CorExtra.verdeNoite, offset: Offset(0, 4)),
  ];

  /// Anel branco à volta das bandeiras: `0 0 0 2px #FFFFFF`.
  static const anelBranco = [
    BoxShadow(color: CorExtra.branco, spreadRadius: 2),
  ];
}
