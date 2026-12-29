import 'package:material_ui/material_ui.dart';

import '../cores.dart';
import '../movimento.dart';

/// O quadro de giz da sala de aula (`actualizacao-fluxo → 3-explicacao`):
/// moldura de madeira de 11, fundo verde escuro e, em baixo, a calha com
/// dois paus de giz. A calha é 8 mais larga de cada lado que a moldura.
///
/// Com [escrever], o desenho revela-se da esquerda para a direita em
/// 900 ms, como se fosse escrito; com o movimento reduzido aparece logo.
class QuadroEscola extends StatefulWidget {
  const QuadroEscola({
    super.key,
    required this.desenho,
    this.descricao,
    this.escrever = false,
    this.altura = alturaOmissao,
    this.giz = true,
  });

  /// O que está escrito no quadro (a imagem do tema, ou o miolo da
  /// pergunta).
  final Widget desenho;

  /// O que o quadro mostra, para o leitor de ecrã. Sem ela, o leitor lê o
  /// [desenho].
  final String? descricao;
  final bool escrever;

  /// A altura toda, da moldura à calha: 292 no Percebe, menos na Sala.
  final double altura;

  /// Os dois paus de giz na calha (a Sala tem lá o Dondo).
  final bool giz;

  static const alturaOmissao = 292.0;
  static const moldura = 11.0;
  static const alturaCalha = 11.0;

  /// A calha sai da moldura para cada lado.
  static const saliencia = 8.0;

  @override
  State<QuadroEscola> createState() => _QuadroEscolaState();
}

class _QuadroEscolaState extends State<QuadroEscola>
    with SingleTickerProviderStateMixin {
  late final _escrita = AnimationController(
    vsync: this,
    duration: Movimento.escreverQuadro,
    value: widget.escrever ? 0 : 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.semMovimento) {
      _escrita.value = 1;
    } else if (_escrita.isDismissed) {
      _escrita.forward();
    }
  }

  @override
  void dispose() {
    _escrita.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final descricao = widget.descricao;
    Widget desenho = AnimatedBuilder(
      animation: _escrita,
      child: widget.desenho,
      builder: (context, desenho) => _escrita.isCompleted
          ? desenho!
          : _Revelar(progresso: _escrita.value, child: desenho!),
    );
    if (descricao != null) {
      desenho = Semantics(
        image: true,
        label: descricao,
        child: ExcludeSemantics(child: desenho),
      );
    }
    return SizedBox(
      height: widget.altura,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // A moldura, o quadro e o desenho.
          Positioned.fill(
            left: QuadroEscola.saliencia,
            right: QuadroEscola.saliencia,
            bottom: QuadroEscola.alturaCalha,
            child: _Moldura(child: desenho),
          ),
          // Os dois paus de giz pousados na madeira de baixo.
          if (widget.giz)
            const Positioned(
              right: QuadroEscola.saliencia + _Giz.daDireita,
              bottom: QuadroEscola.alturaCalha + 1,
              child: _Giz(),
            ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: QuadroEscola.alturaCalha,
            child: _Calha(),
          ),
        ],
      ),
    );
  }
}

/// Mostra o [child] só até [progresso] da largura, com a ponta esbatida.
class _Revelar extends StatelessWidget {
  const _Revelar({required this.progresso, required this.child});

  final double progresso;
  final Widget child;

  /// A largura da ponta esbatida, em fracção da largura.
  static const _ponta = 0.08;

  @override
  Widget build(BuildContext context) {
    final fim = progresso * (1 + _ponta);
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (area) => LinearGradient(
        colors: const [Color(0xFF000000), Color(0x00000000)],
        stops: [(fim - _ponta).clamp(0.0, 1.0), fim.clamp(0.0, 1.0)],
      ).createShader(area),
      child: child,
    );
  }
}

class _Moldura extends StatelessWidget {
  const _Moldura({required this.child});

  final Widget child;

  static const _raio = 10.0;
  static const _raioQuadro = 3.0;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: Cor.madeira,
        ),
        borderRadius: BorderRadius.circular(_raio),
        boxShadow: const [
          BoxShadow(
            color: CorExtra.sombraImagem,
            offset: Offset(0, 14),
            blurRadius: 26,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(QuadroEscola.moldura),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Cor.verdeEscuro, Cor.verde, Cor.verdeEscuro],
            ),
            borderRadius: BorderRadius.circular(_raioQuadro),
          ),
          child: Padding(padding: const EdgeInsets.all(6), child: child),
        ),
      ),
    );
  }
}

/// O pau de giz laranja e o branco.
class _Giz extends StatelessWidget {
  const _Giz();

  /// O branco fica 42 antes do lado direito da moldura.
  static const daDireita = 42.0 - QuadroEscola.saliencia;
  static const _altura = 5.0;

  @override
  Widget build(BuildContext context) {
    final laranja = Color.lerp(Cor.giz, Cor.laranja, 0.45)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _pau(20, laranja),
        const SizedBox(width: 8),
        _pau(30, Cor.giz),
      ],
    );
  }

  Widget _pau(double largura, Color cor) => Container(
    width: largura,
    height: _altura,
    decoration: BoxDecoration(
      color: cor,
      borderRadius: BorderRadius.circular(_altura / 2),
    ),
  );
}

class _Calha extends StatelessWidget {
  const _Calha();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: Cor.madeira,
        ),
        borderRadius: BorderRadius.circular(4),
        boxShadow: const [
          BoxShadow(
            color: CorExtra.sombraImagem,
            offset: Offset(0, 4),
            blurRadius: 8,
          ),
        ],
      ),
    );
  }
}
