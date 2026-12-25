import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_estudo.dart';
import 'widgets/redirecionar.dart';

/// FimEstudo: o Dondo em festa, as certas, o XP e o tempo. «Rever erros»
/// volta às erradas; sem erradas, «Estudar outra vez» recomeça.
class EcraFimEstudo extends ConsumerWidget {
  const EcraFimEstudo({super.key, required this.documento});

  final String documento;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultado = ref.watch(fimEstudoProvider);
    if (resultado == null || resultado.documento != documento) {
      return const Redirecionar(Rotas.estudar);
    }
    void voltar() => context.go(Rotas.estudar);

    return EcraPasso(
      onVoltar: voltar,
      filhos: [
        const Spacer(),
        BlocoMascote(
          imagem: 'masc_festa.png',
          tamanho: 220,
          titulo: 'Estudo concluído!',
          texto: resultado.temErros
              ? 'Revê as perguntas que falhaste.'
              : 'Acertaste todas as perguntas.',
          surgir: true,
          espaco: 20,
        ),
        const SizedBox(height: 24),
        LinhaNumeros([
          (valor: '${resultado.certas}/${resultado.total}', rotulo: 'certas'),
          (valor: '+${resultado.xp}', rotulo: 'XP'),
          (valor: resultado.textoTempo, rotulo: 'tempo'),
        ]),
        const Spacer(),
      ],
      rodape: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (resultado.temErros)
            Botao(
              'Rever erros',
              relevo: true,
              onTap: () => context.go(Rotas.estudoDoc(documento, erros: true)),
            )
          else
            Botao(
              'Estudar outra vez',
              relevo: true,
              onTap: () => context.go(Rotas.estudoDoc(documento)),
            ),
          const SizedBox(height: 8),
          Botao.texto('Voltar a Estudar', onTap: voltar),
        ],
      ),
    );
  }
}
