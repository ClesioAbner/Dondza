import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/imagens.dart';
import '../../../core/widgets/componentes.dart';

/// Atalho de 112 dp do J01 («Criar sala», «Entrar com código», «Turmas»):
/// uma imagem ou um ícone numa caixa branca, título e subtítulo.
class AtalhoJogar extends StatelessWidget {
  const AtalhoJogar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.image,
    this.icon,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? image;
  final Icones? icon;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      semanticLabel: '$title, $subtitle',
      child: Container(
        height: 112,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Cores.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Raios.xl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (image case final image?)
              Image.asset(image, width: 44, height: 44)
            else
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Cores.surface,
                  borderRadius: BorderRadius.circular(Raios.m),
                ),
                alignment: Alignment.center,
                child: Icone(icon!, size: 22, color: Cores.primaryDark),
              ),
            Expanded(
              child: _AoFundo(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      title,
                      style: Tipografia.bodyLarge.copyWith(
                        fontSize: 14,
                        height: 1.2,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: Tipografia.bodySmall.copyWith(
                        fontSize: 11,
                        height: 1.2,
                        color: Cores.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cartão «PERGUNTA DO DIA» do J01, com borda `outlineVariant`.
class CartaoPerguntaDia extends StatelessWidget {
  const CartaoPerguntaDia({
    super.key,
    required this.question,
    required this.xp,
    required this.onTap,
  });

  final String question;
  final int xp;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      semanticLabel: 'Pergunta do dia, mais $xp XP: $question',
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 12, 14, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Raios.xl),
          border: Border.all(color: Cores.outlineVariant),
        ),
        child: Row(
          spacing: 12,
          children: [
            Image.asset(Imagens.daily, width: 60, height: 60),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'PERGUNTA DO DIA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Tipografia.label.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.32,
                            height: 1.3,
                            color: Cores.onAccentContainer,
                          ),
                        ),
                      ),
                      Text(
                        '+$xp XP',
                        style: Tipografia.bodySmall.copyWith(
                          fontSize: 12,
                          height: 1.2,
                          color: Cores.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    question,
                    style: Tipografia.body.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cartão de 116 dp da «Partida rápida» (J01): ícone do tema, nome e a
/// percentagem de respostas certas.
class CartaoTemaRapido extends StatelessWidget {
  const CartaoTemaRapido({
    super.key,
    required this.name,
    required this.image,
    required this.accuracy,
    required this.onTap,
  });

  final String name;
  final String image;
  final int? accuracy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final detail = switch (accuracy) {
      final accuracy? => '$accuracy% certas',
      null => null,
    };
    return Tocavel(
      onTap: onTap,
      semanticLabel: [name, ?detail].join(', '),
      child: Container(
        width: 116,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: Cores.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Raios.xl),
        ),
        child: Column(
          children: [
            Image.asset(image, width: 64, height: 64),
            const SizedBox(height: 8),
            Text(
              name,
              textAlign: TextAlign.center,
              style: Tipografia.bodyLarge.copyWith(fontSize: 14, height: 1.2),
            ),
            if (detail != null) ...[
              const SizedBox(height: 2),
              Text(
                detail,
                style: Tipografia.bodySmall.copyWith(
                  fontSize: 11,
                  height: 1.2,
                  color: Cores.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Põe o [child] no fundo do espaço; se não couber, fica no topo e sai
/// por baixo (como o `justify-content: space-between` do HTML, quando o
/// título ocupa duas linhas).
class _AoFundo extends StatelessWidget {
  const _AoFundo({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomSingleChildLayout(delegate: _NoFundo(), child: child);
  }
}

class _NoFundo extends SingleChildLayoutDelegate {
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      Offset(0, math.max(0, size.height - childSize.height));

  @override
  bool shouldRelayout(_NoFundo oldDelegate) => false;
}
