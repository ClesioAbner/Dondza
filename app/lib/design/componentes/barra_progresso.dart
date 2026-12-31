import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../movimento.dart';

/// Barra de progresso com cantos redondos. Enche da esquerda ao abrir
/// (`.grow` dos HTML).
///
/// Na Pergunta: 12 de altura, verde sobre a cor da linha (as cores por
/// omissão). No cartão da Home: 8 de altura, branco sobre branco a 25 %.
class BarraProgresso extends StatelessWidget {
  const BarraProgresso({
    super.key,
    required this.valor,
    required this.rotulo,
    this.altura = 12,
    this.cor,
    this.corFundo,
  });

  /// De 0 a 1.
  final double valor;

  /// O que o leitor de ecrã diz (ex.: «Pergunta 3 de 5»).
  final String rotulo;

  final double altura;

  /// O cheio: por omissão, o verde do tema.
  final Color? cor;
  final Color? corFundo;

  @override
  Widget build(BuildContext context) {
    final corFundo = this.corFundo ?? context.cores.linha;
    final cor = this.cor ?? context.cores.verdeCheio;
    final raio = BorderRadius.circular(altura);
    return Semantics(
      label: rotulo,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: raio,
          child: Container(
            height: altura,
            color: corFundo,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: valor.clamp(0, 1),
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: cor, borderRadius: raio),
              ).encher(context),
            ),
          ),
        ),
      ),
    );
  }
}
