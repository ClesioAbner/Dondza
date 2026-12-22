import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/widgets/componentes.dart';
import 'controlador_desafios.dart';
import 'domain/desafios.dart';

/// H39 · Notificações: as batalhas, desafios e a liga, por dia.
class EcraAvisos extends ConsumerWidget {
  const EcraAvisos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(desafiosProvider).value?.notices ?? const [];
    final days = <String>[];
    for (final notice in notices) {
      if (!days.contains(notice.day)) days.add(notice.day);
    }
    return Ecra(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TopoFormulario(
            onBack: () => context.popOrGo(Rotas.desafios),
            // O ícone fica a 10 dp da borda, como a seta do outro lado.
            trailing: Transform.translate(
              offset: const Offset(14, 0),
              child: BotaoIcone(
                icon: Icones.sliders,
                iconSize: 22,
                semanticLabel: 'Definições de notificações',
                onPressed: () => context.push(Rotas.notificacoes),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 2, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Notificações',
                    style: Tipografia.headline.copyWith(height: 1.05),
                  ),
                ),
                for (final (i, day) in days.indexed) ...[
                  TituloSeccao(day, top: i == 0 ? 14 : 18),
                  for (final notice in notices.where((n) => n.day == day)) ...[
                    const SizedBox(height: 8),
                    _CartaoAviso(notice: notice),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Uma notificação: ícone num círculo, título, hora e texto. As por ler
/// têm fundo verde-claro (e o leitor de ecrã diz «nova»).
class _CartaoAviso extends StatelessWidget {
  const _CartaoAviso({required this.notice});

  final Aviso notice;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notice.unread ? Cores.surfaceContainerLow : Cores.surface,
        borderRadius: BorderRadius.circular(Raios.l),
        border: Border.all(color: Cores.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: notice.accent
                  ? Cores.accentContainer
                  : Cores.secondaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icone(
              Icones.values.byName(notice.icon),
              size: 22,
              color: notice.accent ? Cores.accentDark : Cores.primaryDark,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Text(
                        notice.title,
                        style: Tipografia.body.copyWith(
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ),
                    Text(
                      notice.time,
                      style: Tipografia.bodySmall.copyWith(
                        fontSize: 12,
                        height: 1.5,
                        color: Cores.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Text(
                  notice.body,
                  style: Tipografia.bodySmall.copyWith(
                    height: 1.4,
                    color: Cores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final label = [
      if (notice.unread) 'Nova',
      notice.title,
      notice.body,
      notice.time,
    ].join(', ');
    final target = notice.battleId != null
        ? Rotas.batalhas
        : (notice.league ? Rotas.liga : null);
    if (target == null) {
      return Semantics(label: label, excludeSemantics: true, child: card);
    }
    return Tocavel(
      onTap: () => context.go(target),
      semanticLabel: label,
      child: card,
    );
  }
}
