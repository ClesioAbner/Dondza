import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/email.dart';
import '../../core/conta/servico_autenticacao.dart';
import '../../design/design.dart';
import 'criar_conta_screen.dart';
import 'widgets/campos_conta.dart';
import 'widgets/pagina_conta.dart';

/// Esqueci a password (`3-esqueci-a-password`): leva o e-mail já escrito em
/// Entrar e manda o link do Firebase, em português. A nova password cria-se
/// na página do Firebase, no navegador.
///
/// Haja conta ou não, segue sempre para «Vê o teu e-mail»: nunca se diz que
/// o e-mail não existe.
class EcraEsqueciPassword extends ConsumerStatefulWidget {
  const EcraEsqueciPassword({super.key, this.email});

  final String? email;

  @override
  ConsumerState<EcraEsqueciPassword> createState() => _EstadoEsqueci();
}

class _EstadoEsqueci extends ConsumerState<EcraEsqueciPassword> {
  late final _email = TextEditingController(text: widget.email);
  var _visto = false;
  var _aMandar = false;
  ErroConta? _falha;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _mandar() async {
    setState(() => _visto = true);
    if (!Email.valido(_email.text)) return;
    final email = Email.limpo(_email.text);
    setState(() {
      _aMandar = true;
      _falha = null;
    });
    try {
      await ref.read(servicoAutenticacaoProvider).mandarLinkPassword(email);
    } on Object catch (erro) {
      if (mounted) {
        setState(() {
          _aMandar = false;
          _falha = erro is ErroConta
              ? erro
              : const ErroConta(FalhaConta.semInternet);
        });
      }
      return;
    }
    if (mounted) context.pushReplacement(Rotas.verEmail, extra: email);
  }

  void _voltar() => context.voltarOuIr(Rotas.entrar);

  @override
  Widget build(BuildContext context) {
    final erro = _visto && !Email.valido(_email.text)
        ? EcraCriarConta.erroEmail
        : _falha?.texto;
    return PaginaConta(
      titulo: 'Esqueceste\na password?',
      pose: PoseDondo.pensa,
      onVoltar: _voltar,
      rodape: RodapeConta(
        pergunta: 'Já te lembraste?',
        ligacao: 'Entrar',
        onTap: _voltar,
      ),
      corpo: [
        Text(
          'Acontece, bro. Escreve o teu e-mail e mandamos-te um link para '
          'criares outra.',
          style: LetraConta.texto(context),
        ),
        const SizedBox(height: 24),
        CampoConta(
          rotulo: 'E-mail',
          controller: _email,
          tipo: TipoCampo.email,
          erro: erro,
          accaoTeclado: TextInputAction.send,
          onChanged: (_) => setState(() => _falha = null),
          onSair: () {
            if (mounted) setState(() => _visto = true);
          },
          onEnviar: _mandar,
        ),
        const SizedBox(height: 24),
        BotaoConta(
          'Mandar o link',
          aEspera: _aMandar,
          textoEspera: 'A mandar',
          onTap: _mandar,
        ),
      ],
    );
  }
}
