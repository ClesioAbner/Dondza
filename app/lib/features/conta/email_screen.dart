import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/email.dart';
import '../../core/conta/repositorio_conta.dart';
import '../../design/design.dart';
import 'rascunho_conta.dart';
import 'widgets/painel_conta.dart';

/// Email: o endereço para onde vai o código de 6 números. «Mandar código»
/// só acende com um email que pareça válido; quem confirma é o servidor.
/// Sem rede, o aviso aparece no próprio painel e o email fica escrito.
class EcraEmail extends ConsumerStatefulWidget {
  const EcraEmail({super.key});

  @override
  ConsumerState<EcraEmail> createState() => _EstadoEmail();
}

class _EstadoEmail extends ConsumerState<EcraEmail> {
  final _email = TextEditingController();
  bool _aEnviar = false;
  bool _semRede = false;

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
        setState(() {
          _aEnviar = false;
          _semRede = true;
        });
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
    return PainelConta(
      onVoltar: () => context.voltarOuIr(Rotas.capa),
      titulo: 'Qual é o teu email?',
      texto: 'Mandamos-te um código de 6 números.',
      corpo: [
        CampoEmail(
          controller: _email,
          // O aviso sai quando se volta a escrever.
          onChanged: (_) => setState(() => _semRede = false),
          onEnviar: _enviar,
        ),
        if (_semRede) const AvisoErro(AvisoErro.semInternet),
      ],
      botao: Botao('Mandar código', onTap: _podeEnviar ? _enviar : null),
    );
  }
}
