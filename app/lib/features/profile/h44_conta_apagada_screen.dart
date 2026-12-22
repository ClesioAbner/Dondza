import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/rotas.dart';
import '../../core/widgets/componentes.dart';

/// H44 · Conta apagada: confirmação e «Voltar ao início» (A06).
class EcraContaApagada extends StatelessWidget {
  const EcraContaApagada({super.key});

  @override
  Widget build(BuildContext context) {
    return Ecra(
      actionGap: 34,
      action: Botao(
        label: 'Voltar ao início',
        onPressed: () => context.go(Rotas.entrada),
      ),
      body: Padding(
        // 230 dp no HTML, que começa 8 dp acima da barra de estado.
        padding: const EdgeInsets.fromLTRB(24, 222, 24, 0),
        child: Column(
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: Cores.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icone(
                Icones.check,
                size: 40,
                color: Cores.primary,
                strokeWidth: 2.6,
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: const Text(
                'A tua conta foi apagada',
                textAlign: TextAlign.center,
                style: Tipografia.headline,
              ),
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                'Os teus dados saem dos nossos servidores em até 30 dias. '
                'Podes voltar quando quiseres.',
                textAlign: TextAlign.center,
                style: Tipografia.body.copyWith(color: Cores.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
