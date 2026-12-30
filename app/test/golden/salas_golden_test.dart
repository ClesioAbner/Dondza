// Capturas das salas e do Duelo de bandeiras (etapa 6, parte B), para
// comparar com o PNG do design com o mesmo ID.
import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/jogar/domain/jogador.dart';
import 'package:dondza/features/salas/controlador_cultura.dart';
import 'package:dondza/features/salas/data/repositorio_salas.dart';
import 'package:dondza/features/salas/domain/sala.dart';
import 'package:flutter/widgets.dart' show EditableText, FocusManager;
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_salas.dart';
import '../support/quiz_png.dart';

void main() {
  setUpAll(loadAppFonts);

  group('salas', () {
    // `7-entrar-numa-sala`: quatro algarismos escritos.
    testWidgets(
      'EntrarSala',
      (tester) => capturarFluxo(
        tester,
        Rotas.entrarSala,
        'EntrarSala',
        extra: comSalas(salasTeste(abertas: true)),
        preparar: (tester) async {
          await tester.enterText(find.byType(EditableText), '4829');
          // Sem o cursor a piscar.
          FocusManager.instance.primaryFocus?.unfocus();
          await esperar(tester);
        },
      ),
    );

    // Para a sala de 10 cheia: os colegas do repositório são só 6.
    const maisColegas = [
      Jogador(id: 'rt', nome: 'Rute', iniciais: 'RT'),
      Jogador(id: 'jo', nome: 'Jordão', iniciais: 'JO'),
      Jogador(id: 'lu', nome: 'Lurdes', iniciais: 'LU'),
    ];

    // A tua sala com [lugares] lugares e [sentados] pessoas (tu primeiro),
    // como nas imagens 6-sala-de-02 a 6-sala-de-10.
    List<Override> salaCom(int lugares, int sentados) => comSalas(
      RepositorioSalasFalso(
        quiz: RepositorioQuizPng(),
        chegada: Duration.zero,
        abertas: [
          Sala(
            codigo: codigoPng,
            config: const ConfigSala(),
            anfitriao: Jogador.tu,
            jogadores: [
              Jogador.tu,
              ...[
                ...RepositorioSalasFalso.colegas,
                ...maisColegas,
              ].take(sentados - 1),
            ],
            lugares: lugares,
          ),
        ],
      ),
    );

    for (final (lugares, sentados) in [
      (2, 1),
      (4, 3),
      (6, 4),
      (8, 6),
      (10, 10),
    ]) {
      final nome = lugares == 4 ? 'Sala' : 'Sala$lugares';
      testWidgets(
        nome,
        (tester) => capturarFluxo(
          tester,
          Rotas.sala(codigoPng),
          nome,
          extra: salaCom(lugares, sentados),
        ),
      );
    }

    // `6-sala-mudar-o-jogo`.
    testWidgets(
      'Sala_Mudar',
      (tester) => capturarFluxo(
        tester,
        Rotas.sala(codigoPng),
        'Sala_Mudar',
        extra: salaCom(4, 3),
        preparar: (tester) async {
          await tester.tap(find.text('Mudar'));
          await esperar(tester);
        },
      ),
    );

    // `6-sala-quem-entrou`: a sala de Ayrton, à espera que comece.
    testWidgets(
      'Sala_QuemEntrou',
      (tester) => capturarFluxo(
        tester,
        Rotas.sala(codigoPng),
        'Sala_QuemEntrou',
        extra: comSalas(
          RepositorioSalasFalso(
            quiz: RepositorioQuizPng(),
            chegada: Duration.zero,
            abertas: [
              salaDeAyrton.copyWith(
                jogadores: [
                  ayrton,
                  RepositorioSalasFalso.colegas.first,
                  Jogador.tu,
                ],
              ),
            ],
          ),
        ),
      ),
    );

    testWidgets(
      'Jogador',
      (tester) => capturarFluxo(
        tester,
        Rotas.sala(codigoPng),
        'Jogador',
        extra: salaCom(4, 3),
        preparar: (tester) async {
          await tester.tap(find.text('Nelson'));
          await esperar(tester);
        },
      ),
    );

    // `10-classificacao-da-sala`.
    testWidgets(
      'Classificacao',
      (tester) => capturarFluxo(
        tester,
        Rotas.classificacao,
        'Classificacao',
        extra: [
          ...comSalas(
            RepositorioSalasFalso(
              quiz: RepositorioQuizPng(),
              chegada: Duration.zero,
              abertas: [salaDeAyrton],
            ),
          ),
          ...comJogoGrupo(classificacaoPng()),
        ],
      ),
    );

    testWidgets(
      'Duelo4',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogoGrupo,
        'Duelo4',
        extra: [...comSalas(salasTeste()), ...comJogoGrupo(duelo4Png())],
      ),
    );

    // `10-batalha-de-bandeiras/2-cultura` e `3-carimbado`.
    testWidgets(
      'Duelo4_Cultura',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogoGrupo,
        'Duelo4_Cultura',
        extra: [
          ...comSalas(salasTeste()),
          ...comJogoGrupo(duelo4Cultura()),
          ...comCultura(const CulturaDuelo.pergunta(culturaPng)),
        ],
      ),
    );

    for (final (nome, ganhou) in [
      ('Duelo4_Carimbado', true),
      ('Duelo4_Quase', false),
    ]) {
      testWidgets(
        nome,
        (tester) => capturarFluxo(
          tester,
          Rotas.jogoGrupo,
          nome,
          extra: [
            ...comSalas(salasTeste()),
            ...comJogoGrupo(duelo4Cultura()),
            ...comCultura(
              CulturaDuelo.fim((curiosidade: curiosidadePng, ganhou: ganhou)),
            ),
          ],
        ),
      );
    }

    // `4-a-nossa-bandeira`: Moçambique vem logo com a pergunta de cultura.
    testWidgets(
      'Duelo4_Mocambique',
      (tester) => capturarFluxo(
        tester,
        Rotas.jogoGrupo,
        'Duelo4_Mocambique',
        extra: [
          ...comSalas(salasTeste()),
          ...comJogoGrupo(duelo4Cultura(pergunta: perguntaMocambique)),
        ],
      ),
    );
  });
}
