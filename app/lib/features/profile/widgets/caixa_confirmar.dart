import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';

/// Caixa de 18 dp com o texto ao lado (H43). Marcada: vermelha com um
/// visto branco; por marcar: só o contorno. Toda a linha é tocável.
class CaixaConfirmar extends StatelessWidget {
  const CaixaConfirmar({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      label: label,
      excludeSemantics: true,
      child: Tocavel(
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Tamanhos.touchMin),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Container(
                width: 18,
                height: 18,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: value ? Cores.error : null,
                  borderRadius: BorderRadius.circular(2),
                  border: value
                      ? null
                      : Border.all(color: Cores.onSurfaceVariant, width: 2),
                ),
                alignment: Alignment.center,
                child: value
                    ? const Icone(
                        Icones.check,
                        size: 14,
                        color: Cores.onPrimary,
                        strokeWidth: 3,
                      )
                    : null,
              ),
              Expanded(
                child: Text(
                  label,
                  style: Tipografia.body.copyWith(fontSize: 14, height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
