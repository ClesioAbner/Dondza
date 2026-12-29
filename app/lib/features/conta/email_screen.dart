import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/email.dart';
import '../../core/conta/repositorio_conta.dart';
import '../../design/design.dart';
import 'rascunho_conta.dart';
import 'widgets/ecra_entrada.dart';

/// Email: o endereço para onde vai o código de 6 números. «Mandar código»
/// só acende com um email que pareça válido; quem confirma é o servidor.
class EcraEmail extends ConsumerStatefulWidget {
  const EcraEmail({super.key});

  @override
  ConsumerState<EcraEmail> createState() => _EstadoEmail();
}

class _EstadoEmail extends ConsumerState<EcraEmail> {
  final _email = TextEditingController();
  bool _aEnviar = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  bool get _podeEnviar => Email.valido(_email.text) && !_aEnviar;

  Future<void> _enviar() async {
    if (!_podeEnviar) return;
    setState(() => _aEnviar = true);
    final email = Email.limpo(_email.text);
    try {
      await ref.read(repositorioContaProvider).enviarCodigo(email);
    } on Object {
      // Sem rede ou o servidor falhou: o botão volta e a pessoa tenta outra vez.
      if (mounted) {
        setState(() => _aEnviar = false);
        avisarFalha(
          context,
          'Não foi possível enviar o código. Tenta outra vez.',
        );
      }
      return;
    }
    ref.read(rascunhoContaProvider.notifier).comEmail(email);
    if (!mounted) return;
    setState(() => _aEnviar = false);
    context.push(Rotas.codigo).ignore();
  }

  @override
  Widget build(BuildContext context) {
    return EcraEntrada(
      onVoltar: () => context.voltarOuIr(Rotas.capa),
      titulo: 'Qual é o teu email?',
      texto: 'Mandamos-te um código de 6 números.',
      filhos: [
        CampoEmail(
          controller: _email,
          onChanged: (_) => setState(() {}),
          onEnviar: _enviar,
        ).entrar(context, atraso: const Duration(milliseconds: 150)),
      ],
      rodape: Botao(
        'Mandar código',
        relevo: true,
        onTap: _podeEnviar ? _enviar : null,
      ),
    );
  }
}
