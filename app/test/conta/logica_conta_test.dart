import 'package:dondza/core/conta/controlador_conta.dart';
import 'package:dondza/core/conta/email.dart';
import 'package:dondza/core/conta/forma_entrada.dart';
import 'package:dondza/core/conta/lembretes.dart';
import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Email', () {
    test('aceita algo@algo.xx, sem espaços', () {
      expect(Email.valido('ana@gmail.com'), isTrue);
      expect(Email.valido(' Ana.Macuacua@Gmail.com '), isTrue);
      expect(Email.valido('ana@gmail'), isFalse);
      expect(Email.valido('ana gmail.com'), isFalse);
      expect(Email.valido('@gmail.com'), isFalse);
    });

    test('limpa os espaços e as maiúsculas', () {
      expect(Email.limpo(' Ana@Gmail.COM '), 'ana@gmail.com');
    });
  });

  group('Perfil', () {
    test('primeiro nome e identificador', () {
      const ana = Perfil(nome: ' Ana  Macuácua ');
      expect(ana.primeiroNome, 'Ana');
      expect(ana.identificador, ' Ana  Macuácua ');
      expect(
        const Perfil(nome: 'Ana', email: 'ana@gmail.com').identificador,
        'ana@gmail.com',
      );
    });

    test('ida e volta em JSON', () {
      const ana = Perfil(
        nome: 'Ana Macuácua',
        email: 'ana@gmail.com',
        lembretes: Lembretes(ligado: false, desafios: false),
        entrada: FormaEntrada.facebook,
      );
      final copy = Perfil.fromJson(ana.toJson());
      expect(copy.nome, ana.nome);
      expect(copy.email, ana.email);
      expect(copy.lembretes.ligado, isFalse);
      expect(copy.entrada, FormaEntrada.facebook);
      expect(copy.lembretes.desafios, isFalse);
    });

    test('um perfil guardado antes destas definições abre na mesma', () {
      final antigo = Perfil.fromJson(const {
        'name': 'Ana',
        'email': 'ana@gmail.com',
      });
      expect(antigo.entrada, isNull);
      expect(antigo.lembretes.desafios, isTrue);
      expect(FormaEntrada.deNome('pombo'), isNull);
    });
  });

  group('ControladorConta', () {
    late ProviderContainer container;
    late RepositorioContaFalso repository;

    setUp(() {
      repository = RepositorioContaFalso.emMemoria();
      container = ProviderContainer(
        overrides: [repositorioContaProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
    });

    test('criar conta guarda-a e entra', () {
      container
          .read(contaProvider.notifier)
          .criar(const Perfil(nome: 'Ana Macuácua'));
      final state = container.read(contaProvider);
      expect(state.entrou, isTrue);
      expect(repository.ler()?.nome, 'Ana Macuácua');
    });

    test('sair termina a sessão e apaga o perfil guardado', () {
      final account = container.read(contaProvider.notifier)
        ..entrar(const Perfil(nome: 'Ana Macuácua'))
        ..sair();
      expect(container.read(contaProvider).entrou, isFalse);
      expect(repository.ler(), isNull);
      expect(account, isNotNull);
    });
  });
}
