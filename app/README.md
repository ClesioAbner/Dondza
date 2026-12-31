# Dondza

App Android de quiz e estudo para alunos moçambicanos (Flutter, Material 3,
letra Nunito). Ainda sem servidor: os dados vêm de `assets/data/` através de
repositórios «falsos», trocados pelo backend (Firebase + Spring Boot) mais
tarde.

## Correr

```sh
flutter pub get
flutter run                 # no emulador ou telemóvel ligado
dart format lib test        # formato
flutter analyze             # tem de dar «No issues found!»
flutter test                # lógica, fluxos e goldens
```

Depois de uma mudança visual intencional, actualizar as imagens de
referência: `flutter test --update-goldens test/golden`. Os goldens foram
gerados em Windows (o CI também corre em Windows).

Tema escuro: os mesmos ecrãs com o telemóvel no escuro ficam em
`test/golden/goldens/escuro/`. Comparar com
`flutter test --dart-define=DONDZA_ESCURO=true test/golden` e actualizar com
`flutter test --update-goldens --dart-define=DONDZA_ESCURO=true test/golden`.
As cores dos dois temas estão em `lib/design/cores_tema.dart`
(`context.cores`, `context.letra`).

## Por onde começar a ler

1. `lib/main.dart` → `lib/app/app.dart`: arranque, tema e providers.
2. `lib/app/rotas.dart`: todos os caminhos, com o ID de cada ecrã.
3. `lib/app/navegacao.dart`: o go_router, as 5 abas e a guarda da conta.
4. `lib/design/design.dart`: tudo o que um ecrã pode usar para se desenhar.
5. Uma área à escolha em `lib/features/`, por exemplo `inicio/`.

## Organização

```
lib/
  main.dart
  app/            arranque, rotas, navegação (go_router) e transições
  core/           o que várias áreas partilham: conta, definições, relógio,
                  números, níveis do caminho, partilha
  design/         cores, letra, medidas, movimento, ícones e componentes
                  (Botao, Cartao, Folha, Esqueleto, ErroCarregar…)
  features/<área>/
    *_screen.dart   um ficheiro por ecrã
    controlador_*   estado com Riverpod
    domain/         modelos imutáveis e regras puras (sem Flutter)
    data/           interface do repositório + implementação …Falso
    widgets/        peças só desta área
assets/
  data/           dados de exemplo (formato em data/SCHEMA.md)
  img/, fonts/    imagens do design e a Nunito
  licencas/       atribuição das bandeiras (flag-icons, MIT)
android/          projecto Android, com o selector de ficheiros e de
                  fotografias em Kotlin (sem pacotes)
marca/            ícone da app e o script que gera os tamanhos
test/
  <área>/         regras e controladores
  fluxo/          percursos completos com a app inteira
  golden/         capturas de cada ecrã (goldens/<ID>.png)
  support/        ajudas: abrir a app, sessão de teste, capturas
```

### Áreas (`lib/features/`)

| Área          | O quê                                                              |
| ------------- | ------------------------------------------------------------------ |
| `entrada`     | Splash e Capa (com a folha «Cria a tua conta»)                     |
| `conta`       | Email, código de 6 números, nome; sair e apagar conta              |
| `abas`        | A estrutura das 5 abas (Início, Estudar, Jogar, Progresso, Perfil) |
| `inicio`      | O Início: continuar, disciplinas, sala da turma                    |
| `aprender`    | Experimenta e «Percebe» (explicação antes das perguntas)           |
| `disciplinas` | As 12 disciplinas, o quiz e os jogos de Geografia                  |
| `caminho`     | O caminho por níveis, a lição, o resultado e «Subiu»               |
| `estudo`      | Estudar com documentos: enviar, régua, a criar, perguntas, fim     |
| `jogar`       | Duelos 1 contra 1: procurar, duelo, fim                            |
| `salas`       | Sala da turma, jogo em grupo, pódio                                |
| `mundo`       | Volta ao mundo: mapa, lugares, passaporte                          |
| `liga`        | A liga semanal e o lugar de cada um                                |
| `progresso`   | Registo de 7 e 30 dias                                             |
| `perfil`      | Perfil, editar, definições, medalhas, relatório, créditos          |
| `lembretes`   | O lembrete diário e o pedido de permissão                          |
| `legal`       | Termos e privacidade                                               |

## Regras rápidas

- Os ecrãs só falam com providers; nunca com ficheiros nem com a rede.
- Só valores de `lib/design/`; nada de cores ou medidas soltas.
- Nomes em português simples. As chaves JSON gravadas no telemóvel não mudam
  (há perfis já guardados com elas).
- Cada ecrã com dados tem: a carregar (esqueleto), vazio, erro e sem rede.
- Acessibilidade: alvos ≥ 48 dp, `Semantics` nos botões de ícone, estado
  nunca só por cor, respeitar «reduzir movimento».
- Pacotes permitidos: flutter_riverpod, go_router, google_fonts,
  flutter_animate, shared_preferences, flutter_svg, pdfrx, path_parsing.
