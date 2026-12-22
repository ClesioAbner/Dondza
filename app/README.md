# Dondza

App de perguntas para Moçambique (Android, Flutter, Material 3). O design
está em `../dondza-design/` (não alterar) e as regras do projeto em
`../dondza-design/CLAUDE.md`.

## Correr

```sh
flutter pub get
flutter run            # no emulador ou telemóvel ligado
flutter analyze        # tem de dar «No issues found!»
dart format lib test
flutter test           # lógica, fluxos e goldens
```

Para atualizar as imagens de referência depois de uma mudança visual
intencional: `flutter test --update-goldens test/golden`.

## Organização

```
lib/
  main.dart, app/      arranque, tema, rotas (rotas.dart) e navegação (go_router, 5 abas)
  core/                tokens do design, componentes partilhados (core/widgets),
                       conta, progresso, catálogo de temas, movimento
  features/<área>/     um ficheiro por ecrã, com o ID do design
                       (ex.: k05_batalha_resultado_screen.dart)
    domain/            modelos imutáveis e regras puras
    data/              interface do repositório + implementação Falsa (assets/data/*.json)
    controlador_*.dart estado com Riverpod
    fluxo_*.dart       liga as regras à navegação
    widgets/           peças só desta área
assets/                dados de exemplo, imagens e fontes Inter
test/                  lógica, fluxos (test/flow) e goldens (test/golden)
```

Áreas: `onboarding`, `account`, `trail`, `lesson`, `challenges`, `league`,
`profile`. Ainda por fazer: Salas (S01–S06) e Estudo (Z01–Z07).

## Regras rápidas

- Só valores de `tokens.json` (em `core/tokens.dart`); textos exatos do design.
- Os ecrãs só falam com providers; sem backend por agora.
- Acessibilidade: alvos ≥ 44 dp, `Semantics` nos botões de ícone.
