import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/nivel_trilha.dart';
import '../design/design.dart' show Aba;
import '../features/abas/estrutura_abas.dart';
import '../features/abas/rolagem_abas.dart';
import '../features/aprender/experimenta_screen.dart';
import '../features/aprender/percebe_screen.dart';
import '../features/avisos/erro_nosso_screen.dart';
import '../features/avisos/manutencao_screen.dart';
import '../features/avisos/nao_existe_screen.dart';
import '../features/avisos/sem_internet_screen.dart';
import '../features/avisos/versao_nova_screen.dart';
import '../features/bandeiras/bandeiras_screen.dart';
import '../features/bandeiras/controlador_bandeiras.dart';
import '../features/bandeiras/jogo_bandeiras_screen.dart';
import '../features/caminho/caminho_screen.dart';
import '../features/caminho/domain/caminho.dart';
import '../features/caminho/licao_screen.dart';
import '../features/caminho/resultado_screen.dart';
import '../features/caminho/rever_screen.dart';
import '../features/conta/confirmar_email_screen.dart';
import '../features/conta/criar_conta_screen.dart';
import '../features/conta/de_novo_screen.dart';
import '../features/conta/entrar_screen.dart';
import '../features/conta/esqueci_password_screen.dart';
import '../features/conta/nome_screen.dart';
import '../features/conta/ver_email_screen.dart';
import '../features/disciplinas/disciplina_screen.dart';
import '../features/disciplinas/disciplinas_screen.dart';
import '../features/disciplinas/domain/disciplina.dart';
import '../features/disciplinas/domain/fonte_ronda.dart';
import '../features/disciplinas/geografia_screen.dart';
import '../features/disciplinas/quiz_screen.dart';
import '../features/entrada/capa_screen.dart';
import '../features/estudo/estudar_screen.dart';
import '../features/inicio/home_screen.dart';
import '../features/jogar/amigo_screen.dart';
import '../features/jogar/desafio_recebido_screen.dart';
import '../features/jogar/domain/sozinho.dart';
import '../features/jogar/duelo_screen.dart';
import '../features/jogar/encontramos_screen.dart';
import '../features/jogar/falta_amigo_screen.dart';
import '../features/jogar/fim_duelo_screen.dart';
import '../features/jogar/jogar_screen.dart';
import '../features/jogar/jogo_sozinho_screen.dart';
import '../features/jogar/procurar_screen.dart';
import '../features/jogar/rever_batalha_screen.dart';
import '../features/jogar/sozinho_screen.dart';
import '../features/legal/agradecimentos_screen.dart';
import '../features/legal/documento_legal_screen.dart';
import '../features/legal/texto_legal.dart';
import '../features/lembretes/lembretes_screen.dart';
import '../features/lembretes/primeiro_lembrete_screen.dart';
import '../features/liga/domain/classificacao.dart';
import '../features/liga/liga_screen.dart';
import '../features/perfil/ajuda_screen.dart';
import '../features/perfil/apagar_conta_screen.dart';
import '../features/perfil/avatar_screen.dart';
import '../features/perfil/bloqueadas_screen.dart';
import '../features/perfil/conta_screen.dart';
import '../features/perfil/creditos_screen.dart';
import '../features/perfil/definicoes_screen.dart';
import '../features/perfil/editar_perfil_screen.dart';
import '../features/perfil/medalhas_screen.dart';
import '../features/perfil/meta_diaria_screen.dart';
import '../features/perfil/os_teus_dados_screen.dart';
import '../features/perfil/perfil_screen.dart';
import '../features/perfil/privacidade_screen.dart';
import '../features/perfil/relatorio_screen.dart';
import '../features/progresso/progresso_screen.dart';
import '../features/salas/classificacao_screen.dart';
import '../features/salas/criar_sala_screen.dart';
import '../features/salas/domain/jogo_grupo.dart';
import '../features/salas/domain/sala.dart';
import '../features/salas/entrar_sala_screen.dart';
import '../features/salas/jogo_grupo_screen.dart';
import '../features/salas/sala_screen.dart';
import '../features/turmas/entrar_turma_screen.dart';
import 'guarda_conta.dart';
import 'navegacao_estudo.dart';
import 'navegacao_mundo.dart';
import 'paginas.dart';
import 'rotas.dart';

/// Navegação da app. Arranca na raiz, que segue para o Início ou para a
/// Capa; os testes podem abrir noutro ecrã com [inicio]. [entrou] diz se há sessão: sem ela só se
/// abre a capa e o caminho para entrar ([GuardaConta]).
GoRouter criarNavegacao({
  String inicio = Rotas.raiz,
  required bool Function() entrou,
}) {
  // Navegador de raiz: os ecrãs de ecrã inteiro abrem por cima das abas.
  final rootKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: inicio,
    redirect: (_, state) =>
        GuardaConta.destino(entrou: entrou(), caminho: state.uri.path),
    // Um ecrã que a app não conhece (um link velho ou errado): 1-404.
    errorPageBuilder: (_, state) => paginaSuave(state, const EcraNaoExiste()),
    routes: [
      ..._entrada(entrou),
      ..._registo(),
      ..._legal(),
      ..._perfil(),
      ..._jogar(),
      _caminho(),
      ..._lembretes(),
      ..._avisos(),
      _disciplinas(),
      ...rotasEstudo(),
      rotaMundo(),
      GoRoute(
        path: Rotas.liga,
        pageBuilder: (_, state) => paginaSuave(
          state,
          EcraLiga(
            inicial: state.uri.queryParameters['aba'] == 'turma'
                ? Ambito.turma
                : Ambito.liga,
          ),
        ),
      ),
      ..._turmas(),
      _abas(),
    ],
  );
}

/// Fluxo 1, entrada: a raiz segue para o Início ou para a Capa.
List<RouteBase> _entrada(bool Function() entrou) => [
  GoRoute(
    path: Rotas.raiz,
    redirect: (_, _) => entrou() ? Rotas.inicio : Rotas.capa,
  ),
  _fade(Rotas.capa, const EcraCapa()),
];

/// Entrar e criar conta: Criar conta ⇄ Entrar (levam o e-mail escrito),
/// Já usou este telemóvel, Esqueci a password → Vê o teu e-mail, e o Nome
/// quando o Google ou o Facebook não o dão. Confirmar o e-mail abre do
/// Início, com sessão.
List<RouteBase> _registo() => [
  _comEmail(Rotas.criarConta, (email) => EcraCriarConta(email: email)),
  _comEmail(Rotas.entrar, (email) => EcraEntrar(email: email)),
  _fade(Rotas.deNovo, const EcraDeNovo()),
  _comEmail(
    Rotas.esqueciPassword,
    (email) => EcraEsqueciPassword(email: email),
  ),
  _comEmail(Rotas.verEmail, (email) => EcraVerEmail(email: email ?? '')),
  _fade(Rotas.confirmarEmail, const EcraConfirmarEmail()),
  _fade(Rotas.nome, const EcraNome()),
];

/// Uma página de conta que recebe o e-mail já escrito no `extra`.
GoRoute _comEmail(String path, Widget Function(String? email) ecra) => GoRoute(
  path: path,
  pageBuilder: (_, state) => paginaSuave(
    state,
    ecra(state.extra is String ? state.extra! as String : null),
  ),
);

/// Os textos legais (Termos, Política, Regras…), com ou sem sessão. Um
/// nome que não existe abre a Política, em vez de um ecrã partido.
List<RouteBase> _legal() => [
  GoRoute(
    path: Rotas.legalSegmento,
    pageBuilder: (context, state) => paginaSuave(
      state,
      EcraDocumentoLegal(TextoLegal.doNome(state.pathParameters['texto'])),
    ),
  ),
];

/// O Caminho de uma disciplina: Percebe → Experimenta → Marra → Resultado
/// → Rever. Em ecrã inteiro, sem a barra das abas.
GoRoute _caminho() => GoRoute(
  path: Rotas.caminhoSegmento,
  pageBuilder: (_, state) => paginaSuave(
    state,

    EcraCaminho(
      // Voltar de uma lição com «andou» faz o mapa de novo, para a mascote
      // andar.
      key: ValueKey(state.uri.toString()),
      disciplina: state.pathParameters['id']!,
      andou: state.uri.queryParameters['andou'] == '1',
    ),
  ),
  routes: [
    GoRoute(
      path: Rotas.resultadoSegmento,
      pageBuilder: (_, state) => paginaSuave(
        state,
        EcraResultado(disciplina: state.pathParameters['id']!),
      ),
      routes: [
        GoRoute(
          path: Rotas.reverSegmento,
          pageBuilder: (_, state) => paginaSuave(
            state,
            EcraRever(disciplina: state.pathParameters['id']!),
          ),
        ),
      ],
    ),
    GoRoute(
      path: Rotas.percebeSegmento,
      redirect: _passoValido,
      pageBuilder: (_, state) {
        final (nivel, no) = _licao(state)!;
        return paginaSuave(
          state,
          EcraPercebe(id: state.pathParameters['id']!, nivel: nivel, no: no),
        );
      },
      routes: [
        GoRoute(
          path: Rotas.experimentaSegmento,
          redirect: _passoValido,
          pageBuilder: (_, state) {
            final (nivel, no) = _licao(state)!;
            return paginaSuave(
              state,
              EcraExperimenta(
                id: state.pathParameters['id']!,
                nivel: nivel,
                no: no,
              ),
            );
          },
        ),
      ],
    ),
    GoRoute(
      path: Rotas.licaoSegmento,
      redirect: _passoValido,
      pageBuilder: (_, state) {
        final (nivel, no) = _licao(state)!;
        return paginaSuave(
          state,

          EcraLicao(
            disciplina: state.pathParameters['id']!,
            nivel: nivel,
            no: no,
          ),
        );
      },
    ),
  ],
);

/// Um nível ou um passo que não existe leva ao caminho.
String? _passoValido(BuildContext _, GoRouterState state) =>
    _licao(state) == null ? Rotas.caminho(state.pathParameters['id']!) : null;

/// O nível e o nó de `/caminho/:id/:nivel/:no`; `null` se não existem.
(NivelTrilha, int)? _licao(GoRouterState state) {
  final nivel = NivelTrilha.values.asNameMap()[state.pathParameters['nivel']];
  final no = int.tryParse(state.pathParameters['no'] ?? '');
  if (nivel == null ||
      no == null ||
      no < 0 ||
      no >= RegrasCaminho.passosPorNivel) {
    return null;
  }
  return (nivel, no);
}

/// Lembretes (`2-lembretes`) e o pedido depois do primeiro passo.
/// Os avisos: o que não existe, a manutenção, o erro do servidor, a versão
/// nova e a falta de rede. Abrem por cima de tudo.
List<RouteBase> _avisos() => [
  _fade(Rotas.naoExiste, const EcraNaoExiste()),
  _fade(Rotas.manutencao, const EcraManutencao()),
  _fade(Rotas.erroNosso, const EcraErroNosso()),
  _fade(Rotas.versaoNova, const EcraVersaoNova()),
  _fade(Rotas.semInternet, const EcraSemInternet()),
];

List<RouteBase> _lembretes() => [
  _fade(Rotas.lembretes, const EcraLembretes()),
  GoRoute(
    path: Rotas.primeiroLembreteSegmento,
    pageBuilder: (_, state) {
      final parametros = state.uri.queryParameters;
      final depois = parametros['depois'];
      return paginaSuave(
        state,
        EcraPrimeiroLembrete(
          depois: depois != null && depois.startsWith('/')
              ? depois
              : Rotas.inicio,
          disciplina: parametros['disciplina'] ?? '',
          passo: int.tryParse(parametros['passo'] ?? '') ?? 1,
        ),
      );
    },
  ),
];

/// Fluxo 3, disciplinas: Outras → D_xxx → Q_xxx e o menu de Geografia
/// (D_geo) com os seus 4 jogos. Em ecrã inteiro, sem a barra das abas.
GoRoute _disciplinas() => GoRoute(
  path: Rotas.disciplinas,
  pageBuilder: (_, state) => paginaSuave(state, const EcraDisciplinas()),
  routes: [
    GoRoute(
      path: Rotas.disciplinaSegmento,
      pageBuilder: (_, state) {
        final id = state.pathParameters['id']!;
        return paginaSuave(
          state,

          id == Disciplina.geografia
              ? const EcraGeografia()
              : EcraDisciplina(id: id),
        );
      },
      routes: [
        GoRoute(
          path: Rotas.jogoSegmento,
          pageBuilder: (_, state) {
            final id = state.pathParameters['id']!;
            return paginaSuave(
              state,

              EcraQuiz(
                fonte: FonteDisciplina(id),
                voltarPara: Rotas.disciplina(id),
              ),
            );
          },
        ),
        GoRoute(
          path: Rotas.modoSegmento,
          redirect: (_, state) =>
              ModoGeo.deCaminho(state.pathParameters['modo']) == null
              ? Rotas.disciplina(Disciplina.geografia)
              : null,
          pageBuilder: (_, state) {
            final modo = ModoGeo.deCaminho(state.pathParameters['modo'])!;
            return paginaSuave(
              state,

              EcraQuiz(
                fonte: FonteGeo(modo),
                voltarPara: Rotas.disciplina(Disciplina.geografia),
              ),
            );
          },
        ),
      ],
    ),
  ],
);

/// Os ecrãs do perfil, em ecrã inteiro por cima das abas. O Perfil é a raiz
/// da aba.
List<RouteBase> _perfil() => [
  _fade(Rotas.medalhas, const EcraMedalhas()),
  _fade(Rotas.editarPerfil, const EcraEditarPerfil()),
  GoRoute(
    path: Rotas.avatar,
    pageBuilder: (_, state) => paginaSuave(
      state,
      EcraAvatar(
        primeiraVez: state.uri.queryParameters[Rotas.primeiraVez] != null,
      ),
    ),
  ),
  _fade(Rotas.relatorio, const EcraRelatorio()),
  _fade(Rotas.definicoes, const EcraDefinicoes()),
  _fade(Rotas.metaDiaria, const EcraMetaDiaria()),
  _fade(Rotas.conta, const EcraConta()),
  _fade(Rotas.osTeusDados, const EcraOsTeusDados()),
  _fade(Rotas.ajuda, const EcraAjuda()),
  _fade(Rotas.privacidade, const EcraPrivacidade()),
  _fade(Rotas.creditos, const EcraCreditos()),
  _fade(Rotas.agradecimentos, const EcraAgradecimentos()),
  _fade(Rotas.bloqueadas, const EcraBloqueadas()),
  _fade(Rotas.apagarConta, const EcraApagarConta()),
];

/// Fluxo 4, Jogar (etapa 6), em ecrã inteiro por cima das abas: o Sozinho; À procura → Encontrámos → Duelo → VitoriaB; o Duelo de bandeiras
/// (Duelo4); e as salas: CriarSala (com o Codigo_Sala) → Sala → jogo →
/// Podio.
List<RouteBase> _jogar() => [
  _fade(Rotas.sozinho, const EcraSozinho()),
  GoRoute(
    path: Rotas.jogoSozinhoSegmento,
    pageBuilder: (_, state) {
      final parametros = state.uri.queryParameters;
      final quantidade = int.tryParse(parametros['n'] ?? '');
      return paginaSuave(
        state,
        EcraJogoSozinho(
          // Uma escolha nova começa do zero.
          key: ValueKey(state.uri.toString()),
          escolha: parametros['escolha'] ?? tudoMisturado,
          quantidade: quantidadesSozinho.contains(quantidade)
              ? quantidade!
              : quantidadesSozinho.first,
        ),
      );
    },
  ),
  GoRoute(
    path: Rotas.procurarSegmento,
    pageBuilder: (_, state) => paginaSuave(
      state,
      EcraProcurar(
        // Uma procura nova (a desforra) começa do zero.
        key: ValueKey(state.uri.toString()),
        contra: state.uri.queryParameters['contra'],
      ),
    ),
  ),
  _fade(Rotas.encontramos, const EcraEncontramos()),
  GoRoute(
    path: Rotas.amigo,
    pageBuilder: (_, state) => paginaSuave(
      state,
      EcraDesafiarAmigo(para: state.uri.queryParameters['para']),
    ),
  ),
  GoRoute(
    path: Rotas.desafioRecebidoSegmento,
    pageBuilder: (_, state) => paginaSuave(
      state,
      EcraDesafioRecebido(id: state.pathParameters['id']!),
    ),
  ),
  _fade(Rotas.faltaAmigo, const EcraFaltaAmigo()),
  _fade(Rotas.duelo, const EcraDuelo()),
  _fade(Rotas.fimDuelo, const EcraFimDuelo()),
  _fade(Rotas.reverBatalha, const EcraReverBatalha()),
  _fade(Rotas.bandeiras, const EcraBandeiras()),
  GoRoute(
    path: Rotas.jogoBandeirasSegmento,
    pageBuilder: (_, state) => paginaSuave(
      state,
      EcraJogoBandeiras(
        key: ValueKey(state.uri.toString()),
        modo: ModoBandeiras.deCaminho(state.pathParameters['modo']),
      ),
    ),
  ),
  // O Duelo de bandeiras a quatro, com a cultura (fase 2): na versão 1
  // nenhum ecrã abre esta rota; o código fica, como pede o fluxo.
  _fade(Rotas.dueloBandeiras, const EcraJogoGrupo(aComecar: DueloBandeiras())),
  GoRoute(
    path: Rotas.criarSala,
    pageBuilder: (_, state) => paginaSuave(
      state,
      EcraCriarSala(
        config: state.uri.queryParameters['jogo'] == 'bandeiras'
            ? const ConfigSala.bandeiras()
            : const ConfigSala(),
      ),
    ),
  ),
  _fade(Rotas.entrarSala, const EcraEntrarSala()),
  GoRoute(
    path: Rotas.salaSegmento,
    pageBuilder: (_, state) =>
        paginaSuave(state, EcraSala(codigo: state.pathParameters['codigo']!)),
  ),
  _fade(Rotas.jogoGrupo, const EcraJogoGrupo()),
  _fade(Rotas.classificacao, const EcraClassificacao()),
];

/// Os 5 separadores, pela ordem de [Aba] (Início, Estudar, Progresso, Perfil
/// e, à parte no menu, Jogar), cada um com a sua pilha e a sua lista.
StatefulShellRoute _abas() {
  return StatefulShellRoute.indexedStack(
    builder: (_, _, navegacao) => EstruturaAbas(navegacao: navegacao),
    branches: [
      _aba(Aba.inicio, Rotas.inicio, const EcraInicio()),
      _aba(Aba.estudar, Rotas.estudar, const EcraEstudar()),
      _aba(Aba.progresso, Rotas.progresso, const EcraProgresso()),
      _aba(Aba.perfil, Rotas.perfil, const EcraPerfil()),
      _aba(Aba.jogar, Rotas.jogar, const EcraJogar()),
    ],
  );
}

/// Um separador: o ecrã com a lista do separador ([RolagemDaAba]).
StatefulShellBranch _aba(Aba aba, String caminho, Widget ecra) =>
    StatefulShellBranch(
      routes: [_instant(caminho, RolagemDaAba(aba: aba, child: ecra))],
    );

/// Turmas: entrar com o código (escrito ou do link do convite).
List<RouteBase> _turmas() => [
  GoRoute(
    path: Rotas.entrarTurmaCaminho,
    pageBuilder: (_, state) => paginaSuave(
      state,
      EcraEntrarTurma(codigo: state.uri.queryParameters['codigo']),
    ),
  ),
  GoRoute(
    path: Rotas.conviteTurma,
    redirect: (_, state) => Rotas.entrarTurma(state.pathParameters['codigo']),
  ),
];

GoRoute _fade(String path, Widget screen) =>
    GoRoute(path: path, pageBuilder: (_, state) => paginaSuave(state, screen));

GoRoute _instant(String path, Widget screen) => GoRoute(
  path: path,
  pageBuilder: (_, state) => paginaSemTransicao(state, screen),
);
