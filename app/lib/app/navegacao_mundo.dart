import 'package:go_router/go_router.dart';

import '../features/mundo/lista_lugares_screen.dart';
import '../features/mundo/lugar_screen.dart';
import '../features/mundo/mapa_screen.dart';
import '../features/mundo/passaporte_screen.dart';
import '../features/mundo/perguntas_lugar_screen.dart';
import '../features/mundo/volta_screen.dart';
import 'paginas.dart';
import 'rotas.dart';

/// A Volta ao mundo (secção 9), em ecrã inteiro por cima das abas:
/// entrada → lugar → perguntas (com o Faltam, o Lugar feito e o Carimbado), as listas, o mapa e o
/// passaporte.
GoRoute rotaMundo() => GoRoute(
  path: Rotas.mundo,
  pageBuilder: (_, state) => paginaSuave(state, const EcraVoltaAoMundo()),
  routes: [
    GoRoute(
      path: Rotas.lugarSegmento,
      pageBuilder: (_, state) =>
          paginaSuave(state, EcraLugar(id: state.pathParameters['id']!)),
      routes: [
        GoRoute(
          path: Rotas.perguntasSegmento,
          pageBuilder: (_, state) => paginaSuave(
            state,
            EcraPerguntasLugar(id: state.pathParameters['id']!),
          ),
        ),
      ],
    ),
    GoRoute(
      path: Rotas.listaSegmento,
      pageBuilder: (_, state) => paginaSuave(
        state,
        EcraListaLugares(zona: state.pathParameters['zona']!),
      ),
    ),
    GoRoute(
      path: Rotas.mapaSegmento,
      pageBuilder: (_, state) => paginaSuave(state, const EcraMapa()),
    ),
    GoRoute(
      path: Rotas.passaporteSegmento,
      pageBuilder: (_, state) => paginaSuave(state, const EcraPassaporte()),
    ),
  ],
);
