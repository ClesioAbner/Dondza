import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';

/// Linha de 64 dp das listas de batalhas e amigos (K01, K07): avatar de
/// 44 dp, nome 16/500 (com o resultado ao lado, 13/500), subtítulo 13 e
/// uma ação à direita. Linha de 1 dp `divider` por baixo.
class LinhaPessoa extends StatelessWidget {
  const LinhaPessoa({
    super.key,
    required this.avatar,
    required this.name,
    required this.subtitle,
    this.score,
    this.trailing,
  });

  final Widget avatar;
  final String name;
  final String subtitle;

  /// Ex.: «3–2».
  final String? score;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final title = Tipografia.bodyLarge.copyWith(height: 1.25);
    return Container(
      constraints: const BoxConstraints(minHeight: 64 + 1),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Cores.divider)),
      ),
      child: Row(
        spacing: 12,
        children: [
          avatar,
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  Text.rich(
                    TextSpan(
                      text: name,
                      children: [
                        if (score case final score?)
                          TextSpan(
                            text: '  $score',
                            style: title.copyWith(fontSize: 13),
                          ),
                      ],
                    ),
                    style: title,
                  ),
                  Text(
                    subtitle,
                    style: Tipografia.bodySmall.copyWith(
                      height: 1.3,
                      color: Cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
