import 'package:flutter/widgets.dart';

import '../movimento.dart';

/// Área tocável do design: semântica de botão e o toque de `INTERFACE.md`
/// (encolhe para 0,98 em 90 ms e volta em 120 ms). Conta quando o dedo
/// levanta. Não vibra: a vibração é só para erros e para a régua.
///
/// Botões, cartões, opções e abas usam todos este widget, para o toque e o
/// leitor de ecrã se comportarem igual em toda a app. Quem quiser também
/// escurecer ao toque (o [Botao]) lê [Tocavel.premido].
class Tocavel extends StatefulWidget {
  const Tocavel({
    super.key,
    required this.child,
    required this.onTap,
    this.rotulo,
    this.escolhido,
    this.onLongPress,
  });

  final Widget child;

  /// `null` desliga o toque.
  final VoidCallback? onTap;

  /// Texto para o leitor de ecrã (os `aria-label` dos HTML). Sem ele, lê-se
  /// o texto que está dentro.
  final String? rotulo;

  /// Para opções e abas que podem estar escolhidas.
  final bool? escolhido;

  /// Carregar demoradamente (as opções de um amigo).
  final VoidCallback? onLongPress;

  /// Se o dedo está em cima do [Tocavel] mais próximo (para escurecer).
  static bool premido(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Premido>()?.premido ?? false;

  @override
  State<Tocavel> createState() => _EstadoTocavel();
}

class _EstadoTocavel extends State<Tocavel> {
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

  void _tocar() => widget.onTap?.call();

  @override
  Widget build(BuildContext context) {
    final ativo = widget.onTap != null;
    final semMovimento = context.semMovimento;
    return Semantics(
      button: true,
      enabled: ativo,
      selected: widget.escolhido,
      label: widget.rotulo,
      excludeSemantics: widget.rotulo != null,
      // Com [rotulo], o que está dentro (o GestureDetector incluído) sai da
      // semântica: o toque do leitor de ecrã tem de vir daqui.
      onTap: ativo ? _tocar : null,
      onLongPress: widget.onLongPress,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ativo ? _tocar : null,
        onLongPress: widget.onLongPress,
        onTapDown: ativo ? (_) => _premir(true) : null,
        onTapUp: ativo ? (_) => _premir(false) : null,
        onTapCancel: () => _premir(false),
        child: AnimatedScale(
          scale: _premido && !semMovimento ? Movimento.escalaPremido : 1,
          duration: semMovimento
              ? Duration.zero
              : (_premido ? Movimento.premir : Movimento.soltar),
          curve: _premido ? Curves.easeOutCubic : Curves.easeInCubic,
          child: _Premido(premido: _premido, child: widget.child),
        ),
      ),
    );
  }
}

class _Premido extends InheritedWidget {
  const _Premido({required this.premido, required super.child});

  final bool premido;

  @override
  bool updateShouldNotify(_Premido antigo) => antigo.premido != premido;
}
