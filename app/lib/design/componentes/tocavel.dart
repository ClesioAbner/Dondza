import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../movimento.dart';

/// Área tocável do design novo: semântica de botão e o `scale(.97)` dos
/// HTML enquanto o dedo está em cima.
///
/// Botões, cartões, opções e abas usam todos este widget, para o toque e o
/// leitor de ecrã se comportarem igual em toda a app.
class Tocavel extends StatefulWidget {
  const Tocavel({
    super.key,
    required this.child,
    required this.onTap,
    this.rotulo,
    this.escolhido,
  });

  final Widget child;

  /// `null` desliga o toque.
  final VoidCallback? onTap;

  /// Texto para o leitor de ecrã (os `aria-label` dos HTML). Sem ele, lê-se
  /// o texto que está dentro.
  final String? rotulo;

  /// Para opções e abas que podem estar escolhidas.
  final bool? escolhido;

  @override
  State<Tocavel> createState() => _EstadoTocavel();
}

class _EstadoTocavel extends State<Tocavel> {
  /// O `:active` dos HTML: encolhe para 97 %.
  static const _escalaPremido = 0.97;

  bool _premido = false;

  void _premir(bool valor) {
    if (_premido != valor) setState(() => _premido = valor);
  }

  @override
  void didUpdateWidget(Tocavel antigo) {
    super.didUpdateWidget(antigo);
    // Desligado com o dedo em cima: não fica encolhido.
    if (widget.onTap == null) _premido = false;
  }

  void _tocar() {
    HapticFeedback.selectionClick();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final ativo = widget.onTap != null;
    final encolher = _premido && !context.semMovimento;
    return Semantics(
      button: true,
      enabled: ativo,
      selected: widget.escolhido,
      label: widget.rotulo,
      excludeSemantics: widget.rotulo != null,
      // Com [rotulo], o que está dentro (o GestureDetector incluído) sai da
      // semântica: o toque do leitor de ecrã tem de vir daqui.
      onTap: ativo ? _tocar : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ativo ? _tocar : null,
        onTapDown: ativo ? (_) => _premir(true) : null,
        onTapUp: ativo ? (_) => _premir(false) : null,
        onTapCancel: () => _premir(false),
        child: Transform.scale(
          scale: encolher ? _escalaPremido : 1,
          child: widget.child,
        ),
      ),
    );
  }
}
