// Capturas da Volta ao mundo, para comparar com
// `actualizacao-fluxo/ecras/9-volta-ao-mundo/*.jpg`.
import 'package:dondza/app/rotas.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_mundo.dart';
import '../support/dados_perfil.dart';

void main() {
  setUpAll(loadAppFonts);

  // Como nos JPG: 14 lugares feitos, a seguir a Ilha de Moçambique.
  // Um repositório novo em cada teste: o Carimbado guarda progresso.
  List<Override> volta() =>
      comVolta(feitos: catorzeFeitos, carimbos: carimbosCatorze);

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await settleImages(tester);
  }

  for (final (rota, nome) in [
    (Rotas.mundo, 'Mundo_Entrada'),
    (Rotas.lugar('ilha'), 'Mundo_Lugar'),
    (Rotas.listaMundo('mocambique'), 'Mundo_Lista'),
    (Rotas.listaMundo('asia'), 'Mundo_ListaAsia'),
    (Rotas.mapaMundo, 'Mundo_Mapa'),
    (Rotas.passaporte, 'Mundo_Passaporte'),
  ]) {
    testWidgets(
      nome,
      (tester) =>
          capturarFluxo(tester, rota, nome, perfil: ayrton, extra: volta()),
    );
  }

  testWidgets(
    'Mundo_Pergunta',
    (tester) => capturarFluxo(
      tester,
      Rotas.perguntasLugar('ilha'),
      'Mundo_Pergunta',
      extra: volta(),
    ),
  );

  testWidgets(
    'Mundo_PerguntaDica',
    (tester) => capturarFluxo(
      tester,
      Rotas.perguntasLugar('ilha'),
      'Mundo_PerguntaDica',
      extra: volta(),
      preparar: (tester) =>
          tester.tap(find.bySemanticsLabel('Dica, faltam 3 hoje')),
    ),
  );

  testWidgets(
    'Mundo_Carimbado',
    (tester) => capturarFluxo(
      tester,
      Rotas.perguntasLugar('ilha'),
      'Mundo_Carimbado',
      extra: volta(),
      preparar: (tester) async {
        for (final (i, r) in respostas('ilha').indexed) {
          await tocar(tester, i < 4 ? r.certa : r.errada);
          await tocar(tester, 'Verificar');
          await tocar(tester, 'Continuar');
        }
      },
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

  testWidgets(
    'Mundo_PassaporteMundo',
    (tester) => capturarFluxo(
      tester,
      Rotas.passaporte,
      'Mundo_PassaporteMundo',
      perfil: ayrton,
      extra: volta(),
      preparar: (tester) => tocar(tester, 'Mundo'),
    ),
  );
}
