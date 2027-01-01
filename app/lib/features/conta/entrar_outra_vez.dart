import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/conta/controlador_conta.dart';
import '../../core/conta/email.dart';
import '../../core/conta/forma_entrada.dart';
import '../../core/conta/repositorio_conta.dart';
import '../../core/conta/servico_autenticacao.dart';
import '../../design/design.dart';
import 'widgets/campos_conta.dart';

/// Antes de apagar a conta, a pessoa entra outra vez (o servidor pede uma
/// sessão com menos de 5 minutos), da forma com que entrou: o Google ou o
/// Facebook pedem a conta de novo; com e-mail, pede-se a password numa
/// folha.
///
/// `true` se é a mesma pessoa; `false` se desistiu ou escolheu outra
/// conta. Sem rede, lança (quem chama avisa e não apaga).
Future<bool> entrarOutraVez(BuildContext context, WidgetRef ref) async {
  final perfil = ref.read(contaProvider).perfil;
  if (perfil == null) return false;
  final email = perfil.email;
  final forma =
      perfil.entrada ??
      (email == null ? FormaEntrada.google : FormaEntrada.email);
  switch (forma) {
    case FormaEntrada.google || FormaEntrada.facebook:
      final rede = RedeSocial.values.byName(forma.name);
      final sessao = await ref
          .read(servicoAutenticacaoProvider)
          .entrarComRede(rede);
      if (sessao == null) return false;
      final outro = sessao.email;
      final mesma =
          email == null ||
          outro == null ||
          Email.limpo(outro) == Email.limpo(email);
      if (!mesma && context.mounted) {
        avisarFalha(context, 'Essa não é a conta com que entraste.');
      }
      return mesma;
    case FormaEntrada.email:
      final certo = await abrirFolha<bool>(
        context,
        titulo: 'Confirma que és tu',
        conteudo: (_) => const _FolhaPassword(),
      );
      return certo ?? false;
  }
}

/// A password outra vez, numa folha. Sem rede, o aviso fica na folha.
class _FolhaPassword extends ConsumerStatefulWidget {
  const _FolhaPassword();

  @override
  ConsumerState<_FolhaPassword> createState() => _EstadoFolhaPassword();
}

class _EstadoFolhaPassword extends ConsumerState<_FolhaPassword> {
  final _password = TextEditingController();
  var _tentou = false;
  var _aConfirmar = false;
  ErroConta? _falha;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    setState(() => _tentou = true);
    if (_password.text.isEmpty || _aConfirmar) return;
    setState(() {
      _aConfirmar = true;
      _falha = null;
    });
    try {
      await ref
          .read(servicoAutenticacaoProvider)
          .confirmarPassword(_password.text);
    } on Object catch (erro) {
      if (mounted) {
        setState(() {
          _aConfirmar = false;
          _falha = erro is ErroConta
              ? erro
              : const ErroConta(FalhaConta.semInternet);
        });
      }
      return;
    }
    if (mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Para apagar a conta, escreve a tua password.',
              style: context.letra.corpo.copyWith(fontSize: 16, height: 1.45),
            ),
            const SizedBox(height: 18),
            CampoConta(
              rotulo: 'Password',
              controller: _password,
              tipo: TipoCampo.password,
              autofocus: true,
              erro:
                  _falha?.texto ??
                  (_tentou && _password.text.isEmpty
                      ? 'Escreve a password.'
                      : null),
              accaoTeclado: TextInputAction.done,
              onChanged: (_) => setState(() => _falha = null),
              onEnviar: _confirmar,
            ),
            const SizedBox(height: 24),
            BotaoConta(
              'Confirmar',
              aEspera: _aConfirmar,
              textoEspera: 'A confirmar',
              onTap: _confirmar,
            ),
          ],
        ),
      ),
    );
  }
}
