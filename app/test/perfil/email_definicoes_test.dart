import 'package:dondza/core/account/email.dart';
import 'package:dondza/core/settings/definicoes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Email.escondido mostra só o princípio e o domínio (Definições)', () {
    expect(Email.escondido('ana.macuacua@gmail.com'), 'an•••@gmail.com');
    expect(Email.escondido(' A@Gmail.com'), 'a•••@gmail.com');
  });

  test('Definicoes: JSON de ida e volta, com os valores do design', () {
    const changed = Definicoes(
      whoCanChallenge: QuemDesafia.ninguem,
      showInLeague: false,
    );
    final back = Definicoes.fromJson(changed.toJson());
    expect(back.whoCanChallenge, QuemDesafia.ninguem);
    expect(back.showInLeague, isFalse);
    expect(back.friendsOnlyProfile, isTrue);

    // Um ficheiro antigo sem chaves usa os valores por omissão.
    final empty = Definicoes.fromJson(const {});
    expect(empty.whoCanChallenge, QuemDesafia.amigos);
    expect(empty.showGrade, isFalse);
  });
}
