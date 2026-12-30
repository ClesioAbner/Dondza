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
  static const fundo = Color(0xFFF7F9F6);
  static const superficie = Color(0xFFF0F5EE);
  static const linha = Color(0xFFDBE5DC);
  static const texto = Color(0xFF1F2A22);
  static const textoSecundario = Color(0xFF566058);

  // Da actualização do design de 2026-12-28 (a base visual).

  /// Fundo das opções e dos cartões claros.
  static const menta = Color(0xFFE7F0E9);

  /// O traço de giz no quadro.
  static const giz = Color(0xFFF3F7F1);

  /// A moldura de madeira do quadro, de cima para baixo.
  static const madeira = [Color(0xFFC9925F), Color(0xFFA06A3F)];

  /// Fundos escuros (Jogar).
  static const noite = Color(0xFF10241A);

  /// Erros e apagar a conta.
  static const erro = Color(0xFFBA1A1A);

  /// A base sólida dos botões verdes (`0 4px 0`). Os botões da versão 1 são
  /// lisos: fica só nos desenhos que a usam como sombra (mapa, Início).
  static const sombraBotao = Color(0xFF1F4632);

  // Da versão 1 do design (`INTERFACE.md`, secção 2).

  /// Fundo das escolhas fortes (avatar sem fotografia, aba activa).
  static const mentaForte = Color(0xFFD3E8D8);

  /// Botão apagado (falta escolher ou preencher): o fundo e o texto.
  static const apagado = Color(0xFFDDE4DC);
  static const textoApagado = Color(0xFF4D574F);

  /// O botão que apaga («Apagar a minha conta») e a resposta errada.
  static const perigo = Color(0xFFB42318);

  /// O contorno dos blocos brancos (`ListaDondza`, `Respostas`).
  static const contornoBloco = Color(0xFFE4EAE4);

  /// O separador fino entre as linhas de um bloco.
  static const separador = Color(0xFFE8EDE8);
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

  /// Brancos transparentes sobre verde e sobre foto (Home, Capa).
  static const brancoCirculo = Color(0x14FFFFFF);
  static const brancoVidro = Color(0x2EFFFFFF);
  static const brancoTrilho = Color(0x40FFFFFF);
  static const brancoApagado = Color(0x59FFFFFF);
  static const brancoContorno = Color(0x66FFFFFF);
  static const brancoMeio = Color(0x80FFFFFF);
  static const brancoSuave = Color(0xD9FFFFFF);

  /// Contorno dos campos e dos botões brancos (folha de entrar, EditarPerfil, Codigo).
  static const contorno = Color(0xFFC3CCC4);

  /// Fundo escuro das fotos (Capa) e véu das folhas de baixo (Classe).
  static const noite = Color(0xFF0B1A12);
  static const veuFolha = Color(0x990B1A12);

  /// Texto de apoio sobre fundo escuro (Aquecimento).
  static const textoNoite = Color(0xFFC9D8CE);

  /// Fundo da opção certa (painel da resposta).
  static const verdeCerto = Color(0xFFDCEDE1);

  /// Avatar de adversário (duelos, Estudar).
  static const tijolo = Color(0xFFA03A14);

  /// Contorno fino das bandeiras (`0 0 0 1px #1F2A2220`, D_geo, GeoEscolhe).
  static const linhaBandeira = Color(0x201F2A22);

  /// Sombra das imagens das perguntas (`drop-shadow(0 4px 8px #1F2A2226)`).
  static const sombraImagem = Color(0x261F2A22);

  /// Sombra das bandeiras empilhadas do D_geo (`0 4px 10px #0002`).
  static const sombraBandeira = Color(0x22000000);

  /// Esqueleto a carregar (`INTERFACE.md`, secção 5): o cinzento e o brilho.
  static const esqueleto = Color(0xFFE3EAE4);
  static const brilhoEsqueleto = Color(0xFFF3F7F1);

  /// Nó do Caminho por desbloquear (T1): o fundo e o número.
  static const noBloqueado = Cor.apagado;
  static const textoNoBloqueado = Cor.textoApagado;

  /// A base mais escura de cada nó (`border-bottom:5px solid #00000026`).
  static const baseNo = Color(0x26000000);

  // O Progresso da actualização do fluxo (`5-progresso`).

  /// O círculo da inicial de quem não tem fotografia (Liga).
  static const porAbrir = Color(0xFFDDE4DC);

  /// O fundo do botão suave («Cancelar» da procura).
  static const botaoSuave = Color(0xFFE1EAE3);

  /// Os três círculos de À procura, de fora para dentro.
  static const radarFora = Color(0xFFECF2EE);
  static const radarMeio = Color(0xFFE2ECE5);
  static const radarDentro = Color(0xFFD3E4D8);

  /// O caderno do Encontrámos: as linhas, a margem, as argolas e a
  /// fita-cola das fotografias.
  static const pauta = Color(0xFFE3E9E4);
  static const margemCaderno = Color(0xFFF6C7B3);
  static const argola = [
    Color(0xFF9DB2A4),
    Color(0xFFE9EFEA),
    Color(0xFF9DB2A4),
  ];
  static const fitaCola = Color(0xCCFDBD95);

  /// O fundo verde do Encontrámos, de cima para baixo.
  static const verdeEncontro = [verdeTopo, Color(0xFF23533A)];

  /// O texto de apoio sobre verde.
  static const textoSobreVerde = Color(0xFFCDE3D4);

  /// O mar à volta do mapa: de cima para baixo.
  static const mar = [Color(0xFFEEF3EF), Color(0xFFE1EAE3)];

  /// As ondas desenhadas no mar.
  static const onda = Color(0xFFC3D4C8);

  /// Província por abrir e a sua espessura.
  static const provinciaPorAbrir = Color(0xFFE9F0EA);
  static const ladoPorAbrir = Color(0xFFB2C3B6);

  /// A espessura da província actual (laranja).
  static const ladoLaranja = Color(0xFFC2410C);

  /// O padrão das províncias conquistadas e os pontos dele.
  static const padrao = Color(0x26FFFFFF);
  static const padraoPonto = Color(0x73FFFFFF);

  /// O pontilhado do caminho que falta e o anel das cidades por abrir.
  static const pontilhado = Color(0xFF4E5D53);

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

  /// O número de quem perdeu a última batalha (Jogar, `6-jogar`).
  static const placarApagado = Color(0xFFB8C8BC);

  /// O visto do aviso escuro «Obrigado. Vamos rever.» (Reportado).
  static const certoNoite = Color(0xFF8FE0A8);

  /// Apagar a conta: o botão e o texto vermelhos (ApagarConta, Definições).
  static const perigo = Cor.perigo;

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

  /// O papel do passaporte (`9-passaporte`) e os arcos desenhados nele.
  static const papelPassaporte = Color(0xFFFAF6EC);
  static const arcoPassaporte = Color(0xFFE6DCC6);

  /// O marcador laranja-claro dos apontamentos (Estudar, Enviar).
  static const marcador = Color(0xFFF9C6A3);

  /// As linhas cinzentas dos apontamentos desenhados.
  static const linhaApontamentos = Color(0xFFD9E2DB);

  /// As marcas pequenas da régua (Nova sessão).
  static const marcaRegua = Color(0xFF9AAA9F);

  /// As tintas dos carimbos do passaporte, uma a seguir à outra.
  static const tintas = [Cor.laranja, Cor.verde, azulJogador, tijolo];
}
