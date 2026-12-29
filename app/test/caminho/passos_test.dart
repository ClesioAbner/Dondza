import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/caminho/domain/passo.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os passos das 13 disciplinas (`assets/data/passos/`), lidos do disco.
ConteudoDisciplina _ler(String idFluxo) => ConteudoDisciplina.fromJson(
  jsonDecode(File('assets/data/passos/$idFluxo.json').readAsStringSync())
      as Map<String, Object?>,
);

RegrasPassos _regras({bool soRevistas = false}) => RegrasPassos.fromJson(
  jsonDecode(File('assets/data/passos/regras.json').readAsStringSync())
      as Map<String, Object?>,
  soRevistas: soRevistas,
);

PerguntaPasso _pergunta(String id, int dificuldade) => PerguntaPasso(
  id: id,
  pergunta: id,
  opcoes: const ['a', 'b', 'c', 'd'],
  certa: 0,
  explicacao: '',
  dificuldade: dificuldade,
  revisto: false,
);

void main() {
  final regras = _regras();

  test('as regras: 10 perguntas, passa com 7, 5 passos por nível', () {
    expect(regras.perguntasPorPasso, 10);
    expect(regras.certasParaPassar, 7);
    expect(regras.passosPorNivel, 5);
    expect(regras.passou(6), isFalse);
    expect(regras.passou(7), isTrue);
  });

  test('as 13 disciplinas têm o Iniciante escrito: 5 passos prontos', () {
    expect(Disciplina.idsFluxo, hasLength(13));
    for (final idFluxo in Disciplina.idsFluxo.values) {
      final conteudo = _ler(idFluxo);
      expect(conteudo.disciplina, idFluxo);
      expect(
        conteudo.escrito(NivelTrilha.iniciante, regras),
        isTrue,
        reason: idFluxo,
      );
      for (var n = 1; n <= 5; n++) {
        final passo = conteudo.passo(NivelTrilha.iniciante, n)!;
        expect(passo.assunto, isNotEmpty, reason: '$idFluxo $n');
        expect(passo.aquecimento, isNotNull, reason: '$idFluxo $n');
        for (final p in passo.perguntas) {
          expect(p.certa, inInclusiveRange(0, p.opcoes.length - 1));
        }
      }
      // O Médio e o Difícil ainda não estão escritos.
      expect(conteudo.escrito(NivelTrilha.medio, regras), isFalse);
    }
  });

  test('cada pergunta tem um id estável e único', () {
    final ids = <String>{};
    for (final idFluxo in Disciplina.idsFluxo.values) {
      for (final passo in _ler(idFluxo).passos) {
        for (final p in passo.perguntas) {
          expect(ids.add(p.id), isTrue, reason: p.id);
        }
      }
    }
    expect(ids, contains('ingles-ini-1-01'));
  });

  test('na versão da loja, um passo sem 10 revistas não abre', () {
    final loja = _regras(soRevistas: true);
    final passo = _ler('ingles').passo(NivelTrilha.iniciante, 1)!;
    // Nenhuma pergunta foi revista por um professor ainda.
    expect(passo.visiveis(loja), isEmpty);
    expect(passo.pronto(loja), isFalse);
    expect(passo.pronto(regras), isTrue);
  });

  group('escolherMarra', () {
    test('3 fáceis, 4 médias e 3 difíceis, por esta ordem', () {
      final perguntas = [
        for (var d = 1; d <= 3; d++)
          for (var i = 0; i < 5; i++) _pergunta('$d-$i', d),
      ];
      final marra = escolherMarra(perguntas, 10, Random(1));
      expect(
        [for (final p in marra) p.dificuldade],
        [
          1, 1, 1, 2, 2, 2, 2, 3, 3, 3, //
        ],
      );
      expect({for (final p in marra) p.id}, hasLength(10));
    });

    test('um grupo que não chega completa-se com o vizinho', () {
      final perguntas = [
        _pergunta('f', 1),
        for (var i = 0; i < 6; i++) _pergunta('m$i', 2),
        for (var i = 0; i < 4; i++) _pergunta('d$i', 3),
      ];
      final marra = escolherMarra(perguntas, 10, Random(2));
      expect(marra, hasLength(10));
      // Sempre da mais fácil para a mais difícil.
      final dificuldades = [for (final p in marra) p.dificuldade];
      expect(dificuldades, [...dificuldades]..sort());
      expect(dificuldades.where((d) => d == 1), hasLength(1));
    });

    test('nunca repete: com menos perguntas, vão as que há', () {
      final marra = escolherMarra(
        [_pergunta('a', 1), _pergunta('b', 3)],
        10,
        Random(3),
      );
      expect([for (final p in marra) p.id], ['a', 'b']);
    });

    test('nos passos verdadeiros, sempre 10 por ordem de dificuldade', () {
      for (final idFluxo in Disciplina.idsFluxo.values) {
        for (final passo in _ler(idFluxo).doNivel(NivelTrilha.iniciante)) {
          final marra = escolherMarra(passo.perguntas, 10, Random(4));
          final dificuldades = [for (final p in marra) p.dificuldade];
          expect(marra, hasLength(10), reason: '$idFluxo ${passo.numero}');
          expect(dificuldades, [...dificuldades]..sort());
        }
      }
    });
  });
}
