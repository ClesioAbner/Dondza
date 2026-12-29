import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../conta/apagar_conta.dart';

/// ApagarConta: o que se perde e «Apagar definitivamente» (ContaApagada).
/// Enquanto apaga, os botões ficam desligados.
class EcraApagarConta extends ConsumerStatefulWidget {
  const EcraApagarConta({super.key});

  @override
  ConsumerState<EcraApagarConta> createState() => _EstadoApagarConta();
}

class _EstadoApagarConta extends ConsumerState<EcraApagarConta> {
  var _aApagar = false;

  Future<void> _apagar() async {
    setState(() => _aApagar = true);
    try {
      await ref.apagarConta();
      if (mounted) context.go(Rotas.contaApagada);
    } on Object {
      if (!mounted) return;
      setState(() => _aApagar = false);
      avisarFalha(context, 'Não foi possível apagar a conta. Tenta outra vez.');
    }
  }

  void _voltar() => context.voltarOuIr(Rotas.definicoes);

  @override
  Widget build(BuildContext context) {
    return EcraPasso(
      titulo: 'Apagar conta',
      onVoltar: _aApagar ? null : _voltar,
      filhos: const [
        SizedBox(height: 16),
        TituloEcra('Apagar a tua conta?'),
        SizedBox(height: 10),
        SubtituloEcra(
          'Apagamos o perfil, o progresso, os pontos e os documentos '
          'enviados. Não dá para recuperar.',
        ),
        SizedBox(height: 16),
        Spacer(),
      ],
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Botao.perigo(
            'Apagar definitivamente',
            onTap: _aApagar ? null : _apagar,
          ),
          const SizedBox(height: 8),
          Botao.texto('Cancelar', onTap: _aApagar ? null : _voltar),
        ],
      ),
    );
  }
}
