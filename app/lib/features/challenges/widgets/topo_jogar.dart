import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../app/rotas.dart';
import '../../../core/progress/controlador_progresso.dart';
import '../../../core/progress/nivel_xp.dart';
import '../../../core/relogio.dart';
import '../../../core/widgets/componentes.dart';
import 'avatar_pessoa.dart';

/// Topo do J01: a foto (abre o perfil), «Olá, Ana» com o nível, a
/// sequência e o sino das notificações (H39) com a bolinha das novas.
class TopoJogar extends ConsumerWidget {
  const TopoJogar({super.key, required this.unread});

  /// Notificações por ler.
  final int unread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressoProvider);
    final now = ref.watch(relogioProvider)();
    final level = NivelXp.of(progress.xp);
    final small = Tipografia.bodySmall.copyWith(
      fontSize: 12,
      height: 1.2,
      color: Cores.onSurfaceVariant,
    );
    return SizedBox(
      height: Tamanhos.touchMin,
      child: Row(
        children: [
          Tocavel(
            onTap: () => context.go(Rotas.perfil),
            semanticLabel: 'Perfil',
            child: const AvatarEu(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                Text(
                  'Olá, ${nomeEu(ref)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Tipografia.question.copyWith(height: 1.2),
                ),
                Row(
                  spacing: 8,
                  children: [
                    Text(
                      'Nível ${level.level}',
                      style: small.copyWith(
                        fontWeight: FontWeight.w500,
                        color: Cores.primary,
                      ),
                    ),
                    SizedBox(
                      width: 64,
                      child: BarraProgresso(value: level.fraction, height: 6),
                    ),
                    Flexible(
                      child: Text(
                        '${level.xpInLevel}/${NivelXp.porNivel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: small,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _Sequencia(days: progress.streak.current(now)),
          const SizedBox(width: 10),
          _Sino(unread: unread),
        ],
      ),
    );
  }
}

/// Pílula laranja de 40 dp com a chama e os dias seguidos.
class _Sequencia extends StatelessWidget {
  const _Sequencia({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: days == 1 ? '1 dia seguido' : '$days dias seguidos',
      excludeSemantics: true,
      child: Container(
        height: 40,
        padding: const EdgeInsets.fromLTRB(8, 0, 12, 0),
        decoration: BoxDecoration(
          color: Cores.accentContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Cores.accentContainerHigh),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            const Icone(Icones.flame, size: 20, color: Cores.accent),
            Text(
              '$days',
              style: Tipografia.button.copyWith(
                fontSize: 14,
                height: 1.2,
                letterSpacing: 0,
                color: Cores.onAccentContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sino de 40 dp (alvo de 44) com a bolinha laranja se houver novas.
class _Sino extends StatelessWidget {
  const _Sino({required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    final label = switch (unread) {
      0 => 'Notificações',
      1 => 'Notificações, 1 nova',
      _ => 'Notificações, $unread novas',
    };
    return Tocavel(
      onTap: () => context.push(Rotas.avisos),
      semanticLabel: label,
      child: SizedBox.square(
        dimension: Tamanhos.touchMin,
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Cores.outlineVariant),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icone(
                  Icones.bell,
                  size: 20,
                  color: Cores.onSurface,
                  strokeWidth: 1.8,
                ),
                if (unread > 0)
                  Positioned(
                    right: 8,
                    top: 7,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Cores.accent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Cores.surface, spreadRadius: 2),
                        ],
                      ),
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
