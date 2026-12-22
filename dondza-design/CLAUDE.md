# Dondza — regras do projeto

## Onde está o quê
- `dondza-design/` — design (NÃO alterar). Ler `HANDOFF.md`, `tokens.json`, `flows.json`, `navigation.json`.
  - Cada ecrã: `dondza-design/screens/<ID>.html` (valores exatos) e `dondza-design/screenshots/<ID>.png` (aspeto final).
- `app/` — a app Flutter (Android, Material 3).

## Regras
- Usa SÓ os valores de `tokens.json` (cores, tipo, espaçamento, raios, movimento). Nada de cores ou tamanhos inventados.
- Textos exatos dos ecrãs, em português de Moçambique.
- 1 px do design = 1 dp. Os 40 dp do topo dos ecrãs são a barra de estado: usar `SafeArea`, não desenhar.
- Cada ecrã tem o nome do ID do design no ficheiro e na rota (ex.: `B12_Errado` → `features/lesson/b12_errado_screen.dart`, rota `/licao/errado`).
- Componentes partilhados em `lib/core/widgets/` (secção 7 do HANDOFF). Ecrãs não duplicam estilos: usam os componentes.
- Estado com Riverpod. Navegação com go_router (StatefulShellRoute, 5 abas: Trilha, Estudo, Desafios, Liga, Perfil).
- Animações com flutter_animate, valores de `tokens.json → motion`. Respeitar `MediaQuery.disableAnimationsOf(context)`.
- Dados: SEM backend por agora. Cada domínio tem uma interface (`abstract interface class LessonRepository`) e uma implementação `Fake…Repository` com dados de exemplo tirados dos ecrãs (perguntas em `assets/data/*.json`). Os ecrãs nunca falam com dados diretamente, só com providers.
- `const` sempre que possível. `dart format` e `flutter analyze` sem avisos antes de dar um passo por terminado.
- Acessibilidade: alvos ≥ 44 dp, `Semantics` nos botões de ícone (usar os `aria-label` dos HTML), estado nunca só por cor.

## Forma de trabalhar
- Um passo de cada vez. No fim: lista do que foi feito, ecrãs/componentes criados, e o que comparar com os PNG. Esperar aprovação antes do passo seguinte.
- Antes de dar um ecrã por feito, compará-lo com o PNG em `dondza-design/screenshots/` e corrigir diferenças de espaçamento, tamanho e cor.
- Não instalar pacotes fora desta lista sem perguntar: flutter_riverpod, go_router, google_fonts, flutter_animate, shared_preferences, flutter_svg.
- Usar o Flutter normal do sistema (não o Puro).
