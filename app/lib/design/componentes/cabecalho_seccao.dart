import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// O título de uma secção com a ligação verde à direita: «Disciplinas» e
/// «Ver todas» na Home, «Medalhas» e «Ver todas» no Perfil.
class CabecalhoSeccao extends StatelessWidget {
  const CabecalhoSeccao(
    this.titulo, {
    super.key,
    required this.acao,
    required this.onAcao,
    this.rotuloAcao,
    this.tamanho = 18,
  });

  final String titulo;

  /// O texto da ligação («Ver todas»).
  final String acao;
  final VoidCallback onAcao;

  /// Para o leitor de ecrã, quando [acao] sozinho não chega («Ver todas as
  /// medalhas»).
  final String? rotuloAcao;

  /// 18 na Home, 20 no Perfil.
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              titulo,
              style: context.letra.tituloAba.copyWith(
                fontSize: tamanho,
                letterSpacing: -0.4,
              ),
            ),
          ),
        ),
        Tocavel(
          onTap: onAcao,
          rotulo: rotuloAcao ?? acao,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Altura.toque),
            child: Center(
              widthFactor: 1,
              child: Text(
                acao,
                style: context.letra.botao.copyWith(color: context.cores.verde),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
