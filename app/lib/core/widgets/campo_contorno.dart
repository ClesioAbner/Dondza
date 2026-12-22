import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import 'icone.dart';

/// Campo de texto com contorno do Material 3 (E28): 56 dp, raio 4, borda
/// `outline` de 1 dp (2 dp verde com o foco) e o rótulo 12 em cima da borda.
///
/// Com [onTap] o campo é só de leitura e serve para escolher de uma lista
/// (Classe, Província): ver [escolherOpcao].
class CampoContorno extends StatelessWidget {
  const CampoContorno({
    super.key,
    required this.label,
    required this.controller,
    this.icon,
    this.prefix,
    this.helper,
    this.hint,
    this.onTap,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;

  /// Ícone de 24 dp à esquerda (ex.: pessoa no «Nome»).
  final Icones? icon;

  /// Texto fixo antes do valor (ex.: «@»).
  final String? prefix;

  /// Nota por baixo, 12 `onSurfaceVariant`.
  final String? helper;
  final String? hint;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;

  static OutlineInputBorder _border(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    const value = TextStyle(
      fontFamily: Tipografia.family,
      fontSize: 16,
      height: 1.5,
      color: Cores.onSurface,
    );
    final small = Tipografia.bodySmall.copyWith(
      fontSize: 12,
      height: 16 / 12,
      color: Cores.onSurfaceVariant,
    );
    // O Material encolhe o rótulo flutuante para 75 %: 16 → 12 dp.
    final label = small.copyWith(fontSize: 16);
    // O texto começa 16 dp depois do ícone ou do «@» (com os 4 dp que o
    // Material já põe a seguir ao prefixo).
    final Widget? lead = switch ((icon, prefix)) {
      (final icon?, _) => Padding(
        padding: const EdgeInsets.only(left: 12, right: 8),
        child: Icone(icon, color: Cores.onSurfaceVariant, strokeWidth: 1.8),
      ),
      (_, final prefix?) => Padding(
        padding: const EdgeInsets.only(left: 16, right: 8),
        child: Text(prefix, style: value),
      ),
      _ => null,
    };
    return TextField(
      controller: controller,
      readOnly: onTap != null,
      onTap: onTap,
      onChanged: onChanged,
      textCapitalization: textCapitalization,
      cursorColor: Cores.primary,
      style: value,
      decoration: InputDecoration(
        labelText: this.label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: label,
        floatingLabelStyle: label,
        hintText: hint,
        hintStyle: value.copyWith(color: Cores.onSurfaceVariant),
        helperText: helper,
        helperStyle: small,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        prefixIcon: lead,
        prefixIconConstraints: const BoxConstraints(),
        border: _border(Cores.outline, 1),
        enabledBorder: _border(Cores.outline, 1),
        focusedBorder: _border(Cores.primary, 2),
      ),
    );
  }
}

/// Abre uma folha em baixo com as [options] e devolve a escolhida
/// (ou `null` se fechar sem escolher). A atual tem um visto.
Future<String?> escolherOpcao(
  BuildContext context, {
  required String title,
  required List<String> options,
  String? selected,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Cores.surface,
    barrierColor: Cores.scrim,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Raios.sheet)),
    ),
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          children: [
            Semantics(
              header: true,
              child: Text(title, style: Tipografia.title),
            ),
            const SizedBox(height: 8),
            for (final option in options)
              _Opcao(
                label: option,
                selected: option == selected,
                onTap: () => Navigator.of(context).pop(option),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Opcao extends StatelessWidget {
  const _Opcao({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 56,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Cores.divider)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Tipografia.bodyLarge.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: Cores.onSurface,
                  ),
                ),
              ),
              if (selected)
                const Icone(
                  Icones.check,
                  size: 22,
                  color: Cores.primary,
                  strokeWidth: 2.6,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
