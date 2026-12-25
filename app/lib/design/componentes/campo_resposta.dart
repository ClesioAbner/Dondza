import 'package:material_ui/material_ui.dart';

import '../cores.dart';
import '../letra.dart';
import '../medidas.dart';

/// A caixa para escrever uma resposta (Aberta): 120 de altura, contorno de
/// 2 (verde enquanto se escreve), cantos de 18 e o texto a 14 da borda.
class CampoResposta extends StatefulWidget {
  const CampoResposta({
    super.key,
    required this.controller,
    required this.onChanged,
    this.ativo = true,
    this.dica = 'Escreve com as tuas palavras',
    this.rotulo = 'A tua resposta',
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// Depois de comparar já não se escreve.
  final bool ativo;

  /// O `placeholder` dos HTML.
  final String dica;

  /// O `aria-label` dos HTML.
  final String rotulo;

  @override
  State<CampoResposta> createState() => _EstadoCampoResposta();
}

class _EstadoCampoResposta extends State<CampoResposta> {
  final _foco = FocusNode();

  static const _altura = 120.0;
  static const _contorno = 2.0;
  static const _recuo = 14.0;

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
    final estilo = Letra.corpo.copyWith(
      fontWeight: FontWeight.w500,
      color: Cor.texto,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.ativo ? _foco.requestFocus : null,
      child: Container(
        height: _altura,
        padding: const EdgeInsets.all(_recuo - _contorno),
        decoration: BoxDecoration(
          color: CorExtra.branco,
          borderRadius: BorderRadius.circular(Raio.opcao),
          border: Border.all(
            color: _foco.hasFocus ? Cor.verde : CorExtra.contorno,
            width: _contorno,
          ),
        ),
        child: Semantics(
          label: widget.rotulo,
          child: TextField(
            controller: widget.controller,
            focusNode: _foco,
            enabled: widget.ativo,
            onChanged: widget.onChanged,
            maxLines: null,
            expands: true,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            style: estilo,
            cursorColor: Cor.verde,
            decoration: InputDecoration.collapsed(
              hintText: widget.dica,
              hintStyle: estilo.copyWith(color: Cor.textoSecundario),
            ),
          ),
        ),
      ),
    );
  }
}
