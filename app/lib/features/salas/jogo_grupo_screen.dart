import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../disciplinas/widgets/corpo_pergunta.dart';
import '../disciplinas/widgets/linha_correcao.dart';
import '../estudo/widgets/redirecionar.dart';
import '../jogar/widgets/relogio_pergunta.dart';
import 'controlador_jogo_grupo.dart';
import 'domain/jogo_grupo.dart';
import 'widgets/placar_grupo.dart';

/// O jogo a quatro (Duelo4, e o jogo de uma sala): a barra das perguntas,
/// os pontos dos quatro e a pergunta. Escolher → Verificar → Continuar; no
/// fim, o Pódio.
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

  ControladorJogoGrupo get _controlador =>
      ref.read(controladorJogoGrupoProvider.notifier);

  /// Para onde volta o × e o Pódio sem jogo.
  String get _volta =>
      widget.aComecar is DueloBandeiras ? Rotas.batalhas : Rotas.jogar;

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

  void _continuar(PartidaGrupo partida) {
    _controlador.seguinte();
    if (partida.ultima) context.go(Rotas.podio);
  }

  void _sair() {
    pararRelogio();
    _controlador.sair();
    context.popOrGo(_volta);
  }

  @override
  Widget build(BuildContext context) {
    final partida = ref.watch(controladorJogoGrupoProvider);
    final origem = widget.aComecar;
    if (_falhou && origem != null) {
      return _Moldura(
        child: ErroCarregar(onTentar: () => _tentarOutraVez(origem)),
      );
    }
    if (_aComecar) return const _Moldura(child: ACarregar());
    if (partida == null || partida.terminada) return Redirecionar(_volta);

    final segundos = partida.origem.segundos;
    if (segundos != null) {
      acertarRelogio(
        pergunta: partida.atual.id,
        parado: partida.respondida,
        segundos: segundos,
        esgotar: _controlador.esgotar,
      );
    }
    final resposta = partida.resposta;
    return _Moldura(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: Margem.ecra - _recuoSair,
              right: Margem.ecra,
            ),
            child: TopoJogo(
              progresso: partida.progresso,
              numero: partida.indice + 1,
              total: partida.total,
              segundos: segundos == null ? null : restantes,
              onSair: _sair,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Margem.ecra, 0, Margem.ecra, 6),
            child: PlacarGrupo(partida: partida),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
              child: CorpoPergunta(
                pergunta: partida.atual,
                estadoDe: partida.estadoDe,
                onEscolher: partida.respondida ? null : _controlador.escolher,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (partida.esgotada)
                  LinhaCorrecao(
                    texto:
                        'O tempo acabou. A certa é: '
                        '${partida.atual.opcoes[resposta!.indiceCerto]}',
                    certa: false,
                  )
                else
                  LinhaCorrecao.de(
                    opcoes: partida.atual.opcoes,
                    indiceCerto: resposta?.indiceCerto,
                    certa: resposta?.certa ?? false,
                  ),
                if (partida.respondida)
                  Botao(
                    'Continuar',
                    relevo: true,
                    onTap: () => _continuar(partida),
                  )
                else
                  Botao(
                    'Verificar',
                    relevo: true,
                    onTap: partida.escolhida == null
                        ? null
                        : () => _responder(_controlador.verificar),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// O × tem `margin-left: -12px`.
  static const _recuoSair = 12.0;
}

/// O fundo e as margens do ecrã do jogo.
class _Moldura extends StatelessWidget {
  const _Moldura({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: Padding(padding: const EdgeInsets.only(bottom: 8), child: child),
      ),
    );
  }
}

/// O estado de cada opção para o desenho: escolhida antes de responder;
/// certa e errada depois.
extension EstadoNoJogoGrupo on PartidaGrupo {
  EstadoOpcao estadoDe(int opcao) {
    final resposta = this.resposta;
    if (resposta == null) {
      return opcao == escolhida ? EstadoOpcao.escolhida : EstadoOpcao.normal;
    }
    if (opcao == resposta.indiceCerto) return EstadoOpcao.certa;
    if (opcao == resposta.escolhida) return EstadoOpcao.errada;
    return EstadoOpcao.normal;
  }
}
