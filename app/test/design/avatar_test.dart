import 'package:dondza/design/design.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os avatares (design → 8.1): a letra de quem não escolheu e o catálogo
/// dos 12 desenhos, 5 peles e 6 fundos.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('a letra de quem não escolheu', () {
    test('o mesmo id dá sempre as mesmas cores', () {
      expect(Avatar.coresDe('ana@gmail.com'), Avatar.coresDe('ana@gmail.com'));
    });

    test('ids diferentes usam as seis cores', () {
      final usadas = {
        for (var i = 0; i < 60; i++) Avatar.coresDe('aluno$i@gmail.com'),
      };
      expect(usadas, hasLength(Avatar.coresLetra.length));
    });

    test('a primeira letra, em maiúscula; sem nome, «?»', () {
      expect(Avatar.letraDe('  ana Macuácua'), 'A');
      expect(Avatar.letraDe('Élio'), 'É');
      expect(Avatar.letraDe(''), '?');
    });
  });

  group('o catálogo', () {
    late CatalogoAvatares catalogo;

    setUpAll(() async => catalogo = await CatalogoAvatares.ler());

    test('12 desenhos, 5 peles e 6 fundos: 360 combinações', () {
      expect(catalogo.avatares, hasLength(12));
      expect(catalogo.peles, hasLength(5));
      expect(catalogo.fundos, hasLength(6));
    });

    test('cada SVG existe e fica sem {PELE}, {SOMBRA} nem {FUNDO}', () async {
      for (final desenho in catalogo.avatares) {
        final original = await rootBundle.loadString(
          '${CatalogoAvatares.pasta}/${desenho.imagem}',
        );
        expect(original, contains('{PELE}'), reason: desenho.id);
        final pintado = await catalogo.svg(
          EscolhaAvatar(avatar: desenho.id, pele: 4, fundo: 5),
        );
        expect(pintado, isNot(contains('{')), reason: desenho.id);
        expect(pintado, contains('#e3b48d'), reason: '${desenho.id}: pele');
        expect(pintado, contains('#f6b48a'), reason: '${desenho.id}: fundo');
      }
    });

    test('um avatar que já não existe não se desenha', () async {
      expect(
        await catalogo.svg(const EscolhaAvatar(avatar: 'bicho_leao')),
        isNull,
      );
    });
  });
}
