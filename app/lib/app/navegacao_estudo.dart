import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/estudo/erro_ficheiro_screen.dart';
import '../features/estudo/estudo_screen.dart';
import '../features/estudo/fim_estudo_screen.dart';
import '../features/estudo/gerar_screen.dart';
import '../features/estudo/opcoes_screen.dart';
import '../features/estudo/reportar_screen.dart';
import 'paginas.dart';
import 'rotas.dart';

/// Fluxo 5, estudar com documentos: Opcoes → Gerar → QuizDoc / Aberta →
/// FimEstudo, com Reportar e os erros do ficheiro. Em ecrã inteiro, sem a
/// barra das abas. [novo] dá o tema do fluxo novo.
List<GoRoute> rotasEstudo(Widget Function(Widget) novo) {
  GoRoute rota(String caminho, Widget Function(GoRouterState) ecra) => GoRoute(
    path: caminho,
    pageBuilder: (_, state) => fadePage(state, novo(ecra(state))),
  );
  String id(GoRouterState state) => state.pathParameters['id']!;

  return [
    rota(Rotas.estudoOpcoes, (_) => const EcraOpcoes()),
    rota(Rotas.estudoGerar, (_) => const EcraGerar()),
    rota(
      Rotas.estudoErroSegmento,
      (state) => EcraErroFicheiro(scan: state.pathParameters['tipo'] == 'scan'),
    ),
    rota(
      Rotas.estudoDocSegmento,
      (state) => EcraEstudo(
        // «Rever erros» é outra sessão do mesmo documento.
        key: ValueKey(state.uri.toString()),
        documento: id(state),
        revisao: state.uri.queryParameters['erros'] == '1',
      ),
    ),
    rota(
      Rotas.estudoReportarSegmento,
      (state) => EcraReportar(
        documento: id(state),
        pergunta: state.uri.queryParameters['p'] ?? '',
      ),
    ),
    rota(
      Rotas.estudoFimSegmento,
      (state) => EcraFimEstudo(documento: id(state)),
    ),
  ];
}
