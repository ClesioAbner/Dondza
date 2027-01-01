import 'package:dondza/core/conta/email.dart';
import 'package:dondza/core/conta/forma_entrada.dart';
import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/core/conta/regras_conta.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/conta/servico_autenticacao.dart';
import 'package:dondza/core/conta/ultima_conta.dart';
import 'package:dondza/design/avatares.dart';
import 'package:flutter_test/flutter_test.dart';

/// As regras de entrar com e-mail e password, sem ecrãs.
void main() {
  group('RegrasConta', () {
    test('o nome tem de 2 a 40 letras, sem contar os espaços das pontas', () {
      expect(RegrasConta.nomeValido(' A '), isFalse);
      expect(RegrasConta.nomeValido('Zé'), isTrue);
      expect(RegrasConta.nomeValido('A' * 40), isTrue);
      expect(RegrasConta.nomeValido('A' * 41), isFalse);
    });

    test('a password tem pelo menos 8', () {
      expect(RegrasConta.passwordComprida('1234567'), isFalse);
      expect(RegrasConta.passwordComprida('marrar27'), isTrue);
    });

    test('as passwords fáceis não servem', () {
      expect(RegrasConta.passwordFacil('12345678'), isTrue);
      expect(RegrasConta.passwordFacil('PASSWORD'), isTrue);
      expect(RegrasConta.passwordFacil('aaaaaaaaa'), isTrue);
      expect(
        RegrasConta.passwordFacil(
          'ayrton@gmail.com',
          email: 'Ayrton@Gmail.com',
        ),
        isTrue,
      );
      expect(
        RegrasConta.passwordFacil('ayrtonmz', email: 'ayrtonmz@gmail.com'),
        isTrue,
      );
      expect(
        RegrasConta.passwordFacil('marrar2027', email: 'ayrton@gmail.com'),
        isFalse,
      );
    });
  });

  group('Email', () {
    test('sugere o fim certo nos enganos comuns', () {
      expect(Email.sugestao('tomas@gmial.com'), 'gmail.com');
      expect(Email.sugestao(' Tomas@HOTMAL.com '), 'hotmail.com');
      expect(Email.sugestao('tomas@gmail.com'), isNull);
      expect(Email.sugestao('gmial.com'), isNull);
    });

    test('corrigido troca só o fim', () {
      expect(Email.corrigido('Tomas.Cossa@gmial.com'), 'tomas.cossa@gmail.com');
      expect(Email.corrigido('tomas@sapo.mz'), 'tomas@sapo.mz');
    });
  });

  group('UltimaConta', () {
    const ayrton = Perfil(
      nome: 'Ayrton Macamo',
      email: 'ayrton@gmail.com',
      entrada: FormaEntrada.email,
      avatar: EscolhaAvatar(avatar: 'a01', pele: 2),
    );

    test('guarda só o primeiro nome, a cara e a forma', () {
      final ultima = UltimaConta.de(ayrton);
      expect(ultima.nome, 'Ayrton');
      expect(ultima.forma, FormaEntrada.email);
      expect(ultima.email, 'ayrton@gmail.com');
      expect(ultima.avatar?.avatar, 'a01');
      expect(ultima.frase, 'Da última vez usaste o e-mail.');
    });

    test('com o Google, não guarda o e-mail', () {
      final ultima = UltimaConta.de(
        ayrton.copyWith(entrada: FormaEntrada.google),
      );
      expect(ultima.email, isNull);
      expect(ultima.frase, 'Da última vez usaste o Google.');
    });

    test('ida e volta pelo JSON, sem password', () {
      final ultima = UltimaConta.de(ayrton);
      final json = ultima.toJson();
      expect(json.keys, isNot(contains('password')));
      expect(UltimaConta.fromJson(json), ultima);
    });

    test('um JSON que não se percebe dá null', () {
      expect(UltimaConta.fromJson({'nome': 'Ayrton'}), isNull);
      expect(UltimaConta.fromJson({'nome': 1, 'forma': 'google'}), isNull);
    });

    test('o repositório lembra e esquece', () async {
      final conta = RepositorioContaFalso.emMemoria();
      expect(conta.ultima(), isNull);
      await conta.lembrar(UltimaConta.de(ayrton));
      expect(conta.ultima()?.nome, 'Ayrton');
      await conta.lembrar(null);
      expect(conta.ultima(), isNull);
    });
  });

  group('ServicoAutenticacaoFalso', () {
    test('criar com e-mail deixa o e-mail por confirmar', () async {
      final servico = ServicoAutenticacaoFalso.emMemoria();
      final sessao = await servico.criarComEmail(
        nome: ' Tomás ',
        email: ' Tomas@Gmail.com',
        password: 'marrar2027',
      );
      expect(sessao.nome, 'Tomás');
      expect(sessao.email, 'tomas@gmail.com');
      expect(sessao.perfil, isNull);
      expect(sessao.emailPorConfirmar, isTrue);
      expect(servico.confirmacoes, 1);
      expect(await servico.emailConfirmado(), isFalse);
      servico.confirmar('tomas@gmail.com');
      expect(await servico.emailConfirmado(), isTrue);
    });

    test('o mesmo e-mail não cria duas contas', () async {
      final servico = ServicoAutenticacaoFalso.emMemoria();
      await expectLater(
        servico.criarComEmail(
          nome: 'Ana',
          email: RepositorioContaFalso.emailExemplo,
          password: 'marrar2027',
        ),
        throwsA(
          isA<ErroConta>().having(
            (erro) => erro.falha,
            'falha',
            FalhaConta.emailJaUsado,
          ),
        ),
      );
    });

    test('entrar: a password errada e o e-mail sem conta dão o mesmo erro', () {
      final servico = ServicoAutenticacaoFalso.emMemoria();
      final credenciais = throwsA(
        isA<ErroConta>().having(
          (erro) => erro.falha,
          'falha',
          FalhaConta.credenciais,
        ),
      );
      expect(
        servico.entrarComEmail(
          RepositorioContaFalso.emailExemplo,
          ServicoAutenticacaoFalso.passwordErrada,
        ),
        credenciais,
      );
      expect(
        servico.entrarComEmail('ninguem@gmail.com', 'marrar2027'),
        credenciais,
      );
    });

    test('a conta de exemplo entra com o perfil dela', () async {
      final servico = ServicoAutenticacaoFalso.emMemoria();
      final sessao = await servico.entrarComEmail(
        ' Ana.Macuacua@gmail.com',
        'marrar2027',
      );
      expect(sessao.perfil, RepositorioContaFalso.exemplo);
      expect(sessao.emailPorConfirmar, isFalse);
    });

    test('o link da password responde igual haja conta ou não', () async {
      final servico = ServicoAutenticacaoFalso.emMemoria();
      await servico.mandarLinkPassword('ninguem@gmail.com');
      expect(servico.linksPassword, ['ninguem@gmail.com']);
    });

    test('falhaSeguinte falha uma vez só', () async {
      final servico = ServicoAutenticacaoFalso.emMemoria()
        ..falhaSeguinte = FalhaConta.muitaGente;
      await expectLater(
        servico.mandarLinkPassword('ana@gmail.com'),
        throwsA(isA<ErroConta>()),
      );
      await servico.mandarLinkPassword('ana@gmail.com');
      expect(servico.linksPassword, hasLength(1));
    });

    test('com outra forma, o texto diz qual', () {
      expect(
        const ErroConta(
          FalhaConta.outraForma,
          forma: FormaEntrada.google,
        ).texto,
        'Já tens conta com o Google. Entra por aí.',
      );
    });
  });
}
