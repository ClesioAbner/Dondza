import 'package:dondza/app/guarda_conta.dart';
import 'package:dondza/app/rotas.dart';
import 'package:flutter_test/flutter_test.dart';

/// Login obrigatório: sem sessão só se abre a entrada e o registo.
void main() {
  String? go(String path, {required bool signedIn}) =>
      GuardaConta.destino(entrou: signedIn, caminho: path);

  test('sem sessão, qualquer ecrã da app vai para a capa', () {
    for (final path in [Rotas.inicio, Rotas.perfil, Rotas.jogar]) {
      expect(go(path, signedIn: false), Rotas.capa, reason: path);
    }
  });

  test('sem sessão, a entrada e o registo abrem', () {
    for (final path in [
      Rotas.splash,
      Rotas.capa,
      Rotas.email,
      Rotas.codigo,
      Rotas.nome,
    ]) {
      expect(go(path, signedIn: false), isNull, reason: path);
    }
  });

  test('com sessão, a capa e entrar saltam para o Início', () {
    for (final path in [Rotas.capa, Rotas.email, Rotas.codigo]) {
      expect(go(path, signedIn: true), Rotas.inicio, reason: path);
    }
    expect(go(Rotas.perfil, signedIn: true), isNull);
    // O Nome cria a conta: já com sessão, não salta antes de ir ao Início.
    expect(go(Rotas.nome, signedIn: true), isNull);
    expect(go(Rotas.splash, signedIn: true), isNull);
  });
}
