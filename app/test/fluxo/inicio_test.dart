import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/aprender/percebe_screen.dart';
import 'package:dondza/features/caminho/data/repositorio_caminho.dart';
import 'package:dondza/features/caminho/domain/caminho.dart';
import 'package:dondza/features/disciplinas/domain/caderno.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:dondza/features/inicio/domain/resumo_inicio.dart';
import 'package:dondza/features/progresso/data/repositorio_registo.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_caminho.dart';
import '../support/passos_ficheiro.dart';
import '../support/sessao.dart';

/// O Início da actualização do fluxo (design → 1-inicio).
void main() {
  Disciplina disciplina(String id, String nome) => Disciplina(
    id: id,
    nome: nome,
    imagem: 'ic_$id.png',
    temas: '',
    porNivel: const {},
  );

  final catalogo = [
    disciplina('mat', 'Matemática'),
    disciplina('por', 'Português'),
    disciplina('ing', 'Inglês'),
    disciplina('fis', 'Física'),
    disciplina('qui', 'Química'),
  ];

  group('Caderno', () {
    test('por começar, e depois o nível e a lição em curso', () {
      final novo = Caderno(disciplina: catalogo.first);
      expect(novo.comecado, isFalse);
      expect(novo.textoNivel, 'Por começar');

      final usado = Caderno(
        disciplina: catalogo.first,
        caminho: const ProgressoCaminho(
          passados: {'iniciante-1', 'iniciante-2'},
        ),
      );
      expect(usado.textoLicao, '3 de 5');
      expect(usado.textoNivel, 'Iniciante, 3 de 5');
      expect(usado.feitas, 2);

      final medio = progressoAte(NivelTrilha.medio, 0);
      expect(
        Caderno(disciplina: catalogo.first, caminho: medio).textoNivel,
        'Médio, 1 de 5',
      );
      // Quem só respondeu no quiz também já começou.
      expect(
        Caderno(disciplina: catalogo[1], usos: 1).textoNivel,
        'Iniciante, 1 de 5',
      );
    });

    test('o passo 5 e o caminho acabado contam como 5 de 5', () {
      final quinto = Caderno(
        disciplina: catalogo.first,
        caminho: progressoAte(NivelTrilha.iniciante, 4),
      );
      expect(quinto.textoLicao, '5 de 5');
      expect(quinto.feitas, 4);
      final acabado = Caderno(
        disciplina: catalogo.first,
        caminho: progressoAte(NivelTrilha.dificil, 5),
      );
      expect(acabado.textoLicao, '5 de 5');
      expect(acabado.feitas, RegrasCaminho.passosPorNivel);
    });
  });

  group('ResumoInicio', () {
    List<Caderno> cadernos([Map<String, int> usos = const {}]) => [
      for (final d in catalogo) Caderno(disciplina: d, usos: usos[d.id] ?? 0),
    ];

    test('conta nova: Matemática e as três seguintes do catálogo', () {
      final resumo = ResumoInicio.de(cadernos());
      expect(resumo.atual.id, 'mat');
      expect([for (final c in resumo.seguintes) c.id], ['por', 'ing', 'fis']);
    });

    test('a última jogada no cartão e as mais usadas na pilha', () {
      final resumo = ResumoInicio.de(
        cadernos({'fis': 4, 'qui': 9, 'ing': 2}),
        ultima: 'fis',
      );
      expect(resumo.atual.id, 'fis');
      // Sem repetir a do cartão; com o mesmo uso, a ordem do catálogo.
      expect([for (final c in resumo.seguintes) c.id], ['qui', 'ing', 'mat']);
    });

    test('uma última que já não existe volta a Matemática', () {
      expect(ResumoInicio.de(cadernos(), ultima: 'xyz').atual.id, 'mat');
    });
  });

  group('registo', () {
    final dia = DateTime(2026, 12, 20);
    DiaEstudo vazio(DateTime d) => DiaEstudo(dia: d, respostas: 0, certas: 0);

    test('a disciplina jogada passa para o fim (a mais recente)', () {
      final registo = vazio(dia)
          .mais(certa: true, disciplina: 'mat')
          .mais(certa: true, disciplina: 'fis')
          .mais(certa: false, disciplina: 'mat');
      expect(registo.disciplinas.keys, ['fis', 'mat']);
      expect(registo.disciplinas['mat']!.respostas, 2);
    });

    test('a última é a do dia mais recente, e os usos somam-se', () {
      final dias = [
        vazio(dia).mais(certa: true, disciplina: 'qui'),
        vazio(dia.subtract(const Duration(days: 1)))
            .mais(certa: true, disciplina: 'por')
            .mais(certa: true, disciplina: 'qui'),
      ];
      expect(ultimaDisciplina(dias), 'qui');
      expect(usosPorDisciplina(dias), {'qui': 2, 'por': 1});
      expect(ultimaDisciplina(const []), isNull);
    });
  });

  group('ecrã', () {
    Future<void> abrir(
      WidgetTester tester, {
      List<Override> mais = const [],
      List<Override>? conta,
    }) async {
      await pumpDondza(
        tester,
        Rotas.inicio,
        overrides: [...(conta ?? sessao()), ...mais],
      );
      await settleImages(tester);
    }

    testWidgets('conta nova: o nome, Matemática por começar e a pilha', (
      tester,
    ) async {
      await abrir(tester);
      for (final texto in [
        RepositorioContaFalso.nomeExemplo,
        'Matemática',
        'Por começar',
        'Começar',
        'Disciplinas',
        'Ver todas',
        'Português',
        'Inglês',
        'Física',
        'Criar sala',
      ]) {
        expect(find.text(texto), findsWidgets, reason: texto);
      }
      // O topo antigo saiu, e o Duelo de bandeiras está só no Jogar.
      for (final texto in [
        'Duelo de bandeiras',
        'Olá!',
        'Faltam 7 perguntas hoje',
        'Lição 3 de 5',
      ]) {
        expect(find.text(texto), findsNothing, reason: texto);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('depois de jogar: a última no cartão, com o nível', (
      tester,
    ) async {
      final hoje = DateTime(agoraTeste.year, agoraTeste.month, agoraTeste.day);
      await abrir(
        tester,
        mais: [
          repositorioRegistoProvider.overrideWithValue(
            RepositorioRegistoMemoria([
              DiaEstudo(dia: hoje, respostas: 0, certas: 0)
                  .mais(certa: true, disciplina: 'qui')
                  .mais(certa: true, disciplina: 'por'),
            ]),
          ),
          repositorioCaminhoProvider.overrideWithValue(
            RepositorioCaminhoMemoria(const {
              'por': ProgressoCaminho(passados: {'iniciante-1', 'iniciante-2'}),
            }),
          ),
        ],
      );
      expect(find.text('Português'), findsOneWidget);
      expect(find.text('Iniciante, 3 de 5'), findsOneWidget);
      expect(find.text('Continuar'), findsOneWidget);
      // Química foi jogada: na pilha diz a lição, não «Começar».
      expect(find.text('Química'), findsOneWidget);
      expect(find.text('1 de 5'), findsOneWidget);
    });

    testWidgets('uma disciplina de nome comprido vai em duas linhas', (
      tester,
    ) async {
      final hoje = DateTime(agoraTeste.year, agoraTeste.month, agoraTeste.day);
      await abrir(
        tester,
        mais: [
          repositorioRegistoProvider.overrideWithValue(
            RepositorioRegistoMemoria([
              DiaEstudo(
                dia: hoje,
                respostas: 0,
                certas: 0,
              ).mais(certa: true, disciplina: 'art'),
            ]),
          ),
        ],
      );
      final nome = tester.widget<Text>(find.text('Artistas de Moçambique'));
      expect(nome.maxLines, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('um nome comprido acaba em reticências, sem overflow', (
      tester,
    ) async {
      await abrir(
        tester,
        conta: sessao(
          perfil: RepositorioContaFalso.exemplo.copyWith(
            nome: 'Maria Esperança da Conceição Nhantumbo Macuácua',
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final nome = tester.widget<Text>(find.textContaining('Maria Esperança'));
      expect(nome.maxLines, 1);
      expect(nome.overflow, TextOverflow.ellipsis);
    });

    testWidgets('sem fotografia mostra o bicho, sempre o mesmo', (
      tester,
    ) async {
      const ayrton = Perfil(nome: 'Ayrton Macamo', email: 'ayrton@gmail.com');
      await abrir(tester, conta: sessao(perfil: ayrton));
      final bicho = Avatar.bichoDe(ayrton.identificador);
      expect(
        find.byWidgetPredicate((w) => w is Imagem && w.ficheiro == bicho),
        findsWidgets,
      );
      expect(find.text('Ayrton Macamo'), findsOneWidget);
    });

    testWidgets('as imagens que se tocam têm texto para o leitor de ecrã', (
      tester,
    ) async {
      await abrir(tester);
      expect(find.bySemanticsLabel('O teu perfil'), findsOneWidget);
      expect(find.bySemanticsLabel('Ver todas'), findsOneWidget);
      // Sem a bandeira ao lado do nome (pedido do utilizador).
      expect(find.bySemanticsLabel('Moçambique'), findsNothing);
    });

    testWidgets('o menu tem as 5 abas e o Início escolhido', (tester) async {
      await abrir(tester);
      for (final aba in Aba.values) {
        expect(find.text(aba.rotulo), findsOneWidget, reason: aba.rotulo);
      }
      final menu = tester.widget<MenuDondza>(find.byType(MenuDondza));
      expect(menu.atual, Aba.inicio);
    });

    testWidgets('«Ver todas» abre as Disciplinas e a seta volta', (
      tester,
    ) async {
      await abrir(tester);
      await tester.tap(find.text('Ver todas'));
      await settleImages(tester);
      expect(find.text('Disciplinas'), findsOneWidget);
      expect(find.text('Jogos e tradições'), findsOneWidget);
      expect(find.text('Biologia'), findsOneWidget);
      expect(find.byType(MenuDondza), findsNothing);

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await settleImages(tester);
      expect(find.text('Ver todas'), findsOneWidget);
    });

    testWidgets('nos cadernos, só os começados dizem a lição', (tester) async {
      await pumpDondza(
        tester,
        Rotas.disciplinas,
        overrides: [
          ...sessao(),
          repositorioCaminhoProvider.overrideWithValue(
            RepositorioCaminhoMemoria(const {
              'fis': ProgressoCaminho(passados: {'iniciante-1', 'iniciante-2'}),
            }),
          ),
        ],
      );
      await settleImages(tester);
      expect(find.text('3 de 5'), findsOneWidget);
      expect(find.bySemanticsLabel('Física, 3 de 5'), findsOneWidget);
      expect(find.bySemanticsLabel('Química'), findsOneWidget);
      expect(find.text('Começar'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('«Começar» numa conta nova explica Matemática', (tester) async {
      await abrir(tester);
      await tester.tap(find.text('Começar').first);
      await settleImages(tester);
      expect(find.byType(EcraPercebe), findsOneWidget);
      expect(find.text('Matemática'), findsOneWidget);
      final passo = passosDe('matematica').doNivel(NivelTrilha.iniciante).first;
      expect(find.text(passo.assunto), findsOneWidget);
    });
  });
}
