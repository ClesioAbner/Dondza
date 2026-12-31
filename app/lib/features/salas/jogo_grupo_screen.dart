import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../bandeiras/widgets/corpo_bandeira.dart';
import '../disciplinas/widgets/corpo_pergunta.dart';
import '../disciplinas/widgets/linha_correcao.dart';
import '../estudo/widgets/redirecionar.dart';
import '../jogar/domain/duelo.dart';
import '../jogar/widgets/relogio_pergunta.dart';
import '../jogar/widgets/topo_batalha.dart';
import 'controlador_cultura.dart';
import 'controlador_jogo_grupo.dart';
import 'domain/jogo_grupo.dart';
import 'widgets/corpo_cultura.dart';
import 'widgets/fim_cultura.dart';
import 'widgets/pergunta_bandeira.dart';

/// O jogo de uma sala (e o Duelo de bandeiras a quatro), como a batalha:
/// à esquerda estás tu com o teu lugar («Tu, 2.º»), à direita quem vai em
/// 1.º (se fores tu, o 2.º), e o anel dos segundos. Tocar numa resposta
/// envia-a logo; a certa fica à vista 1,5 s e segue sozinho. No fim, a
/// classificação. Sair pede confirmação; na sala, sais da classificação.
///
/// No Duelo de bandeiras, quem acerta a bandeira passa à pergunta de
/// cultura e depois ao fim dela (Carimbado), antes da bandeira seguinte.
///
/// Com [aComecar] (o Duelo de bandeiras), o ecrã começa o jogo ele próprio;
/// sem ele, mostra o jogo que a sala começou.
class EcraJogoGrupo extends ConsumerStatefulWidget {
  const EcraJogoGrupo({super.key, this.aComecar});

  final OrigemJogo? aComecar;

  @override
  ConsumerState<EcraJogoGrupo> createState() => _EstadoJogoGrupo();
}

class _EstadoJogoGrupo extends ConsumerState<EcraJogoGrupo>
    with RelogioPergunta<EcraJogoGrupo> {
  /// A pedir as perguntas, ou falhou ao pedir.
  var _aComecar = false;
  var _falhou = false;

  /// A pedir a pergunta de cultura: outro toque em «Continuar» espera.
  var _aAbrirCultura = false;

  /// A certa à vista, antes de seguir.
  Timer? _seguir;

  @override
  void dispose() {
    _seguir?.cancel();
    super.dispose();
  }

  ControladorJogoGrupo get _controlador =>
      ref.read(controladorJogoGrupoProvider.notifier);

  ControladorCultura get _cultura =>
      ref.read(controladorCulturaProvider.notifier);

  @override
  void initState() {
    super.initState();
    final origem = widget.aComecar;
    final partida = ref.read(controladorJogoGrupoProvider);
    final emJogo =
        partida != null && !partida.terminada && partida.origem == origem;
    if (origem != null && !emJogo) {
      _aComecar = true;
      unawaited(_comecar(origem));
    }
  }

  void _tentarOutraVez(OrigemJogo origem) {
    setState(() {
      _aComecar = true;
      _falhou = false;
    });
    unawaited(_comecar(origem));
  }

  Future<void> _comecar(OrigemJogo origem) async {
    try {
      await _controlador.comecar(origem);
      // Uma pergunta de cultura que ficou de um jogo anterior.
      _cultura.fechar();
    } on Object {
      if (mounted) setState(() => _falhou = true);
    } finally {
      if (mounted) setState(() => _aComecar = false);
    }
  }

  /// Manda a resposta; sem rede, avisa e deixa tentar outra vez.
  Future<void> _responder(Future<void> Function() resposta) async {
    try {
      await resposta();
    } on Object {
      if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
    }
  }

  /// «Continuar» depois de uma pergunta do jogo. No Duelo de bandeiras: a
  /// ronda de Moçambique mostra logo a curiosidade; uma bandeira certa
  /// abre a pergunta de cultura, se o país a tem.
  Future<void> _continuar(PartidaGrupo partida) async {
    final resposta = partida.resposta;
    if (resposta == null || _aAbrirCultura) return;
    if (partida.origem is DueloBandeiras) {
      if (resposta.curiosidade case final curiosidade?) {
        _cultura.mostrar(curiosidade, ganhou: resposta.certa);
        return;
      }
      if (resposta.certa) {
        _aAbrirCultura = true;
        try {
          if (await _cultura.abrir(partida)) return;
        } on Object {
          if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
          return;
        } finally {
          _aAbrirCultura = false;
        }
        if (!mounted) return;
      }
    }
    _seguinte(partida);
  }

  /// A pergunta seguinte ou, depois da última, o Pódio.
  void _seguinte(PartidaGrupo partida) {
    _cultura.fechar();
    _controlador.seguinte();
    if (partida.ultima) context.go(Rotas.classificacao);
  }

  void _sair() {
    _seguir?.cancel();
    pararRelogio();
    _cultura.fechar();
    _controlador.sair();
    context.voltarOuIr(Rotas.jogar);
  }

  /// Voltar a meio: pergunta primeiro.
  Future<void> _querSair(PartidaGrupo partida) async {
    final sala = partida.origem is JogoDaSala;
    final sai = await confirmarNaFolha(
      context,
      titulo: 'Queres sair do jogo?',
      texto: sala
          ? 'Se saíres agora, ficas fora da classificação.'
          : 'Se saíres agora, este jogo não conta.',
      ficar: 'Continuar a jogar',
      sair: 'Sair',
      sairApaga: true,
    );
    if (sai && mounted) _sair();
  }

  /// Tocar numa resposta: vai logo, sem «Verificar».
  void _escolher(int opcao) {
    _controlador.escolher(opcao);
    unawaited(_responder(_controlador.verificar));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(controladorJogoGrupoProvider, (antes, depois) {
      if (depois != null &&
          depois.respondida &&
          !(antes?.respondida ?? false)) {
        _seguir?.cancel();
        _seguir = Timer(RegrasDuelo.mostrarCerta, () {
          if (mounted) unawaited(_continuar(depois));
        });
      }
    });
    final partida = ref.watch(controladorJogoGrupoProvider);
    final cultura = ref.watch(controladorCulturaProvider);
    final origem = widget.aComecar;
    if (_falhou && origem != null) {
      return _Moldura(
        child: ErroCarregar(onTentar: () => _tentarOutraVez(origem)),
      );
    }
    if (_aComecar) {
      return Scaffold(
        backgroundColor: context.cores.fundo,
        body: SafeArea(child: EsqueletoPergunta(onSair: _sair)),
      );
    }
    if (partida == null || partida.terminada) {
      return const Redirecionar(Rotas.jogar);
    }
    if (cultura?.fim case final fim?) {
      return FimDaCultura(
        fim: fim,
        ultima: partida.ultima,
        onSeguinte: () => _seguinte(partida),
      );
    }

    final segundos = partida.origem.segundos;
    if (segundos != null) {
      acertarRelogio(
        pergunta: partida.atual.id,
        parado: partida.respondida,
        segundos: segundos,
        esgotar: _controlador.esgotar,
      );
    }
    final perguntaCultura = cultura?.pergunta;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) unawaited(_querSair(partida));
      },
      child: _Moldura(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
              child: _topo(partida, segundos),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Margem.ecra,
                18,
                Margem.ecra,
                4,
              ),
              child: Text(
                '${partida.origem.bandeiras ? 'Bandeira' : 'Pergunta'} '
                '${partida.indice + 1} de ${partida.total}',
                style: context.letra.corpo.copyWith(
                  fontSize: 17,
                  color: context.cores.textoSecundario,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: perguntaCultura != null
                    ? CorpoCultura(
                        pergunta: perguntaCultura,
                        estadoDe: cultura!.estadoDe,
                        onEscolher: cultura.respondida
                            ? null
                            : _cultura.escolher,
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Margem.ecra,
                        ),
                        child: _corpo(partida),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
              child: cultura != null && perguntaCultura != null
                  ? _RodapeCultura(
                      cultura: cultura,
                      onVerificar: () =>
                          _responder(() => _cultura.verificar(partida.id)),
                      onContinuar: _cultura.verFim,
                    )
                  : _RodapeJogo(partida: partida),
            ),
          ],
        ),
      ),
    );
  }

  /// Tu e o teu lugar à esquerda; à direita quem vai em 1.º, ou o 2.º se
  /// o 1.º fores tu.
  Widget _topo(PartidaGrupo partida, int? segundos) {
    final lista = partida.classificacao;
    final tu = lista.firstWhere((c) => c.jogador.souEu);
    final outro = lista.firstWhere((c) => !c.jogador.souEu);
    return TopoBatalha(
      segundos: segundos == null ? null : restantes,
      total: segundos ?? RegrasDuelo.segundos,
      esquerda: (
        jogador: tu.jogador,
        pontos: tu.pontos,
        legenda: 'Tu, ${tu.lugar}.º',
      ),
      direita: (
        jogador: outro.jogador,
        pontos: outro.pontos,
        legenda: '${outro.jogador.nome}, ${outro.lugar}.º',
      ),
    );
  }

  /// A pergunta do jogo: no Duelo de bandeiras, «De que país é?» com a
  /// grelha; as outras (e a ronda de Moçambique), como no quiz.
  Widget _corpo(PartidaGrupo partida) {
    final pergunta = partida.atual;
    final onEscolher = partida.respondida || partida.escolhida != null
        ? null
        : _escolher;
    // As bandeiras de uma sala (secção 6.1): como contra o Dondo.
    if (partida.origem case JogoDaSala(:final config) when config.bandeiras) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TituloBandeira(pergunta),
          const SizedBox(height: 20),
          CorpoBandeira(
            pergunta: pergunta,
            estadoDe: partida.estadoDe,
            onEscolher: onEscolher,
          ),
        ],
      );
    }
    if (partida.origem.bandeiras && pergunta.cultura == null) {
      return PerguntaBandeira(
        pergunta: pergunta,
        estadoDe: partida.estadoDe,
        onEscolher: onEscolher,
      );
    }
    return CorpoPergunta(
      pergunta: pergunta,
      estadoDe: partida.estadoDe,
      onEscolher: onEscolher,
    );
  }
}

/// Por baixo da pergunta do jogo: só «O tempo acabou.», quando acaba.
class _RodapeJogo extends StatelessWidget {
  const _RodapeJogo({required this.partida});

  final PartidaGrupo partida;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Altura.botao,
      child: partida.esgotada
          ? Center(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  'O tempo acabou.',
                  style: context.letra.corpo.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Cor.perigo,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

/// A correcção e o botão da pergunta de cultura.
class _RodapeCultura extends StatelessWidget {
  const _RodapeCultura({
    required this.cultura,
    required this.onVerificar,
    required this.onContinuar,
  });

  final CulturaDuelo cultura;
  final VoidCallback onVerificar;
  final VoidCallback onContinuar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinhaCorrecao.de(
          opcoes: cultura.pergunta!.opcoes,
          indiceCerto: cultura.resposta?.indiceCerto,
          certa: cultura.certa,
        ),
        if (cultura.respondida)
          Botao('Continuar', onTap: onContinuar)
        else
          Botao(
            'Verificar',
            onTap: cultura.escolhida == null ? null : onVerificar,
          ),
      ],
    );
  }
}

/// O fundo e as margens do ecrã do jogo.
class _Moldura extends StatelessWidget {
  const _Moldura({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: Padding(padding: const EdgeInsets.only(bottom: 8), child: child),
      ),
    );
  }
}

/// O estado de cada opção para o desenho: escolhida antes de responder;
/// certa e errada depois.
extension EstadoNoJogoGrupo on PartidaGrupo {
  EstadoOpcao estadoDe(int opcao) => _estadoOpcao(
    opcao,
    escolhida: escolhida,
    indiceCerto: resposta?.indiceCerto,
    respondida: resposta != null,
    escolhidaNaResposta: resposta?.escolhida,
  );
}

/// O mesmo, na pergunta de cultura.
extension EstadoNaCultura on CulturaDuelo {
  EstadoOpcao estadoDe(int opcao) => _estadoOpcao(
    opcao,
    escolhida: escolhida,
    indiceCerto: resposta?.indiceCerto,
    respondida: respondida,
    escolhidaNaResposta: escolhida,
  );
}

EstadoOpcao _estadoOpcao(
  int opcao, {
  required int? escolhida,
  required int? indiceCerto,
  required bool respondida,
  required int? escolhidaNaResposta,
}) {
  if (!respondida) {
    return opcao == escolhida ? EstadoOpcao.escolhida : EstadoOpcao.normal;
  }
  if (opcao == indiceCerto) return EstadoOpcao.certa;
  if (opcao == escolhidaNaResposta) return EstadoOpcao.errada;
  return EstadoOpcao.normal;
}
