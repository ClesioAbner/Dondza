import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/numeros.dart';
import '../../core/widgets/componentes.dart';
import '../lesson/fluxo_licao.dart';
import 'controlador_desafios.dart';
import 'domain/desafios.dart';
import 'widgets/avatar_pessoa.dart';

/// K06 · Batalha de turmas: os pontos das duas turmas esta semana e quem
/// mais ajudou. Jogar uma lição soma pontos à turma.
class EcraTurmas extends ConsumerWidget {
  const EcraTurmas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(desafiosProvider).value;
    return Ecra(
      action: Botao(
        label: 'Jogar pela turma',
        onPressed: FluxoLicao(context, ref).start,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TopoFormulario(onBack: () => context.popOrGo(Rotas.desafios)),
          if (data == null)
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: ListaEsqueleto(header: true),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: _Conteudo(battle: data.classBattle, data: data),
            ),
        ],
      ),
    );
  }
}

class _Conteudo extends ConsumerWidget {
  const _Conteudo({required this.battle, required this.data});

  final BatalhaTurmas battle;
  final Desafios data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final helpers = [...battle.helpers]
      ..sort((a, b) => b.points.compareTo(a.points));
    final myPlace = helpers.indexWhere((h) => h.me);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloSeccao('BATALHA DE TURMAS ${battle.ends}', top: 0),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            '${battle.mine} contra ${battle.theirs}',
            style: Tipografia.headline.copyWith(height: 1.05),
          ),
        ),
        const SizedBox(height: 18),
        _Placar(
          battle: battle,
          myPoints: myPlace < 0 ? null : helpers[myPlace].points,
          myPlace: myPlace + 1,
        ),
        const TituloSeccao('QUEM MAIS AJUDOU', top: 22),
        const SizedBox(height: 4),
        for (final (i, helper) in helpers.indexed)
          _Linha(
            place: i + 1,
            avatar: helper.me
                ? const AvatarEu(size: 40)
                : AvatarPessoa(data.person(helper.personId), size: 40),
            name: helper.me
                ? '${nomeEu(ref)} (tu)'
                : data.person(helper.personId).name,
            games: helper.games,
            points: helper.points,
          ),
      ],
    );
  }
}

/// Cartão com os pontos das duas turmas, a barra e a tua parte.
class _Placar extends StatelessWidget {
  const _Placar({
    required this.battle,
    required this.myPoints,
    required this.myPlace,
  });

  final BatalhaTurmas battle;
  final int? myPoints;
  final int myPlace;

  @override
  Widget build(BuildContext context) {
    final muted = Tipografia.body.copyWith(
      fontSize: 14,
      height: 1.2,
      color: Cores.onSurfaceVariant,
    );
    final points = Tipografia.headline.copyWith(
      fontSize: 30,
      height: 1,
      letterSpacing: -0.6,
    );
    Widget side(String name, int value, {bool mine = false}) => Expanded(
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        spacing: 2,
        children: [
          Text(name, style: muted),
          Text(
            Numeros.milhares(value),
            style: mine ? points.copyWith(color: Cores.primary) : points,
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Cores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Raios.xxl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label:
                '${battle.mine}, ${battle.myPoints} pontos; '
                '${battle.theirs}, ${battle.theirPoints} pontos',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                side('${battle.mine}, a tua', battle.myPoints, mine: true),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'VS',
                    style: Tipografia.bodySmall.copyWith(
                      height: 1.2,
                      color: Cores.onSurfaceVariant,
                    ),
                  ),
                ),
                side(battle.theirs, battle.theirPoints),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ExcludeSemantics(
            child: SizedBox(
              height: 10,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: [
                  _Barra(flex: battle.myPoints, color: Cores.primary),
                  _Barra(flex: battle.theirPoints, color: Cores.outlineVariant),
                ],
              ),
            ),
          ),
          if (myPoints case final myPoints?) ...[
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                text: 'A tua parte: ',
                children: [
                  TextSpan(
                    text: '$myPoints pontos',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Cores.onSurface,
                    ),
                  ),
                  TextSpan(text: ', és a $myPlaceª que mais ajudou.'),
                ],
              ),
              style: Tipografia.bodySmall.copyWith(
                height: 1.3,
                color: Cores.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Barra extends StatelessWidget {
  const _Barra({required this.flex, required this.color});

  final int flex;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}

/// Linha de 64 dp: lugar, foto, nome, partidas e pontos.
class _Linha extends StatelessWidget {
  const _Linha({
    required this.place,
    required this.avatar,
    required this.name,
    required this.games,
    required this.points,
  });

  final int place;
  final Widget avatar;
  final String name;
  final int games;
  final int points;

  @override
  Widget build(BuildContext context) {
    final detail = games == 1
        ? '1 partida esta semana'
        : '$games partidas esta semana';
    return Semantics(
      label: '$place.º, $name, $detail, $points pontos',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64 + 1),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Cores.divider)),
        ),
        child: Row(
          spacing: 14,
          children: [
            Row(
              spacing: 12,
              children: [
                SizedBox(
                  width: 16,
                  child: Text(
                    '$place',
                    style: Tipografia.body.copyWith(
                      fontSize: 14,
                      height: 1.2,
                      color: Cores.onSurfaceVariant,
                    ),
                  ),
                ),
                avatar,
              ],
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    name,
                    style: Tipografia.bodyLarge.copyWith(
                      fontSize: 17,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    detail,
                    style: Tipografia.bodySmall.copyWith(
                      height: 1.2,
                      color: Cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$points',
              style: Tipografia.body.copyWith(
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
