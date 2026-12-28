/// Cores do design novo (`dondza-fluxo/design/tokens.json → cor`).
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
  static const fundo = Color(0xFFF7F9F6);
  static const superficie = Color(0xFFF0F5EE);
  static const linha = Color(0xFFDBE5DC);
  static const texto = Color(0xFF1F2A22);
  static const textoSecundario = Color(0xFF566058);

  // Da actualização do fluxo (`actualizacao-fluxo/PROMPT.md → Base visual`).

  /// Fundo das opções e dos cartões claros.
  static const menta = Color(0xFFE7F0E9);

  /// O traço de giz no quadro.
  static const giz = Color(0xFFF3F7F1);

  /// A moldura de madeira do quadro, de cima para baixo.
  static const madeira = [Color(0xFFC9925F), Color(0xFFA06A3F)];

  /// Fundos escuros (Jogar, Walk).
  static const noite = Color(0xFF10241A);

  /// Erros e apagar a conta.
  static const erro = Color(0xFFBA1A1A);

  /// A base sólida dos botões verdes (`0 4px 0`).
  static const sombraBotao = Color(0xFF1F4632);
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

  /// Fundo e texto da sequência de dias (Home).
  static const laranjaFundo = Color(0xFFFFF1E6);
  static const laranjaTexto = Color(0xFF9A3412);

  /// Véu escuro sobre as fotos (cartão «Desafia a tua turma»): `#0B1A12` a
  /// 88 %, 50 % e 0 %.
  static const veuFoto = [
    Color(0xE00B1A12),
    Color(0x800B1A12),
    Color(0x000B1A12),
  ];

  /// Brancos transparentes sobre verde e sobre foto (Home, Capa, Walk).
  static const brancoCirculo = Color(0x14FFFFFF);
  static const brancoVidro = Color(0x2EFFFFFF);
  static const brancoTrilho = Color(0x40FFFFFF);
  static const brancoApagado = Color(0x59FFFFFF);
  static const brancoContorno = Color(0x66FFFFFF);
  static const brancoMeio = Color(0x80FFFFFF);
  static const brancoSuave = Color(0xD9FFFFFF);

  /// Contorno dos campos e dos botões brancos (Login, CriarPerfil, Codigo).
  static const contorno = Color(0xFFC3CCC4);

  /// Fundo escuro das fotos (Capa) e véu das folhas de baixo (Classe).
  static const noite = Color(0xFF0B1A12);
  static const veuFolha = Color(0x990B1A12);

  /// Apresentação (Walk1–3): fundo, véu da foto e texto de apoio.
  static const noiteVerde = Cor.noite;
  static const textoNoite = Color(0xFFC9D8CE);

  /// Opção certa em miniatura (Walk1).
  static const verdeCerto = Color(0xFFDCEDE1);

  /// Avatar de adversário (Walk3, duelos).
  static const tijolo = Color(0xFFA03A14);

  /// Contorno fino das bandeiras (`0 0 0 1px #1F2A2220`, D_geo, GeoEscolhe).
  static const linhaBandeira = Color(0x201F2A22);

  /// Sombra das imagens das perguntas (`drop-shadow(0 4px 8px #1F2A2226)`).
  static const sombraImagem = Color(0x261F2A22);

  /// Sombra das bandeiras empilhadas do D_geo (`0 4px 10px #0002`).
  static const sombraBandeira = Color(0x22000000);

  /// Esqueleto a carregar (`.sk`: SkCaminho): o cinzento e o brilho.
  static const esqueleto = Color(0xFFE3EAE2);
  static const brilhoEsqueleto = Color(0xFFF3F7F1);

  /// Nó do Caminho por desbloquear (T1): o fundo e o número.
  static const noBloqueado = Color(0xFFDDE4DC);
  static const textoNoBloqueado = Color(0xFF4D574F);

  /// A base mais escura de cada nó (`border-bottom:5px solid #00000026`).
  static const baseNo = Color(0x26000000);

  // O Progresso da actualização do fluxo (`5-progresso`).

  /// As barras do Progresso; a de hoje é laranja.
  static const barra = Color(0xFF8FB89E);

  /// Os pontos das províncias por abrir, na viagem.
  static const porAbrir = Color(0xFFDDE4DC);

  /// As marcas da fita do Boletim.
  static const pinta = Color(0xFFA7CAB2);

  /// O número de quem perdeu a última batalha (Jogar, `6-jogar`).
  static const placarApagado = Color(0xFFB8C8BC);

  /// O visto do aviso escuro «Obrigado. Vamos rever.» (Reportado).
  static const certoNoite = Color(0xFF8FE0A8);

  /// Apagar a conta: o botão e o texto vermelhos (ApagarConta, Definições).
  static const perigo = Cor.erro;

  /// O fundo do × de «Bloquear jogador» (Jogador).
  static const perigoFundo = Color(0xFFFDECEA);

  /// O lugar vazio «Convidar» da sala de espera (Sala).
  static const vaga = Color(0xFF9AA59C);

  /// O bloco do 3.º lugar (Podio).
  static const terceiroLugar = Color(0xFF7C877E);

  /// Os círculos dos colegas no placar a quatro (Duelo4), depois do teu
  /// verde e do [laranjaTexto].
  static const azulJogador = Color(0xFF1D4E89);
  static const roxoJogador = Color(0xFF6B3FA0);
}
