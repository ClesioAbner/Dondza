import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import 'apontamentos.dart';

/// Um documento numa linha (Estudar, Nova sessão): a miniatura dos
/// apontamentos, o título, o detalhe por baixo e, à direita, [direita]
/// (o anel, «Começar», «Trocar»).
class LinhaDocumento extends StatelessWidget {
  const LinhaDocumento({
    super.key,
    required this.titulo,
    required this.detalhe,
    this.direita,
  });

  final String titulo;
  final String detalhe;
  final Widget? direita;

  /// A largura da miniatura (40 × 53).
  static const larguraMiniatura = 40.0;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Apontamentos(largura: larguraMiniatura, linhas: 5),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.letra.opcao.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(detalhe, style: context.letra.corpo.copyWith(height: 1.3)),
            ],
          ),
        ),
        if (direita case final direita?) ...[
          const SizedBox(width: 12),
          direita,
        ],
      ],
    );
  }
}
