import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/tokens.dart';

/// Estrutura comum dos ecrãs de ecrã inteiro.
///
/// - O topo respeita a barra de estado (`SafeArea`), que não se desenha.
/// - O conteúdo faz scroll se não couber (letra grande, ecrãs pequenos).
/// - A [action] (normalmente um `Botao`) fica fixa a 24 dp dos lados e
///   30 dp do fundo, como nos HTML, ou acima da barra de navegação do sistema.
class Ecra extends StatelessWidget {
  const Ecra({
    super.key,
    required this.body,
    this.action,
    this.overlay,
    this.backdrop,
    this.background = Cores.surface,
    this.scrollable = true,
    this.actionGap = 30,
  });

  final Widget body;
  final Widget? action;

  /// Por cima de tudo (ex.: o painel de feedback da lição).
  final Widget? overlay;

  /// Por trás de tudo, a começar no topo do ecrã (por baixo da barra de
  /// estado), ex.: o painel verde-claro do H38.
  final Widget? backdrop;
  final Color background;
  final bool scrollable;

  /// Distância mínima do botão ao fundo (30 dp; 34 no H44).
  final double actionGap;

  /// Distância do botão ao fundo do ecrã.
  static double bottomGap(BuildContext context, [double gap = 30]) =>
      math.max(gap, MediaQuery.viewPaddingOf(context).bottom + Espacos.s);

  @override
  Widget build(BuildContext context) {
    final content = scrollable ? SingleChildScrollView(child: body) : body;
    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          ?backdrop,
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(child: content),
                if (action case final action?)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      12,
                      24,
                      bottomGap(context, actionGap),
                    ),
                    child: action,
                  ),
              ],
            ),
          ),
          if (overlay case final overlay?)
            Positioned(left: 0, right: 0, bottom: 0, child: overlay),
        ],
      ),
    );
  }
}
