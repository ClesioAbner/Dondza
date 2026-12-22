import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/imagens.dart';
import '../../../core/widgets/componentes.dart';

/// Esqueleto dos ecrãs de pergunta (B10–B12, B14, B15).
///
/// Cabeçalho (x, progresso, vidas) → rótulo do tema → Dondo com a pergunta
/// → [body]. Em baixo, o botão «Verificar» ou o painel de feedback.
class EstruturaLicao extends StatelessWidget {
  const EstruturaLicao({
    super.key,
    required this.progress,
    required this.lives,
    required this.topic,
    required this.prompt,
    required this.mascot,
    required this.body,
    required this.onClose,
    required this.onHeartsTap,
    this.action,
    this.feedback,
    this.animateLifeLoss = false,
  });

  final double progress;
  final int lives;
  final String topic;
  final String prompt;
  final Widget mascot;
  final Widget body;
  final VoidCallback onClose;
  final VoidCallback onHeartsTap;
  final Widget? action;
  final Widget? feedback;
  final bool animateLifeLoss;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onClose();
      },
      child: Ecra(
        action: action,
        overlay: feedback,
        body: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TopoLicao(
                progress: progress,
                lives: lives,
                onClose: onClose,
                onHeartsTap: onHeartsTap,
                animateLifeLoss: animateLifeLoss,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _RotuloTema(topic),
                    const SizedBox(height: 8),
                    BalaoDondo.question(text: prompt, mascot: mascot),
                    const SizedBox(height: 6),
                    body,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ícone do tema (24 dp) + rótulo 12/500 em maiúsculas, verde.
class _RotuloTema extends StatelessWidget {
  const _RotuloTema(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        ExcludeSemantics(
          child: Image.asset(
            Imagens.category('cultura'),
            width: 24,
            height: 24,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: Tipografia.label.copyWith(
              fontWeight: FontWeight.w500,
              color: Cores.primary,
            ),
          ),
        ),
      ],
    );
  }
}
