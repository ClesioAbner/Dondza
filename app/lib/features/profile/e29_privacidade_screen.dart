import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/dondo.dart';
import '../../core/settings/definicoes.dart';
import '../../core/settings/repositorio_definicoes.dart';
import '../../core/widgets/componentes.dart';
import 'widgets/cartao_suave.dart';

/// E29 · Privacidade: quem pode desafiar, o que os outros vêem e a nota
/// do Dondo sobre a segurança nas batalhas.
class EcraPrivacidade extends ConsumerWidget {
  const EcraPrivacidade({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(definicoesProvider);
    final update = ref.read(definicoesProvider.notifier).update;
    return EcraFormulario(
      title: 'Privacidade',
      onBack: () => context.popOrGo(Rotas.definicoes),
      children: [
        const TituloSeccao('QUEM TE PODE DESAFIAR'),
        const SizedBox(height: 10),
        Segmentos<QuemDesafia>(
          options: {for (final q in QuemDesafia.values) q: q.label},
          selected: settings.whoCanChallenge,
          onChanged: (q) => update((s) => s.copyWith(whoCanChallenge: q)),
        ),
        const SizedBox(height: 6),
        LinhaInterruptor(
          title: 'Aparecer na liga',
          subtitle: 'Os outros vêem o teu nome e XP',
          value: settings.showInLeague,
          onChanged: (on) => update((s) => s.copyWith(showInLeague: on)),
        ),
        LinhaInterruptor(
          title: 'Perfil só para amigos',
          value: settings.friendsOnlyProfile,
          onChanged: (on) => update((s) => s.copyWith(friendsOnlyProfile: on)),
        ),
        LinhaInterruptor(
          title: 'Mostrar a classe no perfil',
          value: settings.showGrade,
          onChanged: (on) => update((s) => s.copyWith(showGrade: on)),
        ),
        const SizedBox(height: 18),
        CartaoSuave(
          radius: 18,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Row(
            spacing: 12,
            children: [
              const Dondo(PoseDondo.boa, size: 56),
              Expanded(
                child: Text(
                  'Na Dondza não há conversas livres. Nas batalhas só há '
                  'reacções prontas, para jogarmos em segurança.',
                  style: Tipografia.body.copyWith(fontSize: 14, height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
