# Dondza — entrega de design para implementação (Flutter, Android)

Este pacote é a fonte de verdade do design da Dondza. Antes de escrever código, lê este ficheiro inteiro, depois `tokens.json`, `flows.json` e `navigation.json`. Para cada ecrã, abre o HTML em `screens/` (valores exatos) e o PNG em `screenshots/` (aparência final).

---

## 1. O produto

A **Dondza** é uma app moçambicana de quiz para aprender um pouco por dia. Tem uma trilha de lições por níveis, batalhas 1 contra 1, salas ao vivo, ligas semanais e uma secção de **Estudo**, onde a pessoa carrega um documento seu e recebe um resumo e perguntas.

A mascote é o **Dondo**, um pangolim de barro verde com uma capulana laranja. Reage ao que a pessoa faz.

## 2. Regras de produto (não mudar)

- **Só Android** (Google Play). Material 3.
- **Joga-se sem conta.** A primeira lição é sem registo. Para guardar o progresso é preciso um perfil (ecrã `H42_Guardar`).
- **Entrar e criar perfil:** Google, Facebook ou número de telefone com código de 6 dígitos.
- **Não há escolha de classe, professores nem chat.**
- **Apagar conta** é obrigatório e fácil de encontrar (`E27_Conta` → `H43_ApagarConta` → `H44_ContaApagada`). Os dados saem dos servidores em até 30 dias.
- **Vidas:** 5 corações. Cada erro numa lição custa 1. Recupera-se 1 vida a cada 30 minutos, praticando ou pedindo a um amigo (`X03_SemVidas`).
- **Estudo:** PDF, Word ou fotografia do caderno, até 20 páginas. Os documentos são privados: «Os teus documentos são só teus.»
- **Todo o texto da app é português de Moçambique.** Usa os textos exatos dos ecrãs.

## 3. Como ler este pacote

| Pasta / ficheiro | Para que serve |
|---|---|
| `screens/*.html` | Um ficheiro por ecrã, a 393 × 852. **1 px = 1 dp.** Os estilos são inline: cores, tamanhos, raios e espaçamentos exatos. As ligações `href` mostram para onde cada botão leva. |
| `screens/index.html` | Galeria de todos os ecrãs. Abre num browser. |
| `screenshots/*.png` | O aspeto final de cada ecrã, sem animações. |
| `flows.json` | Os 11 fluxos da app, com as telas por ordem (passo 1, 2, 3…). |
| `navigation.json` | O mapa da navegação: para cada ecrã, o título, a aba ativa e os ecrãs para onde leva. |
| `tokens.json` | Cores, tipografia, espaçamento, raios, tamanhos e movimento. **Usa só estes valores.** |
| `assets/img/` | O Dondo (`masc_*.png`, transparentes), os ícones dos temas (`ic_*.png`), os avatares (`s_*.jpg`) e a foto da entrada (`splash_laranja.jpg`). |
| `publicidade/` e `loja/` | Capa, estratégia, campanha (peça principal, cartazes, posts, vitrine) e capturas + texto da ficha do Google Play. PNG a 2× e HTML. **Não são para implementar na app.** |
| `reference/` | Pranchas do sistema de design: cor, tipo, componentes, movimento e as regras do Dondo. |

Notas de leitura:

- Os 40 dp do topo de cada ecrã são a **barra de estado do Android**, que foi desenhada. Não a implementes: usa `SafeArea`.
- A barra de gestos no fundo também é do sistema.
- As classes CSS `sheet`, `okpop`, `shake`, `mjump`, `cnt`, etc. são animações. Estão descritas em `tokens.json → motion.moments` e na secção 8.

## 4. Stack sugerida

- Flutter estável, `useMaterial3: true`, só Android (minSdk 23).
- `go_router` com `StatefulShellRoute` para as 5 abas.
- `flutter_riverpod` para o estado.
- `google_fonts` (Inter), `flutter_animate` para as animações e `flutter_svg` se for preciso.
- Autenticação: Firebase Auth (Google, telefone) + `flutter_facebook_auth`.
- O backend não faz parte deste design. Começa com repositórios falsos (dados de exemplo tirados dos ecrãs) atrás de interfaces.

Estrutura de pastas:
```
lib/
  app/        theme.dart (de tokens.json), router.dart, app.dart
  core/       widgets/ (componentes da secção 7), motion.dart, dondo.dart
  features/
    onboarding/  A00 A06 J02 H42
    auth/        A05 A07 A08 A03 A04 H37 A09 H38
    lesson/      B10 B11 B12 B13 B14 B15 X01 X03
    trail/       T01 T02 T03 T04 X02
    challenges/  J01 K01–K08 S01–S06
    league/      R01 C15
    study/       Z01–Z07
    profile/     E21–E29 H39 H43 H44 F27
```

## 5. Tema

Mapeia `tokens.json → color` para o `ColorScheme`:

- `primary` #336A4C
- `onPrimary` #FFFFFF
- `secondaryContainer` #D0E8D6 e `onSecondaryContainer` #1B3A28
- `surface` #FFFFFF
- `surfaceContainerLow`, `surfaceContainer` e `surfaceContainerHigh`, com os valores do ficheiro
- `onSurface` #2C352E e `onSurfaceVariant` #58615A
- `outline` e `outlineVariant`
- `error` #BA1A1A e `errorContainer` #FFEDEA

O laranja #EA580C **não** é cor do tema. É um acento usado só em XP, sequência, nível Difícil e rótulos «A SEGUIR». Expõe-o numa `ThemeExtension` (`DondzaColors`), junto com `success`, `successContainer` e os tons dourados.

Tipografia: a família é Inter, com a escala de `tokens.json → typography.scale` num `TextTheme`. Os rótulos em maiúsculas usam 12 dp, peso 600 e espaçamento 0.14 em.

## 6. Navegação

A barra inferior é a `NavigationBar` do M3, com indicador em pílula de 64 × 32 e 5 abas:

| Aba | Ecrã raiz |
|---|---|
| Trilha | `T01_Trilha` (ou `T02`/`T04` conforme o estado) |
| Estudo | `Z01_Estudo` |
| Desafios | `J01_Jogar` |
| Liga | `R01_Ranking` |
| Perfil | `E21_Perfil` |

Lições, batalhas, salas e sessões de estudo abrem em ecrã inteiro, sem barra inferior e com um «x» para sair.

### Fluxos principais

- **Primeira vez, sem conta:** A00 Splash → A06 Entrada → J02 Categoria → B10 Lição → B14 V ou F → B13 Completa → H42 Criar perfil
- **Entrar:** A05 (Google, Facebook, número) → A07 Número → A08 Código → T01 Trilha
- **Criar perfil:** A03 → A04 Nome e número (1/3) → H37 Código (2/3) → A09 Meta diária (3/3) → H38 Pronto → T04 Trilha nova
- **Lição:** B10 Pergunta → B11 Certo / B12 Errado → … → B13 Completa. Os formatos são escolha múltipla (B10), verdadeiro ou falso (B14) e completar a frase (B15).
- **Níveis da trilha:** T02 Iniciante → T01 Médio → X02 Nível novo → T03 Difícil
- **Batalha 1 contra 1:** J01 → K02 Procurar → K03 VS → K04 Pergunta (7 rondas) → K08 Ronda → K05 Resultado
- **Sala ao vivo:** S01 Criar → S02 Espera (código) → S04 Pergunta → S06 Classificação → S05 Pódio. Para entrar numa sala: S03.
- **Liga e sequência:** R01 Liga → X01 Sequência → C15 Turma
- **Estudo:** Z01 Carregar → Z02 Escolher → Z03 Preparar → Z04 Resumo → Z05 Escolha múltipla → Z06 Pergunta aberta → Z07 Fim
- **Perfil e conta:** E21 → E28 Editar → E24 Definições → E27 Conta → E29 Privacidade
- **Apagar conta:** E27 → H43 → H44

O mapa completo, ecrã a ecrã, está em `navigation.json`.

## 7. Componentes reutilizáveis

Constrói estes componentes primeiro, em `core/widgets`, e usa-os em todos os ecrãs.

| Componente | Especificação (ver os HTML) |
|---|---|
| `DzButton` | Altura 56, raio pílula, texto 16/500. Variantes: `primary` (verde), `outlined` (borda 1 dp `outline`), `white` (branco com texto #245C3F, para fundos escuros), `ghost` (transparente com borda branca 2 dp a 40%), `danger` (vermelho). |
| `AnswerOption` | Altura 58, raio 16, borda 2 dp e base 3D (`inset 0 -4px` na cor da borda a 20%). Letra num círculo de 30. Estados: `idle`, `selected`, `correct` (sempre com ícone), `wrong` (sempre com ícone). |
| `FeedbackSheet` | Painel no fundo com raio 24 em cima. Ícone de 40 + título 22/600 + explicação 15/1.45 + botão. Verde (`successContainer`) no certo e vermelho (`errorContainer`) no erro. |
| `LessonHeader` | Botão «x» de 44 + barra de progresso de 14 (raio 7) + corações. Os corações levam ao `X03`. |
| `DondoBubble` | O Dondo (104) + balão com borda 2 dp `outlineVariant`, raio 18 e seta à esquerda. |
| `TrailNode` | O nó muda com o nível: **Iniciante** é um círculo, **Médio** um quadrado arredondado e **Difícil** um losango laranja. Estados: feito, atual (pulsa, com etiqueta «COMEÇAR»), bloqueado e baú. |
| `LevelStepper` | Pílulas Iniciante · Médio · Difícil. A pílula Difícil atual é laranja. |
| `StatTile` | Os cartões de XP, precisão e tempo do `B13`. |
| `HeartsCounter`, `StreakCounter` | Ícone de 22 + número 16/600. Os corações são vermelhos e a sequência laranja. |
| `SegmentedChoice`, `FilterChip` | M3 com os tokens. |

## 8. O Dondo

Tem 8 poses em `assets/img/masc_*.png`. É sempre uma pose por ecrã, e **a pose reage ao que a pessoa fez**:

| Pose | Ficheiro | Quando |
|---|---|---|
| Olá | `masc_ola` | Login, trilha sem perfil |
| Pensa | `masc_pensa` | Ao fazer a pergunta da lição |
| Boa | `masc_boa` | Resposta certa, dicas, criar perfil |
| Ups | `masc_ups` | Resposta errada (encoraja, nunca castiga) |
| Festa | `masc_festa` | Lição completa, perfil criado, nível novo |
| Troféu | `masc_trofeu` | Vitória na batalha, pódio |
| Lê | `masc_le` | Estudo (a preparar o documento) |
| Sono | `masc_sono` | Sem vidas |

Regras: o Dondo nunca fica por cima de botões, respostas ou texto. Não aparece em erros graves, pagamentos nem no ecrã de apagar conta. Fala na primeira pessoa, em frases curtas.

## 9. Movimento

Os valores exatos estão em `tokens.json → motion`, e a prancha está em `reference/DsMovimento.html`, que se abre no browser para ver as animações.

| Momento | Ecrã | Flutter |
|---|---|---|
| O painel de feedback sobe | B11, B12 | `SlideTransition` 320 ms, `Cubic(0.2, 0.8, 0.2, 1)` |
| O visto salta | B11, B12 | `scale` 0 → 1, 400 ms, atraso 200, `Cubic(0.2, 0.9, 0.3, 1.3)` |
| A opção errada treme | B12 | `TweenSequence` x: -8, 7, -5, 3, 0, 420 ms |
| O Dondo salta / inclina | B11, B13, K05 / B12 | 700 ms, origem em baixo ao centro |
| Vida perdida, 5 → 4 | B12 | O coração sobe 24 dp e desaparece; o número rola (`AnimatedSwitcher`) |
| O XP conta | B13, K05 | `IntTween` 0 → total, 1100 ms |
| A chama acende | B13 | Escala 0.3 → 1.3 → 1, 600 ms, atraso 1200 |
| Confettis | K05, S05 | 16 peças nas cores da marca, ciclo de 3.2 s |
| O nó atual pulsa | Trilha | Anel de 0 a 20 dp, 1.8 s, em ciclo |

Haptics: `HapticFeedback.lightImpact()` no certo e `mediumImpact()` no erro. O som pode desligar-se nas Definições.

**Movimento reduzido:** se `MediaQuery.of(context).disableAnimations`, mostra logo o estado final, ou um fade de 150 ms.

## 10. Acessibilidade

- O alvo de toque mínimo é 44 dp.
- O estado nunca depende só da cor: há sempre ícone.
- `Semantics` em todos os botões de ícone: «Sair da lição», «5 vidas», «Sequência de 7 dias», etc. Os textos `aria-label` dos HTML já dizem o que pôr.
- As imagens decorativas do Dondo ficam com `excludeSemantics`.
- O texto respeita o tamanho de letra do sistema. Testa com 1.3×.

## 11. Ordem de implementação sugerida

1. Tema a partir de `tokens.json`, a fonte e os componentes da secção 7, com uma página de amostra de componentes.
2. A navegação: as 5 abas com ecrãs vazios e todas as rotas de `navigation.json`.
3. O fluxo «Primeira vez, sem conta» completo, com as animações da lição.
4. A trilha nos três níveis.
5. Entrar, criar perfil e apagar conta.
6. Desafios: batalha 1 contra 1, depois salas ao vivo.
7. Estudo.
8. Perfil, definições e liga.

Em cada ecrã, compara com o PNG de `screenshots/` antes de passar ao seguinte.

---

## Prompt para começar no Claude Code

> Lê `HANDOFF.md`, `tokens.json`, `flows.json` e `navigation.json` nesta pasta. Cria um projeto Flutter (Android, Material 3) chamado `dondza` seguindo a secção 4. Começa pelo passo 1 da secção 11: o tema a partir de `tokens.json` e os componentes da secção 7, comparando cada um com os HTML de `screens/`. Usa só os valores de `tokens.json` e os textos exatos dos ecrãs. No fim de cada passo, mostra-me o que fizeste antes de avançar.
