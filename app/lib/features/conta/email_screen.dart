import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/email.dart';
import '../../core/account/repositorio_conta.dart';
import '../../design/design.dart';
import 'rascunho_conta.dart';

/// Email: o endereço para onde vai o código de 6 números. «Enviar código»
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
      await ref.read(repositorioContaProvider).sendCode(email);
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
    return EcraPasso(
      onVoltar: () => context.popOrGo(Rotas.login),
      filhos: [
        const SizedBox(height: 8),
        const TituloEcra('Qual é o teu email?'),
        const SizedBox(height: 10),
        const SubtituloEcra('Vamos enviar-te um código de 6 números.'),
        const SizedBox(height: 28),
        CampoEmail(
          controller: _email,
          onChanged: (_) => setState(() {}),
          onEnviar: _enviar,
        ).entrar(context, atraso: const Duration(milliseconds: 150)),
        const Spacer(),
      ],
      rodape: Botao(
        'Enviar código',
        relevo: true,
        onTap: _podeEnviar ? _enviar : null,
      ),
    );
  }
}
