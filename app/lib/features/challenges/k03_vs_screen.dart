import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/catalog/repositorio_temas.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/progress/nivel_xp.dart';
import '../../core/widgets/componentes.dart';
import '../profile/data/repositorio_perfil.dart';
import 'domain/partida.dart';
import 'fluxo_batalha.dart';
import 'widgets/avatar_pessoa.dart';
import 'widgets/com_partida.dart';

/// K03 · Frente a frente: tu e o adversário, em fundo verde, antes da
/// primeira pergunta.
class EcraVersus extends ConsumerWidget {
  const EcraVersus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = FluxoBatalha(context, ref);
    return ComPartida(
      builder: (match) => Ecra(
        background: Cores.primary,
        scrollable: false,
        action: Botao(
          label: 'Começar',
          variant: TipoBotao.onDark,
          onPressed: flow.begin,
        ),
        body: Stack(
          children: [
            Positioned(
              left: 10,
              top: 8,
              child: BotaoIcone(
                icon: Icones.close,
                semanticLabel: 'Sair',
                color: Cores.onPrimary,
                onPressed: flow.exit,
              ),
            ),
            // Posições do HTML, menos os 8 dp acima da barra de estado.
            const Positioned(left: 24, right: 24, top: 88, child: _Eu()),
            const Positioned(left: 24, right: 24, top: 320, child: _Vs()),
            Positioned(
              left: 24,
              right: 24,
              top: 420,
              child: _Jogador(
                avatar: AvatarPessoa(
                  match.opponent,
                  size: 104,
                  ring: Cores.surface,
                  ringWidth: 4,
                ),
                name: match.opponent.name,
                detail:
                    'Nível ${match.opponent.level}, '
                    '${match.opponent.accuracy}% certas',
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              top: 632,
              child: _Etiquetas(match: match),
            ),
          ],
        ),
      ),
    );
  }
}

/// A própria pessoa, com o nível e a percentagem de certas do perfil.
class _Eu extends ConsumerWidget {
  const _Eu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = NivelXp.of(ref.watch(progressoProvider).xp).level;
    final guest = ref.watch(contaProvider.select((a) => a.isGuest));
    final accuracy = ref.watch(resumoPerfilProvider).value?.accuracy;
    return _Jogador(
      avatar: const AvatarEu(size: 104, ring: Cores.surface, ringWidth: 4),
      name: nomeEu(ref),
      detail: [
        'Nível $level',
        if (!guest && accuracy != null) '$accuracy% certas',
      ].join(', '),
    );
  }
}

/// Foto de 104 dp com anel branco, nome 24/600 e o nível.
class _Jogador extends StatelessWidget {
  const _Jogador({
    required this.avatar,
    required this.name,
    required this.detail,
  });

  final Widget avatar;
  final String name;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        children: [
          avatar,
          const SizedBox(height: 12),
          Text(
            name,
            style: Tipografia.title.copyWith(
              fontSize: 24,
              letterSpacing: -0.24,
              color: Cores.onPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            style: Tipografia.body.copyWith(
              fontSize: 14,
              height: 1.2,
              color: Cores.secondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

/// Linhas brancas e o círculo laranja «VS».
class _Vs extends StatelessWidget {
  const _Vs();

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: Divider(height: 1, thickness: 1, color: Cores.onPrimaryLine),
    );
    return ExcludeSemantics(
      child: Row(
        spacing: 16,
        children: [
          line,
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Cores.accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Cores.onPrimaryRing, spreadRadius: 6),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              'VS',
              style: Tipografia.title.copyWith(
                fontSize: 26,
                letterSpacing: -0.26,
                color: Cores.onPrimary,
              ),
            ),
          ),
          line,
        ],
      ),
    );
  }
}

/// Tema, número de perguntas e tempo de cada uma.
class _Etiquetas extends ConsumerWidget {
  const _Etiquetas({required this.match});

  final Partida match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref
        .watch(catalogoTemasProvider)
        .value
        ?.byId(match.category)
        .name;
    Widget chip(String text) => EtiquetaPlana(
      text,
      background: Cores.onPrimaryChip,
      foreground: Cores.onPrimary,
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        if (category != null) chip(category),
        chip('${match.rounds} perguntas'),
        chip('${match.secondsPerRound} s cada'),
      ],
    );
  }
}
