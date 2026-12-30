// Capturas da Volta ao mundo, para comparar com os ecrãs do design
// (secção 9-volta-ao-mundo).
import 'package:dondza/app/rotas.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_mundo.dart';
import '../support/dados_perfil.dart';
import '../support/responder_lugar.dart';

void main() {
  setUpAll(loadAppFonts);

  // Como nos JPG: os 4 primeiros de Maputo feitos, a seguir a Fortaleza.
  // Um repositório novo em cada teste: responder guarda progresso.
  List<Override> volta({Set<String>? feitos}) =>
      comVolta(feitos: feitos ?? quatroFeitos);

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await settleImages(tester);
  }

  /// Responde bem às [quantas] primeiras de [lugar].
  Future<void> antes(WidgetTester tester, String lugar, int quantas) async {
    for (var i = 0; i < quantas; i++) {
      await responderLugar(tester, lugar, certa: true);
    }
  }

  testWidgets(
    'Mundo_Capa',
    (tester) => capturarFluxo(
      tester,
      Rotas.mundo,
      'Mundo_Capa',
      extra: comVolta(capa: CapaTeste.primeira),
    ),
  );

  for (final (rota, nome, feitos) in [
    (Rotas.mundo, 'Mundo_Entrada', null),
    (Rotas.lugar('fortaleza'), 'Mundo_Lugar', null),
    (Rotas.listaMundo('mocambique'), 'Mundo_Lista', null),
    (Rotas.listaMundo('africa'), 'Mundo_ListaAfrica', null),
    (Rotas.mapaMundo, 'Mundo_Mapa', null),
    (Rotas.passaporte, 'Mundo_Passaporte', lugaresDaZona('maputo').toSet()),
  ]) {
    testWidgets(
      nome,
      (tester) => capturarFluxo(
        tester,
        rota,
        nome,
        perfil: ayrton,
        extra: volta(feitos: feitos),
      ),
    );
  }

  // As perguntas, uma de cada tipo, com uma resposta escolhida.
  for (final (nome, lugar, antesDela, escolha) in [
    ('Mundo_PerguntaPerto', 'catedral', 0, 1),
    ('Mundo_PerguntaEscolhe', 'catedral', 1, 2),
    ('Mundo_PerguntaCompara', 'estacao', 1, 0),
    ('Mundo_PerguntaFoto', 'estacao', 2, 1),
    ('Mundo_PerguntaMapa', 'gorongosa', 2, 0),
    ('Mundo_PerguntaBandeiras', 'coliseu', 2, 0),
  ]) {
    testWidgets(
      nome,
      (tester) => capturarFluxo(
        tester,
        Rotas.perguntasLugar(lugar),
        nome,
        extra: volta(),
        preparar: (tester) async {
          await antes(tester, lugar, antesDela);
          await escolherNoLugar(tester, lugar, escolha);
        },
      ),
    );
  }

  testWidgets(
    'Mundo_PerguntaDica',
    (tester) => capturarFluxo(
      tester,
      Rotas.perguntasLugar('catedral'),
      'Mundo_PerguntaDica',
      extra: volta(),
      preparar: (tester) async {
        await antes(tester, 'catedral', 3);
        await tester.tap(find.bySemanticsLabel('Dica, faltam 3 hoje'));
      },
    ),
  );

  testWidgets(
    'Mundo_Certa',
    (tester) => capturarFluxo(
      tester,
      Rotas.perguntasLugar('fortaleza'),
      'Mundo_Certa',
      extra: volta(feitos: const {}),
      preparar: (tester) async {
        await antes(tester, 'fortaleza', 2);
        await responderLugar(tester, 'fortaleza', certa: true, seguir: false);
      },
    ),
  );

  testWidgets(
    'Mundo_Faltam',
    (tester) => capturarFluxo(
      tester,
      Rotas.perguntasLugar('fortaleza'),
      'Mundo_Faltam',
      extra: volta(),
      preparar: (tester) async {
        for (var i = 0; i < 6; i++) {
          await responderLugar(tester, 'fortaleza', certa: i != 3 && i != 4);
        }
      },
    ),
  );

  testWidgets(
    'Mundo_LugarFeito',
    (tester) => capturarFluxo(
      tester,
      Rotas.perguntasLugar('casa_ferro'),
      'Mundo_LugarFeito',
      extra: volta(feitos: lugaresDaZona('maputo').take(3).toSet()),
      preparar: (tester) => antes(tester, 'casa_ferro', 6),
    ),
  );

  testWidgets(
    'Mundo_Carimbado',
    (tester) => capturarFluxo(
      tester,
      Rotas.perguntasLugar('fortaleza'),
      'Mundo_Carimbado',
      extra: volta(),
      preparar: (tester) => antes(tester, 'fortaleza', 6),
    ),
  );

  testWidgets(
    'Mundo_MapaLinguas',
    (tester) => capturarFluxo(
      tester,
      Rotas.mapaMundo,
      'Mundo_MapaLinguas',
      extra: volta(),
      preparar: (tester) => tocar(tester, 'Línguas'),
    ),
  );

  testWidgets(
    'Mundo_MapaHistoria',
    (tester) => capturarFluxo(
      tester,
      Rotas.mapaMundo,
      'Mundo_MapaHistoria',
      extra: volta(),
      preparar: (tester) => tocar(tester, 'História'),
    ),
  );
}
