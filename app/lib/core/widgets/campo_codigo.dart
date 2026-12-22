import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';

/// Os 6 quadrados do código por SMS (A08, H37).
///
/// Um campo de texto invisível recebe os números; os quadrados mostram-nos.
/// Preenchido: fundo `surfaceContainerLow`; o seguinte: borda verde de 2 dp.
class CampoCodigo extends StatefulWidget {
  const CampoCodigo({
    super.key,
    required this.controller,
    this.length = 6,
    this.onCompleted,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final int length;
  final ValueChanged<String>? onCompleted;
  final bool autofocus;

  @override
  State<CampoCodigo> createState() => _EstadoCampoCodigo();
}

class _EstadoCampoCodigo extends State<CampoCodigo> {
  final _focus = FocusNode();

  /// Último texto visto, para avisar [CampoCodigo.onCompleted] só uma vez.
  String _last = '';

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    _focus.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    final code = widget.controller.text;
    if (code == _last) return;
    _last = code;
    if (code.length == widget.length) widget.onCompleted?.call(code);
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    return Semantics(
      label: 'Código de ${widget.length} números',
      value: code.split('').join(' '),
      textField: true,
      child: GestureDetector(
        onTap: _focus.requestFocus,
        child: Stack(
          children: [
            // Campo real, invisível: abre o teclado numérico.
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: ExcludeSemantics(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    autofocus: widget.autofocus,
                    keyboardType: TextInputType.number,
                    showCursor: false,
                    enableInteractiveSelection: false,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              spacing: Espacos.s,
              children: [
                for (var i = 0; i < widget.length; i++)
                  Expanded(
                    child: _Caixa(
                      digit: i < code.length ? code[i] : null,
                      active: _focus.hasFocus && i == code.length,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Um quadrado de 58 dp, raio 14, número 26/600.
class _Caixa extends StatelessWidget {
  const _Caixa({required this.digit, required this.active});

  final String? digit;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Movimento.tap,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: digit != null ? Cores.surfaceContainerLow : Cores.surface,
        borderRadius: BorderRadius.circular(Raios.m),
        border: Border.all(
          color: active ? Cores.primary : Cores.outlineVariant,
          width: active ? 2 : 1,
        ),
      ),
      child: Text(
        digit ?? '',
        style: Tipografia.headline.copyWith(
          fontSize: 26,
          height: 1.2,
          letterSpacing: -0.26,
        ),
      ),
    );
  }
}
