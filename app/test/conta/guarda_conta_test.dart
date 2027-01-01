import 'package:dondza/app/guarda_conta.dart';
import 'package:dondza/app/rotas.dart';
import 'package:flutter_test/flutter_test.dart';

/// Login obrigatório: sem sessão só se abre a entrada e o registo.
void main() {
  String? go(String path, {required bool signedIn}) =>
      GuardaConta.destino(entrou: signedIn, caminho: path);

  const entrada = [
    Rotas.capa,
    Rotas.criarConta,
    Rotas.entrar,
    Rotas.deNovo,
    Rotas.esqueciPassword,
    Rotas.verEmail,
  ];

  test('sem sessão, qualquer ecrã da app vai para a capa', () {
    for (final path in [
      Rotas.inicio,
      Rotas.perfil,
      Rotas.jogar,
      Rotas.confirmarEmail,
    ]) {
      expect(go(path, signedIn: false), Rotas.capa, reason: path);
    }
  });

  test('sem sessão, a entrada e o registo abrem', () {
    for (final path in [Rotas.raiz, ...entrada, Rotas.nome]) {
      expect(go(path, signedIn: false), isNull, reason: path);
    }
  });

  test('com sessão, a capa e as páginas de entrar saltam para o Início', () {
    for (final path in entrada) {
      expect(go(path, signedIn: true), Rotas.inicio, reason: path);
    }
    expect(go(Rotas.perfil, signedIn: true), isNull);
    expect(go(Rotas.confirmarEmail, signedIn: true), isNull);
    // O Nome cria a conta: já com sessão, não salta antes de ir ao Início.
    expect(go(Rotas.nome, signedIn: true), isNull);
    expect(go(Rotas.raiz, signedIn: true), isNull);
  });
}
