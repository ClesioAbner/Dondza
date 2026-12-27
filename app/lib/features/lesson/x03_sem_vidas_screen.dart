import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/dondo.dart';
import '../../core/movimento.dart';
import '../../core/widgets/componentes.dart';
import 'fluxo_licao.dart';
import 'widgets/estado_vidas.dart';

/// X03 · Sem vidas: o Dondo a dormir e as três formas de recuperar.
class EcraSemVidas extends ConsumerWidget {
  const EcraSemVidas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void close() => context.popOrGo(Rotas.trilha);

    return Ecra(
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _DondoDorme(),
                const SizedBox(height: 6),
                const _Topo(),
                const SizedBox(height: 16),
                const EstadoVidas(),
                const SizedBox(height: 44),
                BlocoAcao(
                  icon: Icones.book,
                  title: 'Praticar e ganhar 1 vida',
                  subtitle: 'Revê 5 perguntas que já erraste',
                  highlighted: true,
                  onTap: () => FluxoLicao(context, ref).start(practice: true),
                ),
                const SizedBox(height: 10),
                BlocoAcao(
                  icon: Icones.clock,
                  title: 'Esperar',
                  subtitle: 'Uma vida nova a cada 30 minutos',
                  onTap: close,
                ),
                const SizedBox(height: 10),
                BlocoAcao(
                  icon: Icones.users,
                  title: 'Pedir a um amigo',
                  subtitle: 'O Beto pode oferecer-te uma vida',
                  onTap: () => context.push<void>(Rotas.criarSala).ignore(),
                ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            top: 8,
            child: BotaoIcone(
              icon: Icones.close,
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
class _Topo extends StatelessWidget {
  const _Topo();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        Text(
          'Ficaste sem vidas',
          style: Tipografia.headline.copyWith(height: 1.2),
        ),
        Text(
          'Erros custam uma vida. Recupera para continuar a trilha.',
          textAlign: TextAlign.center,
          style: Tipografia.body.copyWith(color: Cores.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Dondo (sono, 150 dp) a respirar, com dois «z» a subir.
class _DondoDorme extends StatelessWidget {
  const _DondoDorme();

  @override
  Widget build(BuildContext context) {
    final z = Tipografia.question.copyWith(
      fontWeight: FontWeight.w700,
      color: Cores.onSurfaceVariant,
    );
    return Center(
      child: SizedBox.square(
        dimension: Tamanhos.mascotHero,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Dondo(
              PoseDondo.sono,
              size: Tamanhos.mascotHero,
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
