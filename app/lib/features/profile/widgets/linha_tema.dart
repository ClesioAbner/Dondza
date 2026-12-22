import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/imagens.dart';
import '../../../core/widgets/componentes.dart';
import '../domain/resumo_perfil.dart';

/// Linha do E23: ícone do tema (44 dp), nome e percentagem, barra de 6 dp
/// e «N perguntas respondidas». Ponto fraco: barra vermelha e o aviso
/// «ponto fraco» para o leitor de ecrã (não só pela cor).
class LinhaTema extends StatelessWidget {
  const LinhaTema({super.key, required this.stat, required this.name});

  final EstatisticaTema stat;
  final String name;

  @override
  Widget build(BuildContext context) {
    final value = Tipografia.body.copyWith(
      height: 1.25,
      fontWeight: FontWeight.w500,
    );
    return Semantics(
      label:
          '$name: ${stat.accuracy}% certas, ${stat.answered} perguntas'
          '${stat.weak ? ', ponto fraco' : ''}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Cores.divider)),
        ),
        child: Row(
          spacing: 12,
          children: [
            Image.asset(Imagens.category(stat.category), width: 44, height: 44),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(name, style: value),
                      Text('${stat.accuracy}%', style: value),
                    ],
                  ),
                  const SizedBox(height: 8),
                  BarraProgresso(
                    value: stat.accuracy / 100,
                    height: 6,
                    fillColor: stat.weak ? Cores.error : Cores.primary,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${stat.answered} perguntas respondidas',
                    style: Tipografia.bodySmall.copyWith(
                      fontSize: 12,
                      height: 1.3,
                      color: Cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
