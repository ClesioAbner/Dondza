import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/settings/repositorio_definicoes.dart';
import '../../core/widgets/componentes.dart';

/// E24 · Definições: conta (E28, E27, E29), jogo (E26, E25, som) e sobre.
class EcraDefinicoes extends ConsumerWidget {
  const EcraDefinicoes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(definicoesProvider);
    final update = ref.read(definicoesProvider.notifier).update;
    return EcraFormulario(
      title: 'Definições',
      onBack: () => context.popOrGo(Rotas.perfil),
      children: [
        const TituloSeccao('CONTA', top: 14),
        const _Ligacao(
          icon: Icones.user,
          title: 'Editar perfil',
          subtitle: 'Nome, foto, classe',
          route: Rotas.editarPerfil,
        ),
        const _Ligacao(
          icon: Icones.shield,
          title: 'Conta e segurança',
          subtitle: 'Formas de entrar e sessões',
          route: Rotas.contaSeguranca,
        ),
        const _Ligacao(
          icon: Icones.lock,
          title: 'Privacidade',
          subtitle: 'Quem te pode desafiar',
          route: Rotas.privacidade,
        ),
        const TituloSeccao('JOGO'),
        const _Ligacao(
          icon: Icones.bell,
          title: 'Notificações',
          subtitle: 'A tua vez, liga, lembrete',
          route: Rotas.notificacoes,
        ),
        _Ligacao(
          icon: Icones.download,
          title: 'Poupança de dados',
          subtitle: settings.dataSaver ? 'Ligada' : 'Desligada',
          route: Rotas.poupancaDados,
        ),
        LinhaLista(
          leading: const CaixaIcone(icon: Icones.checklist),
          title: 'Som e vibração',
          onTap: () => update((s) => s.copyWith(sound: !s.sound)),
          trailing: Interruptor(
            value: settings.sound,
            semanticLabel: 'Som e vibração',
            onChanged: (on) => update((s) => s.copyWith(sound: on)),
          ),
        ),
        const TituloSeccao('SOBRE'),
        LinhaLista(
          leading: const CaixaIcone(icon: Icones.document),
          title: 'Termos e privacidade',
          onTap: () => showComingSoon(context),
        ),
        const LinhaLista(
          leading: CaixaIcone(icon: Icones.device),
          title: 'Dondza 1.0.0',
          subtitle: 'Android, Google Play',
        ),
      ],
    );
  }
}

/// Linha que abre outro ecrã das definições.
class _Ligacao extends StatelessWidget {
  const _Ligacao({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final Icones icon;
  final String title;
  final String subtitle;
  final String route;

  @override
  Widget build(BuildContext context) {
    return LinhaLista(
      leading: CaixaIcone(icon: icon),
      title: title,
      subtitle: subtitle,
      onTap: () => context.push(route),
    );
  }
}
