import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Campo de texto dos formulários (A04, A07, E28): rótulo 13/500 por cima,
/// caixa de 58 dp com raio 14 e borda de 1 dp (`outline`), que passa a
/// 2 dp verde com o foco. Texto 18.
class DzTextField extends StatefulWidget {
  const DzTextField({
    super.key,
    required this.label,
    required this.controller,
    this.leading,
    this.helper,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.autofocus = false,
    this.onSubmitted,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;

  /// Antes do texto (ícone ou indicativo +258).
  final Widget? leading;

  /// Nota por baixo (12, `onSurfaceVariant`).
  final String? helper;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;

  @override
  State<DzTextField> createState() => _DzTextFieldState();
}

class _DzTextFieldState extends State<DzTextField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: DzText.bodySmall.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: DzMotion.tap,
          height: 58,
          // 16 dp no HTML, menos a borda.
          padding: EdgeInsets.symmetric(horizontal: focused ? 14 : 15),
          decoration: BoxDecoration(
            color: DzColors.surface,
            borderRadius: BorderRadius.circular(DzRadius.m),
            border: Border.all(
              color: focused ? DzColors.primary : DzColors.outline,
              width: focused ? 2 : 1,
            ),
          ),
          child: Row(
            spacing: 12,
            children: [
              ?widget.leading,
              Expanded(
                child: Semantics(
                  label: widget.label,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    autofocus: widget.autofocus,
                    keyboardType: widget.keyboardType,
                    inputFormatters: widget.inputFormatters,
                    textInputAction: widget.textInputAction,
                    textCapitalization: widget.textCapitalization,
                    onSubmitted: widget.onSubmitted,
                    onChanged: widget.onChanged,
                    cursorColor: DzColors.primary,
                    cursorWidth: 2,
                    style: DzText.question.copyWith(
                      fontWeight: FontWeight.w400,
                      color: DzColors.onSurface,
                    ),
                    decoration: const InputDecoration.collapsed(hintText: null),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.helper case final helper?) ...[
          const SizedBox(height: 6),
          Text(
            helper,
            style: DzText.bodySmall.copyWith(
              fontSize: 12,
              color: DzColors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
