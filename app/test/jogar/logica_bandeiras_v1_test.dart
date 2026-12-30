import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dondza/features/bandeiras/data/repositorio_progresso_bandeiras.dart';
import 'package:dondza/features/bandeiras/domain/bandeiras.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:flutter_test/flutter_test.dart';

/// As regras das Bandeiras (secção 6.1), sem ecrãs.
void main() {
  final todas = [
    for (final p
        in (jsonDecode(
              File('assets/data/jogar/bandeiras.json').readAsStringSync(),
            ) as Map<String, Object?>)['bandeiras']!
            as List)
      PaisBandeira.fromJson(p as Map<String, Object?>),
  ];
  PaisBandeira pais(String codigo) =>
      todas.firstWhere((p) => p.codigo == codigo);

  /// Conhece [codigos] (acertou-as em dois jogos).
  ConhecidasBandeiras conhece(Iterable<String> codigos) =>
      ConhecidasBandeiras(acertos: {for (final c in codigos) c: 2});

  test('46 países em 3 grupos, com as imagens', () {
    expect(todas, hasLength(46));
    expect(todas.where((p) => p.grupo == 1), hasLength(10));
    expect(todas.where((p) => p.grupo == 2), hasLength(13));
    expect(todas.where((p) => p.grupo == 3), hasLength(23));
    for (final p in todas) {
      expect(
        File('assets/img/${p.imagem}').existsSync(),
        isTrue,
        reason: p.imagem,
      );
    }
    expect(pais('zm').de, 'da Zâmbia');
  });

  group('conhecer', () {
    test('conhecida ao acertar em dois jogos diferentes', () {
      var c = const ConhecidasBandeiras();
      c = c.depoisDoJogo(['mw', 'mw']);
      expect(c.conhece('mw'), isFalse, reason: 'o mesmo jogo conta uma vez');
      c = c.depoisDoJogo(['mw']);
      expect(c.conhece('mw'), isTrue);
      expect(c.total, 1);
    });

    test('o grupo seguinte abre ao conhecer 7 do grupo', () {
      final grupo1 = todas.where((p) => p.grupo == 1).map((p) => p.codigo);
      expect(grupoAtual(todas, const ConhecidasBandeiras()), 1);
      expect(grupoAtual(todas, conhece(grupo1.take(6))), 1);
      expect(grupoAtual(todas, conhece(grupo1.take(7))), 2);
      expect(grupoAtual(todas, conhece(todas.map((p) => p.codigo))), 3);
    });

    test('o progresso guarda-se e lê-se (o Dondo sempre entre 4 e 9)', () {
      final p = ProgressoBandeiras(conhecidas: conhece(['mz']), nivelDondo: 8);
      final lido = ProgressoBandeiras.fromJson(
        jsonDecode(jsonEncode(p.toJson())) as Map<String, Object?>,
      );
      expect(lido.conhecidas.conhece('mz'), isTrue);
      expect(lido.nivelDondo, 8);
      expect(
        ProgressoBandeiras.fromJson(const {'nivelDondo': 20}).nivelDondo,
        RegrasBandeiras.dondoMaximo,
      );
    });
  });

  group('as 10 de um jogo', () {
    test('ao princípio: as 10 do grupo 1', () {
      final escolhidas = escolherBandeiras(
        todas,
        const ConhecidasBandeiras(),
        Random(1),
        grupo: 1,
      );
      expect(escolhidas, hasLength(10));
      expect(escolhidas.every((p) => p.grupo == 1), isTrue);
      expect({for (final p in escolhidas) p.codigo}, hasLength(10));
    });

    test('7 novas e 3 para rever', () {
      final grupo1 = todas.where((p) => p.grupo == 1).map((p) => p.codigo);
      final conhecidas = conhece(grupo1.take(8));
      final grupo = grupoAtual(todas, conhecidas);
      expect(grupo, 2);
      for (var semente = 0; semente < 20; semente++) {
        final escolhidas = escolherBandeiras(
          todas,
          conhecidas,
          Random(semente),
          grupo: grupo,
        );
        expect(escolhidas, hasLength(10));
        final novas = escolhidas.where((p) => !conhecidas.conhece(p.codigo));
        expect(novas, hasLength(7));
        expect(escolhidas.every((p) => p.grupo <= 2), isTrue);
      }
    });

    test('faltando novas, completa com as que já conhece', () {
      final conhecidas = conhece(
        todas.where((p) => p.grupo <= 2).map((p) => p.codigo).skip(2),
      );
      final escolhidas = escolherBandeiras(
        todas,
        conhecidas,
        Random(3),
        grupo: 2,
      );
      expect(escolhidas, hasLength(10));
      expect(
        escolhidas.where((p) => !conhecidas.conhece(p.codigo)),
        hasLength(2),
      );
    });
  });

  group('as perguntas', () {
    test('em 100 jogos: uma só certa e quatro países diferentes', () {
      for (var semente = 0; semente < 100; semente++) {
        final sorte = Random(semente);
        final escolhidas = escolherBandeiras(
          todas,
          const ConhecidasBandeiras(),
          sorte,
          grupo: 1 + semente % 3,
        );
        for (final p in perguntasDasBandeiras(escolhidas, todas, sorte)) {
          final opcoes = p.pergunta.opcoes;
          expect(opcoes, hasLength(4));
          expect(opcoes.toSet(), hasLength(4));
          final codigo = p.codigo;
          expect(opcoes[p.certa], pais(codigo).pais);
          expect(opcoes.where((o) => o == pais(codigo).pais), hasLength(1));
          // As erradas são do mesmo grupo.
          for (final nome in opcoes) {
            expect(
              todas.firstWhere((t) => t.pais == nome).grupo,
              pais(codigo).grupo,
            );
          }
        }
      }
    });

    test('Moçambique só em «Toca na bandeira»', () {
      for (var semente = 0; semente < 30; semente++) {
        final p = perguntaDaBandeira(pais('mz'), todas, Random(semente));
        expect(p.pergunta.forma, FormaPergunta.escolherImagem);
        expect(p.pergunta.enunciado, 'Toca na bandeira de Moçambique');
        expect(p.pergunta.imagensOpcoes[p.certa], 'fl_mz.svg');
      }
    });

    test('os dois tipos, com o «do/da» certo', () {
      final tipos = <FormaPergunta>{};
      for (var semente = 0; semente < 20; semente++) {
        final p = perguntaDaBandeira(pais('mw'), todas, Random(semente));
        tipos.add(p.pergunta.forma);
        if (p.pergunta.forma == FormaPergunta.escolherImagem) {
          expect(p.pergunta.enunciado, 'Toca na bandeira do Malawi');
        } else {
          expect(p.pergunta.enunciado, 'De que país é?');
          expect(p.pergunta.imagem, 'fl_mw.svg');
        }
        expect(p.de[p.certa], 'do Malawi');
      }
      expect(tipos, hasLength(2));
    });
  });

  group('o Dondo', () {
    final perguntas = perguntasDasBandeiras(
      escolherBandeiras(
        todas,
        const ConhecidasBandeiras(),
        Random(1),
        grupo: 1,
      ),
      todas,
      Random(1),
    );

    test('acerta exactamente o nível dele, entre 3 e 9 segundos', () {
      for (var nivel = 4; nivel <= 9; nivel++) {
        for (var semente = 0; semente < 20; semente++) {
          final dondo = sortearDondo(nivel, perguntas, Random(semente));
          final certas = [
            for (final (i, r) in dondo.indexed)
              if (r.escolhida == perguntas[i].certa) i,
          ];
          expect(certas, hasLength(nivel));
          for (final r in dondo) {
            expect(r.escolhida, inInclusiveRange(0, 3));
            expect(r.tempo.inMilliseconds, inInclusiveRange(3000, 9000));
          }
        }
      }
    });

    test('sobe 1 se ganhaste, desce 1 se perdeste; fica entre 4 e 9', () {
      expect(proximoNivelDondo(6, tu: 7, dondo: 6), 7);
      expect(proximoNivelDondo(6, tu: 5, dondo: 6), 5);
      expect(proximoNivelDondo(6, tu: 6, dondo: 6), 6);
      expect(proximoNivelDondo(9, tu: 10, dondo: 9), 9);
      expect(proximoNivelDondo(4, tu: 0, dondo: 4), 4);
    });
  });
}
