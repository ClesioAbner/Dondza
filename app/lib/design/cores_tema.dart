/// As cores que mudam entre o tema claro e o escuro: o único sítio onde se
/// escolhe uma cor pelo tema. Nenhum ecrã pergunta se está no escuro.
///
/// As do claro são as de sempre. As do escuro são as da tabela do pacote
/// `actualizacoes-dondza` (secção 3), que substituem todas as anteriores:
/// fundos quase pretos sem cor, um só verde (`#2F7A55` nos cheios,
/// `#7CC79E` nas letras e ícones) e o laranja só no que interessa. As
/// capas coloridas e os cartões verdes do claro são `#1B1F1C` no escuro.
///
/// O laranja e as cores dos desenhos (fotografias, Dondo, bandeiras) são
/// iguais nos dois temas: ficam em [Cor] e [CorExtra]. Um ecrã lê estas com
/// `context.cores`.
library;

import 'package:material_ui/material_ui.dart';

import 'cores.dart';
import 'cores_conta.dart';
import 'cores_legal.dart';
import 'cores_menu.dart';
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
    required this.verdeCheio,
    required this.cartaoVerde,
    required this.cartaoVerdeVivo,
    required this.interruptorCartao,
    required this.botaoClaroFundo,
    required this.botaoClaroTexto,
    required this.folha,
    required this.fundoAvatar,
    required this.avisoFeito,
    required this.trilho,
    required this.subtituloMenta,
    required this.miniatura,
    required this.topoPerfil,
    required this.cartaoNoite,
    required this.avisoFundo,
    required this.capulana,
    required this.contornoCartao,
    required this.diaRelatorio,
    required this.cartaoConselho,
    required this.capaMenta,
    required this.menu,
    required this.legal,
    required this.conta,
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

  /// O verde dos cheios: o botão principal, o interruptor ligado, a opção
  /// certa, o passo feito, a província conquistada.
  final Color verdeCheio;

  /// Os cartões e as capas verdes (o Início, o Perfil, o código da sala).
  final Color cartaoVerde;

  /// Os cartões verdes mais vivos (enviar apontamentos, o fim da cultura);
  /// no escuro, como os outros cartões.
  final Color cartaoVerdeVivo;

  /// O interruptor ligado dentro de um cartão verde (o cartão da hora dos
  /// Lembretes).
  final Color interruptorCartao;

  /// O botão branco dentro de um cartão verde: o fundo e a letra.
  final Color botaoClaroFundo;
  final Color botaoClaroTexto;

  /// As folhas que sobem de baixo e os diálogos.
  final Color folha;

  /// O fundo de todos os avatares; `null`: o de cada pessoa.
  final Color? fundoAvatar;

  /// O aviso de uma coisa feita («Treino guardado»).
  final Color avisoFeito;

  /// O trilho de uma barra sobre um fundo de cor (a viagem no Progresso).
  final Color trilho;

  /// O subtítulo sobre a cabeça menta do resultado.
  final Color subtituloMenta;

  /// O fundo da miniatura do tema nas Definições.
  final Color miniatura;

  /// O topo do Perfil, de cima para baixo.
  final List<Color> topoPerfil;

  /// O cartão verde-noite («Duelo de bandeiras»).
  final Color cartaoNoite;

  /// O aviso que aparece em baixo e desaparece.
  final Color avisoFundo;

  /// A faixa de capulana por cima dos cartões (Relatório do dia); no
  /// escuro não há.
  final bool capulana;

  /// O contorno dos cartões com sombra: nenhum no claro (chega a sombra);
  /// a linha no escuro, onde a sombra não se vê.
  final Color contornoCartao;

  /// O dia da semana no Relatório do dia.
  final Color diaRelatorio;

  /// O cartão «Para amanhã» do Relatório do dia.
  final Color cartaoConselho;

  /// As capas verde-claras das páginas (Sem internet); no escuro, como os
  /// cartões.
  final Color capaMenta;

  /// As cores do menu de baixo.
  final CoresMenu menu;

  /// As cores dos textos legais e das capas.
  final CoresLegal legal;

  /// As cores das páginas de entrar e de criar conta.
  final CoresConta conta;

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
    verdeCheio: Cor.verde,
    cartaoVerde: Cor.verdeEscuro,
    cartaoVerdeVivo: Cor.verde,
    interruptorCartao: Color(0xFF79B08F),
    botaoClaroFundo: Color(0xFFFFFFFF),
    botaoClaroTexto: Cor.verdeEscuro,
    folha: Color(0xFFFFFFFF),
    fundoAvatar: null,
    avisoFeito: Color(0xFF1F2A22),
    trilho: Color(0xFFFFFFFF),
    subtituloMenta: Color(0xFF3C4A40),
    miniatura: Color(0xFFE7F0E9),
    topoPerfil: [CorExtra.verdeTopo, Cor.verde],
    cartaoNoite: CorExtra.verdeNoite,
    avisoFundo: CorExtra.verdeNoite,
    capulana: true,
    contornoCartao: Color(0x00000000),
    diaRelatorio: Color(0xFFC2410C),
    cartaoConselho: Color(0xFFFDEBDF),
    capaMenta: Color(0xFFD3E8D8),
    menu: CoresMenu.claro,
    legal: CoresLegal.claro,
    conta: CoresConta.claro,
  );

  // A tabela do escuro: fundo #111412, cartões #1B1F1C, botão secundário
  // e linha da pessoa #282E2A, folhas #202521, linhas #2A302C, texto
  // #F1F3F1 e #A3ABA5, apagado #3B433D, verde #2F7A55 e #7CC79E, letras
  // laranja #F0813F, errado #F28B82, marcador #3F4741, avatares #5A655D.
  static const escuro = CoresDondza._(
    brilho: Brightness.dark,
    fundo: _fundoEscuro,
    cartao: _cartaoEscuro,
    superficie: _cartaoEscuro,
    texto: _textoEscuro,
    textoSecundario: _secundarioEscuro,
    verde: _verdeLetra,
    verdeEscuro: _verdeLetra,
    linha: _linhaEscuro,
    separador: _linhaEscuro,
    contornoBloco: _linhaEscuro,
    contorno: _linhaEscuro,
    perigo: _erradoEscuro,
    erro: _erradoEscuro,
    menta: _cartaoEscuro,
    mentaForte: _segundoEscuro,
    apagado: _apagadoEscuro,
    textoApagado: _secundarioEscuro,
    esqueleto: _segundoEscuro,
    brilhoEsqueleto: Color(0xFF333A35),
    laranjaFundo: _segundoEscuro,
    laranjaTexto: Color(0xFFF0813F),
    verdeCerto: _segundoEscuro,
    perigoFundo: _segundoEscuro,
    botaoSuave: _segundoEscuro,
    radar: [_cartaoEscuro, _folhaEscuro, _segundoEscuro],
    pauta: _linhaEscuro,
    margemCaderno: _apagadoEscuro,
    mar: [_fundoEscuro, _fundoEscuro],
    onda: _cartaoEscuro,
    provinciaPorAbrir: _linhaEscuro,
    ladoPorAbrir: Color(0xFF1F2421),
    pontilhado: _secundarioEscuro,
    linhaApontamentos: _linhaEscuro,
    placarApagado: _apagadoEscuro,
    vaga: _apagadoEscuro,
    marcador: Color(0xFF3F4741),
    sobreTexto: _fundoEscuro,
    escolha: _segundoEscuro,
    realce: _segundoEscuro,
    verdeCheio: _verdeCheio,
    cartaoVerde: _cartaoEscuro,
    cartaoVerdeVivo: _cartaoEscuro,
    interruptorCartao: _verdeCheio,
    botaoClaroFundo: _verdeCheio,
    botaoClaroTexto: Color(0xFFFFFFFF),
    folha: _folhaEscuro,
    fundoAvatar: Color(0xFF5A655D),
    avisoFeito: _segundoEscuro,
    trilho: _linhaEscuro,
    subtituloMenta: _secundarioEscuro,
    miniatura: _fundoEscuro,
    topoPerfil: [_cartaoEscuro, _cartaoEscuro],
    cartaoNoite: _cartaoEscuro,
    avisoFundo: _segundoEscuro,
    capulana: false,
    contornoCartao: _linhaEscuro,
    diaRelatorio: _secundarioEscuro,
    cartaoConselho: _cartaoEscuro,
    capaMenta: _cartaoEscuro,
    menu: CoresMenu.escuro,
    legal: CoresLegal.escuro,
    conta: CoresConta.escuro,
  );

  static const _fundoEscuro = Color(0xFF111412);
  static const _cartaoEscuro = Color(0xFF1B1F1C);
  static const _segundoEscuro = Color(0xFF282E2A);
  static const _folhaEscuro = Color(0xFF202521);
  static const _linhaEscuro = Color(0xFF2A302C);
  static const _textoEscuro = Color(0xFFF1F3F1);
  static const _secundarioEscuro = Color(0xFFA3ABA5);
  static const _apagadoEscuro = Color(0xFF3B433D);
  static const _verdeCheio = Color(0xFF2F7A55);
  static const _verdeLetra = Color(0xFF7CC79E);
  static const _erradoEscuro = Color(0xFFF28B82);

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
