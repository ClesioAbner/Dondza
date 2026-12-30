/// As cores que mudam entre o tema claro e o escuro.
///
/// As do claro são as de sempre. As do escuro vêm da tabela do `PROMPT.md`
/// (secção 8: fundo, cartões, texto, texto secundário, verde sobre fundo,
/// separadores, apagar) e do pacote `menu-e-termos`. As que os desenhos não
/// dão seguem a mesma regra: superfícies escuras esverdeadas, com o texto
/// claro por cima.
///
/// O verde dos botões e dos cartões e o laranja são iguais nos dois temas:
/// ficam em [Cor] e [CorExtra]. Um ecrã lê estas com `context.cores`.
library;

import 'package:material_ui/material_ui.dart';

import 'letra.dart';

@immutable
class CoresDondza extends ThemeExtension<CoresDondza> {
  const CoresDondza._({
    required this.brilho,
    required this.fundo,
    required this.cartao,
    required this.superficie,
    required this.texto,
    required this.textoSecundario,
    required this.verde,
    required this.verdeEscuro,
    required this.linha,
    required this.separador,
    required this.contornoBloco,
    required this.contorno,
    required this.perigo,
    required this.erro,
    required this.menta,
    required this.mentaForte,
    required this.apagado,
    required this.textoApagado,
    required this.esqueleto,
    required this.brilhoEsqueleto,
    required this.laranjaFundo,
    required this.laranjaTexto,
    required this.verdeCerto,
    required this.perigoFundo,
    required this.botaoSuave,
    required this.radar,
    required this.pauta,
    required this.margemCaderno,
    required this.mar,
    required this.onda,
    required this.provinciaPorAbrir,
    required this.ladoPorAbrir,
    required this.pontilhado,
    required this.linhaApontamentos,
    required this.placarApagado,
    required this.vaga,
    required this.marcador,
    required this.sobreTexto,
    required this.escolha,
    required this.realce,
  });

  /// Claro ou escuro (para a barra de estado e o Material).
  final Brightness brilho;

  /// O fundo das páginas.
  final Color fundo;

  /// Cartões, listas, folhas de baixo e o menu.
  final Color cartao;

  /// Um fundo um pouco mais forte do que o [fundo] (campos, blocos).
  final Color superficie;

  final Color texto;
  final Color textoSecundario;

  /// O verde sobre o fundo: ícones ([verde]) e texto ([verdeEscuro]). No
  /// escuro são o mesmo verde-claro.
  final Color verde;
  final Color verdeEscuro;

  /// Linhas e contornos finos.
  final Color linha;
  final Color separador;
  final Color contornoBloco;

  /// O contorno dos campos e dos botões brancos.
  final Color contorno;

  /// O texto vermelho de apagar e dos erros (o botão vermelho é igual nos
  /// dois temas: [Cor.perigo]).
  final Color perigo;
  final Color erro;

  /// Fundos verdes claros: opções e cartões suaves, e as escolhas fortes.
  final Color menta;
  final Color mentaForte;

  /// O botão apagado (falta escolher): o fundo e o texto.
  final Color apagado;
  final Color textoApagado;

  /// O esqueleto a carregar: o cinzento e o brilho que passa.
  final Color esqueleto;
  final Color brilhoEsqueleto;

  /// A sequência de dias e os avisos laranja: o fundo e o texto.
  final Color laranjaFundo;
  final Color laranjaTexto;

  /// O fundo da opção certa e o do × vermelho.
  final Color verdeCerto;
  final Color perigoFundo;

  /// O fundo do botão suave («Cancelar» da procura).
  final Color botaoSuave;

  /// Os três círculos de «À procura», de fora para dentro.
  final List<Color> radar;

  /// O caderno: as linhas e a margem.
  final Color pauta;
  final Color margemCaderno;

  /// O mapa: o mar (de cima para baixo), as ondas, a província por abrir e a
  /// sua espessura, e o pontilhado do caminho que falta.
  final List<Color> mar;
  final Color onda;
  final Color provinciaPorAbrir;
  final Color ladoPorAbrir;
  final Color pontilhado;

  /// As linhas dos apontamentos desenhados.
  final Color linhaApontamentos;

  /// O número de quem perdeu a última batalha.
  final Color placarApagado;

  /// O lugar vazio «Convidar» da sala de espera.
  final Color vaga;

  /// O traço de caneta por trás do que importa (termos).
  final Color marcador;

  /// A letra sobre um fundo da cor do [texto] (a resposta escolhida «a
  /// escuro»): branca no claro, quase preta no escuro.
  final Color sobreTexto;

  /// O fundo da escolha clara (segmento escolhido sobre menta): branco no
  /// claro, verde-escuro no escuro.
  final Color escolha;

  /// A linha que se destaca numa lista (a tua classe, tu na Liga).
  final Color realce;

  static const claro = CoresDondza._(
    brilho: Brightness.light,
    fundo: Color(0xFFF7F9F6),
    cartao: Color(0xFFFFFFFF),
    superficie: Color(0xFFF0F5EE),
    texto: Color(0xFF1F2A22),
    textoSecundario: Color(0xFF566058),
    verde: Color(0xFF336A4C),
    verdeEscuro: Color(0xFF245C3F),
    linha: Color(0xFFDBE5DC),
    separador: Color(0xFFE8EDE8),
    contornoBloco: Color(0xFFE4EAE4),
    contorno: Color(0xFFC3CCC4),
    perigo: Color(0xFFB42318),
    erro: Color(0xFFBA1A1A),
    menta: Color(0xFFE7F0E9),
    mentaForte: Color(0xFFD3E8D8),
    apagado: Color(0xFFDDE4DC),
    textoApagado: Color(0xFF4D574F),
    esqueleto: Color(0xFFE3EAE4),
    brilhoEsqueleto: Color(0xFFF3F7F1),
    laranjaFundo: Color(0xFFFFF1E6),
    laranjaTexto: Color(0xFF9A3412),
    verdeCerto: Color(0xFFDCEDE1),
    perigoFundo: Color(0xFFFDECEA),
    botaoSuave: Color(0xFFE1EAE3),
    radar: [Color(0xFFECF2EE), Color(0xFFE2ECE5), Color(0xFFD3E4D8)],
    pauta: Color(0xFFE3E9E4),
    margemCaderno: Color(0xFFF6C7B3),
    mar: [Color(0xFFEEF3EF), Color(0xFFE1EAE3)],
    onda: Color(0xFFC3D4C8),
    provinciaPorAbrir: Color(0xFFE9F0EA),
    ladoPorAbrir: Color(0xFFB2C3B6),
    pontilhado: Color(0xFF4E5D53),
    linhaApontamentos: Color(0xFFD9E2DB),
    placarApagado: Color(0xFFB8C8BC),
    vaga: Color(0xFF9AA59C),
    marcador: Color(0xFFF9C6A3),
    sobreTexto: Color(0xFFFFFFFF),
    escolha: Color(0xFFFFFFFF),
    realce: Color(0xFFD0E8D6),
  );

  static const escuro = CoresDondza._(
    brilho: Brightness.dark,
    fundo: Color(0xFF0F1A14),
    cartao: Color(0xFF1A2820),
    superficie: Color(0xFF16241C),
    texto: Color(0xFFEDF4EF),
    textoSecundario: Color(0xFFA9B8AD),
    verde: Color(0xFF8CCBA3),
    verdeEscuro: Color(0xFF8CCBA3),
    linha: Color(0xFF33463B),
    separador: Color(0xFF2B3C32),
    contornoBloco: Color(0xFF2B3C32),
    contorno: Color(0xFF3D5246),
    perigo: Color(0xFFFFB4AB),
    erro: Color(0xFFFFB4AB),
    menta: Color(0xFF22362A),
    mentaForte: Color(0xFF2C4437),
    apagado: Color(0xFF2B3C32),
    textoApagado: Color(0xFF9AA89E),
    esqueleto: Color(0xFF22312A),
    brilhoEsqueleto: Color(0xFF2C3D33),
    laranjaFundo: Color(0xFF3A2416),
    laranjaTexto: Color(0xFFFFB68A),
    verdeCerto: Color(0xFF1F3B2A),
    perigoFundo: Color(0xFF3B1D1A),
    botaoSuave: Color(0xFF2B3C32),
    radar: [Color(0xFF16241C), Color(0xFF1C2E23), Color(0xFF24392C)],
    pauta: Color(0xFF2B3C32),
    margemCaderno: Color(0xFF6B3A28),
    mar: [Color(0xFF13211A), Color(0xFF0F1A14)],
    onda: Color(0xFF2E4236),
    provinciaPorAbrir: Color(0xFF22312A),
    ladoPorAbrir: Color(0xFF3D5246),
    pontilhado: Color(0xFF9AA89E),
    linhaApontamentos: Color(0xFF33463B),
    placarApagado: Color(0xFF5E6E63),
    vaga: Color(0xFF6F7D73),
    marcador: Color(0xFF8A4A1E),
    sobreTexto: Color(0xFF0F1A14),
    escolha: Color(0xFF33503F),
    realce: Color(0xFF2C4437),
  );

  /// É o tema escuro.
  bool get temaEscuro => brilho == Brightness.dark;

  @override
  CoresDondza copyWith() => this;

  /// O Material anima a troca de tema: as cores trocam a meio.
  @override
  CoresDondza lerp(CoresDondza? outra, double t) =>
      outra == null || t < 0.5 ? this : outra;
}

/// A letra de [Letra] com as cores do tema: o texto principal ou o
/// secundário. É calculada uma vez por tema.
@immutable
class LetraTema {
  LetraTema._(CoresDondza cores)
    : pergunta = Letra.pergunta.copyWith(color: cores.texto),
      tituloAba = Letra.tituloAba.copyWith(color: cores.texto),
      titulo = Letra.titulo.copyWith(color: cores.texto),
      destaque = Letra.destaque.copyWith(color: cores.texto),
      opcao = Letra.opcao.copyWith(color: cores.texto),
      tituloCartao = Letra.tituloCartao.copyWith(color: cores.texto),
      botao = Letra.botao.copyWith(color: cores.texto),
      seccao = Letra.seccao.copyWith(color: cores.texto),
      corpo = Letra.corpo.copyWith(color: cores.textoSecundario),
      apoio = Letra.apoio.copyWith(color: cores.textoSecundario),
      contador = Letra.contador.copyWith(color: cores.texto),
      pequena = Letra.pequena.copyWith(color: cores.texto),
      legenda = Letra.legenda.copyWith(color: cores.textoSecundario),
      rotulo = Letra.rotulo.copyWith(color: cores.texto);

  static final claro = LetraTema._(CoresDondza.claro);
  static final escuro = LetraTema._(CoresDondza.escuro);

  final TextStyle pergunta;
  final TextStyle tituloAba;
  final TextStyle titulo;
  final TextStyle destaque;
  final TextStyle opcao;
  final TextStyle tituloCartao;
  final TextStyle botao;
  final TextStyle seccao;
  final TextStyle corpo;
  final TextStyle apoio;
  final TextStyle contador;
  final TextStyle pequena;
  final TextStyle legenda;
  final TextStyle rotulo;
}

/// `context.cores` e `context.letra`: as cores e a letra do tema que está
/// a ser usado. Fora de um tema da Dondza (alguns testes), as do claro.
extension TemaDondza on BuildContext {
  CoresDondza get cores =>
      Theme.of(this).extension<CoresDondza>() ?? CoresDondza.claro;

  LetraTema get letra => cores.temaEscuro ? LetraTema.escuro : LetraTema.claro;

  /// O tema escuro está a ser usado.
  bool get escuro => cores.temaEscuro;
}
