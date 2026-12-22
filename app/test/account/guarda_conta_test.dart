import 'package:dondza/app/guarda_conta.dart';
import 'package:dondza/app/rotas.dart';
import 'package:flutter_test/flutter_test.dart';

/// Só joga quem tem conta: sem sessão só se abre a capa e o login.
void main() {
  String? go(String path, {required bool signedIn}) =>
      GuardaConta.redirect(signedIn: signedIn, path: path);

  test('sem sessão, qualquer ecrã da app vai para a capa', () {
    for (final path in [
      Rotas.trilha,
      Rotas.perfil,
      Rotas.desafios,
      Rotas.pergunta,
      Rotas.categorias,
    ]) {
      expect(go(path, signedIn: false), Rotas.entrada, reason: path);
    }
  });

  test('sem sessão, a capa e o caminho para entrar abrem', () {
    for (final path in [
      Rotas.splash,
      Rotas.entrada,
      Rotas.entrar,
      Rotas.entrarNumero,
      Rotas.entrarCodigo,
      Rotas.nome,
      Rotas.meta,
    ]) {
      expect(go(path, signedIn: false), isNull, reason: path);
    }
  });

  test('com sessão, a capa e o login saltam para a trilha', () {
    for (final path in [Rotas.entrada, Rotas.entrar, Rotas.entrarNumero]) {
      expect(go(path, signedIn: true), Rotas.trilha, reason: path);
    }
    expect(go(Rotas.perfil, signedIn: true), isNull);
    expect(go(Rotas.perfilCriado, signedIn: true), isNull);
  });
}
