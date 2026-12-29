import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../estudo/widgets/redirecionar.dart';
import 'controlador_duelo.dart';
import 'domain/duelo.dart';

/// VitoriaB: «Ganhaste!», os pontos de cada um e o XP, «Desforra» e
/// «Voltar a Jogar». A derrota e o empate não têm desenho: o mesmo ecrã,
/// com outro título e outra mascote. Contra o Dondo é treino: diz-se que
/// não conta para a liga e, em vez da desforra, «Jogar outra vez».
class EcraFimDuelo extends ConsumerWidget {
  const EcraFimDuelo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partida = ref.watch(controladorDueloProvider);
    if (partida == null || !partida.terminada) {
      return const Redirecionar(Rotas.jogar);
    }
    final textos = TextosFimDuelo.de(partida);
    void voltar() => context.go(Rotas.jogar);
    return EcraPasso(
      onVoltar: voltar,
      filhos: [
        const Spacer(),
        Center(child: Imagem(textos.mascote, largura: 220, altura: 220))
            .surgir(context),
        const SizedBox(height: 20),
        TituloEcra(textos.titulo, centrado: true),
        const SizedBox(height: 10),
        SubtituloEcra(textos.subtitulo, centrado: true),
        const SizedBox(height: 24),
        LinhaNumeros([
          (valor: '${partida.pontosTu}', rotulo: 'tu'),
          (valor: '${partida.pontosAdversario}', rotulo: 'adversário'),
          (valor: '+${partida.xp}', rotulo: 'XP'),
        ]),
        const Spacer(),
      ],
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (partida.adversario.bot)
            Botao(
              'Jogar outra vez',
              relevo: true,
              onTap: () => context.go(Rotas.procurar()),
            )
          else
            Botao(
              'Desforra',
              relevo: true,
              onTap: () =>
                  context.go(Rotas.procurar(contra: partida.adversario.id)),
            ),
          const SizedBox(height: 8),
          Botao.texto('Voltar a Jogar', onTap: voltar),
        ],
      ),
    );
  }
}

/// O título, a frase e a mascote do fim, conforme o resultado.
class TextosFimDuelo {
  const TextosFimDuelo({
    required this.titulo,
    required this.subtitulo,
    required this.mascote,
  });

  factory TextosFimDuelo.de(PartidaDuelo partida) {
    final diferenca = (partida.pontosTu - partida.pontosAdversario).abs();
    if (partida.adversario.bot) {
      return TextosFimDuelo(
        titulo: switch (partida.resultado) {
          ResultadoDuelo.vitoria => 'Ganhaste ao Dondo!',
          ResultadoDuelo.derrota => 'O Dondo ganhou',
          ResultadoDuelo.empate => 'Empate com o Dondo',
        },
        subtitulo: 'Foi um treino: não conta para a liga.',
        mascote: switch (partida.resultado) {
          ResultadoDuelo.vitoria => 'masc_festa.png',
          ResultadoDuelo.derrota => 'masc_pensa.png',
          ResultadoDuelo.empate => 'masc_boa.png',
        },
      );
    }
    return switch (partida.resultado) {
      ResultadoDuelo.vitoria => TextosFimDuelo(
        titulo: 'Ganhaste!',
        subtitulo: 'Por ${_respostas(diferenca)}. Boa batalha.',
        mascote: 'masc_festa.png',
      ),
      ResultadoDuelo.derrota => TextosFimDuelo(
        titulo: 'Perdeste',
        subtitulo: 'Por ${_respostas(diferenca)}. Pede a desforra.',
        mascote: 'masc_pensa.png',
      ),
      ResultadoDuelo.empate => TextosFimDuelo(
        titulo: 'Empate!',
        subtitulo: partida.pontosTu == 1
            ? 'Os dois com 1 certa. Joga a desforra.'
            : 'Os dois com ${partida.pontosTu} certas. Joga a desforra.',
        mascote: 'masc_boa.png',
      ),
    };
  }

  final String titulo;
  final String subtitulo;

  /// Em `assets/img/`.
  final String mascote;

  /// «uma resposta», «duas respostas», «3 respostas».
  static String _respostas(int n) => switch (n) {
    1 => 'uma resposta',
    2 => 'duas respostas',
    _ => '$n respostas',
  };
}
