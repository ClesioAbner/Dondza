import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/rotas.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/relogio.dart';
import '../../core/widgets/componentes.dart';
import 'widgets/com_resumo.dart';
import 'widgets/identidade_perfil.dart';
import 'widgets/numeros_perfil.dart';

/// E21 · Perfil (raiz da aba): quem é, o nível, os números e as ligações
/// para medalhas (E22), estatísticas (E23), amigos (K07) e conta (E27).
class EcraPerfil extends ConsumerWidget {
  const EcraPerfil({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressoProvider);
    final now = ref.watch(relogioProvider)();
    return ComResumo(
      builder: (context, profile, data) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            // 24 dp no HTML, que começa 8 dp acima da barra de estado.
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Titulo(),
                const SizedBox(height: 16),
                IdentidadePerfil(
                  profile: profile,
                  league: data.league,
                  onEdit: () => context.push(Rotas.editarPerfil),
                ),
                const SizedBox(height: 14),
                NivelPerfil(xp: progress.xp),
                const SizedBox(height: 14),
                NumerosPerfil(
                  streak: progress.streak.current(now),
                  wins: data.wins,
                  accuracy: data.accuracy,
                ),
                const SizedBox(height: 4),
                LinhaLista(
                  leading: const CaixaIcone(icon: Icones.award),
                  title: 'Medalhas',
                  subtitle: '${data.medalsEarned} de ${data.medalTotal}',
                  onTap: () => context.push(Rotas.medalhas),
                ),
                LinhaLista(
                  leading: const CaixaIcone(icon: Icones.clock),
                  title: 'Estatísticas',
                  subtitle: 'O que acertas em cada categoria',
                  onTap: () => context.push(Rotas.estatisticas),
                ),
                LinhaLista(
                  leading: const CaixaIcone(icon: Icones.users),
                  title: 'Amigos',
                  subtitle: '${data.friends} amigos, código ${data.friendCode}',
                  // K07 chega com os Desafios.
                  onTap: () => showComingSoon(context),
                ),
                LinhaLista(
                  leading: const CaixaIcone(icon: Icones.shield),
                  title: 'Conta e segurança',
                  subtitle: 'Google, número, sessões',
                  onTap: () => context.push(Rotas.contaSeguranca),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// «Perfil» 32/600 e o botão redondo das definições (E24).
class _Titulo extends StatelessWidget {
  const _Titulo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Tamanhos.touchMin,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                'Perfil',
                style: Tipografia.headline.copyWith(
                  fontSize: 32,
                  height: 1,
                  letterSpacing: -0.64,
                ),
              ),
            ),
          ),
          Tocavel(
            onTap: () => context.push(Rotas.definicoes),
            semanticLabel: 'Definições',
            child: Container(
              width: Tamanhos.touchMin,
              height: Tamanhos.touchMin,
              decoration: BoxDecoration(
                color: Cores.surface,
                shape: BoxShape.circle,
                border: Border.all(color: Cores.divider, width: 1.5),
              ),
              alignment: Alignment.center,
              child: const Icone(
                Icones.sliders,
                size: 22,
                color: Cores.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
