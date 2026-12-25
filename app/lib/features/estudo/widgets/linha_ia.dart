import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// Por baixo de cada pergunta gerada (QuizDoc, Aberta): «Gerada por IA ·
/// página 3» e o botão «Reportar» com a bandeira (regras do fluxo).
class LinhaIa extends StatelessWidget {
  const LinhaIa({super.key, required this.pagina, required this.onReportar});

  final int? pagina;
  final VoidCallback onReportar;

  @override
  Widget build(BuildContext context) {
    final pagina = this.pagina;
    return Row(
      children: [
        Expanded(
          child: Text(
            pagina == null ? 'Gerada por IA' : 'Gerada por IA · página $pagina',
            style: Letra.apoio.copyWith(fontSize: 12),
          ),
        ),
        Tocavel(
          onTap: onReportar,
          rotulo: 'Reportar pergunta',
          child: const SizedBox(
            height: Altura.toque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icone(Icones.bandeira, cor: Cor.texto, tamanho: 18),
                SizedBox(width: 6),
                Text('Reportar', style: Letra.contador),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
