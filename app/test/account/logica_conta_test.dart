import 'package:dondza/core/account/controlador_conta.dart';
import 'package:dondza/core/account/email.dart';
import 'package:dondza/core/account/forma_entrada.dart';
import 'package:dondza/core/account/perfil.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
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
      const ana = Perfil(name: ' Ana  Macuácua ');
      expect(ana.firstName, 'Ana');
      expect(ana.identificador, ' Ana  Macuácua ');
      expect(
        const Perfil(name: 'Ana', email: 'ana@gmail.com').identificador,
        'ana@gmail.com',
      );
    });

    test('ida e volta em JSON', () {
      const ana = Perfil(
        name: 'Ana Macuácua',
        email: 'ana@gmail.com',
        reminder: false,
        entrada: FormaEntrada.facebook,
        avisosDesafios: false,
      );
      final copy = Perfil.fromJson(ana.toJson());
      expect(copy.name, ana.name);
      expect(copy.email, ana.email);
      expect(copy.reminder, isFalse);
      expect(copy.entrada, FormaEntrada.facebook);
      expect(copy.avisosDesafios, isFalse);
    });

    test('um perfil guardado antes destas definições abre na mesma', () {
      final antigo = Perfil.fromJson(const {
        'name': 'Ana',
        'email': 'ana@gmail.com',
      });
      expect(antigo.entrada, isNull);
      expect(antigo.avisosDesafios, isTrue);
      expect(FormaEntrada.deNome('pombo'), isNull);
    });
  });

  group('ControladorConta', () {
    late ProviderContainer container;
    late RepositorioContaFalso repository;

    setUp(() {
      repository = RepositorioContaFalso.inMemory();
      container = ProviderContainer(
        overrides: [repositorioContaProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
    });

    test('criar conta guarda-a e entra', () {
      container
          .read(contaProvider.notifier)
          .create(const Perfil(name: 'Ana Macuácua'));
      final state = container.read(contaProvider);
      expect(state.signedIn, isTrue);
      expect(repository.load()?.name, 'Ana Macuácua');
    });

    test('sair termina a sessão e apaga o perfil guardado', () {
      final account = container.read(contaProvider.notifier)
        ..signIn(const Perfil(name: 'Ana Macuácua'))
        ..signOut();
      expect(container.read(contaProvider).signedIn, isFalse);
      expect(repository.load(), isNull);
      expect(account, isNotNull);
    });
  });
}
