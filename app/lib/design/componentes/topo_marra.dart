import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';
import '../letra.dart';
import 'topo.dart';

/// Como está cada pergunta na barra do topo da Marra.
enum MarcaPergunta {
  /// Certa na primeira resposta: verde.
  certa,

  /// Errada: vermelha.
  errada,

  /// A pergunta em jogo: laranja.
  actual,

  /// Ainda por fazer: cinzento-verde.
  porFazer,
}

/// O topo da Marra (`13-quiz-e-passos`): o ×, uma marca por pergunta e
/// «3 de 10». O leitor de ecrã lê «Pergunta 3 de 10, 2 certas».
class TopoMarra extends StatelessWidget {
  const TopoMarra({
    super.key,
    required this.marcas,
    required this.numero,
    required this.onSair,
  });

  final List<MarcaPergunta> marcas;

  /// A pergunta em jogo, de 1 a [marcas].length.
  final int numero;
  final VoidCallback onSair;

  static const _altura = 52.0;
  static const _marca = 7.0;
  static const _entreMarcas = 4.0;

  static TextStyle _contador(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: Letra.alturaNormal,
    color: context.cores.texto,
  );

  static Color _cor(BuildContext context, MarcaPergunta marca) =>
      switch (marca) {
        MarcaPergunta.certa => context.cores.verdeCheio,
        MarcaPergunta.errada => Cor.perigo,
        MarcaPergunta.actual => Cor.laranja,
        MarcaPergunta.porFazer => context.cores.linha,
      };

  @override
  Widget build(BuildContext context) {
    final certas = marcas.where((m) => m == MarcaPergunta.certa).length;
    return SizedBox(
      height: _altura,
      child: Row(
        children: [
          BotaoIcone(icone: Icones.fechar, rotulo: 'Parar', onTap: onSair),
          const SizedBox(width: _entreMarcas),
          Expanded(
            child: Semantics(
              label:
                  'Pergunta $numero de ${marcas.length}, '
                  '$certas ${certas == 1 ? 'certa' : 'certas'}',
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    for (final (i, marca) in marcas.indexed) ...[
                      if (i > 0) const SizedBox(width: _entreMarcas),
                      Expanded(
                        child: Container(
                          height: _marca,
                          decoration: BoxDecoration(
                            color: _cor(context, marca),
                            borderRadius: BorderRadius.circular(_marca / 2),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ExcludeSemantics(
            child: Text(
              '$numero de ${marcas.length}',
              style: _contador(context),
            ),
          ),
        ],
      ),
    );
  }
}
