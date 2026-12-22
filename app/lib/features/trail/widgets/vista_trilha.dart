import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/account/controlador_conta.dart';
import '../../../core/nivel_trilha.dart';
import '../../../core/progress/controlador_progresso.dart';
import '../../../core/progress/posicao_trilha.dart';
import '../../../core/widgets/componentes.dart';
import '../../lesson/fluxo_licao.dart';
import '../data/repositorio_trilha.dart';
import '../domain/janela_trilha.dart';
import '../domain/unidade_trilha.dart';
import '../geometria_trilha.dart';
import 'aviso_perfil_criado.dart';
import 'cartao_unidade.dart';
import 'faixa_bonus_xp.dart';
import 'faixa_convidado.dart';
import 'mapa_trilha.dart';
import 'proximo_nivel.dart';
import 'topo_trilha.dart';

/// A trilha de um nível (T02, T01 ou T03): topo, níveis, cartão da
/// unidade, mapa e, no fim, o próximo nível ou a faixa 2× XP.
///
/// As posições vêm dos HTML ([GeometriaTrilha]); o mapa fica centrado se o
/// ecrã for mais largo do que 390 dp e faz scroll se for mais baixo.
class VistaTrilha extends ConsumerWidget {
  const VistaTrilha({super.key, required this.level, this.withProfile = false});

  final NivelTrilha level;

  /// Iniciante com perfil (T04): sem a faixa do convidado e com o cartão
  /// da unidade mais acima.
  final bool withProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(unidadesTrilhaProvider).value?[level];
    final position = ref.watch(progressoProvider.select((p) => p.trail));
    final justCreated = ref.watch(contaProvider.select((a) => a.justCreated));
    if (unit == null) return const _TrilhaEsqueleto();

    final step = _stepIn(unit, position);
    final geometry = GeometriaTrilha.of(level);
    final unitTop = withProfile
        ? GeometriaTrilha.unitTopWithProfile
        : geometry.unitTop;
    double y(double html) => html - GeometriaTrilha.htmlTop;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: SizedBox(
            height: y(geometry.footerTop) + 96,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Center(
                    child: SizedBox(
                      width: GeometriaTrilha.width,
                      child: MapaTrilha(
                        level: level,
                        slots: trailWindow(unit, step),
                        onStart: () {
                          // O aviso «Perfil criado…» do T04 já cumpriu.
                          ref.read(contaProvider.notifier).dismissCreated();
                          FluxoLicao(context, ref).start();
                        },
                      ),
                    ),
                  ),
                ),
                _Faixa(top: y(16), child: const TopoTrilha()),
                _Faixa(
                  top: y(68),
                  child: PassosNivel(current: level),
                ),
                if (level == NivelTrilha.iniciante && !withProfile)
                  _Faixa(top: y(116), child: const FaixaConvidado()),
                _Faixa(
                  top: y(unitTop),
                  child: CartaoUnidade(
                    unit: unit,
                    progress: step / unit.lessons,
                  ),
                ),
                if (withProfile && justCreated)
                  _Faixa(
                    top: y(GeometriaTrilha.profileSavedTop),
                    child: AvisoPerfilCriado(
                      xp: ref.read(progressoProvider).xp,
                    ),
                  ),
                _Faixa(
                  top: y(geometry.footerTop),
                  child: _Rodape(unit: unit, step: step),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Passo a mostrar neste nível: o atual, ou tudo feito / nada feito se a
  /// trilha estiver noutro nível.
  int _stepIn(UnidadeTrilha unit, PosicaoTrilha position) {
    if (position.level == level) return position.step;
    return position.level.number > level.number ? unit.steps : 0;
  }
}

/// Faixa de largura total com 16 dp de margem dos lados.
class _Faixa extends StatelessWidget {
  const _Faixa({required this.top, required this.child});

  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(left: 16, right: 16, top: top, child: child);
  }
}

/// No fim da trilha: o nível seguinte (Iniciante, Médio) ou a faixa 2× XP
/// (Difícil).
class _Rodape extends StatelessWidget {
  const _Rodape({required this.unit, required this.step});

  final UnidadeTrilha unit;
  final int step;

  @override
  Widget build(BuildContext context) {
    final next = unit.level.next;
    if (next == null) return const FaixaBonusXp();
    return ProximoNivel(
      next: next,
      remaining: unit.steps - step,
      onTap: () => showComingSoon(context),
    );
  }
}

/// A trilha enquanto a unidade carrega: o topo, o cartão da unidade e os
/// nós em zigue-zague.
class _TrilhaEsqueleto extends StatelessWidget {
  const _TrilhaEsqueleto();

  /// Desvio de cada nó em relação ao centro.
  static const _offsets = [0.0, -0.35, -0.5, -0.2, 0.25];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Esqueleto(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  spacing: 10,
                  children: [
                    BlocoEsqueleto(width: 120, height: 36, radius: Raios.pill),
                    Spacer(),
                    BlocoEsqueleto(width: 64, height: 36, radius: Raios.pill),
                    BlocoEsqueleto(width: 64, height: 36, radius: Raios.pill),
                  ],
                ),
                const SizedBox(height: Espacos.l),
                const BlocoEsqueleto(height: 96, radius: Raios.xl),
                const SizedBox(height: Espacos.xxl),
                for (final x in _offsets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Espacos.xl),
                    child: Align(
                      alignment: Alignment(x, 0),
                      child: const BlocoEsqueleto.circle(size: 66),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
