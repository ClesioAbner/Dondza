// Capturas da aba Jogar e da Batalha rápida, para comparar com
// `actualizacao-fluxo/actualizacao-fluxo/ecras/6-jogar/`.
import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/jogar/data/repositorio_amigos.dart';
import 'package:dondza/features/jogar/domain/duelo.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_jogar.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

void main() {
  setUpAll(loadAppFonts);

  final jogar = comJogar(registo: seteDiasSeguidos());

  /// Abre [rota] e tira a captura [nome] ao fim de [tempo] (em 4 passos):
  /// as imagens carregam fora do relógio falso, que só anda o [tempo].
  Future<void> capturarAos(
    WidgetTester tester,
    String rota,
    String nome, {
    required Duration tempo,
    List<Override> extra = const [],
  }) => comSombras(() async {
    await pumpDondza(
      tester,
      rota,
      overrides: [...sessao(), ...comDuelos(DuelosParados()), ...extra],
      bottomInset: gestosFluxo,
    );
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(tempo ~/ 4);
    }
    await expectScreen(nome);
  });

  /// O Encontrámos com o [encontro], parado no «3» (as páginas já abertas).
  Future<void> capturarEncontro(
    WidgetTester tester,
    Encontro encontro,
    String nome,
  ) => capturarAos(
    tester,
    Rotas.encontramos,
    nome,
    tempo: const Duration(milliseconds: 800),
    extra: comEncontro(encontro),
  );

  group('jogar', () {
    testWidgets(
      'Jogar',
      (tester) => capturarFluxo(tester, Rotas.jogar, 'Jogar', extra: jogar),
    );

    testWidgets(
      'JogarOk',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogar,
        'JogarOk',
        extra: comJogar(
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
          await tester.tap(find.text('Sozinho'));
          await esperar(tester);
        },
      ),
    );

    testWidgets(
      'SalaTurma',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogar,
        'SalaTurma',
        extra: jogar,
        preparar: (tester) async {
          await tester.tap(find.text('Sala da turma'));
          await esperar(tester);
        },
      ),
    );
  });

  group('batalha rápida', () {
    // Aos 4 segundos, como no PNG: ainda «do teu nível».
    testWidgets(
      'Procurar',
      (tester) => capturarAos(
        tester,
        Rotas.procurar(),
        'Procurar',
        tempo: const Duration(seconds: 4),
      ),
    );

    testWidgets(
      'Encontramos',
      (tester) => capturarEncontro(tester, encontroAdelia, 'Encontramos'),
    );

    testWidgets(
      'JogasComigo',
      (tester) => capturarEncontro(tester, encontroDondo, 'JogasComigo'),
    );

    // Abre-se à mão: o relógio do PNG marca «12 s», e o capturarFluxo
    // deixaria passar mais tempo.
    testWidgets('Duelo', (tester) async {
      final perguntas = await RepositorioQuizPng().novaRonda(
        const FonteMistura(RegrasDuelo.perguntas),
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

    // `10-batalha-de-bandeiras/5-lugar-de-mocambique`: nas misturadas, um
    // lugar de Moçambique com a fotografia.
    testWidgets('Duelo_Lugar', (tester) async {
      await comSombras(() async {
        await pumpDondza(
          tester,
          Rotas.duelo,
          overrides: [
            ...sessao(),
            ...comDuelos(duelosTeste()),
            ...comPartida(
              partidaPng(perguntas: [perguntaLugar], tu: 4, adversario: 3),
            ),
          ],
          bottomInset: gestosFluxo,
        );
        await settleImages(tester);
        await expectScreen('Duelo_Lugar');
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

    testWidgets(
      'FimTreino',
      (tester) => capturarFluxo(
        tester,
        Rotas.fimDuelo,
        'FimTreino',
        extra: comPartida(
          const PartidaDuelo(
            id: 'treino',
            disciplina: FonteMistura.id,
            adversario: Jogador.dondo,
            perguntas: [],
            pontosTu: 7,
            pontosAdversario: 5,
          ),
        ),
      ),
    );
  });

  group('desafia um amigo', () {
    testWidgets(
      'Amigo',
      (tester) => capturarFluxo(tester, Rotas.amigo, 'Amigo'),
    );

    testWidgets(
      'AmigoVazio',
      (tester) => capturarFluxo(
        tester,
        Rotas.amigo,
        'AmigoVazio',
        extra: [
          repositorioAmigosProvider.overrideWithValue(
            RepositorioAmigosFalso(amigos: const []),
          ),
        ],
      ),
    );
  });
}

/// A pergunta do PNG `5-lugar-de-mocambique`.
const perguntaLugar = PerguntaQuiz(
  id: 'gorongosa-0',
  enunciado: 'Que lugar é este?',
  opcoes: ['Chimanimani', 'Parque da Gorongosa', 'Cahora Bassa', 'Bazaruto'],
  forma: FormaPergunta.fotografia,
  imagem: 'lugares/v_gorongosa.jpg',
  credito: 'Judy Gallagher, CC BY 2.0',
);
