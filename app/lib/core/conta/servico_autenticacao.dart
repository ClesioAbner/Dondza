import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../apoio.dart';
import 'email.dart';
import 'forma_entrada.dart';
import 'perfil.dart';
import 'repositorio_conta.dart';

/// Porque não deu para entrar ou criar a conta. [texto] é o que o ecrã
/// mostra por baixo do campo.
///
/// O Firebase dá o mesmo erro para o e-mail e para a password: nunca se
/// diz qual dos dois está errado, nem se o e-mail tem conta.
enum FalhaConta {
  credenciais(
    'E-mail ou password errados. Se criaste a conta com o Google, usa o '
    'botão do Google.',
  ),
  emailJaUsado('Já há uma conta com este e-mail.'),
  muitasTentativas(
    'Tentaste muitas vezes. Espera um pouco ou cria outra password.',
  ),
  contaParada('Esta conta está parada. Escreve-nos para ${Apoio.email}.'),
  muitaGente('Há muita gente a entrar agora. Tenta daqui a pouco.'),
  semInternet('Sem internet. O que escreveste não se perdeu.'),

  /// O mesmo e-mail já entra por outra forma («Já tens conta com o
  /// Google. Entra por aí.»): o texto vem de [ErroConta.texto].
  outraForma('');

  const FalhaConta(this._texto);

  final String _texto;
}

/// A falha de um pedido ao serviço de entrar.
class ErroConta implements Exception {
  const ErroConta(this.falha, {this.forma});

  final FalhaConta falha;

  /// Com [FalhaConta.outraForma]: a forma com que a conta já entra.
  final FormaEntrada? forma;

  String get texto => switch ((falha, forma)) {
    (FalhaConta.outraForma, final forma?) =>
      'Já tens conta com o ${forma.nome}. Entra por aí.',
    _ => falha._texto,
  };

  @override
  String toString() => 'ErroConta(${falha.name})';
}

/// Quem acabou de entrar no serviço (o Firebase).
@immutable
class Sessao {
  const Sessao({
    required this.forma,
    this.nome,
    this.email,
    this.perfil,
    this.emailPorConfirmar = false,
  });

  final FormaEntrada forma;

  /// O nome que veio do Google ou do Facebook, ou o escrito ao criar a
  /// conta. O Google pode não o dar.
  final String? nome;

  /// O Facebook pode não o dar.
  final String? email;

  /// A conta que já existia (`GET /v1/eu`); `null` numa conta nova.
  final Perfil? perfil;

  /// Entrou com e-mail e password e ainda não confirmou o endereço.
  final bool emailPorConfirmar;
}

/// Entrar, criar conta e recuperar a password. A password só passa por
/// aqui: nunca vai para a nossa API, nem para registos.
///
/// O Firebase ainda não está ligado: a app usa [ServicoAutenticacaoFalso].
/// A versão verdadeira entra sem mexer nos ecrãs.
abstract interface class ServicoAutenticacao {
  /// Google ou Facebook: se já há conta, entra; se não, cria. `null` se a
  /// pessoa desistiu na janela da rede.
  Future<Sessao?> entrarComRede(RedeSocial rede);

  /// `createUserWithEmailAndPassword`, depois `sendEmailVerification`, em
  /// português.
  Future<Sessao> criarComEmail({
    required String nome,
    required String email,
    required String password,
  });

  /// `signInWithEmailAndPassword`.
  Future<Sessao> entrarComEmail(String email, String password);

  /// `sendPasswordResetEmail`, em português. Responde igual haja conta ou
  /// não: quem pede não fica a saber se o e-mail existe.
  Future<void> mandarLinkPassword(String email);

  /// Manda outra vez o e-mail para confirmar o endereço.
  Future<void> mandarConfirmacao();

  /// `reload()`: `true` se a pessoa já carregou no link do e-mail.
  Future<bool> emailConfirmado();

  /// Pede a password outra vez (mudar o e-mail, apagar a conta).
  Future<void> confirmarPassword(String password);

  /// `verifyBeforeUpdateEmail`: o endereço só muda quando a pessoa
  /// carregar no link que vai para o [novo]. Pede a [password] antes.
  Future<void> mudarEmail({required String novo, required String password});

  /// Termina a sessão no serviço.
  Future<void> sair();
}

/// Sem Firebase: a conta de exemplo dos ecrãs (a «Ana Macuácua») entra com
/// o Google, o Facebook ou o e-mail dela; as contas criadas com e-mail
/// ficam neste telemóvel (só o e-mail e o nome, **nunca a password**), e
/// qualquer password de 8 ou mais serve, menos [passwordErrada].
///
/// Nos testes, [falhaSeguinte] faz o próximo pedido falhar e [desistir]
/// faz a janela do Google ou do Facebook fechar sem conta.
class ServicoAutenticacaoFalso implements ServicoAutenticacao {
  ServicoAutenticacaoFalso(SharedPreferencesWithCache this._prefs);

  /// Só em memória (testes).
  ServicoAutenticacaoFalso.emMemoria() : _prefs = null;

  static const chave = 'dondza.contas-exemplo.v1';

  /// A password que os exemplos dão como errada.
  static const passwordErrada = 'errada123';

  final SharedPreferencesWithCache? _prefs;
  final _memoria = <String, String>{};
  final _confirmados = <String>{};
  String? _actual;

  /// O próximo pedido falha com esta falha (e ela apaga-se).
  FalhaConta? falhaSeguinte;

  /// A janela do Google ou do Facebook fecha sem escolher conta.
  bool desistir = false;

  /// Os e-mails para onde se mandou o link da password (testes).
  final linksPassword = <String>[];

  /// Quantas vezes se mandou o e-mail de confirmação (testes).
  var confirmacoes = 0;

  static String get _exemplo => RepositorioContaFalso.emailExemplo;

  /// As contas criadas com e-mail neste telemóvel: e-mail → nome.
  Map<String, String> get _contas {
    final texto = _prefs?.getString(chave);
    if (texto == null) return _memoria;
    try {
      return (jsonDecode(texto) as Map<String, Object?>).cast();
    } on Object catch (erro) {
      debugPrint('Contas de exemplo inválidas, a ignorar: $erro');
      return _memoria;
    }
  }

  Future<void> _guardar(Map<String, String> contas) async {
    final prefs = _prefs;
    if (prefs == null) {
      _memoria
        ..clear()
        ..addAll(contas);
    } else {
      await prefs.setString(chave, jsonEncode(contas));
    }
  }

  /// Faz de conta que a pessoa carregou no link do e-mail (testes).
  void confirmar(String email) => _confirmados.add(Email.limpo(email));

  void _talvezFalhar() {
    final falha = falhaSeguinte;
    if (falha == null) return;
    falhaSeguinte = null;
    throw ErroConta(falha);
  }

  @override
  Future<Sessao?> entrarComRede(RedeSocial rede) async {
    _talvezFalhar();
    if (desistir) return null;
    final email = rede == RedeSocial.google ? _exemplo : null;
    _actual = email;
    return Sessao(
      forma: rede.forma,
      nome: RepositorioContaFalso.nomeExemplo,
      email: email,
      perfil: RepositorioContaFalso.exemplo,
    );
  }

  @override
  Future<Sessao> criarComEmail({
    required String nome,
    required String email,
    required String password,
  }) async {
    _talvezFalhar();
    final endereco = Email.limpo(email);
    final contas = _contas;
    if (endereco == _exemplo || contas.containsKey(endereco)) {
      throw const ErroConta(FalhaConta.emailJaUsado);
    }
    await _guardar({...contas, endereco: nome.trim()});
    _actual = endereco;
    confirmacoes++;
    return Sessao(
      forma: FormaEntrada.email,
      nome: nome.trim(),
      email: endereco,
      emailPorConfirmar: true,
    );
  }

  @override
  Future<Sessao> entrarComEmail(String email, String password) async {
    _talvezFalhar();
    final endereco = Email.limpo(email);
    final nome = endereco == _exemplo
        ? RepositorioContaFalso.nomeExemplo
        : _contas[endereco];
    if (nome == null || !_passwordCerta(password)) {
      throw const ErroConta(FalhaConta.credenciais);
    }
    _actual = endereco;
    final porConfirmar =
        endereco != _exemplo && !_confirmados.contains(endereco);
    final perfil = endereco == _exemplo
        ? RepositorioContaFalso.exemplo
        : Perfil(nome: nome, email: endereco, emailPorConfirmar: porConfirmar);
    return Sessao(
      forma: FormaEntrada.email,
      nome: nome,
      email: endereco,
      perfil: perfil,
      emailPorConfirmar: porConfirmar,
    );
  }

  bool _passwordCerta(String password) =>
      password.length >= 8 && password != passwordErrada;

  @override
  Future<void> mandarLinkPassword(String email) async {
    _talvezFalhar();
    linksPassword.add(Email.limpo(email));
  }

  @override
  Future<void> mandarConfirmacao() async {
    _talvezFalhar();
    confirmacoes++;
  }

  @override
  Future<bool> emailConfirmado() async {
    _talvezFalhar();
    final actual = _actual;
    return actual != null && _confirmados.contains(actual);
  }

  @override
  Future<void> confirmarPassword(String password) async {
    _talvezFalhar();
    if (!_passwordCerta(password)) {
      throw const ErroConta(FalhaConta.credenciais);
    }
  }

  @override
  Future<void> mudarEmail({
    required String novo,
    required String password,
  }) async {
    await confirmarPassword(password);
    confirmacoes++;
  }

  @override
  Future<void> sair() async => _actual = null;
}

/// Sem override, a versão a fingir só em memória. A `main.dart` dá-lhe as
/// preferências; o Firebase entra aqui quando estiver ligado.
final servicoAutenticacaoProvider = Provider<ServicoAutenticacao>(
  (_) => ServicoAutenticacaoFalso.emMemoria(),
);
