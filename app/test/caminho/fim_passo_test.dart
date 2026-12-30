import 'dart:math';

import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/caminho/domain/caminho.dart';
import 'package:dondza/features/caminho/domain/passo.dart';
import 'package:dondza/features/caminho/domain/textos_fim.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dados_caminho.dart';

/// Um passo escrito com [quantas] perguntas (dificuldades 1, 2, 3 à vez).
Map<String, Object?> _passo(
  NivelTrilha nivel,
  int numero, {
  int quantas = 10,
}) => {
  'nivel': nivel.texto,
  'passo': numero,
  'assunto': 'Passo $numero',
  'perguntas': [
    for (var i = 0; i < quantas; i++)
      {
        'pergunta': 'P$i',
        'opcoes': ['a', 'b', 'c', 'd'],
        'certa': 0,
        'dificuldade': i % 3 + 1,
      },
  ],
};

/// Uma disciplina com os passos de [niveis] escritos, e o passo
/// [incompleto] do Iniciante com só 5 perguntas.
ConteudoDisciplina _conteudo(List<NivelTrilha> niveis, {int? incompleto}) =>
    ConteudoDisciplina.fromJson({
      'disciplina': 'x',
      'passos': [
        for (final nivel in niveis)
          for (var n = 1; n <= 5; n++)
            _passo(
              nivel,
              n,
              quantas: nivel == NivelTrilha.iniciante && n == incompleto
                  ? 5
                  : 10,
            ),
      ],
    });

void main() {
  const regras = RegrasPassos();
  final soIniciante = _conteudo([NivelTrilha.iniciante]);
  final dois = _conteudo([NivelTrilha.iniciante, NivelTrilha.medio]);

  TipoFim tipo(
    int certas, {
    int numero = 3,
    NivelTrilha nivel = NivelTrilha.iniciante,
    ConteudoDisciplina? conteudo,
  }) => tipoDoFim(
    certas: certas,
    total: 10,
    nivel: nivel,
    numero: numero,
    regras: regras,
    conteudo: conteudo ?? soIniciante,
  );

  group('os 7 resultados', () {
    test('0 e 6 certas: ainda não; 7 e 9: passaste; 10: todas certas', () {
      expect(tipo(0), TipoFim.aindaNao);
      expect(tipo(6), TipoFim.aindaNao);
      expect(tipo(7), TipoFim.passaste);
      expect(tipo(9), TipoFim.passaste);
      expect(tipo(10), TipoFim.tudoCerto);
    });

    test('o 5.º passo, com o nível seguinte escrito: passaste de nível', () {
      expect(tipo(9, numero: 5, conteudo: dois), TipoFim.passasteNivel);
    });

    test('o 5.º passo, sem o nível seguinte: acabaste o nível', () {
      expect(tipo(9, numero: 5), TipoFim.acabasteNivelSemMais);
    });

    test('o 5.º passo do Difícil: acabaste a disciplina', () {
      expect(
        tipo(7, numero: 5, nivel: NivelTrilha.dificil),
        TipoFim.acabasteDisciplina,
      );
    });

    test('passou, mas o passo seguinte não tem 10 perguntas', () {
      final conteudo = _conteudo([NivelTrilha.iniciante], incompleto: 4);
      expect(tipo(8, conteudo: conteudo), TipoFim.passasteSemMais);
      expect(tipo(10, conteudo: conteudo), TipoFim.passasteSemMais);
      // Sem passar, fica no passo: o seguinte não importa.
      expect(tipo(3, conteudo: conteudo), TipoFim.aindaNao);
    });

    test('só os de nível são laranja', () {
      expect(TipoFim.values.where((t) => t.deNivel), {
        TipoFim.passasteNivel,
        TipoFim.acabasteDisciplina,
        TipoFim.acabasteNivelSemMais,
      });
      expect(TipoFim.values.where((t) => !t.passou), [TipoFim.aindaNao]);
    });
  });

  group('os textos', () {
    TextosFim textos(String referencia) => textosDoFim(
      finsReferencia[referencia]!.$1,
      paraPassar: regras.certasParaPassar,
    );

    test('5-passaste', () {
      final t = textos('5-passaste');
      expect(t.subtitulo, 'Matemática, passo 3');
      expect(t.titulo, 'Passaste!');
      expect(t.corpo, '8 certas em 10');
      expect(t.cabecalho, 'O passo 4 já está aberto');
      expect(t.texto, 'Podes ir já, ou rever primeiro o que falhaste.');
      expect(t.principal.texto, 'Ir para o passo 4');
      expect(t.segunda.texto, 'Rever as 2 que falhei');
    });

    test('5-passaste-tudo-certo', () {
      final t = textos('5-passaste-tudo-certo');
      expect(t.titulo, 'Todas certas!');
      expect(t.corpo, '10 em 10.\nManingue nice!');
      expect(t.texto, 'Não falhaste nenhuma.');
      expect(t.segunda.texto, 'Voltar ao Início');
    });

    test('6-ainda-nao, com os números verdadeiros', () {
      final t = textos('6-ainda-nao');
      expect(t.titulo, 'Ainda não.');
      expect(t.corpo, '5 certas em 10.\nFaltaram-te 2.');
      expect(t.cabecalho, 'Ficas no passo 3');
      expect(t.texto, 'Voltam as 5 que falhaste e mais 5 novas.');
      expect(t.principal.texto, 'Tentar outra vez');
      expect(t.segunda.texto, 'Ver o quadro primeiro');
    });

    test('ainda não: sem novas que cheguem, voltam as que acertou', () {
      final fim = fimMarra(
        TipoFim.aindaNao,
        certas: 6,
        repeticao: (falhadas: 4, novas: 1, certas: 5),
      );
      final t = textosDoFim(fim, paraPassar: 7);
      expect(t.corpo, '6 certas em 10.\nFaltou-te 1.');
      expect(
        t.texto,
        'Voltam as 4 que falhaste, mais 1 nova e as 5 que acertaste.',
      );
    });

    test('7-passaste-de-nivel', () {
      final t = textos('7-passaste-de-nivel');
      expect(t.subtitulo, 'Matemática');
      expect(t.titulo, 'Passaste para o Médio!');
      expect(t.fraseNivel, '9 certas em 10 no último passo do Iniciante.');
      expect(t.principal.texto, 'Começar o Médio');
      expect(t.segunda.texto, 'Voltar ao Início');
    });

    test('8-acabaste-a-disciplina', () {
      final t = textos('8-acabaste-a-disciplina');
      expect(t.titulo, 'Acabaste tudo!');
      expect(t.fraseNivel, '15 passos, do Iniciante ao Difícil.');
      expect(t.principal.texto, 'Escolher outra disciplina');
      expect(t.segunda.texto, 'Repetir Matemática');
    });

    test('9-acabaste-o-nivel-mas-nao-ha-mais', () {
      final t = textos('9-acabaste-o-nivel-mas-nao-ha-mais');
      expect(t.titulo, 'Acabaste o Iniciante!');
      expect(t.principal.texto, 'Escolher outra disciplina');
      expect(t.segunda.texto, 'Voltar ao Início');
    });

    test('9-passaste-mas-nao-ha-mais', () {
      final t = textos('9-passaste-mas-nao-ha-mais');
      expect(t.subtitulo, 'Biologia, passo 1');
      expect(t.cabecalho, 'O passo 2 chega em breve');
      expect(
        t.texto,
        'Já fizeste tudo o que há em Biologia. Escolhe outra disciplina '
        'para continuares a marrar.',
      );
      expect(t.principal.accao, AccaoFim.outraDisciplina);
      expect(t.segunda.texto, 'Rever as 2 que falhei');
    });
  });

  group('repetir um passo', () {
    final perguntas = soIniciante.passo(NivelTrilha.iniciante, 1)!.perguntas;
    final mais = ConteudoDisciplina.fromJson({
      'disciplina': 'x',
      'passos': [_passo(NivelTrilha.iniciante, 1, quantas: 15)],
    }).passo(NivelTrilha.iniciante, 1)!.perguntas;

    test('conta as que falhou, as novas e as que acertou', () {
      // 15 perguntas, 10 vistas, 5 falhadas: 5 + 5 novas.
      final tentativa = TentativaPasso(
        vistas: [for (final p in mais.take(10)) p.id],
        falhadas: {for (final p in mais.take(5)) p.id},
      );
      expect(contarRepeticao(mais, 10, tentativa), (
        falhadas: 5,
        novas: 5,
        certas: 0,
      ));
      // 10 perguntas: não há novas, voltam as que acertou.
      final so10 = TentativaPasso(
        vistas: [for (final p in perguntas) p.id],
        falhadas: {for (final p in perguntas.take(4)) p.id},
      );
      expect(contarRepeticao(perguntas, 10, so10), (
        falhadas: 4,
        novas: 0,
        certas: 6,
      ));
    });

    test('a conta é a mesma das perguntas que vêm', () {
      final tentativa = TentativaPasso(
        vistas: [for (final p in mais.take(10)) p.id],
        falhadas: {for (final p in mais.skip(2).take(3)) p.id},
      );
      final repeticao = repetirMarra(mais, 10, tentativa, Random(3));
      expect(contarRepeticao(mais, 10, tentativa), (
        falhadas: repeticao.falhadas,
        novas: repeticao.novas,
        certas: repeticao.certas,
      ));
    });

    test('em 50 repetições sorteadas, a dificuldade nunca desce', () {
      final sorte = Random(7);
      for (var j = 0; j < 50; j++) {
        final vistas = ([...mais]..shuffle(sorte)).take(10).toList();
        final tentativa = TentativaPasso(
          vistas: [for (final p in vistas) p.id],
          falhadas: {
            for (final p in vistas)
              if (sorte.nextBool()) p.id,
          },
        );
        final vem = repetirMarra(mais, 10, tentativa, sorte).perguntas;
        expect(vem, hasLength(10));
        expect(vem.map((p) => p.id).toSet(), hasLength(10));
        for (var i = 1; i < vem.length; i++) {
          expect(
            vem[i].dificuldade,
            greaterThanOrEqualTo(vem[i - 1].dificuldade),
          );
        }
        // As que falhou vêm todas.
        expect(vem.map((p) => p.id), containsAll(tentativa.falhadas));
      }
    });
  });
}
