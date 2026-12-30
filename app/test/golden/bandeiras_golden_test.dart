// Capturas das Bandeiras (`6-jogar/12-bandeiras`), para comparar com o PNG
// do design com o mesmo ID.
import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/bandeiras/controlador_bandeiras.dart';
import 'package:dondza/features/bandeiras/data/repositorio_progresso_bandeiras.dart';
import 'package:dondza/features/bandeiras/domain/bandeiras.dart';
import 'package:dondza/features/bandeiras/jogo_bandeiras_screen.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/jogar/domain/jogador.dart';
import 'package:dondza/features/salas/data/repositorio_salas.dart';
import 'package:dondza/features/salas/domain/jogo_grupo.dart';
import 'package:dondza/features/salas/domain/sala.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_bandeiras.dart';
import '../support/dados_salas.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

void main() {
  setUpAll(loadAppFonts);

  PaisBandeira pais(String codigo) =>
      paisesTeste.firstWhere((p) => p.codigo == codigo);

  /// «De que país é?» com a bandeira de [codigo] e os nomes de [opcoes].
  PerguntaComCerta nomes(String codigo, List<String> opcoes) => (
    pergunta: PerguntaQuiz(
      id: 'bandeira-$codigo-pais',
      enunciado: 'De que país é?',
      opcoes: [for (final c in opcoes) pais(c).pais],
      imagem: pais(codigo).imagem,
      forma: FormaPergunta.imagem,
    ),
    certa: opcoes.indexOf(codigo),
    codigo: codigo,
    de: [for (final c in opcoes) pais(c).de],
  );

  /// «Toca na bandeira …» de [codigo] entre as bandeiras de [opcoes].
  PerguntaComCerta tocar(String codigo, List<String> opcoes) => (
    pergunta: PerguntaQuiz(
      id: 'bandeira-$codigo-tocar',
      enunciado: 'Toca na bandeira ${pais(codigo).de}',
      opcoes: [for (final c in opcoes) pais(c).pais],
      imagensOpcoes: [for (final c in opcoes) pais(c).imagem],
      forma: FormaPergunta.escolherImagem,
    ),
    certa: opcoes.indexOf(codigo),
    codigo: codigo,
    de: [for (final c in opcoes) pais(c).de],
  );

  /// As 10 de um jogo, com [aqui] no lugar [indice].
  List<PerguntaComCerta> dez(int indice, PerguntaComCerta aqui) => [
    for (final (i, c) in const [
      'mz',
      'za',
      'tz',
      'zw',
      'mw',
      'ke',
      'ao',
      'et',
      'pt',
      'br',
    ].indexed)
      i == indice ? aqui : nomes(c, [c, 'zm', 'gh', 'rw']),
  ];

  /// As respostas pelas [marcas] («1» certa, «0» errada).
  List<int?> respostas(List<PerguntaComCerta> perguntas, String marcas) => [
    for (final (i, m) in marcas.split('').indexed)
      m == '1' ? perguntas[i].certa : (perguntas[i].certa + 1) % 4,
  ];

  /// As respostas do Dondo pelas [marcas].
  List<RespostaDondo> dondo(List<PerguntaComCerta> perguntas, String marcas) =>
      [
        for (final (i, p) in perguntas.indexed)
          (
            escolhida: i < marcas.length && marcas[i] == '1'
                ? p.certa
                : (p.certa + 3) % 4,
            tempo: const Duration(seconds: 9),
          ),
      ];

  /// O jogo já no ponto do PNG.
  List<Override> comJogo(JogoBandeiras jogo) => [
    ...bandeirasTeste(),
    controladorBandeirasProvider(jogo.modo).overrideWith(() => _JogoFixo(jogo)),
  ];

  /// Abre [rota], deixa as bandeiras carregar e o relógio andar [tempo];
  /// antes da captura corre [preparar].
  Future<void> capturar(
    WidgetTester tester,
    String rota,
    String nome, {
    required List<Override> extra,
    Duration tempo = Duration.zero,
    void Function(WidgetTester tester)? preparar,
  }) => comSombras(() async {
    await pumpDondza(
      tester,
      rota,
      overrides: [...sessao(), ...extra],
      bottomInset: gestosFluxo,
    );
    // O jogo abre e o relógio começa; só depois anda o [tempo].
    for (var i = 0; i < 2; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();
    }
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump(tempo ~/ 4);
    }
    preparar?.call(tester);
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();
    }
    await expectScreen(nome);
  });

  // `1-com-quem-jogas`: já conhece 12.
  testWidgets(
    'Bandeiras',
    (tester) => capturarFluxo(
      tester,
      Rotas.bandeiras,
      'Bandeiras',
      extra: bandeirasTeste(
        progresso: RepositorioProgressoBandeirasMemoria(
          ProgressoBandeiras(
            conhecidas: ConhecidasBandeiras(
              acertos: {for (final p in paisesTeste.take(12)) p.codigo: 2},
            ),
          ),
        ),
      ),
    ),
  );

  group('contra o Dondo', () {
    // Bandeira 6 de 10, tu com 3 e o Dondo com 2.
    final perguntas = dez(5, nomes('ke', ['mw', 'ke', 'gh', 'zm']));
    final antes = JogoBandeiras(
      modo: ModoBandeiras.dondo,
      perguntas: perguntas,
      dondo: dondo(perguntas, '10010'),
      indice: 5,
      respostas: respostas(perguntas, '11001'),
    );

    // `2-contra-o-dondo`: faltam 11 segundos.
    testWidgets(
      'Bandeiras_Dondo',
      (tester) => capturar(
        tester,
        Rotas.jogoBandeiras('dondo'),
        'Bandeiras_Dondo',
        extra: comJogo(antes),
        tempo: const Duration(seconds: 4),
      ),
    );

    // `2-o-dondo-falhou`: acertaste aos 6 segundos; o Dondo escolheu o
    // Malawi.
    testWidgets(
      'Bandeiras_DondoFalhou',
      (tester) => capturar(
        tester,
        Rotas.jogoBandeiras('dondo'),
        'Bandeiras_DondoFalhou',
        extra: comJogo(antes),
        tempo: const Duration(seconds: 9),
        preparar: (tester) {
          final fixo =
              ProviderScope.containerOf(
                    tester.element(find.byType(EcraJogoBandeiras)),
                  ).read(
                    controladorBandeirasProvider(ModoBandeiras.dondo).notifier,
                  )
                  as _JogoFixo;
          fixo.mostrar(
            antes.copyWith(
              escolhida: () => 1,
              dondoRespondeu: true,
              revelada: true,
              respostas: [...antes.respostas, 1],
            ),
          );
        },
      ),
    );

    // `5-ganhaste-ao-dondo`: 7 contra 6.
    testWidgets(
      'Bandeiras_Ganhaste',
      (tester) => capturar(
        tester,
        Rotas.jogoBandeiras('dondo'),
        'Bandeiras_Ganhaste',
        extra: comJogo(
          JogoBandeiras(
            modo: ModoBandeiras.dondo,
            perguntas: perguntas,
            dondo: dondo(perguntas, '0110110110'),
            indice: 10,
            respostas: respostas(perguntas, '1011011101'),
          ),
        ),
      ),
    );

    // `5-ganhou-o-dondo`: 5 contra 6.
    testWidgets(
      'Bandeiras_GanhouDondo',
      (tester) => capturar(
        tester,
        Rotas.jogoBandeiras('dondo'),
        'Bandeiras_GanhouDondo',
        extra: comJogo(
          JogoBandeiras(
            modo: ModoBandeiras.dondo,
            perguntas: perguntas,
            dondo: dondo(perguntas, '1011010110'),
            indice: 10,
            respostas: respostas(perguntas, '0110010110'),
          ),
        ),
      ),
    );
  });

  group('sozinho', () {
    // 5 de 10: certa, certa, errada, certa e agora o Malawi.
    final perguntas = dez(4, tocar('mw', ['ke', 'mw', 'zm', 'ao']));
    final agora = JogoBandeiras(
      modo: ModoBandeiras.sozinho,
      perguntas: perguntas,
      indice: 4,
      respostas: respostas(perguntas, '1101'),
    );

    // `3-sozinho`.
    testWidgets(
      'Bandeiras_Sozinho',
      (tester) => capturar(
        tester,
        Rotas.jogoBandeiras('sozinho'),
        'Bandeiras_Sozinho',
        extra: comJogo(agora),
      ),
    );

    // `3-sozinho-errada`: tocou na do Quénia.
    testWidgets(
      'Bandeiras_SozinhoErrada',
      (tester) => capturar(
        tester,
        Rotas.jogoBandeiras('sozinho'),
        'Bandeiras_SozinhoErrada',
        extra: comJogo(
          agora.copyWith(
            escolhida: () => 0,
            revelada: true,
            respostas: [...agora.respostas, 0],
          ),
        ),
      ),
    );

    // `4-resultado-sozinho`: 8 em 10, falhou o Malawi e a Etiópia.
    testWidgets(
      'Bandeiras_Resultado',
      (tester) => capturar(
        tester,
        Rotas.jogoBandeiras('sozinho'),
        'Bandeiras_Resultado',
        extra: comJogo(
          JogoBandeiras(
            modo: ModoBandeiras.sozinho,
            perguntas: perguntas,
            indice: 10,
            respostas: respostas(perguntas, '1111011011'),
          ),
        ),
      ),
    );
  });

  group('com amigos', () {
    const mercia = Jogador(id: 'me', nome: 'Mércia', iniciais: 'ME');
    const nelson = Jogador(id: 'ne', nome: 'Nelson', iniciais: 'NE');

    // `6-sala`: a tua sala de 4, em «10 bandeiras».
    testWidgets(
      'Bandeiras_Sala',
      (tester) => capturarFluxo(
        tester,
        Rotas.sala(codigoPng),
        'Bandeiras_Sala',
        extra: comSalas(
          RepositorioSalasFalso(
            quiz: RepositorioQuizPng(),
            chegada: Duration.zero,
            abertas: [
              const Sala(
                codigo: codigoPng,
                config: ConfigSala.bandeiras(),
                anfitriao: Jogador.tu,
                jogadores: [Jogador.tu, nelson, mercia],
              ),
            ],
          ),
        ),
      ),
    );

    // `6-a-jogar-com-amigos`: bandeira 7 de 10, a Mércia à frente; faltam
    // 9 segundos.
    testWidgets(
      'Bandeiras_Amigos',
      (tester) => capturar(
        tester,
        Rotas.jogoGrupo,
        'Bandeiras_Amigos',
        tempo: const Duration(seconds: 6),
        extra: [
          ...comSalas(salasTeste()),
          ...comJogoGrupo(
            PartidaGrupo(
              id: 'grupo-png',
              origem: const JogoDaSala(
                codigo: codigoPng,
                config: ConfigSala.bandeiras(),
              ),
              jogadores: const [Jogador.tu, mercia, nelson],
              perguntas: List.filled(
                10,
                PerguntaQuiz(
                  id: 'bandeira-na-pais',
                  enunciado: 'De que país é?',
                  opcoes: const [
                    'Ruanda',
                    'Botsuana',
                    'Namíbia',
                    'África do Sul',
                  ],
                  imagem: pais('na').imagem,
                  forma: FormaPergunta.imagem,
                ),
              ),
              indice: 6,
              pontos: const {'tu': 4, 'me': 5, 'ne': 3},
            ),
          ),
        ],
      ),
    );
  });
}

/// O jogo parado num ponto, sem o relógio do Dondo.
class _JogoFixo extends ControladorBandeiras {
  _JogoFixo(this._jogo) : super(_jogo.modo);

  final JogoBandeiras _jogo;

  @override
  Future<JogoBandeiras> build() async => _jogo;

  /// Muda o ponto (o relógio fica onde estava).
  void mostrar(JogoBandeiras jogo) => state = AsyncData(jogo);
}
