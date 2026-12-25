import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../lembretes/pedir_lembrete.dart';
import 'widgets/pecas_fim.dart';

/// Resultado: a lição acabou («4/5 certas», «+40 XP», «1:52»).
///
/// «Próximo passo» volta ao Caminho, com a mascote a andar, ou abre o
/// Subiu depois do exame. Da primeira vez pergunta antes pelo lembrete
/// (Permissoes).
class EcraResultado extends ConsumerWidget {
  const EcraResultado({super.key, required this.disciplina});

  final String disciplina;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fim = fimDe(ref, disciplina);
    if (fim == null) return SemLicao(disciplina: disciplina);
    final resultado = fim.resultado;
    final depois = fim.subiu
        ? Rotas.subiu(disciplina)
        : Rotas.caminho(disciplina, andou: fim.avancou);
    return EcraPasso(
      onVoltar: () => context.go(Rotas.inicio),
      filhos: [
        const Spacer(),
        const BlocoMascote(
          imagem: 'masc_boa.png',
          tamanho: 220,
          titulo: 'Lição concluída!',
          texto: 'Avançaste mais um passo no caminho.',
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
      rodape: BotoesFim(
        principal: 'Próximo passo',
        onPrincipal: () => perguntarLembrete(context, ref, depois: depois),
      ),
    );
  }
}
