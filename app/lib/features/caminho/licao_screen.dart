import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/nivel_trilha.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import '../disciplinas/controlador_ronda.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../disciplinas/domain/fonte_ronda.dart';
import '../disciplinas/domain/ronda.dart';
import '../disciplinas/widgets/accoes_ronda.dart';
import '../disciplinas/widgets/painel_resposta.dart';
import 'controlador_caminho.dart';
import 'domain/caminho.dart';

/// A Marra de um passo do caminho: as 10 perguntas do passo, em ecrã
/// inteiro e fundo branco. Escolher → Verificar → certa ou errada →
/// Continuar. Depois da última, a Marra conta no caminho e abre o
/// Resultado.
class EcraLicao extends ConsumerStatefulWidget {
  const EcraLicao({
    super.key,
    required this.disciplina,
    required this.nivel,
    required this.no,
  });

  final String disciplina;
  final NivelTrilha nivel;

  /// O passo, de 0 a 4 (o passo 1 é o 0).
  final int no;

  @override
  ConsumerState<EcraLicao> createState() => _EstadoLicao();
}

class _EstadoLicao extends ConsumerState<EcraLicao> {
  /// Para o «tempo» do Resultado.
  late final DateTime _inicio = ref.read(relogioProvider)();

  /// A lição já está a ser contada: outro toque não conta outra vez.
  var _aAcabar = false;

  /// Um passo fechado não se abre: nem por link, nem pelo botão voltar.
  late final bool _aberto = ref
      .read(caminhoProvider(widget.disciplina))
      .podeJogar(widget.nivel, widget.no + 1);

  @override
  void initState() {
    super.initState();
    if (!_aberto) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(Rotas.caminho(widget.disciplina));
      });
    }
  }

  FonteLicao get _fonte => FonteLicao(
    disciplina: widget.disciplina,
    nivel: widget.nivel,
    passo: widget.no + 1,
  );

  void _sair() => context.voltarOuIr(Rotas.caminho(widget.disciplina));

  /// «Continuar»: a pergunta seguinte, ou o fim da lição.
  Future<void> _continuar(Ronda ronda) async {
    if (ronda.indice < ronda.total - 1) {
      ref.read(controladorRondaProvider(_fonte).notifier).seguinte();
      return;
    }
    if (_aAcabar) return;
    _aAcabar = true;
    final disciplina = await ref
        .read(disciplinaProvider(widget.disciplina).future)
        .catchError((Object _) => null);
    await ref
        .read(caminhosProvider.notifier)
        .concluir(
          disciplina: widget.disciplina,
          nomeDisciplina: disciplina?.nome ?? '',
          nivel: widget.nivel,
          resultado: ResultadoLicao(
            no: widget.no,
            certas: ronda.acertos,
            total: ronda.total,
            tempo: ref.read(relogioProvider)().difference(_inicio),
          ),
        );
    if (mounted) context.go(Rotas.resultadoLicao(widget.disciplina));
  }

  @override
  Widget build(BuildContext context) {
    if (!_aberto) return const Scaffold(body: ACarregar());
    final ronda = ref.watch(controladorRondaProvider(_fonte));
    return Scaffold(
      backgroundColor: CorExtra.branco,
      body: SafeArea(
        child: switch (ronda) {
          AsyncData(:final value) when !value.terminada => _Pergunta(
            ronda: value,
            controlador: ref.read(controladorRondaProvider(_fonte).notifier),
            onSair: _sair,
            onContinuar: () => _continuar(value),
          ),
          AsyncError() => ErroCarregar(
            onTentar: () => ref.invalidate(controladorRondaProvider(_fonte)),
          ),
          _ => const ACarregar(),
        },
      ),
    );
  }
}

class _Pergunta extends StatelessWidget {
  const _Pergunta({
    required this.ronda,
    required this.controlador,
    required this.onSair,
    required this.onContinuar,
  });

  final Ronda ronda;
  final ControladorRonda controlador;
  final VoidCallback onSair;
  final VoidCallback onContinuar;

  /// O botão × tem `margin-left: -10px`: o topo começa 10 dp mais à esquerda.
  static const _recuoSair = 10.0;

  @override
  Widget build(BuildContext context) {
    final pergunta = ronda.atual;
    final numero = ronda.indice + 1;
    final escolher = ronda.verificada ? null : controlador.escolher;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: Margem.ecra - _recuoSair,
            right: Margem.ecra,
          ),
          // Na Pergunta a barra conta a pergunta em jogo («3/5» a 60 %).
          child: TopoJogo(
            progresso: numero / ronda.total,
            numero: numero,
            total: ronda.total,
            onSair: onSair,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
            child: Column(
              // Uma pergunta nova entra de novo.
              key: ValueKey(pergunta.id),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 36),
                Semantics(
                  header: true,
                  child: Text(pergunta.enunciado, style: Letra.pergunta),
                ).entrar(context),
                const SizedBox(height: 32),
                for (final (i, opcao) in pergunta.opcoes.indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  OpcaoResposta(
                    texto: opcao,
                    estado: ronda.estadoDe(i),
                    onTap: escolher == null ? null : () => escolher(i),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PainelResposta(ronda: ronda),
              if (ronda.verificada)
                Botao('Continuar', onTap: onContinuar)
              else
                Botao(
                  'Verificar',
                  onTap: ronda.escolhida == null
                      ? null
                      : () => verificarComAviso(context, controlador),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
