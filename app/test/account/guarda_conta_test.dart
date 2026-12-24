import 'package:dondza/app/guarda_conta.dart';
import 'package:dondza/app/rotas.dart';
import 'package:flutter_test/flutter_test.dart';

/// Login obrigatório: sem sessão só se abre a entrada e o registo.
void main() {
  String? go(String path, {required bool signedIn}) =>
      GuardaConta.redirect(signedIn: signedIn, path: path);

  test('sem sessão, qualquer ecrã da app vai para a capa', () {
    for (final path in [
      Rotas.inicio,
      Rotas.trilha,
      Rotas.perfil,
      Rotas.desafios,
      Rotas.pergunta,
      Rotas.categorias,
      Rotas.plano,
    ]) {
      expect(go(path, signedIn: false), Rotas.capa, reason: path);
    }
  });

  test('sem sessão, a entrada e o registo abrem', () {
    for (final path in [
      Rotas.splash,
      Rotas.capa,
      Rotas.walk(1),
      Rotas.walk(3),
      Rotas.login,
      Rotas.numero,
      Rotas.codigo,
      Rotas.criarPerfil,
      Rotas.objectivo,
      Rotas.dados,
      Rotas.aPreparar,
    ]) {
      expect(go(path, signedIn: false), isNull, reason: path);
    }
  });

  test('com sessão, a capa, a apresentação e o login saltam para o Início', () {
    for (final path in [
      Rotas.capa,
      Rotas.walk(2),
      Rotas.login,
      Rotas.numero,
      Rotas.codigo,
    ]) {
      expect(go(path, signedIn: true), Rotas.inicio, reason: path);
    }
    expect(go(Rotas.perfil, signedIn: true), isNull);
    expect(go(Rotas.plano, signedIn: true), isNull);
    expect(go(Rotas.splash, signedIn: true), isNull);
  });
}
