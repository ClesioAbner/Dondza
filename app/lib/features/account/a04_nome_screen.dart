import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/widgets/componentes.dart';
import 'rascunho_conta.dart';

/// A04 · Conta nova, passo 1 de 2: o nome. O número já foi confirmado com
/// o código (A08); a seguir vem a meta (A09).
class EcraNome extends ConsumerStatefulWidget {
  const EcraNome({super.key});

  /// Conta nova: nome (A04) e meta (A09).
  static const steps = 2;

  @override
  ConsumerState<EcraNome> createState() => _EstadoNome();
}

class _EstadoNome extends ConsumerState<EcraNome> {
  late final _name = TextEditingController(
    text: ref.read(rascunhoContaProvider).name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().length >= 2;

  void _continue() {
    ref.read(rascunhoContaProvider.notifier).setName(_name.text);
    context.push(Rotas.meta).ignore();
  }

  @override
  Widget build(BuildContext context) {
    return EcraFormulario(
      step: 1,
      steps: EcraNome.steps,
      title: 'Como te chamas?',
      subtitle: const Text('O teu nome aparece na liga e nas batalhas.'),
      onBack: () => context.popOrGo(Rotas.entrarNumero),
      actionLabel: 'Continuar',
      onAction: _valid ? _continue : null,
      children: [
        const SizedBox(height: 22),
        CampoTexto(
          label: 'Nome',
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _valid ? _continue() : null,
          leading: const Icone(
            Icones.user,
            size: 20,
            color: Cores.onSurfaceVariant,
            strokeWidth: 1.8,
          ),
        ),
      ],
    );
  }
}
