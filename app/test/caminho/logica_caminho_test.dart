import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/caminho/domain/caminho.dart';
import 'package:dondza/features/caminho/domain/passo.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dados_caminho.dart';
import '../support/sessao.dart';

/// Uma Marra do passo [numero] (1–5) com [certas] em 10.
ResultadoLicao _marra(int numero, {int certas = 8}) => ResultadoLicao(
  no: numero - 1,
  certas: certas,
  total: 10,
  tempo: const Duration(seconds: 70),
);

const _regras = RegrasPassos();
const _ini = NivelTrilha.iniciante;

void main() {
  group('ProgressoCaminho', () {
    test('começa no passo 1 do Iniciante, com os outros níveis fechados', () {
      const p = ProgressoCaminho();
      expect(p.nivel, _ini);
      expect(p.passo, 0);
      expect(p.estadoDoNivel(_ini), EstadoNivel.atual);
      expect(p.estadoDoNivel(NivelTrilha.medio), EstadoNivel.bloqueado);
      expect(p.estadoDoPasso(_ini, 1), EstadoNo.atual);
      expect(p.estadoDoPasso(_ini, 2), EstadoNo.bloqueado);
      expect(p.podeJogar(NivelTrilha.medio, 1), isFalse);
    });

    test('6 certas não abrem o passo seguinte; 7 abrem', () {
      final seis = const ProgressoCaminho().registar(
        _ini,
        _marra(1, certas: 6),
        _regras,
      );
      expect(seis.passou(_ini, 1), isFalse);
      expect(seis.estadoDoPasso(_ini, 2), EstadoNo.bloqueado);
      expect(seis.melhor(_ini, 1), 6);

      final sete = seis.registar(_ini, _marra(1, certas: 7), _regras);
      expect(sete.passou(_ini, 1), isTrue);
      expect(sete.passo, 1);
      expect(sete.estadoDoPasso(_ini, 1), EstadoNo.feito);
      expect(sete.estadoDoPasso(_ini, 2), EstadoNo.atual);
      final resumo = sete.resumo(_ini);
      expect(resumo.licoes, 1);
      expect(resumo.percentagem, 70);
    });

    test('do passo 1 ao 5, um a um; o 5.º acaba o nível', () {
      var p = const ProgressoCaminho();
      for (var n = 1; n <= RegrasCaminho.passosPorNivel; n++) {
        expect(p.estadoDoPasso(_ini, n), EstadoNo.atual);
        p = p.registar(_ini, _marra(n), _regras);
      }
      expect(p.estadoDoNivel(_ini), EstadoNivel.concluido);
      expect(p.nivel, NivelTrilha.medio);
      expect(p.passo, 0);
      expect(p.estadoDoPasso(NivelTrilha.medio, 1), EstadoNo.atual);
    });

    test('repetir o passo 1 com 3 certas não fecha nada', () {
      final p = progressoAte(_ini, 3);
      final depois = p.registar(_ini, _marra(1, certas: 3), _regras);
      expect(depois.passou(_ini, 1), isTrue);
      expect(depois.passo, 3);
      expect(depois.resumo(_ini).licoes, p.resumo(_ini).licoes);
    });

    test('repetir guarda só o melhor resultado', () {
      var p = const ProgressoCaminho().registar(
        _ini,
        _marra(1, certas: 9),
        _regras,
      );
      p = p.registar(_ini, _marra(1, certas: 7), _regras);
      expect(p.melhor(_ini, 1), 9);
    });

    test('um passo fechado não se joga nem conta (por link)', () {
      final p = progressoAte(_ini, 2);
      expect(p.podeJogar(_ini, 5), isFalse);
      expect(
        identical(p.registar(_ini, _marra(5, certas: 10), _regras), p),
        isTrue,
      );
    });

    test('os 15 passos acabam o caminho', () {
      final p = progressoAte(NivelTrilha.dificil, 5);
      expect(p.terminado, isTrue);
      expect(p.passo, RegrasCaminho.passosPorNivel);
      expect(p.estadoDoNivel(NivelTrilha.dificil), EstadoNivel.concluido);
    });

    test('guarda e lê em JSON', () {
      final p = progressoAte(
        NivelTrilha.medio,
        2,
      ).registar(NivelTrilha.medio, _marra(3, certas: 9), _regras);
      final lido = ProgressoCaminho.fromJson(p.toJson());
      expect(lido.nivel, NivelTrilha.medio);
      expect(lido.passo, 3);
      expect(lido.melhor(NivelTrilha.medio, 3), 9);
      expect(lido.resumo(NivelTrilha.medio).certas, 9);
    });

    test('lê o formato antigo (o nível e o nó em curso)', () {
      final lido = ProgressoCaminho.fromJson({'nivel': 'medio', 'passo': 2});
      expect(lido.estadoDoNivel(_ini), EstadoNivel.concluido);
      expect(lido.nivel, NivelTrilha.medio);
      expect(lido.passo, 2);
    });

    test('o tempo do Resultado em minutos e segundos', () {
      expect(_marra(1).textoTempo, '1:10');
      const resultado = ResultadoLicao(
        no: 1,
        certas: 4,
        total: 5,
        tempo: Duration(minutes: 1, seconds: 52),
      );
      expect(resultado.textoTempo, '1:52');
      expect(resultado.xp, 40);
    });
  });

  group('ResumoProgresso', () {
    test('7 dias: uma barra por dia, hoje a laranja', () {
      final resumo = ResumoProgresso.de(
        registoExemplo(),
        periodo: Periodo.semana,
        hoje: agoraTeste,
        meta: 10,
      );
      expect(
        [for (final b in resumo.barras) b.rotulo],
        [
          'S', 'T', 'Q', 'Q', 'S', 'S', 'D', //
        ],
      );
      expect(
        [for (final b in resumo.barras) b.valor],
        [
          10, 14, 8, 18, 12, 6, 16, //
        ],
      );
      expect(resumo.barras.last.atual, isTrue);
      expect(resumo.perguntas, 84);
      expect(resumo.textoMeta, '5 de 7');
    });

    test('30 dias: 4 semanas, a de hoje a laranja', () {
      final resumo = ResumoProgresso.de(
        registoExemplo(),
        periodo: Periodo.mes,
        hoje: agoraTeste,
        meta: 10,
      );
      expect(
        [for (final b in resumo.barras) b.rotulo],
        [
          'S1', 'S2', 'S3', 'S4', //
        ],
      );
      expect(resumo.barras.last.valor, 84);
      expect(resumo.barras.last.atual, isTrue);
    });

    test('30 dias: as 4 barras somam o número do anel', () {
      // Respostas há 29 dias: fora das 4 semanas, mas dentro dos 30.
      final dias = [
        DiaEstudo(
          dia: agoraTeste.subtract(const Duration(days: 29)),
          respostas: 6,
          certas: 4,
        ),
        DiaEstudo(dia: agoraTeste, respostas: 3, certas: 3),
      ];
      final resumo = ResumoProgresso.de(
        dias,
        periodo: Periodo.mes,
        hoje: agoraTeste,
        meta: 10,
      );
      expect(resumo.perguntas, 9);
      expect([for (final b in resumo.barras) b.valor], [6, 0, 0, 3]);
    });

    test('sem respostas no período, tudo a zero', () {
      final resumo = ResumoProgresso.de(
        const [],
        periodo: Periodo.semana,
        hoje: agoraTeste,
        meta: 10,
      );
      expect(resumo.perguntas, 0);
      expect(resumo.taxaCertas, 0);
      expect(resumo.textoCertas, '0%');
    });
  });
}
