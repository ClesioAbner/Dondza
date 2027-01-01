import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/email.dart';
import '../../core/conta/repositorio_conta.dart';
import '../../core/conta/servico_autenticacao.dart';
import '../../design/design.dart';
import 'acoes_conta.dart';
import 'criar_conta_screen.dart';
import 'widgets/campos_conta.dart';
import 'widgets/pagina_conta.dart';

/// Entrar (`2-entrar`): o e-mail, a password (escondida), «Entrar» e, por
/// baixo, o Google e o Facebook.
///
/// - «A entrar»: tudo fica preso até o serviço responder.
/// - Password errada: o mesmo aviso para o e-mail e para a password (nunca
///   se diz qual está errado). O e-mail fica; a password apaga-se ao voltar
///   a escrever.
/// - Sem internet: o que foi escrito não se perde; o botão passa a
///   «Tentar outra vez».
class EcraEntrar extends ConsumerStatefulWidget {
  const EcraEntrar({super.key, this.email});

  /// O e-mail escrito em Criar conta ou em Esqueci a password.
  final String? email;

  static const erroPassword = 'Escreve a password.';

  @override
  ConsumerState<EcraEntrar> createState() => _EstadoEntrar();
}

class _EstadoEntrar extends ConsumerState<EcraEntrar> {
  late final _email = TextEditingController(text: widget.email);
  final _password = TextEditingController();
  final _focoEmail = FocusNode();
  final _focoPassword = FocusNode();
  var _vistoEmail = false;
  var _vistaPassword = false;
  var _aEntrar = false;
  int? _aEntrarRede;
  ErroConta? _falha;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _focoEmail.dispose();
    _focoPassword.dispose();
    super.dispose();
  }

  bool get _ocupado => _aEntrar || _aEntrarRede != null;

  String? get _erroEmail => _vistoEmail && !Email.valido(_email.text)
      ? EcraCriarConta.erroEmail
      : null;

  Future<void> _entrar() async {
    setState(() {
      _vistoEmail = true;
      _vistaPassword = true;
    });
    if (!Email.valido(_email.text)) {
      _focoEmail.requestFocus();
      return;
    }
    if (_password.text.isEmpty) {
      _focoPassword.requestFocus();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _aEntrar = true;
      _falha = null;
    });
    final Sessao sessao;
    try {
      sessao = await ref
          .read(servicoAutenticacaoProvider)
          .entrarComEmail(Email.limpo(_email.text), _password.text);
    } on Object catch (erro) {
      if (!mounted) return;
      setState(() {
        _aEntrar = false;
        _falha = erro is ErroConta
            ? erro
            : const ErroConta(FalhaConta.semInternet);
      });
      if (_falha?.falha == FalhaConta.credenciais) {
        // A password fica escolhida: o próximo toque no teclado apaga-a.
        _password.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _password.text.length,
        );
      }
      return;
    }
    if (mounted) ref.seguirSessao(context, sessao);
  }

  Future<void> _rede(RedeSocial rede) async {
    setState(() {
      _aEntrarRede = rede.index;
      _falha = null;
    });
    final Sessao? sessao;
    try {
      sessao = await ref.read(servicoAutenticacaoProvider).entrarComRede(rede);
    } on Object catch (erro) {
      if (mounted) {
        setState(() {
          _aEntrarRede = null;
          _falha = erro is ErroConta
              ? erro
              : const ErroConta(FalhaConta.semInternet);
        });
      }
      return;
    }
    if (!mounted) return;
    if (sessao == null) {
      setState(() => _aEntrarRede = null);
      return;
    }
    ref.seguirSessao(context, sessao);
  }

  @override
  Widget build(BuildContext context) {
    final falha = _falha;
    final semRede = falha?.falha == FalhaConta.semInternet;
    final erroPassword = _vistaPassword && _password.text.isEmpty
        ? EcraEntrar.erroPassword
        : null;
    return PaginaConta(
      titulo: 'Entra na\ntua conta',
      pose: falha == null ? PoseDondo.boa : PoseDondo.ups,
      onVoltar: () => context.voltarOuIr(Rotas.capa),
      rodape: RodapeConta(
        pergunta: 'Ainda não tens conta?',
        ligacao: 'Criar conta',
        onTap: _ocupado
            ? null
            : () => context.pushReplacement(
                Rotas.criarConta,
                extra: Email.limpo(_email.text),
              ),
      ),
      corpo: [
        AutofillGroup(
          child: IgnorePointer(
            ignoring: _ocupado,
            child: Opacity(
              opacity: _ocupado ? 0.5 : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CampoConta(
                    rotulo: 'E-mail',
                    controller: _email,
                    tipo: TipoCampo.email,
                    focusNode: _focoEmail,
                    erro: _erroEmail,
                    onChanged: (_) => setState(() {}),
                    onSair: () {
                      if (mounted) setState(() => _vistoEmail = true);
                    },
                    onEnviar: _focoPassword.requestFocus,
                  ),
                  const SizedBox(height: 14),
                  CampoConta(
                    rotulo: 'Password',
                    controller: _password,
                    tipo: TipoCampo.password,
                    focusNode: _focoPassword,
                    erro: falha?.texto ?? erroPassword,
                    accao: LigacaoCampo(
                      'Esqueci a password',
                      onTap: () => context.push(
                        Rotas.esqueciPassword,
                        extra: Email.limpo(_email.text),
                      ),
                    ),
                    accaoTeclado: TextInputAction.done,
                    onChanged: (_) => setState(() {
                      if (!semRede) _falha = null;
                    }),
                    onEnviar: _entrar,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        BotaoConta(
          semRede ? 'Tentar outra vez' : 'Entrar',
          aEspera: _aEntrar,
          textoEspera: 'A entrar',
          onTap: _ocupado ? null : _entrar,
        ),
        const SizedBox(height: 16),
        const DivisorConta('ou'),
        const SizedBox(height: 16),
        BotoesRedes(
          onGoogle: () => _rede(RedeSocial.google),
          onFacebook: () => _rede(RedeSocial.facebook),
          aEntrar: _aEntrarRede,
          desligados: _aEntrar,
        ),
      ],
    );
  }
}
