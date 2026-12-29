import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import 'domain/caminho.dart';
import 'widgets/pecas_fim.dart';

/// Subiu: passou o exame e o nível seguinte abriu («Passaste para
/// Médio!»). Depois do Difícil, o Caminho da disciplina está acabado.
class EcraSubiu extends ConsumerWidget {
  const EcraSubiu({super.key, required this.disciplina});

  final String disciplina;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fim = fimDe(ref, disciplina);
    if (fim == null) return SemLicao(disciplina: disciplina);
    final seguinte = fim.nivel.seguinte;
    final resumo = fim.resumo;
    return EcraPasso(
      onVoltar: () => context.go(Rotas.inicio),
      filhos: [
        const Spacer(),
        BlocoMascote(
          imagem: 'masc_festa.png',
          tamanho: 220,
          titulo: seguinte == null
              ? 'Caminho concluído!'
              : 'Passaste para ${seguinte.texto}!',
          texto:
              'Concluíste o nível ${fim.nivel.texto} em ${fim.nomeDisciplina}.',
          surgir: true,
          espaco: 20,
        ),
        const SizedBox(height: 24),
        LinhaNumeros([
          (
            valor: '${resumo.licoes}/${RegrasCaminho.licoesPorNivel}',
            rotulo: 'lições',
          ),
          (valor: '${resumo.xp}', rotulo: 'XP'),
          (valor: '${resumo.percentagem}%', rotulo: 'certas'),
        ]),
        const Spacer(),
      ],
      rodape: seguinte == null
          ? Botao(
              'Voltar ao início',
              relevo: true,
              onTap: () => context.go(Rotas.inicio),
            )
          : BotoesFim(
              principal: 'Começar o nível ${seguinte.texto}',
              onPrincipal: () => context.go(Rotas.caminho(disciplina)),
            ),
    );
  }
}
