/// Letra do design novo: Nunito (pesos 400–800), no lugar da Inter do
/// `tokens.json`, por pedido do utilizador.
///
/// Os tamanhos são os dos HTML. O `letter-spacing` dos HTML está em em; aqui
/// já vem em dp (em × tamanho). A fonte vem dentro da app.
///
/// Todos os estilos dizem a altura de linha e o espaçamento, mesmo quando o
/// HTML não os define: sem isso herdavam os do texto do Material (1,43 e
/// 0,25), e o texto ficava mais alto e mais largo do que nos PNG.
library;

import 'package:flutter/painting.dart';

import 'cores.dart';

abstract final class Letra {
  static const familia = 'Nunito';

  /// A altura de linha dos HTML (`line-height: normal` da Inter, 1,21). Fica
  /// igual com a Nunito para os ecrãs manterem as medidas dos PNG.
  static const alturaNormal = 1.21;

  /// Enunciado da pergunta: 28, peso 800, -0.025 em.
  static const pergunta = TextStyle(
    fontFamily: familia,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.18,
    letterSpacing: -0.7,
    color: Cor.texto,
  );

  /// Título de uma aba («Progresso»): 26, peso 800, -0.025 em.
  static const tituloAba = TextStyle(
    fontFamily: familia,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: alturaNormal,
    letterSpacing: -0.65,
    color: Cor.texto,
  );

  /// Título do ecrã («Olá!»): 24, peso 800, -0.025 em.
  static const titulo = TextStyle(
    fontFamily: familia,
    fontSize: 24,
    fontWeight: FontWeight.w800,
    height: alturaNormal,
    letterSpacing: -0.6,
    color: Cor.texto,
  );

  /// Nome em destaque num cartão («Matemática»): 24, peso 700.
  static const destaque = TextStyle(
    fontFamily: familia,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: alturaNormal,
    letterSpacing: 0,
    color: Cor.texto,
  );

  /// Texto de uma opção de resposta: 18, peso 700.
  static const opcao = TextStyle(
    fontFamily: familia,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: alturaNormal,
    letterSpacing: 0,
    color: Cor.texto,
  );

  /// Título de um cartão com foto: 18, peso 700.
  static const tituloCartao = TextStyle(
    fontFamily: familia,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: 0,
    color: Cor.texto,
  );

  /// Botão principal e títulos pequenos de cartão: 16, peso 700.
  static const botao = TextStyle(
    fontFamily: familia,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: alturaNormal,
    letterSpacing: 0,
    color: Cor.texto,
  );

  /// Título de secção («Disciplinas»): 15, peso 700.
  static const seccao = TextStyle(
    fontFamily: familia,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: alturaNormal,
    letterSpacing: 0,
    color: Cor.texto,
  );

  /// Texto por baixo dos títulos: 15, altura 1,5, cor secundária.
  static const corpo = TextStyle(
    fontFamily: familia,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0,
    color: Cor.textoSecundario,
  );

  /// Texto de apoio: 13, peso 400, cor secundária.
  static const apoio = TextStyle(
    fontFamily: familia,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: alturaNormal,
    letterSpacing: 0,
    color: Cor.textoSecundario,
  );

  /// Contadores pequenos («3/5»): 13, peso 700.
  static const contador = TextStyle(
    fontFamily: familia,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: alturaNormal,
    letterSpacing: 0,
    color: Cor.texto,
  );

  /// Texto pequeno de cartão e da barra de navegação: 12, peso 700.
  static const pequena = TextStyle(
    fontFamily: familia,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: alturaNormal,
    letterSpacing: 0,
    color: Cor.texto,
  );

  /// Texto de 12 numa linha de letra 16 (19,4): nos HTML, o `<span>` de 12
  /// dentro de um bloco de 16 fica com a altura da linha do bloco (cartões
  /// com número, Geografia, Duelo de bandeiras).
  static const legenda = TextStyle(
    fontFamily: familia,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: alturaNormal * 16 / 12,
    letterSpacing: 0,
    color: Cor.textoSecundario,
  );

  /// Rótulo em maiúsculas («CONTINUA, INICIANTE»): 12, peso 700, 0.08 em.
  static const rotulo = TextStyle(
    fontFamily: familia,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: alturaNormal,
    letterSpacing: 0.96,
    color: Cor.texto,
  );
}
