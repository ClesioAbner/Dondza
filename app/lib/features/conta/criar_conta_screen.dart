import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/email.dart';
import '../../core/conta/regras_conta.dart';
import '../../core/conta/repositorio_conta.dart';
import '../../core/conta/servico_autenticacao.dart';
import '../../design/design.dart';
import 'acoes_conta.dart';
import 'widgets/campos_conta.dart';
import 'widgets/pagina_conta.dart';

/// Criar conta (`1-criar-conta`): o Google e o Facebook primeiro; depois o
/// nome, o e-mail e a password na mesma página.
///
/// Os erros só aparecem depois de sair do campo ou de tocar no botão. O
/// e-mail com um fim que parece engano mostra «Querias dizer gmail.com?»,
/// sem impedir. Um e-mail que já tem conta mostra «Entrar nela», sem dizer
/// de que forma a conta foi criada.
class EcraCriarConta extends ConsumerStatefulWidget {
  const EcraCriarConta({super.key, this.email});

  /// O e-mail escrito em Entrar.
  final String? email;

  static const erroNome = 'Escreve o teu nome, com 2 letras ou mais.';
  static const erroEmail = 'Escreve o e-mail todo, como ana@gmail.com.';
  static const ajudaPassword = 'Pelo menos 8 letras ou números.';
  static const passwordFacil = 'Essa é fácil de adivinhar. Inventa outra.';

  @override
  ConsumerState<EcraCriarConta> createState() => _EstadoCriarConta();
}

enum _Campo { nome, email, password }

class _EstadoCriarConta extends ConsumerState<EcraCriarConta> {
  final _nome = TextEditingController();
  late final _email = TextEditingController(text: widget.email);
  final _password = TextEditingController();
  final _focos = {for (final campo in _Campo.values) campo: FocusNode()};

  /// Os campos de onde a pessoa já saiu: só esses mostram erros.
  final _vistos = <_Campo>{};
  var _aCriar = false;

  /// 0: o Google está a responder; 1: o Facebook.
  int? _aEntrar;
  ErroConta? _falha;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _password.dispose();
    for (final foco in _focos.values) {
      foco.dispose();
    }
    super.dispose();
  }

  String? _erroNome() =>
      RegrasConta.nomeValido(_nome.text) ? null : EcraCriarConta.erroNome;

  String? _erroEmail() =>
      Email.valido(_email.text) ? null : EcraCriarConta.erroEmail;

  bool _passwordCurta() => !RegrasConta.passwordComprida(_password.text);

  String? _erroPassword() =>
      !_passwordCurta() &&
          RegrasConta.passwordFacil(_password.text, email: _email.text)
      ? EcraCriarConta.passwordFacil
      : null;

  bool get _ocupado => _aCriar || _aEntrar != null;

  void _saiu(_Campo campo) {
    if (!mounted) return;
    setState(() => _vistos.add(campo));
  }

  Future<void> _criar() async {
    setState(() => _vistos.addAll(_Campo.values));
    final primeiroErrado = [
      if (_erroNome() != null) _Campo.nome,
      if (_erroEmail() != null) _Campo.email,
      if (_passwordCurta() || _erroPassword() != null) _Campo.password,
    ].firstOrNull;
    if (primeiroErrado != null) {
      _focos[primeiroErrado]!.requestFocus();
      return;
    }
    setState(() {
      _aCriar = true;
      _falha = null;
    });
    final Sessao sessao;
    try {
      sessao = await ref
          .read(servicoAutenticacaoProvider)
          .criarComEmail(
            nome: _nome.text,
            email: Email.limpo(_email.text),
            password: _password.text,
          );
    } on ErroConta catch (erro) {
      if (mounted) {
        setState(() {
          _aCriar = false;
          _falha = erro;
        });
      }
      return;
    } on Object {
      if (mounted) {
        setState(() {
          _aCriar = false;
          _falha = const ErroConta(FalhaConta.semInternet);
        });
      }
      return;
    }
    if (mounted) ref.seguirSessao(context, sessao);
  }

  Future<void> _rede(RedeSocial rede) async {
    setState(() {
      _aEntrar = rede.index;
      _falha = null;
    });
    final Sessao? sessao;
    try {
      sessao = await ref.read(servicoAutenticacaoProvider).entrarComRede(rede);
    } on Object catch (erro) {
      if (mounted) {
        setState(() {
          _aEntrar = null;
          _falha = erro is ErroConta
              ? erro
              : const ErroConta(FalhaConta.semInternet);
        });
      }
      return;
    }
    if (!mounted) return;
    // Cancelar no Google volta ao formulário, sem mensagem.
    if (sessao == null) {
      setState(() => _aEntrar = null);
      return;
    }
    ref.seguirSessao(context, sessao);
  }

  void _irParaEntrar() =>
      context.pushReplacement(Rotas.entrar, extra: Email.limpo(_email.text));

  @override
  Widget build(BuildContext context) {
    final falha = _falha;
    final emailUsado = falha?.falha == FalhaConta.emailJaUsado;
    final sugestao = Email.sugestao(_email.text);
    final erroEmail = emailUsado
        ? falha!.texto
        : (_vistos.contains(_Campo.email) ? _erroEmail() : null);
    final passwordVista = _vistos.contains(_Campo.password);

    return PaginaConta(
      titulo: 'Cria a\ntua conta',
      pose: PoseDondo.ola,
      altura: PaginaConta.alturaCriar,
      margemTopo: 20,
      onVoltar: () => context.voltarOuIr(Rotas.capa),
      rodape: RodapeConta(
        pergunta: 'Já tens conta?',
        ligacao: 'Entrar',
        onTap: _ocupado ? null : _irParaEntrar,
      ),
      corpo: [
        BotoesRedes(
          onGoogle: () => _rede(RedeSocial.google),
          onFacebook: () => _rede(RedeSocial.facebook),
          aEntrar: _aEntrar,
          desligados: _aCriar,
        ),
        const SizedBox(height: 14),
        const DivisorConta('ou com o e-mail'),
        const SizedBox(height: 11),
        AutofillGroup(
          child: IgnorePointer(
            ignoring: _ocupado,
            child: Opacity(
              opacity: _ocupado ? 0.5 : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CampoConta(
                    rotulo: 'Nome',
                    controller: _nome,
                    tipo: TipoCampo.nome,
                    focusNode: _focos[_Campo.nome],
                    erro: _vistos.contains(_Campo.nome) ? _erroNome() : null,
                    onChanged: (_) => setState(() {}),
                    onSair: () => _saiu(_Campo.nome),
                    onEnviar: _focos[_Campo.email]!.requestFocus,
                  ),
                  const SizedBox(height: 15),
                  CampoConta(
                    rotulo: 'E-mail',
                    controller: _email,
                    tipo: TipoCampo.email,
                    focusNode: _focos[_Campo.email],
                    erro: erroEmail,
                    ligacaoErro: emailUsado
                        ? (texto: 'Entrar nela', onTap: _irParaEntrar)
                        : null,
                    depois: sugestao != null && erroEmail == null
                        ? SugestaoEmail(
                            sugestao,
                            onTap: () => setState(() {
                              _email.text = Email.corrigido(_email.text);
                            }),
                          )
                        : null,
                    onChanged: (_) => setState(() {
                      if (emailUsado) _falha = null;
                    }),
                    onSair: () => _saiu(_Campo.email),
                    onEnviar: _focos[_Campo.password]!.requestFocus,
                  ),
                  const SizedBox(height: 15),
                  CampoConta(
                    rotulo: 'Password',
                    controller: _password,
                    tipo: TipoCampo.passwordNova,
                    focusNode: _focos[_Campo.password],
                    erro: passwordVista ? _erroPassword() : null,
                    ajuda: EcraCriarConta.ajudaPassword,
                    ajudaErrada: passwordVista && _passwordCurta(),
                    accaoTeclado: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onSair: () => _saiu(_Campo.password),
                    onEnviar: _criar,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (falha != null && !emailUsado) AvisoConta(falha.texto),
        const SizedBox(height: 16),
        BotaoConta(
          'Criar conta',
          aEspera: _aCriar,
          textoEspera: 'A criar a conta',
          onTap: _ocupado ? null : _criar,
        ),
        const SizedBox(height: 12),
        const TermosConta(),
      ],
    );
  }
}
