import 'package:dondza/core/account/account_controller.dart';
import 'package:dondza/core/account/account_repository.dart';
import 'package:dondza/core/account/daily_goal.dart';
import 'package:dondza/core/account/phone_number.dart';
import 'package:dondza/core/account/profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PhoneNumber', () {
    test('aceita só números de Moçambique (82–87, 9 algarismos)', () {
      expect(PhoneNumber.isValid('84 123 4567'), isTrue);
      expect(PhoneNumber.isValid('871234567'), isTrue);
      expect(PhoneNumber.isValid('81 123 4567'), isFalse);
      expect(PhoneNumber.isValid('84 123 456'), isFalse);
    });

    test('formata como no design', () {
      expect(PhoneNumber.format('841234567'), '84 123 4567');
      expect(PhoneNumber.format('8412'), '84 12');
      expect(PhoneNumber.international('841234567'), '+258 84 123 4567');
    });
  });

  group('Profile', () {
    test('primeiro nome e iniciais', () {
      const ana = Profile(name: ' Ana  Macuácua ');
      expect(ana.firstName, 'Ana');
      expect(ana.initials, 'AM');
    });

    test('ida e volta em JSON', () {
      const ana = Profile(
        name: 'Ana Macuácua',
        phone: '841234567',
        goal: DailyGoal.serio,
        reminder: false,
      );
      final copy = Profile.fromJson(ana.toJson());
      expect(copy.name, ana.name);
      expect(copy.phone, ana.phone);
      expect(copy.goal, DailyGoal.serio);
      expect(copy.reminder, isFalse);
    });
  });

  group('AccountController', () {
    late ProviderContainer container;
    late FakeAccountRepository repository;

    setUp(() {
      repository = FakeAccountRepository.inMemory();
      container = ProviderContainer(
        overrides: [accountRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
    });

    test('criar perfil guarda-o e marca «acabado de criar»', () {
      container
          .read(accountProvider.notifier)
          .create(const Profile(name: 'Ana Macuácua'));
      final state = container.read(accountProvider);
      expect(state.isGuest, isFalse);
      expect(state.justCreated, isTrue);
      expect(repository.load()?.name, 'Ana Macuácua');
    });

    test('sair volta a convidado e apaga o perfil guardado', () {
      final account = container.read(accountProvider.notifier)
        ..signIn(const Profile(name: 'Ana Macuácua'))
        ..signOut();
      expect(container.read(accountProvider).isGuest, isTrue);
      expect(repository.load(), isNull);
      expect(account, isNotNull);
    });
  });
}
