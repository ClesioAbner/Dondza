/// Cores da Dondza (os tokens `cor` do design).
///
/// [Cor] tem só as 8 cores do ficheiro de tokens. As que os HTML usam e o
/// ficheiro não tem estão em [CorExtra], cada uma com o sítio onde aparece,
/// para se poderem levar para os tokens quando o design as fixar.
library;

import 'package:flutter/painting.dart';

/// `tokens.json → cor`.
abstract final class Cor {
  static const verde = Color(0xFF336A4C);
  static const verdeEscuro = Color(0xFF245C3F);
  static const laranja = Color(0xFFEA580C);

  // Da actualização do design de 2026-12-28 (a base visual).

  /// O traço de giz no quadro.
  static const giz = Color(0xFFF3F7F1);

  /// A moldura de madeira do quadro, de cima para baixo.
  static const madeira = [Color(0xFFC9925F), Color(0xFFA06A3F)];

  /// Fundos escuros (Jogar).
  static const noite = Color(0xFF10241A);

  /// A base sólida dos botões verdes (`0 4px 0`). Os botões da versão 1 são
  /// lisos: fica só nos desenhos que a usam como sombra (mapa, Início).
  static const sombraBotao = Color(0xFF1F4632);

  // Da versão 1 do design (`INTERFACE.md`, secção 2).

  /// O botão que apaga («Apagar a minha conta») e a resposta errada.
  static const perigo = Color(0xFFB42318);
}

/// Cores dos HTML que ainda não estão em `tokens.json`.
abstract final class CorExtra {
  /// Cartões, barra de navegação, fundo da Pergunta.
  static const branco = Color(0xFFFFFFFF);

  /// O alto do topo verde do Perfil, que desce para o [Cor.verde].
  static const verdeTopo = Color(0xFF3F7A59);

  /// Pílula da aba ativa e textos claros sobre verde (Home).
  static const verdeClaro = Color(0xFFD0E8D6);

  /// Fim do degradê do cartão «Continua» e fundo do «Duelo de bandeiras».
  static const verdeNoite = Cor.sombraBotao;

  /// Véu escuro sobre as fotos (cartão «Desafia a tua turma»): `#0B1A12` a
  /// 88 %, 50 % e 0 %.
  static const veuFoto = [
    Color(0xE00B1A12),
    Color(0x800B1A12),
    Color(0x000B1A12),
  ];

  /// O fundo da fotografia desfocada de um ficheiro que não se leu
  /// (ErroFicheiro), de cima para baixo: escuro nos dois temas.
  static const fotoEscura = [Color(0xFF2D322E), Color(0xFF171B18)];

  /// Brancos transparentes sobre verde e sobre foto (Home, Capa).
  static const brancoCirculo = Color(0x14FFFFFF);
  static const brancoVidro = Color(0x2EFFFFFF);
  static const brancoTrilho = Color(0x40FFFFFF);
  static const brancoApagado = Color(0x59FFFFFF);
  static const brancoContorno = Color(0x66FFFFFF);
  static const brancoMeio = Color(0x80FFFFFF);
  static const brancoSuave = Color(0xD9FFFFFF);

  /// Fundo escuro das fotos (Capa) e véu das folhas de baixo (Classe).
  static const noite = Color(0xFF0B1A12);
  static const veuFolha = Color(0x990B1A12);

  /// Texto de apoio sobre fundo escuro (Aquecimento).
  static const textoNoite = Color(0xFFC9D8CE);

  /// Avatar de adversário (duelos, Estudar).
  static const tijolo = Color(0xFFA03A14);

  /// Contorno fino das bandeiras (`0 0 0 1px #1F2A2220`, D_geo, GeoEscolhe).
  static const linhaBandeira = Color(0x201F2A22);

  /// Sombra das imagens das perguntas (`drop-shadow(0 4px 8px #1F2A2226)`).
  static const sombraImagem = Color(0x261F2A22);

  /// Sombra das bandeiras empilhadas do D_geo (`0 4px 10px #0002`).
  static const sombraBandeira = Color(0x22000000);

  /// A base mais escura de cada nó (`border-bottom:5px solid #00000026`).
  static const baseNo = Color(0x26000000);

  // O Progresso da actualização do fluxo (`5-progresso`).

  static const argola = [
    Color(0xFF9DB2A4),
    Color(0xFFE9EFEA),
    Color(0xFF9DB2A4),
  ];
  static const fitaCola = Color(0xCCFDBD95);

  /// O texto de apoio sobre verde.
  static const textoSobreVerde = Color(0xFFCDE3D4);

  /// A espessura da província actual (laranja).
  static const ladoLaranja = Color(0xFFC2410C);

  /// O padrão das províncias conquistadas e os pontos dele.
  static const padrao = Color(0x26FFFFFF);
  static const padraoPonto = Color(0x73FFFFFF);

  /// O halo da cidade onde está o Dondo.
  static const haloLaranja = Color(0x80F59A62);

  /// Os lápis da semana: as três faces da madeira e a ponta.
  static const lapisVerde = [
    Color(0xFF2F6A4A),
    Color(0xFF4B8A66),
    Cor.verdeEscuro,
  ];
  static const lapisLaranja = [Cor.laranja, Color(0xFFF47C3C), ladoLaranja];
  static const madeiraLapis = Color(0xFFEBCBA5);

  /// As marcas da fita do Boletim.
  static const pinta = Color(0xFFA7CAB2);

  /// A folha clara da planta (Experimenta de Biologia).
  static const folhaClara = Color(0xFF7DB693);

  /// O giz verde-claro das linhas pequenas do quadro escrito (Percebe).
  static const gizVerde = Color(0xFFA8D9BA);

  /// O giz laranja-claro do que se destaca no quadro escrito.
  static const gizLaranja = Color(0xFFFFB68A);

  /// O visto verde-claro sobre o fundo escuro (o aviso de feito).
  static const certoNoite = Color(0xFF8FE0A8);

  /// Apagar a conta: o botão e o texto vermelhos (ApagarConta, Definições).
  static const perigo = Cor.perigo;

  /// O bloco do 3.º lugar (Podio).
  static const terceiroLugar = Color(0xFF7C877E);

  /// Os círculos dos colegas no placar a quatro (Duelo4), depois do teu
  /// verde e do [laranjaTexto].
  static const azulJogador = Color(0xFF1D4E89);
  static const roxoJogador = Color(0xFF6B3FA0);

  /// O papel do passaporte (`9-passaporte`) e os arcos desenhados nele.
  static const papelPassaporte = Color(0xFFFAF6EC);
  static const arcoPassaporte = Color(0xFFE6DCC6);

  /// As marcas pequenas da régua (Nova sessão).
  static const marcaRegua = Color(0xFF9AAA9F);

  /// As tintas dos carimbos do passaporte, uma a seguir à outra.
  static const tintas = [Cor.laranja, Cor.verde, azulJogador, tijolo];

  /// A faixa de capulana por cima do cartão do Relatório do dia: cinco
  /// cores que se repetem.
  static const capulana = [
    Cor.verdeEscuro,
    Cor.laranja,
    folhaClara,
    Cor.verdeEscuro,
    Color(0xFFF8C4A4),
  ];
}
