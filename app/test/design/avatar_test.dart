import 'package:dondza/design/design.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os avatares (design → 8.1): a letra de quem não escolheu e o catálogo
/// dos 36 desenhos, 8 peles e 8 fundos.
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

    test('36 desenhos, 8 peles e 8 fundos, cada um com a sua pele e fundo', () {
      expect(catalogo.avatares, hasLength(36));
      expect(catalogo.peles, hasLength(8));
      expect(catalogo.fundos, hasLength(8));
      expect(catalogo.avatares.map((d) => d.id).toSet(), hasLength(36));
      for (final desenho in catalogo.avatares) {
        expect(desenho.pele, inInclusiveRange(0, 7), reason: desenho.id);
        expect(desenho.fundo, inInclusiveRange(0, 7), reason: desenho.id);
      }
    });

    test('a ordem do ecrã mostra as 8 peles uma vez, com o seu nome', () {
      expect(catalogo.ordemPeles.toSet(), {0, 1, 2, 3, 4, 5, 6, 7});
      expect(catalogo.pelesNoEcra.first.$2.descricao, 'Muito escura');
      expect(catalogo.pelesNoEcra.last.$2.descricao, 'Muito clara');
    });

    test('na lista, cada avatar com a sua pele e o fundo da lista', () {
      final trancas = catalogo.desenho('trancas')!;
      expect(
        catalogo.naLista(trancas),
        EscolhaAvatar(
          avatar: 'trancas',
          pele: trancas.pele,
          fundo: catalogo.fundoDaLista,
        ),
      );
    });

    test('outro avatar larga o fundo antigo; outra pele guarda-o', () {
      const antiga = EscolhaAvatar(avatar: 'curto', pele: 1, fundo: 4);
      expect(
        antiga.comPele(3),
        const EscolhaAvatar(avatar: 'curto', pele: 3, fundo: 4),
      );
      expect(antiga.comAvatar('afro', pele: 0).fundo, isNull);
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
