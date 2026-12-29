// Capturas da etapa 5 (Estudar com documentos), para comparar com
// o PNG do design com o mesmo ID.
import 'dart:async';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/estudo/data/gerador_perguntas.dart';
import 'package:dondza/features/estudo/domain/documento.dart';
import 'package:dondza/features/estudo/domain/estudo.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_estudo.dart';

void main() {
  setUpAll(loadAppFonts);

  group('etapa 5: estudar', () {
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

    testWidgets(
      'QuizDoc',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoDoc('bio'),
        'QuizDoc',
        extra: comEstudo(iniciais: [documentoQuizDoc()]),
      ),
    );

    testWidgets(
      'Aberta',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoDoc('bio'),
        'Aberta',
        extra: comEstudo(iniciais: [documentoAberta()]),
      ),
    );

    testWidgets(
      'Reportar',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoDoc('bio'),
        'Reportar',
        extra: comEstudo(iniciais: [documentoQuizDoc()]),
        preparar: (tester) async {
          await tester.tap(find.text('Reportar'));
          await esperar(tester);
        },
      ),
    );

    testWidgets(
      'Reportado',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoDoc('bio'),
        'Reportado',
        extra: comEstudo(iniciais: [documentoQuizDoc()]),
        preparar: (tester) async {
          await tester.tap(find.text('Reportar'));
          await esperar(tester);
          await tester.tap(find.text('A resposta está errada'));
          await esperar(tester);
        },
      ),
    );

    testWidgets(
      'FimEstudo',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoFim('bio'),
        'FimEstudo',
        extra: [...comEstudo(), ...comFimEstudo()],
      ),
    );

    testWidgets(
      'ErroFicheiro',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoErro(scan: false),
        'ErroFicheiro',
        extra: comEstudo(),
      ),
    );

    testWidgets(
      'ErroScan',
      (tester) => capturarFluxo(
        tester,
        Rotas.estudoErro(scan: true),
        'ErroScan',
        extra: comEstudo(),
      ),
    );
  });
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
}
