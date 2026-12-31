import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../caminho/widgets/corpo_rever.dart';
import '../caminho/widgets/pergunta_marra.dart';
import '../denuncias/denunciar.dart';
import '../disciplinas/controlador_ronda.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../disciplinas/domain/pergunta_quiz.dart';
import '../disciplinas/domain/ronda.dart';
import '../disciplinas/widgets/accoes_ronda.dart';
import '../estudo/widgets/redirecionar.dart';
import 'controlador_sozinho.dart';
import 'domain/sozinho.dart';
import 'widgets/resultado_sozinho.dart';

/// O jogo do Sozinho: os ecrãs da Marra (secção 14), sem «passas com 7»,
/// com as perguntas dos passos já passados de [escolha] (uma disciplina,
/// ou [tudoMisturado]). Sair a meio não conta, sem perguntar nada. No fim,
/// o resultado e a revisão das que falhou.
class EcraJogoSozinho extends ConsumerStatefulWidget {
  const EcraJogoSozinho({
    super.key,
    required this.escolha,
    required this.quantidade,
  });

  final String escolha;
  final int quantidade;

  @override
  ConsumerState<EcraJogoSozinho> createState() => _EstadoJogoSozinho();
}

class _EstadoJogoSozinho extends ConsumerState<EcraJogoSozinho> {
  /// Lida uma só vez: uma escolha que mudasse a meio não muda o jogo.
  OpcaoSozinho? _opcao;

  /// A errada aberta na revisão; `null` no jogo ou no resultado.
  int? _aRever;

  void _sair() => context.voltarOuIr(Rotas.sozinho);

  @override
  Widget build(BuildContext context) {
    final opcao = _opcao ??= ref
        .watch(opcoesSozinhoProvider)
        .value
        ?.where((o) => o.id == widget.escolha)
        .firstOrNull;
    if (opcao == null) {
      final opcoes = ref.watch(opcoesSozinhoProvider);
      return Scaffold(
        backgroundColor: context.cores.fundo,
        body: SafeArea(
          child: switch (opcoes) {
            AsyncError() => ErroCarregar(
              onTentar: () => ref.invalidate(opcoesSozinhoProvider),
            ),
            // A escolha já não existe (um link velho): de volta à escolha.
            AsyncData() => const Redirecionar(Rotas.sozinho),
            _ => EsqueletoPergunta(onSair: _sair),
          },
        ),
      );
    }
    final fonte = opcao.fonte(widget.quantidade);
    final ronda = ref.watch(controladorRondaProvider(fonte));
    final controlador = ref.read(controladorRondaProvider(fonte).notifier);
    return switch (ronda) {
      AsyncData(:final value) when value.terminada => _fim(
        opcao,
        value,
        controlador,
      ),
      AsyncData(:final value) => Scaffold(
        backgroundColor: context.cores.fundo,
        body: SafeArea(
          bottom: false,
          child: PerguntaMarra(
            ronda: value,
            contexto: value.atual.origem ?? '',
            voltaAAparecer: false,
            onEscolher: controlador.escolher,
            onConfirmar: () => verificarComAviso(context, controlador),
            onSeguinte: controlador.seguinte,
            onDenunciar: () => _denunciar(value.atual),
            onSair: _sair,
          ),
        ),
      ),
      AsyncError() => Scaffold(
        backgroundColor: context.cores.fundo,
        body: SafeArea(
          child: ErroCarregar(
            onTentar: () => ref.invalidate(controladorRondaProvider(fonte)),
          ),
        ),
      ),
      _ => Scaffold(
        backgroundColor: context.cores.fundo,
        body: SafeArea(child: EsqueletoPergunta(onSair: _sair)),
      ),
    };
  }

  /// O resultado, ou a revisão das que falhou.
  Widget _fim(OpcaoSozinho opcao, Ronda ronda, ControladorRonda controlador) {
    final aRever = _aRever;
    if (aRever != null && ronda.erros.isNotEmpty) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (saiu, _) {
          if (!saiu) setState(() => _aRever = null);
        },
        child: CorpoRever(
          key: ValueKey('rever-$aRever'),
          erradas: ronda.erros,
          inicio: aRever.clamp(0, ronda.erros.length - 1),
          onVoltar: () => setState(() => _aRever = null),
        ),
      );
    }
    return ResultadoSozinho(
      subtitulo: subtituloSozinho(opcao),
      ronda: ronda,
      onJogarOutraVez: controlador.jogarOutraVez,
      onRever: (i) => setState(() => _aRever = i),
      onFechar: () => context.go(Rotas.jogar),
    );
  }

  Future<void> _denunciar(PerguntaQuiz pergunta) => denunciarPergunta(
    context,
    ref,
    idPergunta: pergunta.id,
    enunciado: pergunta.enunciado,
    onOfensiva: () => ref.read(repositorioQuizProvider).esconder(pergunta.id),
  );
}
