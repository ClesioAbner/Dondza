import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/numeros.dart';
import '../../core/widgets/componentes.dart';
import 'data/repositorio_liga.dart';
import 'domain/classificacao.dart';
import 'widgets/podio_turma.dart';

/// C15 · Ranking da turma: o pódio da semana e, por baixo, os outros.
class EcraTurma extends ConsumerWidget {
  const EcraTurma({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final league = ref.watch(ligaProvider).value;
    final places = ref.watch(classificacaoProvider(Ambito.turma));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TopoFormulario(onBack: () => context.popOrGo(Rotas.liga)),
            if (league == null || places == null)
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: ListaEsqueleto(rows: 7),
              )
            else
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Titulo(className: league.className),
                      // O pódio começa a 210 dp no HTML (202 aqui).
                      const SizedBox(height: 88),
                      PodioTurma(top3: places.take(3).toList()),
                      const SizedBox(height: 6),
                      for (final (i, place) in places.indexed.skip(3))
                        _Linha(position: i + 1, place: place),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// «10.ª B, ESTA SEMANA» e «A turma está a subir».
class _Titulo extends StatelessWidget {
  const _Titulo({required this.className});

  final String className;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        TituloSeccao(
          '$className\u2002\u2002ESTA SEMANA',
          top: 0,
          color: Cores.primaryDark,
        ),
        Semantics(
          header: true,
          child: Text(
            'A turma está a subir',
            style: Tipografia.headline.copyWith(height: 1.05),
          ),
        ),
      ],
    );
  }
}

/// Linha de 64 dp: lugar, nome e pontos.
class _Linha extends StatelessWidget {
  const _Linha({required this.position, required this.place});

  final int position;
  final Lugar place;

  @override
  Widget build(BuildContext context) {
    final text = Tipografia.bodyLarge.copyWith(height: 1.25);
    final points = Numeros.milhares(place.points);
    return Semantics(
      label: '$position.º lugar, ${place.label}, $points pontos',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64 + 1),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Cores.divider)),
        ),
        child: Row(
          spacing: 14,
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$position',
                style: text.copyWith(color: Cores.onSurfaceVariant),
              ),
            ),
            Expanded(
              child: Text(place.label, style: text.copyWith(fontSize: 17)),
            ),
            Text(points, style: text),
          ],
        ),
      ),
    );
  }
}
