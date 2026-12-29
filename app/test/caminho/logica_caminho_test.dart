import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/caminho/domain/caminho.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dados_caminho.dart';
import '../support/sessao.dart';

ResultadoLicao _licao(int no, {int certas = 4}) => ResultadoLicao(
  no: no,
  certas: certas,
  total: 5,
  tempo: const Duration(seconds: 70),
);

void main() {
  group('ProgressoCaminho', () {
    test('começa na lição 1 do Iniciante, com os outros níveis fechados', () {
      const p = ProgressoCaminho();
      expect(p.estadoDoNivel(NivelTrilha.iniciante), EstadoNivel.atual);
      expect(p.estadoDoNivel(NivelTrilha.medio), EstadoNivel.bloqueado);
      expect(p.estadoDoNo(NivelTrilha.iniciante, 0), EstadoNo.atual);
      expect(p.estadoDoNo(NivelTrilha.iniciante, 1), EstadoNo.bloqueado);
      expect(p.podeJogar(NivelTrilha.medio, 0), isFalse);
    });

    test('fazer o nó em curso avança um passo e soma ao nível', () {
      final p = const ProgressoCaminho().concluir(
        NivelTrilha.iniciante,
        _licao(0),
      );
      expect(p.passo, 1);
      expect(p.estadoDoNo(NivelTrilha.iniciante, 0), EstadoNo.feito);
      expect(p.estadoDoNo(NivelTrilha.iniciante, 1), EstadoNo.atual);
      final resumo = p.resumo(NivelTrilha.iniciante);
      expect(resumo.licoes, 1);
      expect(resumo.xp, 40);
      expect(resumo.percentagem, 80);
    });

    test('rever uma lição já feita não muda o caminho', () {
      const p = ProgressoCaminho(passo: 3);
      expect(identical(p.concluir(NivelTrilha.iniciante, _licao(1)), p), true);
    });

    test('o exame passa ao nível seguinte; o do Difícil acaba o caminho', () {
      final medio = const ProgressoCaminho(passo: RegrasCaminho.exame)
          .concluir(NivelTrilha.iniciante, _licao(RegrasCaminho.exame));
      expect(medio.nivel, NivelTrilha.medio);
      expect(medio.passo, 0);
      expect(medio.estadoDoNivel(NivelTrilha.iniciante), EstadoNivel.concluido);

      final fim = const ProgressoCaminho(
        nivel: NivelTrilha.dificil,
        passo: RegrasCaminho.exame,
      ).concluir(NivelTrilha.dificil, _licao(RegrasCaminho.exame));
      expect(fim.terminado, isTrue);
      expect(fim.estadoDoNivel(NivelTrilha.dificil), EstadoNivel.concluido);
      expect(fim.estadoDoNo(NivelTrilha.dificil, 0), EstadoNo.feito);
    });

    test('guarda e lê em JSON', () {
      final p = const ProgressoCaminho(
        nivel: NivelTrilha.medio,
        passo: 2,
      ).concluir(NivelTrilha.medio, _licao(2, certas: 5));
      final lido = ProgressoCaminho.fromJson(p.toJson());
      expect(lido.nivel, NivelTrilha.medio);
      expect(lido.passo, 3);
      expect(lido.resumo(NivelTrilha.medio).xp, 50);
    });

    test('o tempo do Resultado em minutos e segundos', () {
      expect(_licao(0).textoTempo, '1:10');
      expect(fimResultado.resultado.textoTempo, '1:52');
      expect(fimResultado.resultado.xp, 40);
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
