import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import 'botao.dart';
import 'ecra.dart';
import 'topo_formulario.dart';

/// Ecrã com seta e título (formulários A04–A09, S03; ecrãs secundários
/// E22–E29, H43): passo, título 28/600, texto, conteúdo e, em baixo, o
/// botão principal (16 dp acima do teclado quando este está aberto).
class EcraFormulario extends StatelessWidget {
  const EcraFormulario({
    super.key,
    required this.title,
    required this.onBack,
    required this.children,
    this.actionLabel,
    this.onAction,
    this.footer,
    this.subtitle,
    this.step,
    this.steps = 3,
    this.lead,
    this.trailing,
  });

  /// Título; `null` quando o ecrã começa com outra coisa ([lead]).
  final String? title;
  final Widget? subtitle;
  final VoidCallback onBack;

  /// Passo de criar conta (1…[steps]), ou `null`.
  final int? step;
  final int steps;

  /// Em vez do título (ex.: o Dondo com a pergunta no A09).
  final Widget? lead;

  /// Texto do botão principal; `null` (e sem [footer]) não mostra botão.
  final String? actionLabel;

  /// `null` desativa o botão (campos por preencher).
  final VoidCallback? onAction;

  /// Em vez do botão principal (ex.: dois botões no H43).
  final Widget? footer;

  /// À direita da seta (ex.: «Guardar» no E28).
  final Widget? trailing;
  final List<Widget> children;

  /// O que fica em baixo: [footer], o botão principal ou nada.
  Widget? get _bottom {
    if (footer != null) return footer;
    final label = actionLabel;
    return label == null ? null : Botao(label: label, onPressed: onAction);
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TopoFormulario(
              onBack: onBack,
              step: step,
              steps: steps,
              trailing: trailing,
            ),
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
                          style: Tipografia.headline.copyWith(height: 1.05),
                        ),
                      ),
                    if (subtitle case final subtitle?) ...[
                      const SizedBox(height: 6),
                      DefaultTextStyle.merge(
                        style: Tipografia.body.copyWith(
                          height: 1.45,
                          color: Cores.onSurfaceVariant,
                        ),
                        child: subtitle,
                      ),
                    ],
                    ...children,
                  ],
                ),
              ),
            ),
            if (_bottom case final bottom?)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  12,
                  24,
                  keyboard ? 16 : Ecra.bottomGap(context),
                ),
                child: bottom,
              )
            else
              SizedBox(height: MediaQuery.viewPaddingOf(context).bottom),
          ],
        ),
      ),
    );
  }
}
