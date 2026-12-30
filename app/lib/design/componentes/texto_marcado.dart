import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../cores_legal.dart';
import '../cores_tema.dart';

/// Um bocado de texto com a sua maneira: a negrito, um link, a marcador
/// ou um espaço ainda por preencher (`[[ASSIM]]`).
@immutable
class Pedaco {
  const Pedaco(
    this.texto, {
    this.negrito = false,
    this.link,
    this.marcado = false,
    this.porPreencher = false,
  });

  final String texto;
  final bool negrito;

  /// O endereço, se o bocado é um link.
  final String? link;

  /// Com o traço de caneta por trás.
  final bool marcado;

  /// Um espaço por preencher: mostra-se com fundo de aviso.
  final bool porPreencher;

  @override
  bool operator ==(Object other) =>
      other is Pedaco &&
      other.texto == texto &&
      other.negrito == negrito &&
      other.link == link &&
      other.marcado == marcado &&
      other.porPreencher == porPreencher;

  @override
  int get hashCode => Object.hash(texto, negrito, link, marcado, porPreencher);

  @override
  String toString() => texto;
}

/// Um texto feito de [Pedaco]s. O que vai a marcador leva um traço de
/// caneta por trás da metade de baixo das letras, linha a linha (nunca uma
/// caixa); os links vão sublinhados e abrem com [onLink].
class TextoMarcado extends StatefulWidget {
  const TextoMarcado(this.pedacos, {super.key, this.estilo, this.onLink});

  final List<Pedaco> pedacos;
  final TextStyle? estilo;
  final ValueChanged<String>? onLink;

  /// Onde começa e acaba o traço, em fracção da altura das letras.
  static const inicioTraco = 0.56;
  static const fimTraco = 0.94;

  @override
  State<TextoMarcado> createState() => _EstadoTextoMarcado();
}

class _EstadoTextoMarcado extends State<TextoMarcado> {
  /// Um reconhecedor por link, largado quando o texto muda ou sai.
  var _toques = <TapGestureRecognizer?>[];

  @override
  void initState() {
    super.initState();
    _criarToques();
  }

  @override
  void didUpdateWidget(TextoMarcado antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.pedacos != widget.pedacos || antigo.onLink != widget.onLink) {
      _largarToques();
      _criarToques();
    }
  }

  @override
  void dispose() {
    _largarToques();
    super.dispose();
  }

  void _criarToques() {
    final onLink = widget.onLink;
    _toques = [
      for (final pedaco in widget.pedacos)
        switch (pedaco.link) {
          final link? when onLink != null =>
            TapGestureRecognizer()..onTap = () => onLink(link),
          _ => null,
        },
    ];
  }

  void _largarToques() {
    for (final toque in _toques) {
      toque?.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cores = CoresLegal.de(context);
    final estilo = DefaultTextStyle.of(context).style.merge(widget.estilo);
    final faixas = <TextRange>[];
    var posicao = 0;
    final filhos = <InlineSpan>[];
    for (final (i, pedaco) in widget.pedacos.indexed) {
      final texto = pedaco.porPreencher ? '[${pedaco.texto}]' : pedaco.texto;
      if (pedaco.marcado) {
        faixas.add(TextRange(start: posicao, end: posicao + texto.length));
      }
      posicao += texto.length;
      filhos.add(
        TextSpan(
          text: texto,
          recognizer: _toques[i],
          style: TextStyle(
            fontWeight: pedaco.negrito ? FontWeight.w700 : null,
            color: pedaco.porPreencher
                ? CoresLegal.porPreencherLetra
                : pedaco.link != null
                ? context.cores.verdeEscuro
                : null,
            backgroundColor: pedaco.porPreencher
                ? CoresLegal.porPreencherFundo
                : null,
            decoration: pedaco.link != null ? TextDecoration.underline : null,
          ),
        ),
      );
    }
    return _Marcador(
      faixas: faixas,
      cor: cores.marcador,
      child: RichText(
        textScaler: MediaQuery.textScalerOf(context),
        text: TextSpan(style: estilo, children: filhos),
      ),
    );
  }
}

/// Pinta o traço de caneta por trás das [faixas] do parágrafo filho.
class _Marcador extends SingleChildRenderObjectWidget {
  const _Marcador({
    required this.faixas,
    required this.cor,
    required RichText super.child,
  });

  final List<TextRange> faixas;
  final Color cor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMarcador(faixas, cor);

  @override
  void updateRenderObject(BuildContext context, _RenderMarcador render) {
    render
      ..faixas = faixas
      ..cor = cor;
  }
}

class _RenderMarcador extends RenderProxyBox {
  _RenderMarcador(this._faixas, this._cor);

  List<TextRange> _faixas;
  set faixas(List<TextRange> valor) {
    if (listEquals(valor, _faixas)) return;
    _faixas = valor;
    markNeedsPaint();
  }

  Color _cor;
  set cor(Color valor) {
    if (valor == _cor) return;
    _cor = valor;
    markNeedsPaint();
  }

  /// O que o traço sai das letras para os lados.
  static const _folga = 2.0;

  @override
  void paint(PaintingContext context, Offset offset) {
    final paragrafo = child;
    if (paragrafo is RenderParagraph && _faixas.isNotEmpty) {
      final tinta = Paint()..color = _cor;
      for (final faixa in _faixas) {
        final caixas = paragrafo.getBoxesForSelection(
          TextSelection(baseOffset: faixa.start, extentOffset: faixa.end),
        );
        for (final caixa in caixas) {
          final altura = caixa.bottom - caixa.top;
          context.canvas.drawRect(
            Rect.fromLTRB(
              caixa.left - _folga,
              caixa.top + altura * TextoMarcado.inicioTraco,
              caixa.right + _folga,
              caixa.top + altura * TextoMarcado.fimTraco,
            ).shift(offset),
            tinta,
          );
        }
      }
    }
    super.paint(context, offset);
  }
}
