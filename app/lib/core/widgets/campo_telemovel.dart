import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../account/telemovel.dart';
import 'campo_texto.dart';

/// Campo «Telemóvel» com a bandeira, o indicativo +258 e a nota das
/// operadoras (A04, A07). O texto fica formatado (84 123 4567).
class CampoTelemovel extends StatelessWidget {
  const CampoTelemovel({
    super.key,
    required this.controller,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return CampoTexto(
      label: 'Telemóvel',
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      inputFormatters: const [_FormatoTelemovel()],
      helper: 'Vodacom, Tmcel ou Movitel. Sem palavra-passe.',
      leading: const _Indicativo(),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }
}

/// Bandeira de Moçambique (20 × 14) e «+258», com um traço à direita.
class _Indicativo extends StatelessWidget {
  const _Indicativo();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Moçambique, ${Telemovel.prefix}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.only(right: 12),
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: Cores.outlineVariant)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: const SizedBox(
                width: 20,
                height: 14,
                child: CustomPaint(painter: _PintorBandeira()),
              ),
            ),
            Text(
              Telemovel.prefix,
              style: Tipografia.question.copyWith(color: Cores.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}

/// As faixas da bandeira, como no gradiente do HTML.
class _PintorBandeira extends CustomPainter {
  const _PintorBandeira();

  // Cores da bandeira (não são cores da interface).
  static const _stripes = [
    (0.0, 0.33, Color(0xFF009A44)),
    (0.33, 0.40, Color(0xFF000000)),
    (0.40, 0.60, Color(0xFFFCE100)),
    (0.60, 0.67, Color(0xFF000000)),
    (0.67, 1.0, Color(0xFFD21034)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (from, to, color) in _stripes) {
      canvas.drawRect(
        Rect.fromLTRB(0, size.height * from, size.width, size.height * to),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorBandeira old) => false;
}

/// Aceita só algarismos (até 9) e escreve-os como «84 123 4567».
class _FormatoTelemovel extends TextInputFormatter {
  const _FormatoTelemovel();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = Telemovel.digits(newValue.text);
    if (digits.length > Telemovel.length) {
      digits = digits.substring(0, Telemovel.length);
    }
    final text = Telemovel.format(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
