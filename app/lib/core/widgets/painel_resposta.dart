import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import '../movimento.dart';
import 'botao.dart';
import 'icone.dart';

/// Painel de feedback no fundo da lição (B11 certo, B12 errado).
///
/// Sobe de baixo (320 ms); o ícone de 40 dp salta; o «+10 XP» aparece a
/// subir. Verde (`successContainer`) no certo, vermelho no erro.
class PainelResposta extends StatelessWidget {
  const PainelResposta({
    super.key,
    required this.correct,
    required this.title,
    required this.explanation,
    required this.onContinue,
    this.xpEarned,
  });

  final bool correct;
  final String title;
  final String explanation;
  final VoidCallback onContinue;

  /// Mostrado ao lado do título quando a resposta está certa.
  final int? xpEarned;

  @override
  Widget build(BuildContext context) {
    final accent = correct ? Cores.primaryDark : Cores.error;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(24, 22, 24, 28 + bottomInset),
        decoration: BoxDecoration(
          color: correct ? Cores.successContainer : Cores.errorContainer,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(Raios.sheet),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 12,
              children: [
                _IconeResultado(correct: correct, color: accent),
                Expanded(child: _Titulo(title, accent, xpEarned)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              explanation,
              style: Tipografia.body.copyWith(
                height: 1.45,
                color: Cores.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            Botao(
              label: 'Continuar',
              onPressed: onContinue,
              variant: correct ? TipoBotao.primary : TipoBotao.danger,
            ),
          ],
        ),
      ),
    ).dzAnimate(context).dzSheetIn();
  }
}

/// Círculo de 40 dp com o visto ou o x.
class _IconeResultado extends StatelessWidget {
  const _IconeResultado({required this.correct, required this.color});

  final bool correct;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icone(
        correct ? Icones.check : Icones.close,
        size: correct ? 24 : 22,
        color: Cores.onPrimary,
        strokeWidth: 3,
      ),
    ).dzAnimate(context).dzPop();
  }
}

/// Título 22/500 com o XP ganho em laranja.
class _Titulo extends StatelessWidget {
  const _Titulo(this.text, this.color, this.xp);

  final String text;
  final Color color;
  final int? xp;

  @override
  Widget build(BuildContext context) {
    final style = Tipografia.title.copyWith(fontWeight: FontWeight.w500);
    return Text.rich(
      TextSpan(
        style: style.copyWith(color: color),
        children: [
          TextSpan(text: text),
          if (xp != null) ...[
            const TextSpan(text: ' '),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: Text(
                '+$xp XP',
                style: style.copyWith(color: Cores.accent),
              ).dzAnimate(context).dzRise(),
            ),
          ],
        ],
      ),
    );
  }
}
