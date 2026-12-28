import 'package:dondza/core/account/email.dart';
import 'package:dondza/core/progress/nivel_xp.dart';
import 'package:dondza/core/settings/definicoes.dart';
import 'package:dondza/features/profile/domain/resumo_perfil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NivelXp', () {
    test('começa no nível 1 com 0 XP', () {
      final level = NivelXp.of(0);
      expect(level.level, 1);
      expect(level.xpInLevel, 0);
      expect(level.fraction, 0);
    });

    test('3320 XP é o nível 7 com 320 de 500 (E21)', () {
      final level = NivelXp.of(3320);
      expect(level.level, 7);
      expect(level.xpInLevel, 320);
      expect(level.fraction, closeTo(0.64, 1e-9));
    });

    test('500 XP certos passam ao nível seguinte', () {
      expect(NivelXp.of(499).level, 1);
      expect(NivelXp.of(500).level, 2);
      expect(NivelXp.of(500).xpInLevel, 0);
    });

    test('XP negativo conta como 0', () {
      expect(NivelXp.of(-10).level, 1);
    });
  });

  test('Email.escondido mostra só o princípio e o domínio (E27)', () {
    expect(Email.escondido('ana.macuacua@gmail.com'), 'an•••@gmail.com');
    expect(Email.escondido(' A@Gmail.com'), 'a•••@gmail.com');
  });

  test('Definicoes: JSON de ida e volta, com os valores do design', () {
    const changed = Definicoes(
      sound: false,
      notifyDailyQuestion: true,
      whoCanChallenge: QuemDesafia.ninguem,
    );
    final back = Definicoes.fromJson(changed.toJson());
    expect(back.sound, isFalse);
    expect(back.notifyDailyQuestion, isTrue);
    expect(back.whoCanChallenge, QuemDesafia.ninguem);
    expect(back.dataSaver, isTrue);

    // Um ficheiro antigo sem chaves usa os valores por omissão.
    final empty = Definicoes.fromJson(const {});
    expect(empty.whoCanChallenge, QuemDesafia.amigos);
    expect(empty.showGrade, isFalse);
  });

  test('EstatisticaTema: abaixo de 50 % é ponto fraco', () {
    const weak = EstatisticaTema(
      category: 'fisica',
      accuracy: 41,
      answered: 61,
    );
    const ok = EstatisticaTema(category: 'cultura', accuracy: 50, answered: 9);
    expect(weak.weak, isTrue);
    expect(ok.weak, isFalse);
  });
}
