import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../cores.dart';
import '../letra.dart';
import '../medidas.dart';

/// Os campos de escrever do design novo.
///
/// - [CampoTexto]: rótulo de 13 e caixa branca de 52 com contorno de 1,5
///   (CriarPerfil).
/// - [CampoTelefone]: o «+258» e o número, numa caixa de 60 (Numero).
/// - [CampoCodigo]: as 6 casas do código por SMS (Codigo).

/// O rótulo por cima de um campo: 13, peso 700.
class _Rotulo extends StatelessWidget {
  const _Rotulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: Text(texto, style: Letra.contador));
}

/// Campo de uma linha com rótulo por cima: caixa branca de 52, contorno de
/// 1,5 (2 e verde quando está a escrever) e o texto a 16 da borda.
class CampoTexto extends StatefulWidget {
  const CampoTexto({
    super.key,
    required this.rotulo,
    required this.controller,
    this.teclado = TextInputType.text,
    this.maiusculas = TextCapitalization.sentences,
    this.onChanged,
  });

  final String rotulo;
  final TextEditingController controller;
  final TextInputType teclado;
  final TextCapitalization maiusculas;
  final ValueChanged<String>? onChanged;

  @override
  State<CampoTexto> createState() => _EstadoCampoTexto();
}

class _EstadoCampoTexto extends State<CampoTexto> {
  final _foco = FocusNode();

  /// O texto fica sempre no mesmo sítio: 1,5 de contorno + 16 (HTML).
  static const _recuo = 17.5;

  @override
  void initState() {
    super.initState();
    _foco.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _foco.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contorno = _foco.hasFocus
        ? const BorderSide(color: Cor.verde, width: 2)
        : const BorderSide(color: CorExtra.contorno, width: 1.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Rotulo(widget.rotulo),
        const SizedBox(height: 6),
        // Toda a caixa abre o teclado, não só a linha do texto.
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _foco.requestFocus,
          child: Container(
            height: Altura.campo,
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.symmetric(horizontal: _recuo - contorno.width),
            decoration: BoxDecoration(
              color: CorExtra.branco,
              borderRadius: BorderRadius.circular(Raio.campo),
              border: Border.fromBorderSide(contorno),
            ),
            child: Semantics(
              label: widget.rotulo,
              child: TextField(
                controller: widget.controller,
                focusNode: _foco,
                keyboardType: widget.teclado,
                textCapitalization: widget.maiusculas,
                onChanged: widget.onChanged,
                style: Letra.botao.copyWith(fontWeight: FontWeight.w500),
                cursorColor: Cor.verde,
                decoration: const InputDecoration.collapsed(hintText: null),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// O número de telemóvel: «+258», uma linha e os 9 algarismos.
class CampoTelefone extends StatefulWidget {
  const CampoTelefone({
    super.key,
    required this.controller,
    this.onChanged,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  static const rotulo = 'Número de telemóvel';

  @override
  State<CampoTelefone> createState() => _EstadoCampoTelefone();
}

class _EstadoCampoTelefone extends State<CampoTelefone> {
  final _foco = FocusNode();

  @override
  void dispose() {
    _foco.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Rotulo(CampoTelefone.rotulo),
        const SizedBox(height: 8),
        // Toda a caixa abre o teclado, também o «+258».
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _foco.requestFocus,
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: CorExtra.branco,
              borderRadius: BorderRadius.circular(Raio.botao),
              border: Border.all(color: Cor.verde, width: 2),
            ),
            child: Row(
              children: [
                Text('+258', style: Letra.botao.copyWith(fontSize: 17)),
                const SizedBox(width: 12),
                Container(width: 1, height: 24, color: Cor.linha),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    label: CampoTelefone.rotulo,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _foco,
                      autofocus: widget.autofocus,
                      onChanged: widget.onChanged,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d ]')),
                        LengthLimitingTextInputFormatter(11),
                      ],
                      style: Letra.opcao.copyWith(fontWeight: FontWeight.w600),
                      cursorColor: Cor.verde,
                      decoration: const InputDecoration.collapsed(
                        hintText: '84 000 0000',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// As 6 casas do código por SMS. Um campo invisível recebe os números; as
/// casas mostram-nos. A casa seguinte tem contorno verde de 2.
class CampoCodigo extends StatefulWidget {
  const CampoCodigo({
    super.key,
    required this.controller,
    this.casas = 6,
    this.onCompleto,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final int casas;
  final ValueChanged<String>? onCompleto;
  final bool autofocus;

  @override
  State<CampoCodigo> createState() => _EstadoCampoCodigo();
}

class _EstadoCampoCodigo extends State<CampoCodigo> {
  final _foco = FocusNode();

  /// O último código visto, para avisar [CampoCodigo.onCompleto] uma vez.
  String _ultimo = '';

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_mudou);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_mudou);
    _foco.dispose();
    super.dispose();
  }

  void _mudou() {
    setState(() {});
    final codigo = widget.controller.text;
    if (codigo == _ultimo) return;
    _ultimo = codigo;
    if (codigo.length == widget.casas) widget.onCompleto?.call(codigo);
  }

  @override
  Widget build(BuildContext context) {
    final codigo = widget.controller.text;
    return Semantics(
      label: 'Código de ${widget.casas} dígitos',
      value: codigo.split('').join(' '),
      textField: true,
      child: GestureDetector(
        onTap: _foco.requestFocus,
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: ExcludeSemantics(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _foco,
                    autofocus: widget.autofocus,
                    keyboardType: TextInputType.number,
                    showCursor: false,
                    enableInteractiveSelection: false,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.casas),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              spacing: 8,
              children: [
                for (var i = 0; i < widget.casas; i++)
                  Expanded(
                    child: _Casa(
                      digito: i < codigo.length ? codigo[i] : null,
                      seguinte: i == codigo.length,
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

/// Uma casa de 60, cantos de 14, número 22/800.
class _Casa extends StatelessWidget {
  const _Casa({required this.digito, required this.seguinte});

  final String? digito;
  final bool seguinte;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: CorExtra.branco,
        borderRadius: BorderRadius.circular(Raio.casaCodigo),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Raio.casaCodigo),
        border: Border.all(
          color: seguinte ? Cor.verde : CorExtra.contorno,
          width: seguinte ? 2 : 1.5,
        ),
      ),
      child: Text(
        digito ?? '',
        style: Letra.destaque.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
