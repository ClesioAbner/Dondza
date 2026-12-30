import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../disciplinas/data/repositorio_quiz.dart';
import '../../disciplinas/domain/disciplina.dart';
import '../../progresso/domain/boletim.dart';

/// «Notas do mês» no Perfil: a melhor disciplina e a mais fraca, com a nota
/// do boletim (secção 5). Só aparece com duas disciplinas com nota ou mais.
class NotasDoMes extends ConsumerWidget {
  const NotasDoMes(this.boletim, {super.key});

  final Boletim boletim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disciplinas = <String, Disciplina>{
      for (final d in ref.watch(disciplinasProvider).value ?? <Disciplina>[])
        d.id: d,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartaoFoto),
        boxShadow: Sombra.suave,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          children: [
            _Linha(
              rotulo: 'A melhor',
              nota: boletim.notas.first,
              disciplina: disciplinas[boletim.notas.first.disciplina],
            ),
            Divider(height: 1, thickness: 1, color: context.cores.linha),
            _Linha(
              rotulo: 'A precisar de ti',
              nota: boletim.maisFraca,
              disciplina: disciplinas[boletim.maisFraca.disciplina],
            ),
          ],
        ),
      ),
    );
  }
}

/// Uma disciplina: a capa, «A melhor» e o nome, e a nota grande à direita
/// (verde se positiva, vermelha se não; o leitor de ecrã diz a nota).
class _Linha extends StatelessWidget {
  const _Linha({
    required this.rotulo,
    required this.nota,
    required this.disciplina,
  });

  final String rotulo;
  final NotaDisciplina nota;
  final Disciplina? disciplina;

  static const _icone = 34.0;

  @override
  Widget build(BuildContext context) {
    final nome = disciplina?.nome ?? nota.disciplina;
    final capa = disciplina?.capa;
    return Semantics(
      label: '$rotulo: $nome, ${nota.nota} em 20',
      container: true,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 74),
        child: Row(
          children: [
            SizedBox.square(
              dimension: _icone,
              child: capa == null
                  ? null
                  : Imagem(
                      capa,
                      largura: _icone,
                      altura: _icone,
                      reduzir: true,
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rotulo,
                      style: context.letra.corpo.copyWith(
                        fontSize: 14.5,
                        color: context.cores.textoSecundario,
                      ),
                    ),
                    Text(
                      nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.letra.tituloCartao.copyWith(fontSize: 17),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${nota.nota}',
              style: context.letra.tituloAba.copyWith(
                fontSize: 28,
                letterSpacing: -1.5,
                color: nota.positiva ? context.cores.verde : context.cores.erro,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
