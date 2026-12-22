import 'package:dondza/core/account/controlador_conta.dart';
import 'package:dondza/core/account/meta_diaria.dart';
import 'package:dondza/core/account/perfil.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:dondza/core/account/telemovel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Telemovel', () {
    test('aceita só números de Moçambique (82–87, 9 algarismos)', () {
      expect(Telemovel.isValid('84 123 4567'), isTrue);
      expect(Telemovel.isValid('871234567'), isTrue);
      expect(Telemovel.isValid('81 123 4567'), isFalse);
      expect(Telemovel.isValid('84 123 456'), isFalse);
    });

    test('formata como no design', () {
      expect(Telemovel.format('841234567'), '84 123 4567');
      expect(Telemovel.format('8412'), '84 12');
      expect(Telemovel.international('841234567'), '+258 84 123 4567');
    });
  });

  group('Perfil', () {
    test('primeiro nome e iniciais', () {
      const ana = Perfil(name: ' Ana  Macuácua ');
      expect(ana.firstName, 'Ana');
      expect(ana.initials, 'AM');
    });

    test('ida e volta em JSON', () {
      const ana = Perfil(
        name: 'Ana Macuácua',
        phone: '841234567',
        goal: MetaDiaria.serio,
        reminder: false,
      );
      final copy = Perfil.fromJson(ana.toJson());
      expect(copy.name, ana.name);
      expect(copy.phone, ana.phone);
      expect(copy.goal, MetaDiaria.serio);
      expect(copy.reminder, isFalse);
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

    test('criar conta guarda-a e marca «acabado de criar»', () {
      container
          .read(contaProvider.notifier)
          .create(const Perfil(name: 'Ana Macuácua'));
      final state = container.read(contaProvider);
      expect(state.signedIn, isTrue);
      expect(state.justCreated, isTrue);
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
