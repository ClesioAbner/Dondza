// Capturas da aba Jogar e das batalhas (etapa 6), para comparar com
// `dondza-fluxo/dondza-fluxo/ecras/png/<ID>.png`.
import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/domain/duelo.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_jogar.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

void main() {
  setUpAll(loadAppFonts);

  final jogar = comJogar(
    atividade: atividadeExemplo(),
    registo: seteDiasSeguidos(),
  );

  group('jogar', () {
    testWidgets(
      'Jogar',
      (tester) => capturarFluxo(tester, Rotas.jogar, 'Jogar', extra: jogar),
    );

    // Ainda sem batalhas: 0 a 0 e «Primeira batalha».
    testWidgets(
      'JogarVazio',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogar,
        'JogarVazio',
        extra: [
          ...comJogar(),
          ...comDuelos(duelosTeste(historico: const [])),
        ],
      ),
    );

    // A última foi perdida: o Dondo «ups» e «Desforra».
    testWidgets(
      'JogarPerdeu',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogar,
        'JogarPerdeu',
        extra: [
          ...comJogar(),
          ...comDuelos(
            duelosTeste(historico: [RepositorioDuelosFalso.exemplo.last]),
          ),
        ],
      ),
    );

    testWidgets(
      'JogarOk',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogar,
        'JogarOk',
        extra: comJogar(
          atividade: atividadeExemplo(),
          registo: seteDiasSeguidos(),
          aviso: 'Treino guardado: +20 XP',
        ),
      ),
    );

    testWidgets(
      'Praticar',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogar,
        'Praticar',
        extra: jogar,
        preparar: (tester) async {
          await tester.tap(find.text('5'));
          await esperar(tester);
        },
      ),
    );
  });

  group('batalhas', () {
    testWidgets(
      'Batalhas',
      (tester) => capturarFluxo(
        tester,
        Rotas.batalhas,
        'Batalhas',
        extra: comDuelos(duelosTeste()),
      ),
    );

    testWidgets(
      'Procurar',
      (tester) => capturarFluxo(
        tester,
        Rotas.procurar('mat'),
        'Procurar',
        extra: comDuelos(DuelosParados()),
      ),
    );

    // Abre-se à mão: o relógio do PNG marca «12 s», e o capturarFluxo
    // deixaria passar mais tempo.
    testWidgets('Duelo', (tester) async {
      final perguntas = await RepositorioQuizPng().novaRonda(
        const FonteTreino(disciplina: 'mat', quantidade: RegrasDuelo.perguntas),
      );
      await comSombras(() async {
        await pumpDondza(
          tester,
          Rotas.duelo,
          overrides: [
            ...sessao(),
            ...comDuelos(duelosTeste()),
            ...comPartida(
              partidaPng(perguntas: perguntas, tu: 3, adversario: 2),
            ),
          ],
          bottomInset: gestosFluxo,
        );
        for (var i = 0; i < 3; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(seconds: 1));
        }
        expect(find.text('12 s'), findsOneWidget);
        await expectScreen('Duelo');
      });
    });

    testWidgets(
      'VitoriaB',
      (tester) => capturarFluxo(
        tester,
        Rotas.fimDuelo,
        'VitoriaB',
        extra: comPartida(partidaPng(tu: 6, adversario: 4)),
      ),
    );
  });
}
