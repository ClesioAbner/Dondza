import 'package:dondza/core/conta/email.dart';
import 'package:dondza/core/definicoes/definicoes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Email.escondido mostra só o princípio e o domínio (Definições)', () {
    expect(Email.escondido('ana.macuacua@gmail.com'), 'an•••@gmail.com');
    expect(Email.escondido(' A@Gmail.com'), 'a•••@gmail.com');
  });

  test('Definicoes: JSON de ida e volta, com os valores do design', () {
    const changed = Definicoes(
      quemDesafia: QuemDesafia.ninguem,
      mostrarNaLiga: false,
    );
    final back = Definicoes.fromJson(changed.toJson());
    expect(back.quemDesafia, QuemDesafia.ninguem);
    expect(back.mostrarNaLiga, isFalse);
    expect(back.perfilSoAmigos, isTrue);

    // Um ficheiro antigo sem chaves usa os valores por omissão.
    final empty = Definicoes.fromJson(const {});
    expect(empty.quemDesafia, QuemDesafia.amigos);
    expect(empty.mostrarClasse, isFalse);
  });
}
