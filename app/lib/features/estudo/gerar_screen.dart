import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_envio.dart';
import 'widgets/redirecionar.dart';

/// Gerar («A gerar»): a IA lê o documento e faz as perguntas. Com elas
/// prontas, abre a primeira (QuizDoc ou Aberta). «Cancelar» e a seta
/// cancelam. Sem rede ou com falha da IA, «Tentar outra vez».
class EcraGerar extends ConsumerWidget {
  const EcraGerar({super.key});

  void _cancelar(BuildContext context, WidgetRef ref) {
    ref.read(envioProvider.notifier).limpar();
    context.go(Rotas.estudar);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(geracaoProvider, (_, geracao) {
      if (geracao case AsyncData(:final value)) {
        context.go(Rotas.estudoDoc(value.id));
        ref.read(envioProvider.notifier).limpar();
      }
    });
    final geracao = ref.watch(geracaoProvider);
    if (geracao case AsyncError(error: SemEnvio())) {
      return const Redirecionar(Rotas.estudar);
    }
    return EcraPasso(
      titulo: 'A gerar',
      onVoltar: () => context.popOrGo(Rotas.estudoOpcoes),
      filhos: [
        if (geracao.hasError) ...[
          const Spacer(),
          ErroCarregar(onTentar: () => ref.invalidate(geracaoProvider)),
          const Spacer(),
        ] else
          const _ALer(),
      ],
      rodape: Botao.texto('Cancelar', onTap: () => _cancelar(context, ref)),
    );
  }
}

/// «A ler o teu documento…» e o esqueleto da pergunta que vem aí.
class _ALer extends StatelessWidget {
  const _ALer();

  static const _espaco = SizedBox(height: 12);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            'A ler o teu documento…',
            style: Letra.opcao.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        _espaco,
        Text(
          'Pode demorar um minuto.',
          style: Letra.apoio.copyWith(fontSize: 14),
        ),
        _espaco,
        const Esqueleto(altura: 12, raio: 6),
        _espaco,
        const FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: 0.7,
          child: Esqueleto(altura: 28, raio: 12),
        ),
        for (var i = 0; i < 4; i++) ...[
          _espaco,
          const Esqueleto(altura: 60, raio: Raio.cartao),
        ],
      ],
    );
  }
}
