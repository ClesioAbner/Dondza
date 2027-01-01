// Capturas dos ecrãs do fluxo novo, para comparar com
// o PNG do design com o mesmo ID (393 × 852, com 40 dp de
// barra de estado e 20 dp de barra de gestos).
import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/forma_entrada.dart';
import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/conta/servico_autenticacao.dart';
import 'package:dondza/core/conta/ultima_conta.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/core/partilha.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:dondza/features/entrada/entrada_dondza.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show EditableText, FocusManager;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_caminho.dart';
import '../support/passos_ficheiro.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// A barra de gestos dos PNG do fluxo.
const _gestos = gestosFluxo;

const _capturar = capturarFluxo;

/// Escreve [texto] no campo número [campo] e tira o cursor, como nos PNG.
Future<void> _escrever(WidgetTester tester, String texto, {int campo = 0}) {
  return tester.enterText(find.byType(EditableText).at(campo), texto);
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.tap(find.text(texto).last);
  await esperar(tester);
}

/// Uma lição de Matemática com as perguntas do PNG ([quizPng]).
final _licaoPng = Rotas.licao('mat', NivelTrilha.iniciante, 2);

/// Responde certo às duas primeiras perguntas da Marra e escolhe [escolha]
/// na 3.ª: o PNG mostra a 3.ª.
Future<void> _naPergunta3(
  WidgetTester tester, {
  String? escolha = '144',
}) async {
  for (var i = 0; i < 2; i++) {
    await _tocar(tester, '144');
    await _tocar(tester, 'Confirmar');
    await _tocar(tester, 'Próxima');
  }
  if (escolha != null) await _tocar(tester, escolha);
}

/// `13-quiz-e-passos`: a Marra do passo 3 de Matemática na 3.ª pergunta.
Future<void> _capturarMarra(
  WidgetTester tester,
  String nome, {
  String? escolha = '144',
  Future<void> Function(WidgetTester)? depois,
}) => _capturar(
  tester,
  _licaoPng,
  nome,
  extra: [...quizPng(), ...caminhoMat(progressoAte(NivelTrilha.iniciante, 2))],
  preparar: (tester) async {
    await _naPergunta3(tester, escolha: escolha);
    await depois?.call(tester);
  },
);

void main() {
  setUpAll(loadAppFonts);

  group('etapa 1', () {
    testWidgets('Home', (tester) => _capturar(tester, Rotas.inicio, 'Home'));
  });

  group('passo 4: Marra', () {
    testWidgets('Marra', (tester) => _capturarMarra(tester, 'Marra'));

    testWidgets(
      'Marra_certa',
      (tester) => _capturarMarra(
        tester,
        'Marra_certa',
        depois: (tester) => _tocar(tester, 'Confirmar'),
      ),
    );

    testWidgets(
      'Marra_errada',
      (tester) => _capturarMarra(
        tester,
        'Marra_errada',
        escolha: '24',
        depois: (tester) => _tocar(tester, 'Confirmar'),
      ),
    );

    testWidgets(
      'Marra_erro',
      (tester) => _capturarMarra(
        tester,
        'Marra_erro',
        escolha: '24',
        depois: (tester) async {
          await _tocar(tester, 'Confirmar');
          await tester.tap(find.bySemanticsLabel('Há um erro nesta pergunta'));
          await esperar(tester);
        },
      ),
    );

    testWidgets(
      'Marra_parar',
      (tester) => _capturarMarra(
        tester,
        'Marra_parar',
        escolha: null,
        depois: (tester) async {
          await tester.tap(find.bySemanticsLabel('Parar'));
          await esperar(tester);
        },
      ),
    );
  });

  group('etapa 2: entrada', () {
    // Arranque: o nome inteiro no laranja, antes de a Capa se abrir por
    // dentro do «o» (`0-arranque`). Com as animações ligadas.
    testWidgets('Arranque', (tester) async {
      useDesignSurface(tester, bottomInset: _gestos);
      rootBundle.clear();
      await tester.pumpWidget(
        ProviderScope(
          overrides: sessao(perfil: null),
          child: const DondzaApp(),
        ),
      );
      // As letras (SVG) carregam fora do relógio falso.
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      // A última letra acaba de subir aos 1570 ms; o nome fica até aos 2100.
      await tester.pump(const Duration(milliseconds: 1800));
      await expectScreen('Arranque');
      // Deixa a entrada acabar, para não ficarem relógios pendentes.
      await tester.pump(EntradaDondza.limite);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets(
      'Capa',
      (tester) => _capturar(tester, Rotas.capa, 'Capa', perfil: null),
    );
  });

  group('etapa 2: conta', () {
    /// O nome, o e-mail e a password do Ayrton dos PNG.
    Future<void> preencherCriar(WidgetTester tester, String email) async {
      await _escrever(tester, 'Ayrton Macamo');
      await _escrever(tester, email, campo: 1);
      await _escrever(tester, 'marrar2027', campo: 2);
    }

    Future<void> preencherEntrar(WidgetTester tester, String password) async {
      await _escrever(tester, 'ayrton@gmail.com');
      await _escrever(tester, password, campo: 1);
    }

    testWidgets(
      'Criar_conta',
      (tester) => _capturar(
        tester,
        Rotas.criarConta,
        'Criar_conta',
        perfil: null,
        preparar: (tester) => preencherCriar(tester, 'ayrton@gmail.com'),
      ),
    );

    // O e-mail de exemplo já tem conta: «Entrar nela».
    testWidgets(
      'Criar_email_usado',
      (tester) => _capturar(
        tester,
        Rotas.criarConta,
        'Criar_email_usado',
        perfil: null,
        preparar: (tester) async {
          await preencherCriar(tester, RepositorioContaFalso.emailExemplo);
          FocusManager.instance.primaryFocus?.unfocus();
          await _tocar(tester, 'Criar conta');
        },
      ),
    );

    testWidgets(
      'Nome',
      (tester) => _capturar(
        tester,
        Rotas.nome,
        'Nome',
        perfil: null,
        preparar: (tester) async {
          await _escrever(tester, 'Ayrton Macamo');
          FocusManager.instance.primaryFocus?.unfocus();
        },
      ),
    );

    testWidgets(
      'Entrar',
      (tester) => _capturar(
        tester,
        Rotas.entrar,
        'Entrar',
        perfil: null,
        preparar: (tester) async {
          await preencherEntrar(tester, 'marrar2027');
          FocusManager.instance.primaryFocus?.unfocus();
        },
      ),
    );

    testWidgets(
      'Entrar_password_errada',
      (tester) => _capturar(
        tester,
        Rotas.entrar,
        'Entrar_password_errada',
        perfil: null,
        extra: [
          servicoAutenticacaoProvider.overrideWithValue(
            ServicoAutenticacaoFalso.emMemoria()
              ..falhaSeguinte = FalhaConta.credenciais,
          ),
        ],
        preparar: (tester) async {
          await preencherEntrar(tester, 'marrar2026');
          FocusManager.instance.primaryFocus?.unfocus();
          await _tocar(tester, 'Entrar');
          FocusManager.instance.primaryFocus?.unfocus();
        },
      ),
    );

    testWidgets(
      'Entrar_sem_internet',
      (tester) => _capturar(
        tester,
        Rotas.entrar,
        'Entrar_sem_internet',
        perfil: null,
        extra: [
          servicoAutenticacaoProvider.overrideWithValue(
            ServicoAutenticacaoFalso.emMemoria()
              ..falhaSeguinte = FalhaConta.semInternet,
          ),
        ],
        preparar: (tester) async {
          await preencherEntrar(tester, 'marrar2027');
          FocusManager.instance.primaryFocus?.unfocus();
          await _tocar(tester, 'Entrar');
          FocusManager.instance.primaryFocus?.unfocus();
        },
      ),
    );

    // Já usou este telemóvel, com o Google.
    testWidgets(
      'De_novo',
      (tester) => _capturar(
        tester,
        Rotas.deNovo,
        'De_novo',
        perfil: null,
        ultima: const UltimaConta(nome: 'Ayrton', forma: FormaEntrada.google),
      ),
    );

    testWidgets(
      'Esqueci_password',
      (tester) => _capturar(
        tester,
        Rotas.esqueciPassword,
        'Esqueci_password',
        perfil: null,
        preparar: (tester) async {
          await _escrever(tester, 'ayrton@gmail.com');
          FocusManager.instance.primaryFocus?.unfocus();
        },
      ),
    );

    testWidgets(
      'Ver_email',
      (tester) => _capturar(
        tester,
        Rotas.esqueciPassword,
        'Ver_email',
        perfil: null,
        extra: [partilhaProvider.overrideWithValue(PartilhaFalsa())],
        preparar: (tester) async {
          await _escrever(tester, 'ayrton@gmail.com');
          FocusManager.instance.primaryFocus?.unfocus();
          await _tocar(tester, 'Mandar o link');
        },
      ),
    );

    testWidgets(
      'Confirmar_email',
      (tester) => _capturar(
        tester,
        Rotas.confirmarEmail,
        'Confirmar_email',
        perfil: _porConfirmar,
        extra: [partilhaProvider.overrideWithValue(PartilhaFalsa())],
      ),
    );

    testWidgets(
      'Inicio_confirmar_email',
      (tester) => _capturar(
        tester,
        Rotas.inicio,
        'Inicio_confirmar_email',
        perfil: _porConfirmar,
      ),
    );
  });

  group('etapa 2: textos legais e classe', () {
    testWidgets(
      'Termos',
      (tester) => _capturar(tester, Rotas.termos, 'Termos', perfil: null),
    );

    // Uma conta nova, sem classe: a linha por baixo do nome desaparece.
    testWidgets(
      'PerfilSemClasse',
      (tester) => _capturar(
        tester,
        Rotas.perfil,
        'PerfilSemClasse',
        perfil: const Perfil(nome: 'Tomás Cossa', email: 'tomas@gmail.com'),
      ),
    );
  });

  group('etapa 3: disciplinas', () {
    Future<void> capturar(
      WidgetTester tester,
      String rota,
      String nome, {
      Future<void> Function(WidgetTester tester)? preparar,
    }) => _capturar(tester, rota, nome, extra: quizPng(), preparar: preparar);

    testWidgets(
      'Outras',
      (tester) => capturar(tester, Rotas.disciplinas, 'Outras'),
    );

    /// Percebe e Experimenta de um passo, com o caminho lá.
    Future<void> capturarPasso(
      WidgetTester tester,
      PassoAberto passo,
      String nome, {
      bool experimenta = false,
      Future<void> Function(WidgetTester tester)? preparar,
    }) => _capturar(
      tester,
      experimenta ? passo.experimenta : passo.percebe,
      nome,
      extra: [...quizPng(), ...passo.caminho],
      preparar: preparar,
    );

    // O passo com o quadro em imagem (3-explicacao, 4-pergunta).
    for (final (idFluxo, id) in [
      ('matematica', 'mat'),
      ('artistas_mocambique', 'art'),
    ]) {
      testWidgets(
        'Percebe_$id',
        (tester) => capturarPasso(
          tester,
          PassoAberto.comImagem(idFluxo),
          'Percebe_$id',
        ),
      );
    }

    // O quadro escrito a giz (3-explicacao/passos).
    for (final (id, numero) in [('mat', 4), ('por', 1), ('por', 4)]) {
      testWidgets(
        'Percebe_$id$numero',
        (tester) => capturarPasso(
          tester,
          PassoAberto(id, numero),
          'Percebe_$id$numero',
        ),
      );
    }

    for (final MapEntry(key: id, value: idFluxo)
        in Disciplina.idsFluxo.entries) {
      testWidgets(
        'Experimenta_$id',
        (tester) => capturarPasso(
          tester,
          PassoAberto.comImagem(idFluxo),
          'Experimenta_$id',
          experimenta: true,
        ),
      );
    }

    // Um passo sem visual: o papel quadriculado, só com texto.
    testWidgets(
      'Experimenta_mat4',
      (tester) => capturarPasso(
        tester,
        PassoAberto('mat', 4),
        'Experimenta_mat4',
        experimenta: true,
      ),
    );

    testWidgets(
      'Experimenta_certa',
      (tester) => capturarPasso(
        tester,
        PassoAberto.comImagem('matematica'),
        'Experimenta_certa',
        experimenta: true,
        preparar: (tester) => tester.tap(find.text('25')),
      ),
    );

    testWidgets(
      'Experimenta_errada',
      (tester) => capturarPasso(
        tester,
        PassoAberto.comImagem('matematica'),
        'Experimenta_errada',
        experimenta: true,
        preparar: (tester) => tester.tap(find.text('12')),
      ),
    );

    testWidgets(
      'D_his',
      (tester) => capturar(tester, Rotas.disciplina('his'), 'D_his'),
    );

    testWidgets(
      'D_geo',
      (tester) => capturar(tester, Rotas.disciplina('geo'), 'D_geo'),
    );

    testWidgets(
      'Q_his',
      (tester) => capturar(tester, Rotas.jogoDisciplina('his'), 'Q_his'),
    );

    // Os HTML não desenham a correcção: depois de «Verificar» com a errada.
    testWidgets(
      'Q_his depois de verificar',
      (tester) => capturar(
        tester,
        Rotas.jogoDisciplina('his'),
        'Q_his_verificada',
        preparar: (tester) async {
          await _tocar(tester, '1970');
          await _tocar(tester, 'Verificar');
        },
      ),
    );

    // O fim da ronda (não desenhado nos HTML): 10 respostas, 3 certas.
    testWidgets(
      'Fim da ronda',
      (tester) => capturar(
        tester,
        Rotas.jogoDisciplina('his'),
        'Q_his_fim',
        preparar: (tester) async {
          for (var i = 0; i < 10; i++) {
            await _tocar(tester, i < 3 ? '1962' : '1959');
            await _tocar(tester, 'Verificar');
            await _tocar(tester, 'Continuar');
          }
        },
      ),
    );

    for (final (modo, nome) in [
      ('bandeira', 'GeoBandeira'),
      ('escolhe', 'GeoEscolhe'),
      ('mapa', 'GeoMapa'),
      ('cultura', 'GeoCultura'),
    ]) {
      testWidgets(
        nome,
        (tester) => capturar(tester, Rotas.jogoGeo(modo), nome),
      );
    }

    testWidgets(
      'GeoEscolhe depois de verificar',
      (tester) => capturar(
        tester,
        Rotas.jogoGeo('escolhe'),
        'GeoEscolhe_verificada',
        preparar: (tester) async {
          await tester.tap(find.bySemanticsLabel('Ruanda'));
          await esperar(tester);
          await _tocar(tester, 'Verificar');
        },
      ),
    );
  });
}

/// O Ayrton dos PNG da conta: entrou com e-mail e ainda não o confirmou.
const _porConfirmar = Perfil(
  nome: 'Ayrton Macamo',
  email: 'ayrton@gmail.com',
  entrada: FormaEntrada.email,
  emailPorConfirmar: true,
);
