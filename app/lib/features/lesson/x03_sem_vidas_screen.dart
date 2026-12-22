import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/pages.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/dondo.dart';
import '../../core/motion.dart';
import '../../core/widgets/widgets.dart';
import 'lesson_flow.dart';
import 'widgets/lives_status.dart';

/// X03 · Sem vidas: o Dondo a dormir e as três formas de recuperar.
class SemVidasScreen extends ConsumerWidget {
  const SemVidasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void close() => context.popOrGo(AppRoutes.trilha);

    return DzScreen(
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SleepingDondo(),
                const SizedBox(height: 6),
                const _Header(),
                const SizedBox(height: 16),
                const LivesStatus(),
                const SizedBox(height: 44),
                DzActionTile(
                  icon: DzIcons.book,
                  title: 'Praticar e ganhar 1 vida',
                  subtitle: 'Revê 5 perguntas que já erraste',
                  highlighted: true,
                  onTap: () => LessonFlow(context, ref).start(practice: true),
                ),
                const SizedBox(height: 10),
                DzActionTile(
                  icon: DzIcons.clock,
                  title: 'Esperar',
                  subtitle: 'Uma vida nova a cada 30 minutos',
                  onTap: close,
                ),
                const SizedBox(height: 10),
                DzActionTile(
                  icon: DzIcons.users,
                  title: 'Pedir a um amigo',
                  subtitle: 'O Beto pode oferecer-te uma vida',
                  onTap: () => showComingSoon(context),
                ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            top: 8,
            child: DzIconButton(
              icon: DzIcons.close,
              semanticLabel: 'Fechar',
              onPressed: close,
            ),
          ),
        ],
      ),
    );
  }
}

/// Título e explicação centrados.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        Text('Ficaste sem vidas', style: DzText.headline.copyWith(height: 1.2)),
        Text(
          'Erros custam uma vida. Recupera para continuar a trilha.',
          textAlign: TextAlign.center,
          style: DzText.body.copyWith(color: DzColors.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Dondo (sono, 150 dp) a respirar, com dois «z» a subir.
class _SleepingDondo extends StatelessWidget {
  const _SleepingDondo();

  @override
  Widget build(BuildContext context) {
    final z = DzText.question.copyWith(
      fontWeight: FontWeight.w700,
      color: DzColors.onSurfaceVariant,
    );
    return Center(
      child: SizedBox.square(
        dimension: DzSizes.mascotHero,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Dondo(
              DondoPose.sono,
              size: DzSizes.mascotHero,
            ).dzAnimate(context, loop: true).dzBreathe(),
            Positioned(
              left: 130,
              top: 14,
              child: ExcludeSemantics(child: Text('z', style: z))
                  .dzAnimate(context, loop: true, rest: 0.3)
                  .dzSnore(),
            ),
            Positioned(
              left: 142,
              top: 2,
              child:
                  ExcludeSemantics(
                        child: Text('z', style: z.copyWith(fontSize: 14)),
                      )
                      .dzAnimate(context, loop: true, delay: 1200.ms, rest: 0.3)
                      .dzSnore(),
            ),
          ],
        ),
      ),
    );
  }
}
