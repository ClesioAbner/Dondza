import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/disciplinas/data/banco_quiz.dart';
import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/disciplinas/domain/ronda.dart';
import 'package:flutter_test/flutter_test.dart';

/// O motor do quiz: o banco, o sorteio das rondas e a correcção.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  RepositorioQuizLocal repositorio([int semente = 7]) =>
      RepositorioQuizLocal(sorte: Random(semente));

  group('banco', () {
    final banco = BancoQuiz.fromJson(
      disciplinas: _json(BancoQuiz.ficheiroDisciplinas),
      geografia: _json(BancoQuiz.ficheiroGeografia),
    );

    test('as 12 disciplinas do fluxo, pela ordem do Outras', () {
      expect(banco.disciplinas.map((d) => d.disciplina.id), [
        'mat', 'por', 'ing', 'fis', 'qui', 'inf', //
        'geo', 'his', 'hmu', 'ger', 'art', 'jog',
      ]);
    });

    test('ids únicos e estáveis, 4 opções diferentes, por rever', () {
      final ids = <String>{};
      for (final d in banco.disciplinas) {
        for (final (i, p) in d.perguntas.indexed) {
          final id = '${d.disciplina.id}-${(i + 1).toString().padLeft(3, '0')}';
          expect(p.id, id);
          expect(ids.add(p.id), isTrue, reason: p.id);
          expect({p.certa, ...p.erradas}, hasLength(4), reason: p.id);
          expect(p.revisto, isFalse, reason: p.id);
        }
      }
    });

    test('as imagens existem em assets/img', () {
      final ficheiros = [
        for (final d in banco.disciplinas) d.disciplina.imagem,
        for (final p in banco.paises) p.bandeira,
        for (final m in [...banco.mapas, ...banco.monumentos]) m.imagem,
      ].where((f) => f.contains('.'));
      for (final f in ficheiros) {
        expect(File('assets/img/$f').existsSync(), isTrue, reason: f);
      }
    });

    test('46 países, com nomes diferentes', () {
      expect(banco.paises, hasLength(46));
      expect(banco.paises.map((p) => p.nome).toSet(), hasLength(46));
    });

    test('cada pergunta tem uma explicação curta', () {
      for (final d in banco.disciplinas) {
        for (final p in d.perguntas) {
          final explicacao = p.explicacao;
          expect(explicacao, isNotNull, reason: p.id);
          expect(explicacao!.trim(), isNotEmpty, reason: p.id);
          expect(explicacao.length, lessThanOrEqualTo(160), reason: p.id);
        }
      }
    });
  });

  group('Disciplina', () {
    test('o resumo do D_xxx', () async {
      final his = (await repositorio().disciplinas()).firstWhere(
        (d) => d.id == 'his',
      );
      expect(his.resumo, '16 perguntas, de Iniciante a Difícil');
      expect(his.porNivel, {
        NivelTrilha.iniciante: 6,
        NivelTrilha.medio: 5,
        NivelTrilha.dificil: 5,
      });
      expect(his.perguntasNaRonda, 10);
    });
  });

  group('rondas', () {
    test('até 10 perguntas da disciplina, por ordem de nível', () async {
      final ronda = await repositorio().novaRonda(const FonteDisciplina('his'));
      expect(ronda, hasLength(10));
      expect(ronda.map((p) => p.id).toSet(), hasLength(10));
      expect(ronda.every((p) => p.id.startsWith('his-')), isTrue);
      final niveis = [for (final p in ronda) p.nivel!.index];
      expect(niveis, [...niveis]..sort());
    });

    test('a correcção diz onde estava a certa', () async {
      final repo = repositorio();
      final ronda = await repo.novaRonda(const FonteDisciplina('mat'));
      final pergunta = ronda.first;
      final certa = [
        for (var i = 0; i < 4; i++) await repo.verificar(pergunta.id, i),
      ].where((c) => c.certa);
      expect(certa, hasLength(1));
    });

    test('a explicação só vem com a correcção', () async {
      final repo = repositorio();
      final ronda = await repo.novaRonda(const FonteDisciplina('his'));
      final correcao = await repo.verificar(ronda.first.id, 0);
      expect(correcao.explicacao, isNotEmpty);

      // Na Geografia as perguntas não têm explicação.
      final geo = await repo.novaRonda(const FonteGeo(ModoGeo.bandeira));
      expect((await repo.verificar(geo.first.id, 0)).explicacao, isNull);
    });

    test('não corrige perguntas de outra ronda', () async {
      final repo = repositorio();
      await repo.novaRonda(const FonteDisciplina('mat'));
      expect(() => repo.verificar('his-001', 0), throwsStateError);
    });

    test('Geografia: bandeiras, mapas (8) e monumentos (6)', () async {
      final repo = repositorio();
      final bandeiras = await repo.novaRonda(const FonteGeo(ModoGeo.bandeira));
      expect(bandeiras, hasLength(10));
      expect(bandeiras.first.forma, FormaPergunta.imagem);
      expect(bandeiras.first.imagem, startsWith('fl_'));
      expect(bandeiras.first.nivel, isNull);

      final escolhe = await repo.novaRonda(const FonteGeo(ModoGeo.escolhe));
      expect(escolhe.first.forma, FormaPergunta.escolherImagem);
      expect(escolhe.first.imagensOpcoes, hasLength(4));
      expect(escolhe.first.enunciado, startsWith('Toca na bandeira: '));

      expect(await repo.novaRonda(const FonteGeo(ModoGeo.mapa)), hasLength(8));
      expect(
        await repo.novaRonda(const FonteGeo(ModoGeo.cultura)),
        hasLength(6),
      );
    });
  });

  group('Ronda', () {
    const pergunta = PerguntaQuiz(
      id: 'p1',
      enunciado: '?',
      opcoes: ['a', 'b', 'c', 'd'],
    );
    const ronda = Ronda(perguntas: [pergunta, pergunta]);

    test('escolher → corrigir → seguinte → fim', () {
      final escolhida = ronda.escolher(2);
      expect(escolhida.escolhida, 2);
      expect(escolhida.verificada, isFalse);
      expect(escolhida.contador, '1/2');
      expect(escolhida.progresso, 0);

      final corrigida = escolhida.corrigir(
        const Correcao(escolhida: 2, indiceCerto: 1),
      );
      expect(corrigida.verificada, isTrue);
      expect(corrigida.progresso, 0.5);
      // Depois de verificar já não se muda.
      expect(corrigida.escolher(0).escolhida, 2);

      final fim = corrigida
          .seguinte()
          .escolher(1)
          .corrigir(const Correcao(escolhida: 1, indiceCerto: 1))
          .seguinte();
      expect(fim.terminada, isTrue);
      expect(fim.acertos, 1);
      expect(fim.erros.single.escolhida, 'c');
      expect(fim.erros.single.certa, 'b');
    });

    test('sem verificar não avança', () {
      expect(ronda.escolher(0).seguinte().indice, 0);
    });
  });
}

Map<String, Object?> _json(String caminho) =>
    jsonDecode(File(caminho).readAsStringSync()) as Map<String, Object?>;
