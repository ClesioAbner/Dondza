// Capturas de Estudar e da sessão de estudo (`11-sessao-de-estudo`), para
// comparar com a imagem do design com o mesmo número.
import 'dart:async';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/estudo/data/gerador_perguntas.dart';
import 'package:dondza/features/estudo/domain/documento.dart';
import 'package:dondza/features/estudo/domain/estudo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_estudo.dart';

void main() {
  setUpAll(loadAppFonts);

  group('11: sessão de estudo', () {
    testWidgets(
      'Estudar',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudar,
        'Estudar',
        extra: comEstudo(iniciais: documentosEstudar()),
      ),
    );

    testWidgets(
      'EstudarVazio',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudar,
        'EstudarVazio',
        extra: comEstudo(),
      ),
    );

    // 0-antes-de-enviar
    testWidgets(
      'Consentimento',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudar,
        'Consentimento',
        extra: comEstudo(iniciais: documentosEstudar()),
        preparar: (tester) async {
          await tester.tap(find.text('Enviar PDF ou Word'));
          await esperar(tester);
        },
      ),
    );

    testWidgets(
      'Enviar',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudar,
        'Enviar',
        extra: comEstudo(iniciais: documentosEstudar(), consentiu: true),
        preparar: (tester) async {
          await tester.tap(find.text('Enviar PDF ou Word'));
          await esperar(tester);
        },
      ),
    );

    testWidgets(
      'NovaSessao',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudar,
        'NovaSessao',
        extra: comEstudo(
          iniciais: documentosEstudar(),
          consentiu: true,
          ultimoPedido: const PedidoPerguntas(
            tipo: TipoPergunta.misturadas,
            quantidade: 10,
          ),
        ),
        preparar: (tester) async {
          await tester.tap(find.text('Enviar PDF ou Word'));
          await esperar(tester);
          await tester.tap(find.text('Escolher no telemóvel'));
          await esperar(tester);
        },
      ),
    );

    // A criar: a IA ainda não respondeu (sem números do servidor).
    testWidgets(
      'ACriar',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudar,
        'ACriar',
        extra: comEstudo(consentiu: true, gerador: _GeradorParado()),
        preparar: (tester) async {
          await tester.tap(find.text('Enviar PDF ou Word'));
          await esperar(tester);
          await tester.tap(find.text('Escolher no telemóvel'));
          await esperar(tester);
          await tester.tap(find.text('Criar 10 perguntas'));
          await esperar(tester);
        },
      ),
    );

    // 5-pergunta-com-figura
    testWidgets(
      'QuizDoc',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoDoc('bio'),
        'QuizDoc',
        extra: [
          ...comEstudo(iniciais: [documentoQuizDoc()]),
          ...comFiguras,
        ],
        preparar: (tester) async {
          await tester.tap(find.text('Cloroplasto'));
          await esperar(tester);
        },
      ),
    );

    // 6-pergunta-sem-figura
    testWidgets(
      'SemFigura',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoDoc('bio'),
        'SemFigura',
        extra: comEstudo(iniciais: [documentoSemFigura()]),
        preparar: (tester) async {
          await tester.tap(find.text('Mitocôndria'));
          await esperar(tester);
        },
      ),
    );

    // 7-certa
    testWidgets(
      'Certa',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoDoc('bio'),
        'Certa',
        extra: [
          ...comEstudo(iniciais: [documentoQuizDoc()]),
          ...comFiguras,
        ],
        preparar: (tester) => _responder(tester, 'Cloroplasto'),
      ),
    );

    // 8-errada
    testWidgets(
      'Errada',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoDoc('bio'),
        'Errada',
        extra: [
          ...comEstudo(iniciais: [documentoQuizDoc()]),
          ...comFiguras,
        ],
        preparar: (tester) => _responder(tester, 'Mitocôndria'),
      ),
    );

    // 9-escrever
    testWidgets(
      'Escrever',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoDoc('bio'),
        'Escrever',
        extra: comEstudo(iniciais: [documentoAberta()]),
        preparar: (tester) async {
          await tester.enterText(find.byType(TextField), respostaMembrana);
          await esperar(tester);
          FocusManager.instance.primaryFocus?.unfocus();
          await esperar(tester);
        },
      ),
    );

    // 10-comparar
    testWidgets(
      'Comparar',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoDoc('bio'),
        'Comparar',
        extra: comEstudo(iniciais: [documentoAberta()]),
        preparar: (tester) async {
          await tester.enterText(find.byType(TextField), respostaMembrana);
          await esperar(tester);
          await tester.tap(find.text('Comparar com o documento'));
          await esperar(tester);
        },
      ),
    );

    // 11-resultado
    testWidgets(
      'FimEstudo',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoFim('bio'),
        'FimEstudo',
        extra: [...comEstudo(), ...comFimEstudo()],
      ),
    );

    // 12-ficheiro-ilegivel
    testWidgets(
      'ErroFicheiro',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoErro(
          ProblemaFicheiro.fotografias,
          nome: 'Fotos do caderno.pdf',
          paginas: 6,
        ),
        'ErroFicheiro',
        extra: comEstudo(),
      ),
    );
  });
}

/// Toca em [opcao] e em «Confirmar».
Future<void> _responder(WidgetTester tester, String opcao) async {
  await tester.tap(find.text(opcao));
  await esperar(tester);
  await tester.tap(find.text('Confirmar'));
  await esperar(tester);
}

/// Uma IA que nunca responde (Gerar fica «A ler o teu documento…»).
class _GeradorParado implements GeradorPerguntas {
  @override
  Future<PerguntasGeradas> gerar(
    DocumentoLido documento,
    PedidoPerguntas pedido,
  ) => Completer<PerguntasGeradas>().future;

  @override
  Future<bool> corrigirAberta({
    required String pergunta,
    required String modelo,
    required String resposta,
  }) async => true;

  @override
  Future<List<bool>> ideiasDitas({
    required String pergunta,
    required List<String> ideias,
    required String resposta,
  }) async => [for (final _ in ideias) true];
}
