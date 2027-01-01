import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/fila_envio.dart';
import '../../design/design.dart';

/// «Esta foi culpa nossa» (`3-erro-nosso`): o servidor respondeu 500, ou
/// aconteceu um erro que a app não esperava. «A tua resposta está
/// guardada» só quando há mesmo resultados em fila. «Tentar outra vez»
/// fecha a página com `true`, para quem a abriu repetir.
class EcraErroNosso extends ConsumerWidget {
  const EcraErroNosso({super.key});

  static const titulo = 'Esta foi culpa nossa';
  static const comFila =
      'A tua resposta está guardada. Quem falhou foi o Dondza.';
  static const semFila = 'Quem falhou foi o Dondza. Tenta outra vez.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guardada = ref.watch(resultadosPorEnviarProvider) > 0;
    return PaginaAviso(
      onFechar: () => context.voltarOuIr(Rotas.inicio),
      filhos: [
        const TituloAviso(titulo),
        TextoAviso(guardada ? comFila : semFila),
        const SizedBox(height: 20),
        const Center(
          child: Ilustracao(
            'folha-erro',
            largura: 345,
            altura: 325,
            parteDoEcra: 0.4,
          ),
        ),
      ],
      principal: Botao(
        'Tentar outra vez',
        onTap: () =>
            context.canPop() ? context.pop(true) : context.go(Rotas.inicio),
      ),
      segundo: Botao.texto(
        'Voltar ao Início',
        onTap: () => context.go(Rotas.inicio),
      ),
    );
  }
}
