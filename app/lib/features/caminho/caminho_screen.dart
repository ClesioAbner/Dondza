import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/nivel_trilha.dart';
import '../../design/design.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import 'controlador_caminho.dart';
import 'data/repositorio_passos.dart';
import 'domain/caminho.dart';
import 'domain/passo.dart';
import 'passo_em_curso.dart';
import 'widgets/esqueleto_caminho.dart';
import 'widgets/geometria_caminho.dart';
import 'widgets/mapa_caminho.dart';

/// O caminho de uma disciplina (`2-caminho`), o mesmo para as 13: os
/// separadores dos 3 níveis, o mapa com os 5 passos e a estrela, e o botão
/// do passo em curso.
///
/// Com [andou] (acabou de passar um passo), o Dondo vem a andar do passo
/// anterior e o botão diz «A caminho do passo N» até ele chegar.
class EcraCaminho extends ConsumerStatefulWidget {
  const EcraCaminho({super.key, required this.disciplina, this.andou = false});

  /// O id da disciplina (`ing`).
  final String disciplina;
  final bool andou;

  /// Quanto tempo fica a frase de um passo fechado.
  static const duracaoAviso = Duration(seconds: 3);

  @override
  ConsumerState<EcraCaminho> createState() => _EstadoCaminho();
}

class _EstadoCaminho extends ConsumerState<EcraCaminho> {
  /// O nível escolhido nos separadores; `null` mostra o nível em curso.
  NivelTrilha? _escolhido;

  /// O Dondo está a andar.
  late bool _aCaminhar = widget.andou && _podeAndar(_progresso);

  /// O passo fechado em que se tocou, com a frase por baixo durante 3 s.
  int? _marcado;
  String? _aviso;
  Timer? _fimAviso;

  ProgressoCaminho get _progresso =>
      ref.read(caminhoProvider(widget.disciplina));

  /// Só se anda de um passo para o seguinte dentro do mesmo nível.
  static bool _podeAndar(ProgressoCaminho p) => p.passo > 0 && !p.terminado;

  @override
  void dispose() {
    _fimAviso?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disciplina = ref.watch(disciplinaProvider(widget.disciplina));
    final conteudo = ref.watch(conteudoProvider(widget.disciplina));
    final regras = ref.watch(regrasPassosProvider);
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: switch ((disciplina, conteudo, regras)) {
          (
            AsyncData(value: final d?),
            AsyncData(value: final c),
            AsyncData(value: final r),
          ) =>
            _conteudo(d.nome, c, r),
          (AsyncData(value: null), _, _) ||
          (AsyncError(), _, _) ||
          (_, AsyncError(), _) ||
          (_, _, AsyncError()) => ErroCarregar(
            onTentar: () => ref
              ..invalidate(disciplinasProvider)
              ..invalidate(conteudoProvider(widget.disciplina))
              ..invalidate(regrasPassosProvider),
          ),
          _ => EsqueletoCaminho(
            onVoltar: () => context.voltarOuIr(Rotas.disciplinas),
          ),
        },
      ),
    );
  }

  /// O nível que se vê ao entrar: o que está em curso, ou o último escrito
  /// se esse ainda não existe (acabou o Iniciante e o Médio vem depois).
  NivelTrilha _padrao(
    ProgressoCaminho progresso,
    ConteudoDisciplina conteudo,
    RegrasPassos regras,
  ) {
    var nivel = progresso.nivel;
    while (nivel.index > 0 && !conteudo.escrito(nivel, regras)) {
      nivel = NivelTrilha.values[nivel.index - 1];
    }
    return nivel;
  }

  Widget _conteudo(
    String nome,
    ConteudoDisciplina conteudo,
    RegrasPassos regras,
  ) {
    final progresso = ref.watch(caminhoProvider(widget.disciplina));
    final visto = _escolhido ?? _padrao(progresso, conteudo, regras);
    final estadoNivel = progresso.estadoDoNivel(visto);
    final atual = estadoNivel == EstadoNivel.atual;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Topo(
                titulo: nome,
                grande: true,
                onVoltar: () => context.voltarOuIr(Rotas.disciplinas),
              ),
              Segmentos(
                tamanhoLetra: 14,
                escolhida: visto.index,
                opcoes: [
                  for (final nivel in NivelTrilha.values)
                    _segmento(nivel, progresso, conteudo, regras),
                ],
                onEscolher: (i) {
                  final nivel = NivelTrilha.values[i];
                  if (_aCaminhar || !conteudo.escrito(nivel, regras)) return;
                  setState(() {
                    _escolhido = nivel;
                    _esconderAviso();
                  });
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: _AreaMapa(
                  foco: atual ? progresso.passo : GeometriaCaminho.estrela,
                  child: MapaCaminho(
                    // Outro nível é outro mapa.
                    key: ValueKey(visto),
                    passos: [
                      for (var n = 1; n <= RegrasCaminho.passosPorNivel; n++)
                        progresso.estadoDoPasso(visto, n),
                    ],
                    assuntos: [
                      for (var n = 1; n <= RegrasCaminho.passosPorNivel; n++)
                        conteudo.passo(visto, n)?.assunto ?? '',
                    ],
                    estrelaFeita: estadoNivel == EstadoNivel.concluido,
                    linhaAte: switch (estadoNivel) {
                      EstadoNivel.concluido => GeometriaCaminho.estrela,
                      EstadoNivel.atual => progresso.passo,
                      EstadoNivel.bloqueado => 0,
                    },
                    dondo: switch (estadoNivel) {
                      EstadoNivel.concluido => GeometriaCaminho.estrela,
                      EstadoNivel.atual => progresso.passo,
                      EstadoNivel.bloqueado => null,
                    },
                    vemDe: atual && _aCaminhar ? progresso.passo - 1 : null,
                    onChegou: () => setState(() => _aCaminhar = false),
                    marcado: _marcado,
                    onNo: (no) =>
                        _tocar(visto, no, progresso, conteudo, regras),
                  ),
                ),
              ),
              if (_aviso case final aviso?)
                Positioned(
                  left: Margem.ecra,
                  right: Margem.ecra,
                  bottom: 0,
                  child: AvisoFeito(aviso, visto: false),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 10, Margem.ecra, 8),
          child: _botao(visto, progresso, conteudo, regras),
        ),
      ],
    );
  }

  Segmento _segmento(
    NivelTrilha nivel,
    ProgressoCaminho progresso,
    ConteudoDisciplina conteudo,
    RegrasPassos regras,
  ) {
    final estado = progresso.estadoDoNivel(nivel);
    if (estado == EstadoNivel.atual && !conteudo.escrito(nivel, regras)) {
      // Seria o seguinte, mas ainda não está escrito: diz-se, sem cadeado.
      return Segmento(
        '${nivel.texto} em breve',
        bloqueado: true,
        rotulo: '${nivel.texto} em breve',
      );
    }
    return switch (estado) {
      EstadoNivel.concluido => Segmento(
        nivel.texto,
        icone: Icones.certo,
        corIcone: context.cores.verde,
        espessuraIcone: 3,
        rotulo: '${nivel.texto}, feito',
      ),
      EstadoNivel.atual => Segmento(nivel.texto),
      EstadoNivel.bloqueado => Segmento(
        nivel.texto,
        icone: Icones.cadeado,
        bloqueado: true,
        rotulo: '${nivel.texto}, fechado',
      ),
    };
  }

  /// Tocar numa bolinha: o passo em curso abre-se, um feito mostra a folha
  /// para repetir, um fechado diz o que falta.
  void _tocar(
    NivelTrilha nivel,
    int no,
    ProgressoCaminho progresso,
    ConteudoDisciplina conteudo,
    RegrasPassos regras,
  ) {
    if (no == GeometriaCaminho.estrela) {
      if (progresso.estadoDoNivel(nivel) != EstadoNivel.concluido) {
        _avisar(no, nivel, progresso);
      }
      return;
    }
    switch (progresso.estadoDoPasso(nivel, no + 1)) {
      case EstadoNo.atual:
        _abrirAtual();
      case EstadoNo.feito:
        _folhaFeito(nivel, no, progresso, conteudo, regras);
      case EstadoNo.bloqueado:
        _avisar(no, nivel, progresso);
    }
  }

  /// A frase de um passo fechado, com o número do passo que falta, durante
  /// 3 s. O leitor de ecrã também a lê.
  void _avisar(int no, NivelTrilha nivel, ProgressoCaminho progresso) {
    final texto = nivel == progresso.nivel
        ? 'Ainda não. Passa primeiro o passo ${progresso.passo + 1}.'
        : 'Ainda não. Acaba primeiro o ${progresso.nivel.texto}.';
    _fimAviso?.cancel();
    setState(() {
      _marcado = no;
      _aviso = texto;
    });
    SemanticsService.sendAnnouncement(
      View.of(context),
      texto,
      Directionality.of(context),
    );
    _fimAviso = Timer(EcraCaminho.duracaoAviso, () {
      if (mounted) setState(_esconderAviso);
    });
  }

  void _esconderAviso() {
    _fimAviso?.cancel();
    _marcado = null;
    _aviso = null;
  }

  /// O passo em curso: primeiro o quadro (Percebe), ou a Marra na mesma
  /// pergunta se ficou a meio.
  void _abrirAtual() => context.push(ref.passoEmCurso(widget.disciplina));

  /// Repetir um passo feito: a Marra dele. Repetir nunca fecha nada.
  void _repetir(NivelTrilha nivel, int no) =>
      context.push(Rotas.licao(widget.disciplina, nivel, no));

  void _folhaFeito(
    NivelTrilha nivel,
    int no,
    ProgressoCaminho progresso,
    ConteudoDisciplina conteudo,
    RegrasPassos regras,
  ) {
    final assunto = conteudo.passo(nivel, no + 1)?.assunto;
    final melhor = progresso.melhor(nivel, no + 1);
    abrirFolha<void>(
      context,
      titulo: assunto ?? 'Passo ${no + 1}',
      conteudo: (folha) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            melhor == null
                ? 'Passo ${no + 1}, feito.'
                : '$melhor ${melhor == 1 ? 'certa' : 'certas'} em '
                      '${regras.perguntasPorPasso}',
            style: context.letra.corpo.copyWith(
              color: context.cores.textoSecundario,
            ),
          ),
          const SizedBox(height: 20),
          Botao(
            'Repetir',
            onTap: () {
              Navigator.of(folha).pop();
              _repetir(nivel, no);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _botao(
    NivelTrilha visto,
    ProgressoCaminho progresso,
    ConteudoDisciplina conteudo,
    RegrasPassos regras,
  ) {
    if (_aCaminhar) {
      // A andar não se toca (`3-a-andar`).
      return Botao('A caminho do passo ${progresso.passo + 1}', onTap: null);
    }
    final seguinte = progresso.nivel;
    if (progresso.terminado || !conteudo.escrito(seguinte, regras)) {
      // Não há mais passos escritos (`5-iniciante-feito`).
      return Botao(
        'Escolher outra disciplina',
        onTap: () => context.voltarOuIr(Rotas.disciplinas),
      );
    }
    if (visto != seguinte && progresso.passo == 0) {
      return Botao('Começar o ${seguinte.texto}', onTap: _abrirAtual);
    }
    return Botao('Começar o passo ${progresso.passo + 1}', onTap: _abrirAtual);
  }
}

/// A zona do mapa: encolhe tudo junto nos ecrãs estreitos ou baixos. Se
/// assim as bolinhas ficavam pequenas de mais para tocar, encolhe só pela
/// largura e faz scroll, a começar no passo [foco].
class _AreaMapa extends StatefulWidget {
  const _AreaMapa({required this.foco, required this.child});

  final int foco;
  final Widget child;

  /// Abaixo disto as bolinhas de 68 ficavam com menos de 48.
  static const _menorEscala = 0.72;

  @override
  State<_AreaMapa> createState() => _EstadoAreaMapa();
}

class _EstadoAreaMapa extends State<_AreaMapa> {
  ScrollController? _rolar;

  @override
  void dispose() {
    _rolar?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        const largura = GeometriaCaminho.largura;
        const altura = GeometriaCaminho.altura;
        final pelaLargura = (limites.maxWidth / largura).clamp(0.0, 1.0);
        final escala = [
          pelaLargura,
          limites.maxHeight / altura,
        ].reduce((a, b) => a < b ? a : b);
        if (escala >= _AreaMapa._menorEscala) {
          return Align(
            alignment: Alignment.topCenter,
            child: _encolhido(escala),
          );
        }
        // Não cabe: scroll, com o passo em curso ao meio.
        final centro = GeometriaCaminho.centro(widget.foco).dy * pelaLargura;
        _rolar ??= ScrollController(
          initialScrollOffset: (centro - limites.maxHeight / 2).clamp(
            0.0,
            altura * pelaLargura - limites.maxHeight,
          ),
        );
        return SingleChildScrollView(
          controller: _rolar,
          child: Center(child: _encolhido(pelaLargura)),
        );
      },
    );
  }

  Widget _encolhido(double escala) => SizedBox(
    width: GeometriaCaminho.largura * escala,
    height: GeometriaCaminho.altura * escala,
    child: FittedBox(child: widget.child),
  );
}
