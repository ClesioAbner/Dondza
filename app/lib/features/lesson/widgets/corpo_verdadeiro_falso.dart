import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/movimento.dart';
import '../../../core/widgets/componentes.dart';
import '../domain/sessao_licao.dart';
import 'estado_resposta_de.dart';

/// Os dois cartões Verdadeiro / Falso do B14.
class CorpoVerdadeiroFalso extends StatelessWidget {
  const CorpoVerdadeiroFalso({
    super.key,
    required this.session,
    required this.onSelect,
  });

  final SessaoLicao session;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final labels = session.question.options;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        spacing: 12,
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: _CartaoVF(
                label: labels[i],
                icon: i == 0 ? Icones.check : Icones.close,
                state: answerStateOf(session, i),
                animate: session.selected == i,
                onTap: session.answered ? null : () => onSelect(i),
              ),
            ),
        ],
      ),
    );
  }
}

/// Cartão de 150 dp: círculo de 52 dp com o ícone e o texto 18/500.
class _CartaoVF extends StatelessWidget {
  const _CartaoVF({
    required this.label,
    required this.icon,
    required this.state,
    required this.animate,
    required this.onTap,
  });

  final String label;
  final Icones icon;
  final EstadoResposta state;
  final bool animate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (background, border, circle) = switch (state) {
      EstadoResposta.idle => (
        Cores.surface,
        Cores.outlineVariant,
        Cores.surfaceContainerLow,
      ),
      EstadoResposta.selected => (
        Cores.secondaryContainer,
        Cores.primary,
        Cores.primary,
      ),
      EstadoResposta.correct => (
        Cores.successContainer,
        Cores.primary,
        Cores.primary,
      ),
      EstadoResposta.wrong => (Cores.errorContainer, Cores.error, Cores.error),
    };
    final idle = state == EstadoResposta.idle;

    Widget card = Caixa3D(
      height: 150,
      radius: Raios.xl,
      color: background,
      borderColor: border,
      baseColor: idle ? border : border.withValues(alpha: 0.33),
      depth: 5,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: circle, shape: BoxShape.circle),
            child: Icone(
              icon,
              size: 26,
              strokeWidth: 2.6,
              color: idle ? Cores.primaryDark : Cores.onPrimary,
            ),
          ),
          Text(label, style: Tipografia.question.copyWith(height: 1.2)),
        ],
      ),
    );
    if (animate && state == EstadoResposta.wrong) {
      card = card.dzAnimate(context).dzShake();
    }

    return Tocavel(
      onTap: onTap,
      selected: state == EstadoResposta.selected,
      semanticLabel: switch (state) {
        EstadoResposta.correct => '$label, certo',
        EstadoResposta.wrong => '$label, errado',
        EstadoResposta.selected => '$label, escolhido',
        EstadoResposta.idle => label,
      },
      child: card,
    );
  }
}
