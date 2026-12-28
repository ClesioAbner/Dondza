import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/widgets/componentes.dart';
import 'data/repositorio_liga.dart';
import 'domain/classificacao.dart';
import 'widgets/cartao_liga.dart';
import 'widgets/linha_ranking.dart';

/// Classificação escolhida no R01 (começa na liga).
final ambitoProvider = NotifierProvider<_ControladorAmbito, Ambito>(
  _ControladorAmbito.new,
);

class _ControladorAmbito extends Notifier<Ambito> {
  @override
  Ambito build() => Ambito.liga;

  void choose(Ambito scope) => state = scope;
}

/// R01 · Ranking (aberto do Perfil, com a seta para voltar): a liga da
/// semana, ou a classificação da turma ou da escola. O botão de cima abre
/// o pódio da turma (C15).
class EcraRanking extends ConsumerWidget {
  const EcraRanking({super.key});

  /// A seta (alvo de 44, ícone de 26) fica com o ícone na margem de 20.
  static const _recuoSeta = 10.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(ambitoProvider);
    final league = ref.watch(ligaProvider).value;
    final places = ref.watch(classificacaoProvider(scope));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          // 24 dp no HTML, que começa 8 dp acima da barra de estado.
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  // A seta encosta à margem, como nos outros ecrãs.
                  Transform.translate(
                    offset: const Offset(-_recuoSeta, 0),
                    child: BotaoIcone(
                      icon: Icones.back,
                      iconSize: 26,
                      semanticLabel: 'Voltar',
                      onPressed: () => context.popOrGo(Rotas.perfil),
                    ),
                  ),
                  Expanded(
                    child: TituloAba(
                      title: 'Liga',
                      icon: Icones.users,
                      semanticLabel: 'Ranking da turma',
                      onPressed: () => context.push(Rotas.turma),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Segmentos<Ambito>(
                options: {for (final s in Ambito.values) s: s.label},
                selected: scope,
                onChanged: ref.read(ambitoProvider.notifier).choose,
              ),
              if (league == null || places == null)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: ListaEsqueleto(header: true),
                )
              else ...[
                if (scope == Ambito.liga) ...[
                  const SizedBox(height: 16),
                  CartaoLiga(league: league),
                ],
                const SizedBox(height: 10),
                ..._rows(league, places, scope),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// As linhas da classificação. Na liga, os primeiros sobem: têm a seta e
  /// a linha «SOBEM PARA…» fica a seguir ao último deles.
  List<Widget> _rows(Liga league, List<Lugar> places, Ambito scope) {
    final promotion = scope == Ambito.liga ? league.promoted : 0;
    return [
      for (final (i, place) in places.indexed) ...[
        LinhaRanking(
          position: i + 1,
          place: place,
          label: switch (scope) {
            Ambito.escola when place.me => '${place.name} (a tua turma)',
            _ => place.label,
          },
          rising: i < promotion,
          showPhoto: scope != Ambito.escola,
        ),
        if (i + 1 == promotion && i + 1 < places.length)
          LinhaSubida(nextLeague: league.nextLeague),
      ],
    ];
  }
}
