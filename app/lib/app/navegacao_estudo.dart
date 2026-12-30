import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/estudo/a_criar_screen.dart';
import '../features/estudo/antes_de_enviar_screen.dart';
import '../features/estudo/domain/documento.dart';
import '../features/estudo/erro_ficheiro_screen.dart';
import '../features/estudo/estudo_screen.dart';
import '../features/estudo/fim_estudo_screen.dart';
import '../features/estudo/nova_sessao_screen.dart';
import 'paginas.dart';
import 'rotas.dart';

/// A sessão de estudo: Antes de enviar → Nova sessão → A criar → as
/// perguntas → o resultado, e o ficheiro que não se lê. Em ecrã inteiro, sem a
/// barra das abas.
List<GoRoute> rotasEstudo() {
  GoRoute rota(String caminho, Widget Function(GoRouterState) ecra) => GoRoute(
    path: caminho,
    pageBuilder: (_, state) => paginaSuave(state, ecra(state)),
  );
  String id(GoRouterState state) => state.pathParameters['id']!;

  return [
    rota(Rotas.estudoAntesDeEnviar, (_) => const EcraAntesDeEnviar()),
    rota(Rotas.estudoSessao, (_) => const EcraNovaSessao()),
    rota(Rotas.estudoCriar, (_) => const EcraACriar()),
    rota(
      Rotas.estudoErroSegmento,
      (state) => EcraErroFicheiro(
        problema: ProblemaFicheiro.deNome(state.pathParameters['tipo']),
        nome: state.uri.queryParameters['nome'],
        paginas: int.tryParse(state.uri.queryParameters['paginas'] ?? ''),
      ),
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
      Rotas.estudoFimSegmento,
      (state) => EcraFimEstudo(documento: id(state)),
    ),
  ];
}
