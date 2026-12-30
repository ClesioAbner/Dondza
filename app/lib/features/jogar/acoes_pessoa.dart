import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../denuncias/widgets/folha_denuncia.dart';
import 'data/repositorio_amigos.dart';
import 'domain/jogador.dart';
import 'widgets/folha_pessoa.dart';

export 'widgets/folha_pessoa.dart' show AccaoPessoa;

/// Abre as opções de [pessoa] e faz o que se escolheu: tirar dos amigos,
/// bloquear ou denunciar (que esconde logo a fotografia para ti). Devolve
/// a escolha; «Desafiar» fica para quem chamou, que sabe para onde ir.
Future<AccaoPessoa?> opcoesDaPessoa(
  BuildContext context,
  WidgetRef ref,
  Jogador pessoa, {
  required bool amigos,
}) async {
  final accao = await abrirFolhaPessoa(context, pessoa, amigos: amigos);
  if (accao == null || accao == AccaoPessoa.desafiar || !context.mounted) {
    return accao;
  }
  final repositorio = ref.read(repositorioAmigosProvider);
  final nome = pessoa.nome;
  try {
    final String texto;
    switch (accao) {
      case AccaoPessoa.tirar:
        await repositorio.tirar(pessoa.id);
        texto = 'Tiraste $nome dos amigos.';
      case AccaoPessoa.bloquear:
        await repositorio.bloquear(pessoa.id);
        texto = 'Bloqueaste $nome.';
      case AccaoPessoa.denunciar:
        ref.read(escondidasProvider.notifier).esconder(pessoa.id);
        await repositorio.denunciar(pessoa.id);
        texto = obrigadoDenuncia;
      case AccaoPessoa.desafiar:
        return accao;
    }
    ref
      ..invalidate(amigosProvider)
      ..invalidate(desafiosRecebidosProvider);
    if (context.mounted) avisarFalha(context, texto);
  } on Object {
    if (context.mounted) avisarFalha(context, 'Sem internet. Tenta outra vez.');
  }
  return accao;
}
