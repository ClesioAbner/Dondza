import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';

/// Opção de resposta da batalha (K04): 60 dp, branca, borda
/// `outlineVariant`, letra num círculo de 32 dp e texto 17/500.
///
/// Uma opção tirada pelo 50:50 fica esbatida e não se pode escolher.
class OpcaoBatalha extends StatelessWidget {
  const OpcaoBatalha({
    super.key,
    required this.letter,
    required this.text,
    required this.onTap,
    this.removed = false,
  });

  final String letter;
  final String text;
  final VoidCallback onTap;
  final bool removed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: removed ? 0.35 : 1,
      child: Tocavel(
        onTap: removed ? null : onTap,
        semanticLabel: removed
            ? 'Opção $letter: $text, tirada'
            : 'Opção $letter: $text',
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Cores.surface,
            borderRadius: BorderRadius.circular(Raios.l),
            border: Border.all(color: Cores.outlineVariant),
          ),
          child: Row(
            spacing: 14,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Cores.surfaceContainerLow,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  letter,
                  style: Tipografia.bodyLarge.copyWith(
                    fontSize: 14,
                    height: 1.2,
                    color: Cores.primaryDark,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  text,
                  style: Tipografia.bodyLarge.copyWith(
                    fontSize: 17,
                    height: 1.2,
                    decoration: removed ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ajuda da batalha (K04): «50:50», «+10 s», «Saltar», com quantas restam
/// num círculo laranja no canto.
class BotaoAjuda extends StatelessWidget {
  const BotaoAjuda({
    super.key,
    required this.label,
    required this.detail,
    required this.count,
    required this.onTap,
  });

  final String label;
  final String detail;
  final int count;

  /// `null` quando não se pode usar (já usada nesta ronda).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && count > 0;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Tocavel(
        onTap: enabled ? onTap : null,
        semanticLabel: '$label: $detail, $count disponíveis',
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: double.infinity,
              height: 64,
              decoration: BoxDecoration(
                color: Cores.accentContainer,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Cores.accentContainerHigh),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 2,
                children: [
                  Text(
                    label,
                    style: Tipografia.bodyLarge.copyWith(
                      fontSize: 17,
                      height: 1.2,
                      color: Cores.onAccentContainer,
                    ),
                  ),
                  Text(
                    detail,
                    style: Tipografia.bodySmall.copyWith(
                      fontSize: 11,
                      height: 1.2,
                      color: Cores.onAccentContainer,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: -4,
              top: -6,
              child: Container(
                constraints: const BoxConstraints(minWidth: 22),
                height: 22,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: Cores.accent,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: const [
                    BoxShadow(color: Cores.surface, spreadRadius: 2),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  '$count',
                  style: Tipografia.bodyLarge.copyWith(
                    fontSize: 12,
                    height: 1.2,
                    color: Cores.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
