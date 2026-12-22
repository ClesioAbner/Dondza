import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'dz_button.dart';
import 'dz_screen.dart';
import 'form_header.dart';

/// Ecrã de formulário (A04, A07, A08, H37, A09, S03, E28): seta, passo,
/// título 28/600, texto, campos e o botão principal, que fica 16 dp acima
/// do teclado quando este está aberto.
class DzFormScreen extends StatelessWidget {
  const DzFormScreen({
    super.key,
    required this.title,
    required this.onBack,
    required this.actionLabel,
    required this.onAction,
    required this.children,
    this.subtitle,
    this.step,
    this.lead,
  });

  /// Título; `null` quando o ecrã começa com outra coisa ([lead]).
  final String? title;
  final Widget? subtitle;
  final VoidCallback onBack;

  /// Passo de criar perfil (1–3), ou `null`.
  final int? step;

  /// Em vez do título (ex.: o Dondo com a pergunta no A09).
  final Widget? lead;

  final String actionLabel;

  /// `null` desativa o botão (campos por preencher).
  final VoidCallback? onAction;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormHeader(onBack: onBack, step: step),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ?lead,
                    if (title case final title?)
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: DzText.headline.copyWith(height: 1.05),
                        ),
                      ),
                    if (subtitle case final subtitle?) ...[
                      const SizedBox(height: 6),
                      DefaultTextStyle.merge(
                        style: DzText.body.copyWith(
                          height: 1.45,
                          color: DzColors.onSurfaceVariant,
                        ),
                        child: subtitle,
                      ),
                    ],
                    ...children,
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                12,
                24,
                keyboard ? 16 : DzScreen.bottomGap(context),
              ),
              child: DzButton(label: actionLabel, onPressed: onAction),
            ),
          ],
        ),
      ),
    );
  }
}
