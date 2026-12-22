import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/settings/repositorio_definicoes.dart';
import '../../core/widgets/componentes.dart';

/// E26 · Notificações: quatro interruptores e a promessa de mandar poucas.
class EcraNotificacoes extends ConsumerWidget {
  const EcraNotificacoes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(definicoesProvider);
    final update = ref.read(definicoesProvider.notifier).update;
    return EcraFormulario(
      title: 'Notificações',
      onBack: () => context.popOrGo(Rotas.definicoes),
      children: [
        const SizedBox(height: 6),
        LinhaInterruptor(
          title: 'É a tua vez',
          subtitle: 'Quando o adversário joga a ronda dele',
          value: settings.notifyTurn,
          onChanged: (on) => update((s) => s.copyWith(notifyTurn: on)),
        ),
        LinhaInterruptor(
          title: 'Desafios novos',
          subtitle: 'Quando um amigo te desafia',
          value: settings.notifyChallenges,
          onChanged: (on) => update((s) => s.copyWith(notifyChallenges: on)),
        ),
        LinhaInterruptor(
          title: 'Fim da liga',
          subtitle: 'Um dia antes de fechar',
          value: settings.notifyLeagueEnd,
          onChanged: (on) => update((s) => s.copyWith(notifyLeagueEnd: on)),
        ),
        LinhaInterruptor(
          title: 'Pergunta do dia',
          subtitle: 'Todos os dias às 18:00',
          value: settings.notifyDailyQuestion,
          onChanged: (on) => update((s) => s.copyWith(notifyDailyQuestion: on)),
        ),
        const SizedBox(height: 18),
        Text(
          'Mandamos poucas. Nunca depois das 21:00.',
          style: Tipografia.body.copyWith(
            fontSize: 14,
            height: 1.45,
            color: Cores.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
