import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../cores_tema.dart';
import '../movimento.dart';
import 'imagem.dart';

/// Os 5 separadores da app, pela ordem do menu e do leitor de ecrã: os
/// quatro da barra e, à parte, o Jogar (o último).
enum Aba {
  inicio('Início', 'inicio'),
  estudar('Estudar', 'estudar'),
  progresso('Progresso', 'progresso'),

  /// Mostra a fotografia da pessoa, não um ícone.
  perfil('Perfil', null),

  /// O botão redondo à direita da barra.
  jogar('Jogar', 'jogar_botao');

  const Aba(this.rotulo, this.icone);

  final String rotulo;

  /// O nome do SVG em `assets/img/menu/` (o activo acaba em `_activo`).
  final String? icone;

  /// Os quatro que ficam dentro da barra.
  static const daBarra = [inicio, estudar, progresso, perfil];
}

/// O menu flutuante (`menu-e-termos`, secção 1): uma barra redonda com
/// Início, Estudar, Progresso e Perfil e, à direita, o botão redondo Jogar.
/// Fica por cima do conteúdo, que passa por trás (ver `EstruturaAbas`).
///
/// O fundo do separador activo acende no escolhido e apaga no antigo, sem
/// deslizar; com o Jogar aberto, apaga enquanto o botão ganha um anel. O activo
/// muda também o ícone (cheio) e o peso do nome: não se distingue só pela
/// cor.
class MenuDondza extends StatelessWidget {
  const MenuDondza({
    super.key,
    required this.atual,
    required this.onEscolher,
    required this.foto,
  });

  final Aba atual;
  final ValueChanged<Aba> onEscolher;

  /// A fotografia redonda da pessoa (ou as iniciais), para o Perfil, com
  /// [tamanhoIcone] de lado.
  final Widget foto;

  static const altura = 66.0;
  static const tamanhoIcone = 25.0;
  static const margem = 16.0;
  static const larguraMaxima = 480.0;

  /// O degradê que esconde o conteúdo por baixo do menu.
  static const alturaDegrade = 112.0;

  /// A distância do menu ao fundo do ecrã: 24, ou a área segura + 4 se ela
  /// passar de 20 (navegação por três botões).
  static double distancia(BuildContext context) {
    final segura = MediaQuery.paddingOf(context).bottom;
    return segura > 20 ? segura + 4 : 24;
  }

  /// O que o menu tapa em baixo (a barra e a distância ao fundo). Para os
  /// botões presos em baixo de um separador.
  static double acima(BuildContext context) => altura + distancia(context);

  /// O espaço no fim das listas dos cinco separadores: o último cartão sobe
  /// por completo acima do menu. O único sítio com esta conta.
  static double espacoFim(BuildContext context) => acima(context) + 24;

  static const _interior = 6.0;
  static const _entreBarraEBotao = 10.0;

  /// A letra do telemóvel faz crescer os nomes até 1,2 vezes, não mais: a
  /// barra tem altura fixa e os nomes também estão no leitor de ecrã.
  static const _escalaMaxima = 1.2;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMenu.de(context);
    final duracao = context.semMovimento ? Duration.zero : Movimento.menu;
    final jogar = atual == Aba.jogar;
    final estreito = MediaQuery.sizeOf(context).width < 340;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _escalaMaxima,
      child: Semantics(
        container: true,
        role: SemanticsRole.tabBar,
        explicitChildNodes: true,
        child: SizedBox(
          height: MenuDondza.altura,
          child: Row(
            children: [
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cores.barra,
                    borderRadius: BorderRadius.circular(MenuDondza.altura / 2),
                    border: Border.all(color: cores.contorno),
                    boxShadow: cores.sombra,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(_interior),
                    child: Row(
                      children: [
                        for (final aba in Aba.daBarra)
                          Expanded(
                            child: _Separador(
                              aba: aba,
                              ativo: aba == atual,
                              estreito: estreito,
                              duracao: duracao,
                              foto: foto,
                              cores: cores,
                              onTap: () => onEscolher(aba),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: _entreBarraEBotao),
              _BotaoJogar(
                ativo: jogar,
                estreito: estreito,
                duracao: duracao,
                cores: cores,
                onTap: () => onEscolher(Aba.jogar),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// As cores do menu, no claro e no escuro (`menu-e-termos`, secção 1).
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

  static const _branco = Color(0xFFFFFFFF);

  static const claro = CoresMenu._(
    barra: _branco,
    contorno: Color(0xFFE1E8E1),
    activoFundo: Color(0xFFE1EFE5),
    activo: Color(0xFF245C3F),
    outros: Color(0xFF4F5B53),
    jogar: Color(0xFF245C3F),
    jogarActivo: Color(0xFF245C3F),
    iconeJogarActivo: _branco,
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
    barra: Color(0xFF1F2F26),
    contorno: Color(0xFF33463B),
    activoFundo: Color(0xFF33503F),
    activo: Color(0xFFCFEBD8),
    outros: Color(0xFFB4C2B8),
    jogar: Color(0xFF33704F),
    jogarActivo: Color(0xFFA9D9B9),
    iconeJogarActivo: Color(0xFF12201A),
    sombra: [
      BoxShadow(
        color: Color(0x66000000),
        offset: Offset(0, 12),
        blurRadius: 28,
      ),
      BoxShadow(color: Color(0x66000000), offset: Offset(0, 2), blurRadius: 6),
    ],
  );

  static CoresMenu de(BuildContext context) => context.escuro ? escuro : claro;
}

/// O fundo de um separador: acende no escolhido e apaga no antigo, cada
/// um no seu lugar (a pedido do utilizador, nada desliza de um separador
/// para o outro). Ao apagar, encolhe para 0,7.
class _FundoActivo extends StatelessWidget {
  const _FundoActivo({
    required this.visivel,
    required this.duracao,
    required this.cor,
  });

  final bool visivel;
  final Duration duracao;
  final Color cor;

  static const _raio = 27.0;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: visivel ? 1 : 0.7,
      duration: duracao,
      curve: Movimento.curvaMenu,
      child: AnimatedOpacity(
        opacity: visivel ? 1 : 0,
        duration: duracao,
        curve: Movimento.curvaMenu,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(_raio),
          ),
        ),
      ),
    );
  }
}

/// Um separador da barra: o ícone (ou a fotografia, no Perfil) e o nome
/// por baixo.
class _Separador extends StatelessWidget {
  const _Separador({
    required this.aba,
    required this.ativo,
    required this.estreito,
    required this.duracao,
    required this.foto,
    required this.cores,
    required this.onTap,
  });

  final Aba aba;
  final bool ativo;
  final bool estreito;
  final Duration duracao;
  final Widget foto;
  final CoresMenu cores;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icone = aba.icone;
    return _Premivel(
      aba: aba,
      ativo: ativo,
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: _FundoActivo(
              visivel: ativo,
              duracao: duracao,
              cor: cores.activoFundo,
            ),
          ),
          _IconeENome(
            nome: aba.rotulo,
            cor: ativo ? cores.activo : cores.outros,
            negrito: ativo,
            estreito: estreito,
            icone: icone == null
                ? ClipOval(child: foto)
                : _Svg(
                    'menu/${ativo ? '${icone}_activo' : icone}.svg',
                    trocas: {
                      // Os SVG vêm com o verde e o cinzento do claro; no
                      // escuro, o branco de dentro dos cheios fica da cor do
                      // fundo activo.
                      _TrocaCores.verdeSvg: cores.activo,
                      _TrocaCores.cinzentoSvg: cores.outros,
                      if (context.escuro) _TrocaCores.branco: cores.activoFundo,
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// O botão redondo Jogar, 66 × 66, a 10 da barra. Aberto, ganha um anel:
/// 3 da cor do fundo da página e, por fora, 2,5 do verde do botão.
class _BotaoJogar extends StatelessWidget {
  const _BotaoJogar({
    required this.ativo,
    required this.estreito,
    required this.duracao,
    required this.cores,
    required this.onTap,
  });

  final bool ativo;
  final bool estreito;
  final Duration duracao;
  final CoresMenu cores;
  final VoidCallback onTap;

  static const _folga = 3.0;
  static const _anel = 2.5;

  @override
  Widget build(BuildContext context) {
    final fundo = ativo ? cores.jogarActivo : cores.jogar;
    final icone = ativo ? cores.iconeJogarActivo : CoresMenu._branco;
    final pagina = context.cores.fundo;
    return _Premivel(
      aba: Aba.jogar,
      ativo: ativo,
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: ativo ? 1 : 0),
        duration: duracao,
        curve: Movimento.curvaMenu,
        builder: (context, t, filho) => Container(
          width: MenuDondza.altura,
          height: MenuDondza.altura,
          decoration: BoxDecoration(
            color: fundo,
            shape: BoxShape.circle,
            // O anel cresce com [t]; pintados por ordem: o verde por fora,
            // a folga da cor da página por cima.
            boxShadow: t > 0
                ? [
                    BoxShadow(color: fundo, spreadRadius: (_folga + _anel) * t),
                    BoxShadow(color: pagina, spreadRadius: _folga * t),
                  ]
                : cores.sombra,
          ),
          child: filho,
        ),
        child: _IconeENome(
          nome: Aba.jogar.rotulo,
          cor: icone,
          negrito: true,
          estreito: estreito,
          icone: _Svg(
            ativo ? 'menu/jogar_botao_activo.svg' : 'menu/jogar_botao.svg',
            trocas: {
              // O recorte do lápis é da cor do botão; o traço, do ícone.
              _TrocaCores.verdeBotaoSvg: fundo,
              _TrocaCores.branco: icone,
            },
          ),
        ),
      ),
    );
  }
}

/// O ícone de 25 e, a 2 por baixo, o nome (11,5, peso 600; activo 700;
/// abaixo de 340 de largura, 10,5).
class _IconeENome extends StatelessWidget {
  const _IconeENome({
    required this.nome,
    required this.cor,
    required this.negrito,
    required this.estreito,
    required this.icone,
  });

  final String nome;
  final Color cor;
  final bool negrito;
  final bool estreito;
  final Widget icone;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox.square(dimension: MenuDondza.tamanhoIcone, child: icone),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          // Com a letra grande num ecrã estreito, o nome encolhe em vez de
          // sair do separador.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              nome,
              maxLines: 1,
              softWrap: false,
              style: context.letra.pequena.copyWith(
                fontSize: estreito ? 10.5 : 11.5,
                height: 1.2,
                fontWeight: negrito ? FontWeight.w700 : FontWeight.w600,
                color: cor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Um separador para o leitor de ecrã (o nome, «separador», activo ou
/// não) que, ao tocar, encolhe para 0,93 em 80 ms e volta em 160 ms.
class _Premivel extends StatefulWidget {
  const _Premivel({
    required this.aba,
    required this.ativo,
    required this.onTap,
    required this.child,
  });

  final Aba aba;
  final bool ativo;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Premivel> createState() => _EstadoPremivel();
}

class _EstadoPremivel extends State<_Premivel> {
  bool _premido = false;

  void _premir(bool valor) {
    if (_premido != valor) setState(() => _premido = valor);
  }

  @override
  Widget build(BuildContext context) {
    final semMovimento = context.semMovimento;
    return Semantics(
      container: true,
      role: SemanticsRole.tab,
      selected: widget.ativo,
      label: widget.aba.rotulo,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => _premir(true),
        onTapUp: (_) => _premir(false),
        onTapCancel: () => _premir(false),
        child: AnimatedScale(
          scale: _premido && !semMovimento ? 0.93 : 1,
          duration: semMovimento
              ? Duration.zero
              : Duration(milliseconds: _premido ? 80 : 160),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Um SVG de `assets/img/` com algumas cores trocadas (os do menu vêm com
/// as cores do claro).
class _Svg extends StatelessWidget {
  const _Svg(this.ficheiro, {required this.trocas});

  final String ficheiro;
  final Map<Color, Color> trocas;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.asset(
        Imagem.caminho(ficheiro),
        width: MenuDondza.tamanhoIcone,
        height: MenuDondza.tamanhoIcone,
        colorMapper: _TrocaCores(trocas),
      ),
    );
  }
}

/// Troca cores de um SVG ao lê-lo. Igual a outra com as mesmas trocas, para
/// o SVG lido ficar guardado e não se ler outra vez.
class _TrocaCores extends ColorMapper {
  const _TrocaCores(this.trocas);

  final Map<Color, Color> trocas;

  static const verdeSvg = Color(0xFF336A4C);
  static const verdeBotaoSvg = Color(0xFF245C3F);
  static const cinzentoSvg = Color(0xFF4F5B53);
  static const branco = Color(0xFFFFFFFF);

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => trocas[color] ?? color;

  @override
  bool operator ==(Object other) =>
      other is _TrocaCores &&
      other.trocas.length == trocas.length &&
      trocas.entries.every((e) => other.trocas[e.key] == e.value);

  @override
  int get hashCode => Object.hashAllUnordered(
    trocas.entries.map((e) => Object.hash(e.key, e.value)),
  );
}
