// Capturas da aba Jogar e da Batalha rápida, para comparar com os ecrãs
// do design (secção 6-jogar).
import 'package:dondza/app/rotas.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/jogar/data/repositorio_amigos.dart';
import 'package:dondza/features/jogar/domain/duelo.dart';
import 'package:dondza/features/jogar/domain/sozinho.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_jogar.dart';
import '../support/dados_sozinho.dart';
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
  });

  group('sozinho', () {
    // `11-sozinho`: Matemática e Português com dois passos cada.
    testWidgets(
      'Sozinho',
      (tester) => capturarFluxo(
        tester,
        Rotas.sozinho,
        'Sozinho',
        extra: [...jogar, ...quizPng(), ...passadosSozinho()],
      ),
    );

    testWidgets(
      'Sozinho_SemPassos',
      (tester) => capturarFluxo(
        tester,
        Rotas.sozinho,
        'Sozinho_SemPassos',
        extra: [...jogar, ...quizPng(), ...passadosSozinho(mat: 0, por: 0)],
      ),
    );

    // `11-sozinho-resultado`: 8 em 10, falhou as duas primeiras.
    testWidgets(
      'Sozinho_Resultado',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogoSozinho(tudoMisturado, 10),
        'Sozinho_Resultado',
        extra: [...jogar, ...quizSozinhoPng(), ...passadosSozinho()],
        preparar: (tester) async {
          for (var i = 0; i < 10; i++) {
            final opcoes = find.descendant(
              of: find.byType(Respostas),
              matching: find.byType(Tocavel),
            );
            await tester.tap(i < 2 ? opcoes.at(1) : opcoes.first);
            await tester.pump();
            await tester.tap(find.text('Confirmar'));
            await esperar(tester);
            await tester.tap(
              find.text(i < 2 ? 'Percebi, próxima' : 'Próxima').last,
            );
            await esperar(tester);
          }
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
      (tester) => capturarEncontro(tester, encontroMercia, 'Encontramos'),
    );

    testWidgets(
      'JogasComigo',
      (tester) => capturarEncontro(tester, encontroDondo, 'JogasComigo'),
    );

    // `8-batalha`: a 8.ª pergunta, 4 contra 3, com o relógio nos 11.
    // Abre-se à mão: o capturarFluxo deixaria passar mais tempo.
    Future<void> capturarBatalha(
      WidgetTester tester,
      String nome, {
      Future<void> Function(WidgetTester tester)? depois,
    }) async {
      final perguntas = await RepositorioQuizPng().novaRonda(
        const FonteMistura(RegrasDuelo.perguntas),
      );
      await comSombras(() async {
        await pumpDondza(
          tester,
          Rotas.duelo,
          overrides: [
            ...sessao(),
            // As respostas nunca chegam: fica «À espera de Nelson...».
            ...comDuelos(DuelosParados()),
            ...comPartida(
              partidaPng(perguntas: perguntas, tu: 4, adversario: 3, indice: 7),
            ),
          ],
          bottomInset: gestosFluxo,
        );
        for (var i = 0; i < 4; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump(const Duration(seconds: 1));
        }
        expect(find.bySemanticsLabel('11 segundos'), findsOneWidget);
        await depois?.call(tester);
        await expectScreen(nome);
      });
    }

    testWidgets('Duelo', (tester) => capturarBatalha(tester, 'Duelo'));

    testWidgets(
      'Duelo_espera',
      (tester) => capturarBatalha(
        tester,
        'Duelo_espera',
        depois: (tester) async {
          await tester.tap(find.text('x = 4'));
          await tester.pump();
        },
      ),
    );

    testWidgets(
      'Duelo_sair',
      (tester) => capturarBatalha(
        tester,
        'Duelo_sair',
        depois: (tester) async {
          await tester.binding.handlePopRoute();
          await esperar(tester);
        },
      ),
    );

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

    // `9-ganhaste`, `9-perdeste`, `9-empate`.
    for (final (nome, tu, outro) in [
      ('VitoriaB', 7, 5),
      ('DerrotaB', 5, 7),
      ('EmpateB', 6, 6),
    ]) {
      testWidgets(
        nome,
        (tester) => capturarFluxo(
          tester,
          Rotas.fimDuelo,
          nome,
          extra: comPartida(partidaPng(tu: tu, adversario: outro)),
        ),
      );
    }

    testWidgets(
      'FimTreino',
      (tester) => capturarFluxo(
        tester,
        Rotas.fimDuelo,
        'FimTreino',
        extra: comPartida(
          partidaPng(tu: 7, adversario: 5, contra: Jogador.dondo),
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

    testWidgets(
      'Opcoes_Pessoa',
      (tester) => capturarFluxo(
        tester,
        Rotas.amigo,
        'Opcoes_Pessoa',
        preparar: (tester) async {
          await tester.longPress(find.text('Nelson'));
          await esperar(tester);
        },
      ),
    );

    testWidgets(
      'DesafioRecebido',
      (tester) => capturarFluxo(
        tester,
        Rotas.desafioRecebido(desafioNelson.id),
        'DesafioRecebido',
        extra: [
          repositorioAmigosProvider.overrideWithValue(
            RepositorioAmigosFalso(recebidos: [desafioNelson]),
          ),
        ],
      ),
    );

    testWidgets(
      'FaltaAmigo',
      (tester) => capturarFluxo(
        tester,
        Rotas.faltaAmigo,
        'FaltaAmigo',
        extra: comPartida(partidaPng(tu: 7, desafio: desafioANelson)),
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
