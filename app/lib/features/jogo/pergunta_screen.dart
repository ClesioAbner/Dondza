import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_pergunta.dart';
import 'data/repositorio_jogo.dart';
import 'domain/pergunta_jogo.dart';

/// Pergunta: uma pergunta de escolha múltipla, em ecrã inteiro e fundo
/// branco. «Verificar» só acende depois de escolher; depois de verificar,
/// as opções dizem qual era a certa e o botão passa a «Continuar».
class EcraPergunta extends ConsumerWidget {
  const EcraPergunta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emJogo = ref.watch(perguntaAtualProvider);
    return Scaffold(
      backgroundColor: CorExtra.branco,
      body: SafeArea(
        child: switch (emJogo) {
          AsyncData(:final value) => _Conteudo(value),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}

class _Conteudo extends ConsumerWidget {
  const _Conteudo(this.emJogo);

  final PerguntaEmJogo emJogo;

  /// O botão × tem `margin-left: -10px`: o topo começa 10 dp mais à esquerda.
  static const _recuoSair = 10.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(controladorPerguntaProvider);
    final controlador = ref.read(controladorPerguntaProvider.notifier);
    final pergunta = emJogo.pergunta;
    void sair() => context.popOrGo(Rotas.inicio);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: Margem.ecra - _recuoSair,
            right: Margem.ecra,
          ),
          child: TopoJogo(
            progresso: emJogo.progresso,
            numero: emJogo.numero,
            total: emJogo.total,
            onSair: sair,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
            child: Column(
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
                    estado: estado.estadoDe(i, correta: pergunta.correta),
                    onTap: estado.verificada
                        ? null
                        : () => controlador.escolher(i),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
          child: estado.verificada
              ? Botao('Continuar', onTap: sair)
              : Botao(
                  'Verificar',
                  onTap: estado.escolhida == null
                      ? null
                      : controlador.verificar,
                ),
        ),
      ],
    );
  }
}
