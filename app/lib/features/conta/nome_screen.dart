import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'acoes_conta.dart';
import 'rascunho_conta.dart';
import 'widgets/ecra_entrada.dart';

/// Nome: o último passo de uma conta nova. «Continuar» cria a conta e abre
/// o Início. Com Google ou Facebook o nome já vem escrito.
class EcraNome extends ConsumerStatefulWidget {
  const EcraNome({super.key});

  @override
  ConsumerState<EcraNome> createState() => _EstadoNome();
}

class _EstadoNome extends ConsumerState<EcraNome> {
  late final _nome = TextEditingController(
    text: ref.read(rascunhoContaProvider).nome,
  );

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  bool get _pronto => _nome.text.trim().isNotEmpty;

  void _continuar() {
    if (!_pronto) return;
    ref.criarConta(context, _nome.text);
  }

  @override
  Widget build(BuildContext context) {
    return EcraEntrada(
      onVoltar: () => context.voltarOuIr(Rotas.capa),
      titulo: 'Como te chamas?',
      texto: 'É o nome que os teus colegas vão ver.',
      filhos: [
        CampoNome(
          controller: _nome,
          maximo: RascunhoConta.maxNome,
          onChanged: (_) => setState(() {}),
          onEnviar: _continuar,
        ).entrar(context, atraso: const Duration(milliseconds: 150)),
      ],
      rodape: Botao(
        'Continuar',
        relevo: true,
        onTap: _pronto ? _continuar : null,
      ),
    );
  }
}
