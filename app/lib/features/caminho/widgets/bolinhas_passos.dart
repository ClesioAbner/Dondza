import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/caminho.dart';

/// Os passos 1 a 5 do nível no resultado: feitos a verde com o visto, o
/// actual com o anel laranja, os fechados a cinzento. Não se tocam.
class BolinhasPassos extends StatelessWidget {
  const BolinhasPassos({super.key, required this.estados});

  /// Um estado por passo, do 1 ao 5.
  final List<EstadoNo> estados;

  static const _lado = 38.0;
  static const _folga = 6.0;

  static const _numero = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: 1,
  );

  String get _rotulo {
    final feitos = estados.where((e) => e == EstadoNo.feito).length;
    final actual = estados.indexOf(EstadoNo.atual);
    return [
      '$feitos de ${estados.length} passos feitos',
      if (actual >= 0) 'estás no passo ${actual + 1}',
    ].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _rotulo,
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (final (i, estado) in estados.indexed) ...[
              if (i > 0)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _folga),
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: estados[i - 1] == EstadoNo.feito
                            ? context.cores.verdeCheio
                            : context.cores.linha,
                        borderRadius: BorderRadius.circular(1.5),
                      ),
                    ),
                  ),
                ),
              _Bolinha(numero: i + 1, estado: estado),
            ],
          ],
        ),
      ),
    );
  }
}

class _Bolinha extends StatelessWidget {
  const _Bolinha({required this.numero, required this.estado});

  final int numero;
  final EstadoNo estado;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: BolinhasPassos._lado,
      height: BolinhasPassos._lado,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (estado) {
          EstadoNo.feito => context.cores.verdeCheio,
          EstadoNo.atual => context.cores.cartao,
          EstadoNo.bloqueado => context.cores.contornoBloco,
        },
        border: estado == EstadoNo.atual
            ? Border.all(color: Cor.laranja, width: 3)
            : null,
      ),
      child: switch (estado) {
        EstadoNo.feito => const Icone(
          Icones.certo,
          cor: CorExtra.branco,
          tamanho: 18,
        ),
        EstadoNo.atual => Text(
          '$numero',
          style: BolinhasPassos._numero.copyWith(color: context.cores.texto),
        ),
        EstadoNo.bloqueado => Text(
          '$numero',
          style: BolinhasPassos._numero.copyWith(
            color: context.cores.textoSecundario,
          ),
        ),
      },
    );
  }
}
