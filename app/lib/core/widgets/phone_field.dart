import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../account/phone_number.dart';
import 'dz_text_field.dart';

/// Campo «Telemóvel» com a bandeira, o indicativo +258 e a nota das
/// operadoras (A04, A07). O texto fica formatado (84 123 4567).
class PhoneField extends StatelessWidget {
  const PhoneField({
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
    return DzTextField(
      label: 'Telemóvel',
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      inputFormatters: const [_PhoneFormatter()],
      helper: 'Vodacom, Tmcel ou Movitel. Sem palavra-passe.',
      leading: const _CountryCode(),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }
}

/// Bandeira de Moçambique (20 × 14) e «+258», com um traço à direita.
class _CountryCode extends StatelessWidget {
  const _CountryCode();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Moçambique, ${PhoneNumber.prefix}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.only(right: 12),
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: DzColors.outlineVariant)),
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
                child: CustomPaint(painter: _FlagPainter()),
              ),
            ),
            Text(
              PhoneNumber.prefix,
              style: DzText.question.copyWith(color: DzColors.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}

/// As faixas da bandeira, como no gradiente do HTML.
class _FlagPainter extends CustomPainter {
  const _FlagPainter();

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
  bool shouldRepaint(_FlagPainter old) => false;
}

/// Aceita só algarismos (até 9) e escreve-os como «84 123 4567».
class _PhoneFormatter extends TextInputFormatter {
  const _PhoneFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = PhoneNumber.digits(newValue.text);
    if (digits.length > PhoneNumber.length) {
      digits = digits.substring(0, PhoneNumber.length);
    }
    final text = PhoneNumber.format(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
