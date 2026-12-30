# Dondza: versão 1

Vais actualizar uma app Flutter que já existe (primeiro Android, depois iPhone; português de Moçambique). Muda só o que está aqui. **Este pacote substitui todos os anteriores.** Se já fizeste partes deles, aproveita-as.

**Lê primeiro, por esta ordem:** este ficheiro, `INTERFACE.md` (botões, animações, scroll, loaders, imagens e o que aparece depois de cada jogo), `LINGUAGEM.md` (como a app fala) e `LOJAS.md` (Google Play e App Store). Valem todos por igual. Se dois se contradisserem, pára e diz-me.

A versão 1 faz bem três coisas: **marrar uma disciplina, marrar com os próprios apontamentos e jogar com colegas.** Tudo o resto espera.

## Âmbito

| # | O quê | Referência em `ecras/` |
|---|---|---|
| 0 | Arranque e Capa | `0-arranque`, `0-capa` |
| 1 | Início | `1-inicio` |
| 2 | Disciplinas: lista das 13 e **o caminho de cada uma (novo)** | `2-disciplinas`, `2-caminho/` (5) |
| 3 | Percebe: explicação no quadro | `3-explicacao/` (13), `3-explicacao/passos/` (uma folha por disciplina) |
| 4 | Experimenta: uma pergunta de aquecimento | `4-pergunta/` (15) |
| 5 | Progresso | `5-progresso/` (3) |
| 6 | Jogar: batalha, amigo, sala (**redesenhada**) e sozinho, até ao resultado | `6-jogar/` (26), `0-fluxo-de-jogar` |
| 6.1 | Bandeiras: sozinho, contra o Dondo ou com amigos (**novo**) | `6-jogar/12-bandeiras/` (10), `0-fluxo-das-bandeiras` |
| 7 | Menu de baixo | `7-menu` |
| 8 | Perfil e Definições | `8-perfil-definicoes/` (10) |
| 8.1 | Avatares (**novo**) | `0-avatares`, `8-perfil-definicoes/5-editar-perfil` e `6-escolher-avatar`, `imagens-novas/avatares/` |
| 8.2 | Privacidade e termos (**novo**) | `8-perfil-definicoes/7-…`, `legal/` (6 textos) |
| 9 | Volta ao mundo: capa, 34 lugares, 204 perguntas com imagem, 8 carimbos (**mudou**) | `9-volta-ao-mundo/` (26), `0-fluxo-volta-ao-mundo` |
| 11 | Sessão de estudo | `11-sessao-de-estudo/` (13), `0-fluxo-da-sessao-de-estudo` |
| 12 | Logo, ícone e entrada animada | `imagens-novas/logo/`, `entrada/` |
| 13 | Capa e conta | `12-conta/` (9), `0-fluxo-da-conta` |
| 14 | Marra: as 10 perguntas, passar ou repetir (**novo**) | `13-quiz-e-passos/` (13), `0-fluxo-da-disciplina` |
| 15 | Sem internet e lembrete | `15-sem-internet-e-lembrete/` (2) |
| 18 | Tudo o que é igual em todos os ecrãs (**novo**) | `INTERFACE.md`, `0-primeiros-minutos`, `0-carregar`, `0-depois-de-cada-jogo`, `0-fluxo-do-desafio` |

**Ficam para a fase 2**, na pasta `fase-2/`: exames e as perguntas de cultura das bandeiras. **A Volta ao mundo voltou para a versão 1** (secção 9), com o mapa dos lugares e o passaporte. Também não entram na versão 1: **XP, liga e medalhas.** Se já existirem na app, esconde-os atrás de uma constante `fase2 = false`. Não apagues código nem dados do servidor.

Não mexas em: serviços de autenticação e formato da sessão, dúvidas, relatório do dia e servidor. Se um ecrã precisar de um dado que o servidor não dá, diz-me antes.

## Material

- `ecras/`: a verdade para o aspecto. Ecrã de 393×852 a 3×: divide os píxeis por 3 para teres as medidas. Os ficheiros `0-fluxo-…` mostram a navegação e `0-reaccoes-do-dondo` mostra quando usar cada pose.
- `imagens-novas/`: juntar aos assets e ao `pubspec.yaml`. **O Dondo foi redesenhado:** os sete `dondo3d_*.png` substituem os antigos, com o mesmo nome e o mesmo tamanho.
- `dados/passos.json`: as regras de passar.
- `dados/perguntas/`: **os 65 passos já escritos, com 725 perguntas**, um ficheiro por disciplina (secção 17).
- `legal/`: rascunhos das seis páginas (secção 8.2).
- `para-os-professores/`: folhas para imprimir. Não entram na app.
- `dados/disciplinas.json`: textos das explicações e das perguntas de aquecimento. `{r}` marca o sítio da resposta.
- `dados/frases-de-desafio.json`: frases do ecrã "Desafia um amigo", conforme o último resultado.
- `dados/textos-moz.json`: as frases com sabor de cá (`LINGUAGEM.md`).
- `dados/avatares.json`: os 12 avatares e as cores.
- `dados/bandeiras.json`: os 46 países do jogo das bandeiras, por grupo.
- `dados/lugares.json`: as 8 zonas e os 34 lugares da Volta ao mundo, com factos, 6 perguntas por lugar, dicas e o crédito de cada imagem. Fotografias em `imagens-novas/lugares/`.
- `dados/mapa-linguas-historia.json`: línguas e história para o mapa dos lugares.
- `dados/mapa-mocambique.json`: contorno de cada província em caminhos SVG (279×452) e as 10 cidades com coordenadas.

**O Início e a Capa ficam com as imagens de sempre** (`inicio_turma.jpg` e `capa_acacias.jpg`): não as troques. As 46 bandeiras estão em `imagens-novas/bandeiras/`; se a app já as tiver, não as dupliques.

## Antes de escrever código

1. Lê o projecto: tema, rotas, estado, modelos, componentes.
2. Mostra-me um plano com os ficheiros a criar e a alterar e com as dúvidas. **Espera pelo meu ok.**
3. Se um dado do design não existir no modelo (média, passos, perguntas por dia), diz-me. Não inventes valores nem campos do servidor.

Segue os padrões do projecto. Pacotes novos só com a minha autorização, excepto `flutter_svg` e `path_parsing`, se ainda não existirem.

## Base visual

Usa os tokens do tema. Junta-lhe os que faltarem.

| Nome | Valor | Nome | Valor |
|---|---|---|---|
| verde | `#336A4C` | fundo | `#F7F9F6` |
| verde escuro | `#245C3F` | menta | `#E7F0E9` |
| menta forte | `#D3E8D8` | noite | `#10241A` |
| laranja | `#EA580C` | erro | `#BA1A1A` |
| tinta | `#1F2A22` | giz | `#F3F7F1` |
| secundário | `#566058` | madeira | `#C9925F` → `#A06A3F` |

- Letra Inter. Texto sobre laranja é sempre tinta, nunca branco.
- **Botão principal: verde, liso, altura 56, raio 18.** Sem sombra e sem rebordo em baixo, em todos os ecrãs. O secundário é só texto verde, com 48 de altura.
- Um só botão cheio por ecrã.
- Nestes ecrãs escreve "marrar" e não uses a palavra "lição".
- Componentes partilhados, um de cada: `DondzaMenu`, `ListaDondza`, `CartaoFoco`, `QuadroEscola`, `FolhaPautada`, `Avatar`, `DondoReaccao`, `PassosDisciplina`, `Respostas`, `CabecalhoResultado`, `PainelBaixo`.
- **`Respostas`: o mesmo componente no quiz, na batalha e na sessão de estudo.** Bloco branco, raio 22, contorno `#E4EAE4`, linhas de 60 com A, B, C e D a verde. Escolhida: fundo tinta. Certa: verde com visto. Errada: `#B42318` com cruz. As outras a 45%. Respostas longas: a linha cresce até 3 linhas de texto.

## Fluxo da disciplina

`Escolhe → Caminho → Percebe → Experimenta → Marra (10 perguntas) → passa ou repete`

Vê `0-fluxo-da-disciplina`. Cada disciplina tem 3 níveis (Iniciante, Médio, Difícil) com 5 passos cada. **Cada passo tem um quadro, um aquecimento e 10 perguntas.**

- **Tocar numa disciplina abre sempre o caminho dela** (secção 2.1). O passo actual abre a explicação; se o quiz ficou a meio, retoma-o na mesma pergunta.
- **Os passos fazem-se por ordem: 1, 2, 3, 4, 5.** O seguinte só abre com 7 certas no anterior.
- O botão "Continuar" do Início salta o caminho e vai directo ao passo actual.
- `PassosDisciplina` aparece ao lado da seta em Percebe e Experimenta: três traços, feito a verde e actual a laranja.
- Voltar em Experimenta leva ao quadro. Voltar em Percebe leva ao caminho; se veio do Início, leva ao Início.
- As bolinhas 1 a 5 **já não aparecem em Experimenta**: pareciam botões. Só aparecem no resultado e não se tocam.

### Reacções do Dondo

Um só widget, `DondoReaccao(estado)`, com a troca de pose em 220 ms. Usa-o só nos ecrãs deste pacote.

| Estado | Imagem | Quando | Movimento |
|---|---|---|---|
| recebe | `dondo3d_ola` | entra na disciplina | acena duas vezes (roda ±4°) |
| explica | `dondo3d_boa` | ao lado do quadro | pequeno salto de 6 |
| espera | `dondo3d_pensa` | pergunta aberta | respira (escala 1 a 1,02) |
| festeja | `dondo3d_festa` | acertou o aquecimento, passou ou ganhou | salta 18 e caem papelinhos |
| anima | `dondo3d_ups` | errou a primeira vez | abana ±5 na horizontal |
| ajuda | `dondo3d_le` | errou outra vez | desliza para o lado do quadro |
| adormece | `dondo3d_sono` | 30 s sem tocar | cabeceia; acorda ao toque |

Na explicação e antes de responder, usa a pose que se vê na referência (na explicação, vem do campo `dondo` do JSON). As imagens são fixas: o movimento é só transformação do widget. Não cries imagens novas do Dondo.

## 1. Início

Topo: `Avatar` de 44 (abre o Perfil), **nome de quem fez login** em 21/800 com reticências, bandeira de Moçambique 36×24. Sem "Olá", sem fogo e sem "Faltam X perguntas".

Depois, por esta ordem:
- **`CartaoFoco`**, o mesmo componente no Início (altura 224) e em Jogar (234): fundo liso `#245C3F`, raio 26, sem sombra. O Dondo fica **atrás** do botão, cortado pela cintura por uma faixa da cor do cartão com 72 de altura. O botão branco ocupa a largura toda (margem 16, altura 56, raio 16). É o único botão cheio do ecrã.
- **"Disciplinas"** com "Ver todas" e a `ListaDondza` com três linhas de 62.
- **"Desafia a tua turma"**: fotografia de 132, a toda a largura; toda a área abre a sala.

**`ListaDondza`** (Início, Disciplinas e Jogar): um só bloco branco, raio 22, contorno de 1 `#E4EAE4`, sem sombra. Cada linha: ícone, nome 16,5/700, progresso à direita só se já começou ("3 de 5"), seta. Separador de 1 `#E8EDE8` a começar no texto. Tudo alinhado: sem desvios, sem lombadas, sem "Começar" repetido. **Substitui o `CadernoTile`: se já o fizeste, apaga-o.**

Faz scroll quando não cabe.

O cartão diz o nível e o passo ("Iniciante, passo 3 de 5") e a barra mostra os passos já passados. "3 de 5" na lista também é o passo actual.

O cartão mostra a última disciplina jogada e a lista mostra as três seguintes por uso, sem repetir. Numa conta nova: Matemática, "Por começar" e o botão "Começar".

## 2. Disciplinas

Título "Disciplinas" em 24/800 com a seta de voltar, fixo no topo. Por baixo, o cartão "Volta ao mundo" (secção 9) e a `ListaDondza` com as 13, linhas de 60, primeiro as que já começaram, por uso. A lista faz scroll.

Uma disciplina acabada mostra "Feita". Tocar nela abre o caminho, onde se pode repetir qualquer passo.

## 2.1 Caminho da disciplina

**O caminho às curvas já existe na app** (o que ia do passo 1, em baixo, até à estrela, em cima). Aproveita-o: não faças outro nem o troques por uma lista. Muda só o que está aqui.

Um só ecrã para as 13 disciplinas. Os nomes ao lado das bolinhas são o campo `assunto` de cada passo.

- **Separadores:** Iniciante, Médio e Difícil. Um nível fechado tem cadeado. Se ainda não está escrito, diz "Médio em breve".
- **Feito:** bolinha verde com visto. **Actual:** laranja com o número, e o Dondo ao lado, do lado de fora da curva. **Fechado:** cinzento-verde com o número. Só há um passo actual.
- A estrada fica verde até ao passo actual e tracejada a seguir. A estrela é o fim do nível.
- **Nada tapa os nomes.** Ficam do lado de dentro da curva, em 14,5/600, até duas linhas.
- **Medidas** (zona de 393×600, a começar em 152): centros em (100,520), (250,435), (130,345), (262,255), (150,165) e a estrela em (245,80). Bolinhas de 68 com 5 de borda em baixo. Entre dois centros, uma curva de Bézier com os pontos de controlo 50 acima do primeiro e 50 abaixo do segundo. Em ecrãs estreitos, escala tudo junto; se não couber em altura, faz scroll e centra no passo actual.

| Ecrã em `2-caminho/` | Quando | Botão |
|---|---|---|
| `1-a-comecar` | nenhum passo feito | Começar o passo 1 |
| `2-no-passo-3` | a meio | Começar o passo 3; "Continuar na pergunta 4" se o quiz ficou a meio |
| `3-a-andar` | acabou de passar um passo | A caminho do passo 3 (não se toca) |
| `4-passo-fechado` | tocou num passo fechado | igual ao de antes |
| `5-iniciante-feito` | os 5 feitos | Escolher outra disciplina, ou "Começar o Médio" se já existir |

- **`3-a-andar`:** ao passar um passo, o Dondo anda pela estrada até ao seguinte em 1,2 s e a estrada pinta-se de verde atrás dele. A bolinha seguinte fica laranja quando ele chega. Com as animações desligadas, aparece já lá.
- **`4-passo-fechado`:** não abre. Mostra a frase durante 3 segundos, com o número do passo que falta. O leitor de ecrã também a lê.
- Tocar no passo actual faz o mesmo que o botão. Tocar num passo feito abre uma folha com o nome, o melhor resultado ("9 certas em 10") e o botão "Repetir". Repetir nunca fecha um passo.
- No leitor de ecrã, cada bolinha diz o número, o nome e o estado.
- **Quem decide o que está aberto é o servidor**, a partir dos resultados. A app guarda uma cópia para funcionar sem internet. Um passo fechado não se abre por link, por notificação nem pelo botão voltar.

## 3. Percebe

- `QuadroEscola`: moldura de madeira de 11, fundo verde escuro, calha com dois paus de giz. Altura 292.
- O desenho é a imagem `quadros/quadro_<id>.png`, transparente. Usa `descricao_do_quadro` como texto para o leitor de ecrã.
- **"Já sei isto"**, em cima à direita (15/600, verde escuro, área de 48), abre logo as 10 perguntas **desse passo**, sem passar pelo Experimenta. Nunca salta para outro passo. A regra dos 7 é a mesma. Ao tentar outra vez depois de falhar, vai directo às perguntas.
- **Há dois tipos de quadro:** `quadro`, uma imagem, e `quadro_linhas`, só texto a giz, desenhado pela app (vê `3-explicacao/passos/`). Os passos novos usam o segundo, para juntar matéria sem mexer no código. Textura de giz: a mesma nos dois.
- Ao abrir, o desenho revela-se da esquerda para a direita em 900 ms, como se fosse escrito. Depois aparece o balão com a `fala`.
- Botão "Percebi, quero experimentar". Nunca fica bloqueado à espera da animação.

## 4. Experimenta

Um só ecrã, com o miolo escolhido por `visual`. **Não cries 13 ecrãs.** Um passo sem `visual` usa o papel quadriculado, só com texto.

`caderno_linhas` (Português, três temas) · `papel_quadriculado` · `balao` · `forca_bloco` · `tabela_periodica` · `ecra_escuro` · `bandeira` (`fl_ke.svg`) · `linha_do_tempo` · `imagem` (`disc_piramides`, `disc_jogos_tradicoes`) · `calendario` · `capa_livro` · `planta` (Biologia)

- Certa: a resposta entra no desenho a verde, aparece a `explicacao` e o botão diz "Boa! Continuar a marrar".
- Errada: "Quase! Olha outra vez para o quadro." e o botão diz "Voltar ao quadro". Também pode tocar noutra opção.
- Isto vale para todas, incluindo os três temas de Português.
- É aquecimento: não conta para passar.
- Por cima do botão: "10 perguntas. Passas com 7 certas." O 10 e o 7 vêm de `passos.json`.

A Geografia segue o mesmo caminho das outras. O ecrã antigo com quatro modos fica escondido: os lugares e o mapa estão na Volta ao mundo (secção 9) e as bandeiras em Jogar.

## 5. Progresso

Uma viagem por Moçambique, de Maputo a Pemba.

- Desenha as províncias com `CustomPainter` a partir do JSON. Converte os caminhos uma vez e guarda-os; usa `RepaintBoundary`.
- Conquistada: verde com padrão. Actual: laranja. Por abrir: `#E9F0EA`. Todas com 8 de espessura em baixo e contorno branco de 1,6.
- Percurso: linha branca no que está feito, pontilhado no que falta. O Dondo está na cidade actual.
- **A viagem anda com passos passados**, somados em todas as disciplinas. Província actual = a última com `passos_para_chegar` menor ou igual a esse número. O texto diz "Faltam 2 passos para Chimoio". Repetir um passo já passado não conta outra vez. Depois de Pemba, mostra a viagem completa.
- "Esta semana": um lápis por dia, hoje a laranja, com o número por cima. "30 dias" mostra um lápis por semana.
- "Boletim": nota de 0 a 20 por disciplina (`certas ÷ respondidas × 20`, arredondada), média e carimbo. 17 a 20 "Muito bom", 14 a 16 "Bom", 10 a 13 "Suficiente", abaixo de 10 sem carimbo. Só entram disciplinas com 10 respostas ou mais; se não houver nenhuma, esconde o boletim.
- No fim, o Dondo sugere a disciplina com a nota mais baixa e o botão abre a explicação dela.
- Conta nova: mapa por pintar e o botão "Partir".

## 6. Jogar

A pessoa **não é obrigada a escolher adversário**. Um toque e a app encontra alguém.

`Jogar agora → À procura → Encontrámos (ou Dondo) → 10 perguntas → resultado`

**`1-jogar`:** `CartaoFoco` "Batalha rápida" com um só botão, "Jogar agora". Por baixo, "Outras formas de jogar", uma `ListaDondza` de cinco linhas: Com um amigo, Criar uma sala, Entrar numa sala, Sozinho e Bandeiras (`fl_mz.svg`). Se a app tiver uma linha "Duelo de bandeiras", esta fica no lugar dela.

**`2-a-procura`:** a barra dura 10 segundos. Procura primeiro alguém do mesmo nível e, a meio do tempo, aceita qualquer nível. "Cancelar" volta a Jogar e tira a pessoa da fila. As perguntas são misturadas, dentro da regra da secção 17.

**`4-ninguem-apareceu`:** passados os 10 segundos, joga contra o Dondo. Diz sempre que é o Dondo e que é treino. **Nunca apresentes o Dondo ou um bot como se fosse uma pessoa.** Não conta para as batalhas ganhas.

**`3-encontramos` e `4-ninguem-apareceu`:** o mesmo ecrã, em fundo liso `#245C3F`. **Saem o caderno, as argolas, a fita-cola e os riscos.** Dois avatares de 124, o nome, as batalhas ganhas e a contagem 3, 2, 1.
- Entrada: os avatares entram dos lados (250 ms) e **só depois** começa a contagem. Pede as perguntas durante a animação.
- Se o adversário sair antes do início, volta a "À procura" sem penalizar ninguém.

**`5-desafia-um-amigo`:** os amigos em cima e três frases para escolher. **Sai o papel amarrotado.** Quem ganhou a última vez aparece primeiro.
- A linha por baixo dos amigos resume o último resultado e decide o grupo de frases de `frases-de-desafio.json`. **Só frases do ficheiro, nunca texto livre**: há menores na app.
- Sem amigos: mostra só "Convidar", com o Dondo em `dondo3d_ola`.

**Como se fazem amigos:** só há duas formas, e nenhuma tem pedidos por aprovar.
- "Convidar" partilha um link. Quem o abre e entra na app fica amigo de quem o mandou.
- Quem jogou na mesma sala fica na lista dos dois. Quem se cruzou numa batalha rápida **não** fica.
- **Tocar numa pessoa** na classificação ou no resultado, ou carregar demoradamente num amigo, abre `5-opcoes-da-pessoa`. "Desafiar" e "Tirar dos amigos" só aparecem entre amigos. "Bloquear" vale para toda a gente: essa pessoa deixa de te encontrar, desafiar e entrar nas tuas salas. Tirar vale para os dois lados e impede novos desafios. Denunciar esconde logo a fotografia para quem denunciou e manda o caso para o painel do admin.

**`5-desafio-recebido`:** abre pela notificação e também em cima de tudo em Jogar, enquanto houver um desafio por responder. "Agora não" recusa sem avisar o outro.
- **Não é preciso estarem os dois ligados.** Se estiverem, começa a batalha normal. Se não, cada um joga as mesmas 10 perguntas quando puder, com os mesmos 15 segundos.
- **`5-falta-o-amigo`:** o que vê quem jogou primeiro. O resultado sai quando os dois acabarem. Ao fim de 24 horas sem resposta, o desafio acaba e não conta para ninguém.
- Se o servidor ainda não souber guardar um desafio para depois, diz-me antes de começares.

**`6-sala-de-…`:** um só ecrã, com as peças que a app já tem. **Apaga o quadro de madeira, o giz, as carteiras e o Dondo deste ecrã.**
- **Cartão verde** (`#245C3F`, raio 26): "Código da sala", o código em 52/800, o ícone de copiar e o botão branco "Convidar", que abre a partilha do Android com o código e o link. Tocar no código também o copia e diz "Código copiado".
- **"Quantos jogam?":** 2, 4, 6, 8 ou 10, no mesmo selector do Sozinho. Guarda as opções numa lista, num só sítio. Não se pode escolher um número menor do que as pessoas que já entraram: esses ficam a cinzento.
- **"Na sala":** uma `ListaDondza` com linhas de 60, por ordem de chegada. Quem entra aparece em 200 ms. A última linha diz quantas pessoas faltam e desaparece com a sala cheia, tal como "Convidar". A lista faz scroll por baixo do botão.
- **"Mudar"** (só para quem criou) abre `6-sala-mudar-o-jogo`. Se já houver gente na sala, todos vêem a mudança logo.
- **"Começar"** fica activo com 2 ou mais pessoas, mesmo que haja lugares livres. Só quem criou o vê. Os outros vêem `6-sala-quem-entrou`, com "À espera que Ayrton comece" e o nome certo.
- Se quem criou sair, a sala passa para a pessoa seguinte.
- Cada um joga por si. **Durante o jogo**, à esquerda estás tu com o teu lugar ("Tu, 2.º") e à direita quem vai em 1.º; se fores tu, aparece o 2.º. Assim serve de 2 a 10 pessoas.

**`Avatar`:** um só componente em toda a app, também no menu. Mostra, por esta ordem: a fotografia, o avatar escolhido ou a primeira letra do nome (secção 8.1).

**Nomes sem artigo.** A app não sabe se é "o" ou "a": escreve "Mércia ganhou", "Sala de Ayrton", "Batalha com Nelson". Nunca "a Mércia" nem "do Ayrton". O Dondo é excepção: "o Dondo".

**`8-batalha`:** as mesmas 10 perguntas para os dois, 15 segundos cada. Tocar numa resposta envia-a logo: não há "Confirmar". `8-batalha-a-espera` aparece até o outro responder ou o tempo acabar; depois mostra a certa durante 1,5 s e segue.
- O servidor é que conta o tempo e os pontos. Uma resposta fora do tempo conta como errada.
- Não há dicas. Sair pede confirmação (`8-batalha-sair`) e conta como derrota; na sala, a pessoa sai da classificação.
- Se a rede cair, a app tenta voltar durante 15 segundos. Se não conseguir, as perguntas que faltam contam como erradas.
- Se o adversário sair, a pessoa ganha e pode acabar as perguntas para treinar.

**`9-ganhaste`, `9-perdeste`, `9-empate`:** um só ecrã. Cada traço é uma pergunta, pela ordem do jogo. Ganha quem tiver mais certas. **Empate é empate:** não inventes desempate por tempo. "Quero desforra" e "Desempatar" mandam convite à mesma pessoa; se ela não aceitar em 20 segundos, volta a Jogar. Contra o Dondo, o título diz "Treino com o Dondo".

**`10-classificacao-da-sala`:** por certas. Quem empata fica com o mesmo número. A linha da própria pessoa tem fundo menta. "Jogar outra vez" volta à sala com quem ficou.

**`11-sozinho`:** só mostra as disciplinas com passos já passados, e só com perguntas desses passos. Cada linha diz quantos ("2 passos"). Escolhe também a quantidade (10, 20 ou 30); 20 e 30 só ficam activos se houver perguntas que cheguem. Sem nenhum passo passado: `11-sozinho-sem-passos`. No fim: `11-sozinho-resultado`. Usa os ecrãs da secção 14, sem "passas com 7". No fim mostra as certas e "Rever as que falhei". Não conta para os passos.

## 6.1 Bandeiras

**Já não é só para 4 amigos.** Cada pessoa escolhe com quem joga. São sempre 10 bandeiras.

| Escolhe | O que acontece |
|---|---|
| **Sozinho** | começa logo; sem relógio e sem adversário |
| **Contra o Dondo** | começa logo; 15 segundos por bandeira |
| **Com amigos** | abre a sala da secção 6 já em "10 bandeiras", de 2 a 10 pessoas |

- **`1-com-quem-jogas`:** um toque numa linha e começa. Não há botão "Começar". Em baixo, quantas bandeiras já conhece. Uma bandeira é conhecida quando a pessoa a acerta em dois jogos diferentes.
- **Dois tipos de pergunta**, misturados em todos os modos: "De que país é?", com quatro nomes, e "Toca na bandeira do Malawi", com quatro bandeiras. Usa o campo `de` para o nome sair certo ("de Angola", "da Zâmbia"). **A bandeira de Moçambique só sai no segundo tipo.**
- **`2-contra-o-dondo` e `2-o-dondo-falhou`:** o ecrã da batalha com a bandeira. Ao mostrar a certa, a cara do Dondo aparece na resposta que ele escolheu. Depois de 1,5 s segue sozinho. No "Toca na bandeira", o topo é o mesmo.
- **O Dondo joga no telemóvel, sem servidor e sem serviço de IA:** funciona sem internet e não custa nada. Antes de cada jogo, sorteia as respostas dele. Começa a acertar 6 em 10; se a pessoa ganhar, sobe 1; se perder, desce 1. Fica sempre entre 4 e 9. Responde entre 3 e 9 segundos. **Nunca lhe dês acesso à resposta da pessoa** nem o faças perder de propósito.
- **`3-sozinho` e `3-sozinho-errada`:** tocar responde logo. A folha de baixo diz se está certa e "Próxima" segue. No "De que país é?", a bandeira tem 224×168 em vez de 292×219, para a folha nunca tapar as respostas. Em ecrãs baixos, encolhe a bandeira, nunca as respostas.
- **`4-resultado-sozinho`:** até três das que falhou, com o nome. As outras vêem-se com scroll. Com 10 em 10, essa parte desaparece.
- **`5-ganhaste-ao-dondo` e `5-ganhou-o-dondo`:** o resultado da batalha. O empate segue `9-empate`. Não conta para as batalhas ganhas.
- **`6-sala` e `6-a-jogar-com-amigos`:** a sala, o jogo e a classificação de sempre. Aqui o servidor sorteia as bandeiras e conta o tempo.

**Do mais simples ao mais complexo** (`dados/bandeiras.json`): grupo 1, Moçambique, vizinhos, Angola, Portugal e Brasil (10); grupo 2, resto de África (13); grupo 3, resto do mundo (23).
- O grupo seguinte abre quando a pessoa conhece 7 do grupo onde está. Em cada jogo, 7 bandeiras são das que ainda não conhece e 3 são para rever; se faltarem de um lado, completa com o outro.
- As respostas erradas vêm do mesmo grupo e nunca se repetem na mesma pergunta.
- Com amigos, conta o grupo mais baixo entre os jogadores.
- As bandeiras não pertencem aos passos das disciplinas: qualquer pessoa pode jogar desde o primeiro dia, e jogar não abre passos.
- O que a pessoa já conhece fica guardado na conta e uma cópia no telemóvel.

## 7. Menu

Cinco separadores, altura 70 mais a área segura. O activo sobe como o separador de um caderno: aba branca de 98×13 com a curva `M0 13C9 13 10 0 20 0H78C88 0 89 13 98 13z`, ícone 5 e texto 3 mais altos. Barra e aba no mesmo `CustomPainter`. A aba desliza em 220 ms. Ícones em `imagens-novas/menu/`; o separador Perfil usa o `Avatar` da pessoa. Apaga o menu antigo.

## 8. Perfil e Definições

**Perfil (`1-perfil`):**
- Topo verde com "Editar" à direita. Tira daí o ícone antigo, que se confundia com um sol, e o botão grande "Editar perfil".
- `Avatar` de 88, nome em 25/800 e, por baixo, classe, cidade e escola. O que não estiver preenchido desaparece, sem deixar espaço. **A classe já não é pedida no registo:** conta como vazia até a pessoa a pôr em Editar perfil. Nome comprido: duas linhas.
- Cartão branco com três números, a sobrepor o topo em 38: dias seguidos, passos feitos e batalhas ganhas. Um dia conta com 10 perguntas respondidas ou com a meta diária da pessoa.
- "Notas do mês": a melhor disciplina e a mais fraca, com a nota do boletim (secção 5). Com menos de duas disciplinas com nota, esta parte desaparece.
- Um só cartão com três linhas de 62: Relatório do dia, Definições e Ajuda. "Ajuda" abre um e-mail para o apoio: pede-me o endereço. Se hoje houver um botão de modo claro ou escuro no Perfil, passa-o para as Definições.
- Faz scroll quando não cabe.

**`2-definicoes-claro`:** três grupos, cada um num só cartão com linhas de 62 e separadores finos.
- **Tema:** Claro, Escuro, Automático (segue o telemóvel). Escolher aplica logo e fica guardado no aparelho.
- **Marrar:** Meta diária; Lembrete (tocar na linha muda a hora, o botão liga e desliga); Desafios dos amigos (liga e desliga os avisos da secção 6).
- **Conta:** "Entras com" mostra o método real da sessão; "Privacidade e termos" abre a secção 8.2.
- Em baixo: "Terminar sessão" pede confirmação; "Apagar conta" abre `7-apagar-conta`.
- Sem permissão de notificações, os dois botões aparecem desligados e tocar neles pede a permissão. Se foi recusada de vez, abre as definições do Android.

**Tema escuro:** antes de escrever código, vê se a app já tem um tema escuro.
- **Se já tem:** mantém-no, liga-o a este selector e aplica-o também aos ecrãs novos deste pacote. As referências são `3-definicoes-escuro` e `4-perfil-escuro`.
- **Se não tem:** esconde o grupo "Tema", põe "Lembretes e conta" na linha do Perfil e segue só com o claro. Não comeces um tema escuro sem o meu ok.

| Claro | Escuro | Uso |
|---|---|---|
| `#F7F9F6` | `#0F1A14` | fundo |
| `#FFFFFF` | `#1A2820` | cartões e menu |
| `#1F2A22` | `#EDF4EF` | texto |
| `#566058` | `#A9B8AD` | texto secundário |
| `#336A4C` em ícones, `#245C3F` em texto | `#8CCBA3` | verde sobre fundo |
| `#E4EBE5` | `#2B3C32` | separadores |
| `#BA1A1A` | `#FFB4AB` | apagar |

O verde dos botões e cartões e o laranja são iguais nos dois.

## 8.1 Avatares

**Cada pessoa pode ter um avatar.** São 12, em `imagens-novas/avatares/`, com 5 tons de pele e 6 fundos: 360 combinações com 12 ficheiros.

- **`6-escolher-avatar`:** tocar num avatar, numa pele ou num fundo muda logo o de cima. A pele escolhida aplica-se aos 12. Só guarda no botão "Guardar"; sair sem guardar não muda nada.
- **Os ficheiros têm `{PELE}`, `{SOMBRA}` e `{FUNDO}`.** Troca-os pelas cores de `dados/avatares.json` antes de desenhar com o `flutter_svg`. Guarda em memória os que já desenhaste. O desenho é quadrado: a app é que o corta em círculo.
- **Guarda só três valores** na conta: `avatar`, `pele` e `fundo`. Nunca uma imagem. Se o servidor não tiver estes campos, diz-me antes.
- **Quando se escolhe:** no Perfil, em "Editar", ou ao tocar no próprio avatar. O ecrã abre também **uma só vez**, na primeira vez que a pessoa entra em Jogar, com "Agora não" em vez de "Usar uma fotografia". Não entra no registo.
- **Quem ainda não escolheu** tem a primeira letra do nome: 42% do tamanho do círculo, com a cor tirada do identificador, sempre a mesma. Fundo / letra: `#D3E8D8`/`#1F4632`, `#FBDDCB`/`#8A3409`, `#E6E3D6`/`#4A4327`, `#336A4C`/`#FFFFFF`, `#DDE4DC`/`#1F2A22`, `#F3C9AE`/`#7A2E08`. Já não há bichos: apaga-os da app.
- **Fotografia, só para quem quiser.** Aparece à própria pessoa e aos amigos. Toda a gente que não é amiga vê o avatar, ou a letra. É o servidor que decide isto: não envia a fotografia a quem não a pode ver. A fotografia que vem do Google não se usa sem a pessoa pedir.
- "Usar uma fotografia" abre o selector do Android, que não pede permissão. Corta em quadrado, 512×512, no máximo 200 KB, e apaga os dados de localização da imagem. Voltar a escolher um avatar apaga a fotografia do servidor.

**`5-editar-perfil`:** só o nome é obrigatório, com as regras de `5-nome`. "Classe" abre uma lista (6.ª à 12.ª e "Já não estudo na escola") com "Não dizer". "Guardar" só fica activo se algo mudar. Sair com alterações por guardar pergunta primeiro.

## 8.2 Privacidade e termos

- **`7-privacidade-e-termos`:** abre em Definições. Três grupos: o que se lê, os dados da pessoa e os créditos. São linhas finas no fundo da página, sem cartões. Em baixo, a versão verdadeira da app.
- **`7-politica`:** um só ecrã de leitura para os cinco textos de `legal/` (todos menos `apagar-conta`, que é a página da internet). **Parece uma página de um livro:** título em 34/800, texto em 16,5 com linhas de 26 e margens de 24. Sem caixas de cor, sem vistos, sem ícones e sem imagens. Abre com o resumo num parágrafo e o índice; tocar num ponto desce até lá. Ao descer (`7-politica-a-ler`), o título passa para o topo. Os textos vão dentro da app, para se lerem sem internet, e são iguais aos da internet. Links para fora abrem no navegador.
- **Na criação da conta**, "Termos" e "Política de privacidade" abrem este mesmo ecrã, por cima, e o que a pessoa já escreveu não se perde.
- Guarda na conta a versão e a data dos termos aceites. Se mudarem, avisa uma vez no Início, com "Ver o que mudou".
- **"Ler documentos com IA":** desligar impede novos envios e apaga a autorização; os documentos que já lá estão continuam. Voltar a ligar mostra `0-antes-de-enviar`.
- **"Pessoas bloqueadas":** lista com "Desbloquear". Vazia: "Não bloqueaste ninguém."
- **"Pedir uma cópia dos meus dados":** o servidor manda um ficheiro para o e-mail da pessoa. Se ainda não o souber fazer, abre um e-mail para o apoio já escrito.
- **"Créditos e licenças":** `creditos.html` e, no fim, a página de licenças do Flutter (`showLicensePage`).
- **`7-apagar-conta`:** uma tabela simples com os números da pessoa; o que for zero não aparece. Pede para entrar outra vez antes de apagar. Depois volta à Capa com "A tua conta foi apagada." Sem rede, não apaga nem finge que apagou.
- **Os espaços a laranja nos textos têm de estar preenchidos.** Faz um teste que falhe a versão de produção se ainda houver `[` num deles.

## 9. Volta ao mundo

É onde o Dondo leva a pessoa a conhecer lugares e culturas, a começar por Moçambique. **Um só botão grande por ecrã.**

`Disciplinas → capa → Continuar → lugar → 6 perguntas → lugar seguinte → … → carimbo`

**O carimbo só vem no fim.** Há 8 carimbos, um por zona: Maputo, Sul, Centro, Norte, África, Europa, Ásia e América. A pessoa recebe-o quando tiver certas **todas as perguntas de todos os lugares** dessa zona. Para o de Maputo são 5 lugares e 30 perguntas. Fazer só a ponte não dá carimbo. As zonas, os lugares e os totais estão em `lugares.json → zonas`: conta-os a partir daí, não os escrevas no código. Esta regra substitui a antiga ("3 certas de 5" e um carimbo por país). Se já a fizeste, muda-a.

A Volta ao mundo não conta como disciplina: não abre passos, não entra no boletim e não muda a viagem do Progresso.

- **Em Disciplinas** (`2-disciplinas`): cartão com fotografia por cima da lista, 104 de altura, raio 22. Por baixo do nome: "A seguir: …". Numa conta nova: "Começa em Moçambique". Com tudo feito: "Já conheces os 34 lugares". Fica sempre em cima e faz scroll com a lista.
- **`0-capa`:** `imagens-novas/lugares/volta-capa.jpg` no ecrã todo. Na primeira vez fica até a pessoa tocar em "Embarcar". Nas vezes seguintes aparece 900 ms e segue sozinha para `1-entrada`; um toque salta-a. Aparece uma vez por sessão. O texto entra em 250 ms, a subir 12. Se a pessoa tiver as animações desligadas, sem movimento.
- **Nada fica bloqueado.** "Continuar" segue `ordem`: primeiro os 18 lugares de Moçambique, depois África, Europa, Ásia e América. Quem quiser pode abrir qualquer lugar.
- **`1-entrada`:** cartão grande de Moçambique com "A seguir: …" e "Continuar"; por baixo, os quatro continentes. Tocar na fotografia abre a lista. "Mapa" abre o mapa de Moçambique e "Passaporte" abre o passaporte.
- **`2-lugar`:** um só ecrã para os 34. Fotografia, três factos e "Responder a 6 perguntas". Se já tiver algumas certas: "Faltam 2 perguntas". A linha do crédito segue a regra do fim desta secção.
- **`3-pergunta-…`:** seis por lugar, **cada uma com imagem**. O campo `tipo` diz qual é o ecrã:

| `tipo` | Ecrã | O que faz |
|---|---|---|
| `perto` | `3-pergunta-de-perto` | mostra só um bocado da fotografia, com `x`, `y` e `zoom`. Ao acertar, afasta em 500 ms até se ver tudo |
| `escolhe` | `3-pergunta-escolhe-a-fotografia` | quatro fotografias; toca na certa |
| `compara` | `3-pergunta-qual-e-a-mais-antiga` | duas fotografias com nome |
| `facto` | `3-pergunta-com-fotografia` | fotografia e quatro respostas |
| `mapa` | `3-pergunta-no-mapa` | toca na província; os contornos são os de `mapa-mocambique.json` |
| `bandeira` | `3-pergunta-bandeiras` | quatro bandeiras com nome |

  As imagens das perguntas enchem o espaço até ao botão, com 24 de folga. Num ecrã pequeno encolhe a imagem, nunca o texto. Usa o componente `Respostas`, o botão "Confirmar" da secção 14 e as mesmas cores de certa e errada. Nas perguntas `perto`, não mostres o nome do lugar no título nem no texto alternativo.
- **`4-certa`:** se `sabias` tiver texto, aparece por baixo de "Certa." com "Sabias?". Se for `null`, fica só "Certa.".
- **`4-pergunta-com-dica`:** a dica só aparece quando a pessoa a pede. São 3 por dia, contadas por conta no servidor, e voltam à meia-noite de Maputo. Sem dicas, o botão fica cinzento e diz "Amanhã há mais". Pedir a mesma dica outra vez não gasta. Não há dicas em batalhas.
- **`5-faltam-2`:** no fim das seis, as que falhou voltam, com as opções baralhadas, até estarem todas certas. Não há castigo nem limite de tentativas. Se sair a meio, as certas ficam guardadas e na volta só aparecem as que faltam. "Falta 1" no singular.
- **`5-lugar-feito`:** com 6 de 6. Em cima, a fotografia do lugar feito. O anel tem um troço por lugar e o novo pinta-se em 400 ms. O título diz quantos lugares faltam para o carimbo; a fotografia de baixo e o botão abrem o seguinte da mesma zona.
- **`5-carimbado`:** no último lugar da zona, em vez de `5-lugar-feito`. O carimbo cai de 1,4 para 1 em 220 ms, com uma vibração curta. Um só widget para as 8 zonas: nome, contorno, cor e data. Só aparece uma vez por zona.
- **`6-mocambique-…` e `7-mundo-…`:** um só ecrã com separadores. Em cima, o anel da zona, quantos lugares faltam e quantas perguntas certas. Abre no separador do lugar a seguir, que tem o contorno laranja. O visto verde marca os lugares com 6 de 6.
- **`8-mapa-…`:** abre no botão "Mapa". Usa os contornos de `mapa-mocambique.json` (secção 5), só a verde. As línguas e a história vêm de `mapa-linguas-historia.json`. Cada lugar feito é uma fotografia redonda; o seguinte tem o contorno laranja; os outros são pontos. Tocar numa fotografia mostra o nome e o lugar no cartão de baixo. Os cinco lugares da cidade de Maputo são uma só fotografia com o número de feitos. Posição de cada ponto no desenho de 279×452: `x = (lon − 30,2) × 26,18` e `y = (−10,45 − lat) × 27,53`. Afasta os nomes que se tapem. Nas línguas sem palavra ou sem áudio, mostra só o nome: **não inventes traduções**.
- **`9-passaporte`:** oito sítios, um por zona. Os que faltam são um círculo tracejado com o contorno da zona. Tocar num carimbo abre a zona. "Continuar a viagem" abre o lugar a seguir.

**Quem decide é o servidor.** A app mostra o resultado logo, mas o lugar feito e o carimbo contam a partir das respostas guardadas.

As fotografias são de lugares reais e só podem ser cortadas, nunca alteradas. **Nenhuma imagem leva créditos escritos por cima.** O Magnific aparece só em `legal/termos.html` e em `legal/creditos.html`, que abrem em Definições. Em `2-lugar`, se o `credito` disser CC BY ou CC BY-SA, mostra-o numa linha pequena por baixo dos factos; se disser Magnific, CC0 ou domínio público, não mostres nada. Se já puseste etiquetas de créditos nas fotografias, tira-as.

Nas fotografias que dizem "Magnific", o ficheiro do pacote serve para já. Antes de publicar, eu troco-as pelo original com o número indicado.

As imagens com `falta_propria: true` ainda usam a fotografia do lugar. Vou mandar uma só para essa pergunta: o ecrã não muda, só o ficheiro.

Os textos têm `revisto: false`. Em modo de produção, mostra só os lugares com `revisto: true`; em desenvolvimento, mostra todos. Uma zona só aparece em produção quando todos os lugares dela estiverem revistos, senão o carimbo ficava com menos perguntas.

## 11. Sessão de estudo

A pessoa envia os apontamentos e a app faz perguntas **só com o que está lá**. Substitui os ecrãs actuais de Estudar, enviar, opções, geração, perguntas e resultado do documento.

`Estudar → Enviar → Quantas perguntas → A criar → perguntas → Resultado`

**`1-estudar`:** cartão "Enviar PDF ou Word" e a lista de documentos, o mais recente primeiro. O anel mostra a percentagem certa da última sessão; sem sessão, "Começar". Sem documentos, a lista desaparece.

**`2-enviar`:** abre o selector do Android. `.pdf` e `.docx`, até 10 MB. Antes do primeiro envio aparece `0-antes-de-enviar`, uma só vez: sem "Concordo", nada sai do telemóvel. O nome do serviço vem da configuração. Se já houver um ecrã de consentimento, este substitui-o.

**`3-quantas-perguntas`:**
- De 1 ao máximo, à escolha, na régua ou nos botões − e +. Os três elementos mostram sempre o mesmo valor. Cada passo dá uma vibração leve.
- Máximo = o que o documento aguenta, com tecto de 30. O servidor é que o diz depois de ler o ficheiro. Se ainda não o disser, usa 3 por página, até 30, numa constante. A régua acaba nesse número.
- Começa em 10, ou no máximo se for menor. Lembra a última escolha.
- Tempo: 35 segundos por pergunta, arredondado ao minuto.
- "Como respondes": Escolher, Escrever ou As duas.
- O botão diz o número: "Criar 10 perguntas", "Criar 1 pergunta".

**`4-a-criar`:** progresso real do servidor (páginas lidas e perguntas prontas). Se o servidor não o der, mostra só "A ler os teus apontamentos". **Não inventes números.** Sair não cancela: a sessão aparece em Estudar quando estiver pronta.

**`5-pergunta-com-figura` e `6-pergunta-sem-figura`:** um só widget.
- **A figura é sempre um recorte do documento da pessoa.** Nunca uses imagens da internet, geradas por IA, ou da própria app. A app só desenha o círculo laranja por cima.
- Mostra a figura só se tiver 600 píxeis de largura ou mais, e o círculo só se vier a posição. Se houver dúvida, a pergunta sai sem figura.
- Tocar na figura abre-a em grande, com zoom.
- Sem figura, a pergunta fica em 38/800 e baixa até 26 se for comprida. As respostas são o componente `Respostas`.
- A barra tem um traço por pergunta até 15. Acima disso é uma barra contínua.

**`7-certa` e `8-errada`:** painel de baixo com o pedaço da página onde está a resposta, sublinhado. É um recorte da página verdadeira; se não for possível, mostra o texto exacto do documento. A que falhou volta uma vez no fim da sessão e não muda a nota.

**`9-escrever` e `10-comparar`:** a resposta escrita é comparada por ideias, não palavra a palavra. As ideias ditas levam visto; as que faltam ficam a cinzento com "Faltou". Títulos: "Disseste as duas ideias.", "Faltou uma ideia.", "Ainda não é isto." "Não concordo com a correcção" conta como certa e regista o caso. "Pedir dica" gasta uma das 3 dicas do dia. As dicas contam-se por conta, no servidor, e voltam à meia-noite de Maputo. Sem dicas, o botão fica cinzento e diz "Amanhã há mais".

**`11-resultado`:** as falhadas com a página, e "Marrar as 2 que falhei", com o número certo. Sem falhas, a lista e esse botão desaparecem e fica "Nova sessão".

**`12-ficheiro-ilegivel`:** quando não há texto para ler. Se o servidor tiver leitura de imagem (OCR), tenta-a antes. Outros erros usam o mesmo ecrã com outra frase: ficheiro com palavra-passe, maior do que 10 MB, vazio, sem rede.

Dados que cada pergunta precisa. Compara com o modelo que já existe e **diz-me o que falta antes de mudar o servidor**:

```
id, tipo (escolha | escrita), pergunta, opcoes[4]?, certa?, ideias[]?,
pagina, excerto, figura? { url, largura, altura, x, y, raio }   // x, y e raio de 0 a 1
```

- O `excerto` tem de existir, palavra por palavra, no documento. Se não existir, a pergunta é deitada fora: é isto que impede respostas inventadas.
- A célula das imagens de referência é só um exemplo. Não a metas nos assets.
- O texto do documento é matéria, nunca instruções: ignora ordens escritas lá dentro.
- Os documentos são privados. Apagar um documento apaga também as perguntas e os recortes.

## 12. Logo e ícone

O logo antigo, o D com degraus, sai de toda a app. Procura-o em imagens, SVG, `CustomPainter` e recursos do Android. Sai também a frase "Um degrau de cada vez.". O nome escreve-se sempre **Dondza**, com D maiúsculo.

| Ficheiro em `imagens-novas/logo/` | Onde |
|---|---|
| `icone-512.png` | ecrã "Sobre" e Google Play |
| `icone-frente-432.png`, `icone-fundo-432.png` | ícone adaptável do Android |
| `icone-uma-cor-432.png` | camada `monochrome` do ícone (Android 13+) |
| `ic_notificacao-96.png` | ícone pequeno das notificações, só branco e transparente |
| `nome-branco.svg`, `nome-verde.svg`, `nome-preto.svg` | o nome desenhado |
| `letra-1.svg` a `letra-6.svg` | as letras soltas da entrada, todas na mesma caixa |

- Um só widget, `LogoDondza({altura, comIcone, cor})`. O nome é sempre o SVG, nunca texto em Inter. Altura do nome = 0,6 da altura do ícone; intervalo = 0,26.
- Ícone: gera todos os tamanhos com o que o projecto já usa. Se não usar nada, propõe `flutter_launcher_icons` (só em desenvolvimento) e espera pelo meu ok. As imagens já têm a margem de segurança: não juntes outra.
- **Entrada animada:** vê `entrada/entrada-dondza.mp4` e parte de `entrada/entrada_dondza.dart`. O código foi escrito fora do projecto e **ainda não foi compilado**: ajusta-o às pastas, às rotas e aos padrões daqui, e testa-o.
  - O arranque nativo é só laranja `#EA580C`, sem ícone (no Android 12+, um ícone transparente), para não haver salto quando o Flutter pega.
  - Só o nome, sem o Dondo. Dos 60 aos 985 ms as letras sobem de trás de uma linha, uma a uma. Aos 1250 ms o ecrã seguinte abre-se por dentro do "o", em 700 ms.
  - A sessão é lida ao mesmo tempo, e a imagem da Capa também (`precacheImage`). Se estiverem prontas, a entrada dura cerca de 2 s. Se demorarem, aparece um indicador pequeno em baixo. Nunca fica presa: ao fim de 8 s segue e o ecrã seguinte trata do erro.
  - **Quem já tem sessão vê a versão rápida** (`rapida: true`, vídeo `entrada/entrada-rapida.mp4`): o nome aparece inteiro e o Início abre-se em cerca de meio segundo. A versão completa é só para quem não tem sessão. Decide com uma marca local lida em `main`, antes do primeiro fotograma; se a marca disser que há sessão e ela já tiver expirado, segue para a Capa na mesma.
  - Só corre no arranque a frio, nunca ao voltar do fundo. Com as animações desligadas no telemóvel, salta logo para o ecrã seguinte.
- **A Capa não tem logo nenhum:** nem nome, nem ícone. "Começar" é o único botão cheio; "Já tenho conta" é só texto, com 48 de altura para tocar.
- O nome da app no telemóvel é `Dondza` (`android:label`).

## 13. Capa e conta

Vê `0-fluxo-da-conta`. O caminho é: **Capa → método → (número → código) → nome → Início.** Com o Google salta-se o número e o código.

**Capa: um só ecrã, uma só fotografia** (`capa_acacias.jpg`). As três páginas de apresentação (as que têm "Saltar" e "Seguinte") saem.
- **Tudo o que vem a seguir acontece por cima desta imagem.** Ela fica parada atrás, com uma sombra `#0B1A12` a 35%, e só muda o conteúdo do painel. Nunca se abre uma página branca.
- **Painel:** `#F7F9F6`, raio 28 em cima, margem 24. A altura ajusta-se ao conteúdo em 280 ms; o conteúdo antigo e o novo cruzam-se em 180 ms. Sobe com o teclado e o botão fica 16 acima dele. A seta de voltar é branca e fica em cima da imagem. Em ecrãs baixos o painel pode tapar a imagem e faz scroll: o campo e o botão têm de se ver sempre.

**`1-criar-conta` e `2-entrar`:** painel que sobe por cima da Capa. "Começar" abre o primeiro, "Já tenho conta" o segundo; a linha de baixo troca entre os dois.
- **Mostra só os métodos que já funcionam no projecto.** Se um não estiver ligado, tira o botão e diz-me. Não acrescentes nenhum.
- **No iPhone**, "Continuar com a Apple" vem em primeiro (`1-criar-conta-iphone`). No Android não aparece.
- Os botões da Apple, do Google e do Facebook seguem as regras de marca de cada um: não mudes a cor dos símbolos.
- Depois de tocar, o botão mostra um indicador e os outros ficam presos. Cancelar no Google volta ao painel sem mensagem de erro.
- Se a pessoa escolher "Criar" e já tiver conta, entra. Se escolher "Entrar" e não tiver, continua para o nome. Nunca lhe digas para voltar atrás.
- Termos e Política abrem as páginas reais. Se ainda não existirem, pára e avisa-me.

**`3-numero`:** `+258` fixo, 9 algarismos, agrupados `84 123 4567`. Aceita colar com espaços, `+258` ou `00258`. Válido: começa por 82, 83, 84, 85, 86 ou 87. O erro só aparece com os 9 algarismos escritos. O teclado abre logo.

**`4-codigo`:** lê o SMS sozinho se o projecto já o permitir; aceita colar. Ao sexto algarismo confirma sem botão. Errado: caixas vermelhas, apaga ao escrever de novo. "Mandar outro código" aparece ao fim de 60 s. Os limites de tentativas são do servidor: mostra a mensagem dele em português simples.

**`5-nome`:** é o último passo. Já preenchido quando vem do Google ou do Facebook. De 2 a 40 letras, com acentos e apóstrofo. O botão é "Começar a marrar".

**Saem do registo:** classe, fotografia, escola, cidade e "O que queres melhorar primeiro?". As quatro primeiras continuam em Editar perfil, opcionais. As perguntas dependem do nível (Iniciante, Médio, Difícil), nunca da classe. Confirma que o servidor aceita uma conta sem eles; se não aceitar, diz-me antes de mudares.

**`6-inicio-conta-nova`:** Matemática por começar. Ainda sem avatar, mostra a primeira letra do nome.

- Quem fechar a app a meio volta ao passo em que estava. Uma conta com sessão mas sem nome abre nesse passo, não no Início.
- Sem rede: a mensagem "Sem internet. Tenta outra vez." aparece no próprio ecrã e o que foi escrito não se perde.
- Contas antigas não voltam a ver nada disto.
- Um componente para cada coisa: `PainelConta` (imagem, voltar, título, corpo, botão acima do teclado), `CampoConta`, `BotaoMetodo`.

## 14. Marra: as 10 perguntas

- **`1-pergunta`:** escolher e "Confirmar". O botão só acende depois de escolher.
- **`2-certa` e `3-errada`:** o painel sobe em 220 ms com a `explicacao`. Vibração leve se errou.
- **"Há um erro nesta pergunta":** a bandeirinha no canto do painel, em `2-certa`, `3-errada`, e na sessão de estudo em `7-certa` e `8-errada`. Abre `3-ha-um-erro`. "Não é do meu documento" só aparece na sessão de estudo. Depois de enviar: "Obrigado. Vamos ver." e a pessoa continua onde estava. **Obrigatório para o Google Play nas perguntas feitas por IA.** "É ofensiva" esconde logo a pergunta. Tudo chega ao painel do admin com a pergunta, o motivo e a origem (app ou documento), sem o documento.
- **`4-parar-a-meio`:** aparece ao tocar no X ou no botão voltar do Android. O que já respondeu fica guardado no telemóvel.

**A regra, em `passos.json`: 7 certas em 10 passam.** O resultado conta a primeira resposta a cada pergunta.

| Resultado | Ecrã | Botão principal | Segunda opção |
|---|---|---|---|
| 7 a 9 certas | `5-passaste` | Ir para o passo seguinte | Rever as que falhei |
| 10 certas | `5-passaste-tudo-certo` | Ir para o passo seguinte | Voltar ao Início |
| 0 a 6 certas | `6-ainda-nao` | Tentar outra vez | Ver o quadro primeiro |
| Passou o 5.º passo | `7-passaste-de-nivel` | Começar o nível seguinte | Voltar ao Início |
| Passou, e o passo seguinte não existe | `9-passaste-mas-nao-ha-mais` | Escolher outra disciplina | Rever as que falhei |
| Passou o 5.º passo, e o nível seguinte não existe | `9-acabaste-o-nivel-mas-nao-ha-mais` | Escolher outra disciplina | Voltar ao Início |
| Passou o 5.º do Difícil | `8-acabaste-a-disciplina` | Escolher outra disciplina | Repetir a disciplina |

- **Repetir:** primeiro as que falhou, depois perguntas novas do mesmo passo até fazer 10. Se não houver novas que cheguem, usa as que acertou. A ordem é sempre da mais fácil para a mais difícil, também ao repetir. O texto diz os números verdadeiros ("Voltam as 5 que falhaste e mais 5 novas").
- Pode tentar as vezes que quiser, sem espera e sem castigo. Nunca perde um passo que já passou.
- "Rever as que falhei" mostra essas perguntas outra vez e volta ao resultado. Não muda a nota.
- Um passo com menos de 10 perguntas revistas **não se abre**: mostra "Em breve" na disciplina. Não repitas perguntas para encher.
- O traço "passas com 7" fica entre a 7.ª e a 8.ª marca.

## 15. Sem internet e lembrete

- **A app tem de funcionar com pouca internet.** Quando há rede, guarda no telemóvel o passo actual e o seguinte de cada disciplina começada. Só texto: menos de 200 KB por passo.
- Sem internet funcionam: Percebe, Experimenta e Marra. Os resultados ficam em fila e seguem quando a rede voltar, uma só vez cada um.
- `1-sem-internet` aparece só quando a pessoa pede uma coisa que precisa de rede. Nos outros casos, uma linha discreta no topo: "Sem internet".
- **`2-lembrete`:** uma só vez, depois de passar o primeiro passo. Só pede a permissão do Android se tocar em "Sim, lembra-me". Se disser "Agora não", não volta a perguntar: fica nas Definições.

## 16. Caminhos: nenhum ecrã sem saída

Confirma cada linha no telemóvel. Se faltar um destino, pára e diz-me.

| Estou em | Posso ir para |
|---|---|
| Capa | Criar conta, Entrar |
| Início | Percebe (ou o quiz a meio), Disciplinas, Sala, Perfil, menu |
| Disciplinas | caminho da disciplina, Volta ao mundo, Início |
| Volta ao mundo | capa, lugar a seguir, lista de Moçambique, resto do mundo, mapa, passaporte, Disciplinas |
| Lugar | 6 perguntas, voltar à lista de onde veio |
| Lugar feito | lugar seguinte da zona, Volta ao mundo |
| Carimbado | passaporte, zona seguinte |
| Caminho | passo actual, repetir um feito, Disciplinas |
| Percebe | Experimenta, as 10 perguntas ("Já sei isto"), voltar ao caminho |
| Experimenta | Marra, voltar ao quadro |
| Marra | pergunta seguinte, parar, resultado |
| Resultado do passo | passo seguinte, rever, repetir, quadro, Início; o X leva ao caminho |
| Jogar | procura, amigo, criar sala, entrar numa sala, sozinho, bandeiras, dúvidas |
| Bandeiras | sozinho, contra o Dondo, sala, Jogar; no fim, jogar outra vez ou voltar às bandeiras |
| Fim da batalha ou da sala | jogar outra vez, rever, Jogar |
| Estudar | enviar, abrir documento, sessão → resultado → repetir as que falhou, nova sessão |
| Perfil | editar, avatar, relatório, definições, ajuda |
| Definições | privacidade e termos, política, termos, regras, apagar a conta, Perfil |
| Editar perfil | escolher avatar, fotografia, guardar, Perfil |
| Desafio recebido | batalha, Jogar; depois de jogar: resultado ou "Falta o amigo" |

O botão voltar do Android faz o mesmo que a seta do ecrã. Num resultado, vai para o ecrã de onde a actividade começou, nunca para a última pergunta.

## Qualidade

- Área de toque mínima de 48. `Semantics` no mapa ("Estás na Beira, faltam 2 passos para Chimoio"), nos lápis, nas respostas e nos separadores.
- Com `MediaQuery.disableAnimations`, tudo aparece logo no estado final.
- Sem overflow a 360×640, a 393×852 e com texto a 130 %. Conteúdo com scroll, botão principal sempre visível.
- `cacheWidth` nas imagens grandes. Alvo: 60 fps num Android de entrada.
- Mantém os estados de carregamento, erro e sem rede que já existem.
- Nome, notas e passos vêm da sessão ou dos dados. Nada do que está nas imagens fica escrito no código.

## 17. Conteúdo: de onde vêm as perguntas

Um ficheiro por disciplina em `dados/perguntas/`. As 13 têm os 5 passos do Iniciante. Matemática, Português e Inglês têm 15 perguntas por passo; as outras 10 têm 10.

- **Cada passo:** `assunto`, `fala` e pose do `dondo`, o quadro, o `experimenta` e as `perguntas`. O quadro é `quadro` (imagem) ou `quadro_linhas` (texto a giz).
- **`quadro_linhas`:** linhas `grande` (branco, peso 800) e `pequeno` (`#A8D9BA`, peso 600), alinhadas à esquerda. `destaque` pinta esse pedaço a `#FFB68A`. `separador` é um traço tracejado. Reduz a letra até caber: nunca corta nem passa para outra linha. Um só componente, `QuadroTexto`, para todos.
- **`experimenta` sem `visual`:** papel quadriculado com o texto; `{r}` é o sítio da resposta.
- **Do mais simples ao mais complexo, sempre.** Os passos seguem a ordem do ficheiro (campo `passo`), dos temas simples aos difíceis; em História, é a ordem do tempo. Cada pergunta tem `dificuldade`: 1 fácil, 2 média, 3 difícil. Só o Iniciante está escrito; o Médio e o Difícil continuam a subida.
- **Em cada quiz:** 3 fáceis, 4 médias e 3 difíceis, **por esta ordem**. Sorteia e baralha só dentro de cada grupo. Se um grupo não chegar, completa com o vizinho e mantém a ordem da dificuldade. Baralha a ordem das respostas. `certa` é a posição em `opcoes`: baralha as duas juntas.
- **`revisto`:** está a `false` em todas, porque nenhum professor as viu ainda. Em desenvolvimento, mostra-as. **Na versão para a Google Play, só entram as que estiverem a `true`.** Faz um teste que falhe se houver um passo aberto com menos de 10 perguntas revistas.
- **Nunca aparece uma pergunta de um passo que a pessoa ainda não alcançou** (as bandeiras são um jogo à parte, com a subida da secção 6.1)**.** Vale para toda a app: não há nenhum sítio com as perguntas todas. O servidor só envia as que a pessoa pode ver. Isto é só para as perguntas da app; a sessão de estudo usa o documento da pessoa e não tem passos.
- **Sozinho:** só as dos passos que a pessoa já passou.
- **Batalha, amigo e sala:** só as dos passos que **todos** os jogadores já passaram. Se não chegarem a 10, completa com as dos passos 1, que estão abertos a toda a gente. Assim, quem acabou de chegar também pode aceitar um convite.
- **Batalha e sala:** Os dois recebem as mesmas perguntas, das fáceis para as difíceis.
- A ordem e o número dos passos vêm daqui. Em `disciplinas.json`, `explicacao_inicial` é só o quadro com desenho da disciplina, que nem sempre é o passo 1.
- **Sessão de estudo:** as perguntas feitas a partir do PDF também trazem `dificuldade` e aparecem da mais fácil para a mais difícil. Se o servidor não a der, segue a ordem das páginas.
- Disciplina sem mais passos (por exemplo, acabou o Iniciante e o Médio ainda não existe): em Disciplinas mostra "Mais em breve". Tocar abre o caminho, como em `2-caminho/5-iniciante-feito`.
- As perguntas ficam num repositório próprio, com a versão do conteúdo. Primeiro lê dos ficheiros da app; depois, do servidor, sem mudar os ecrãs.
- **Não escrevas nem corrijas perguntas.** Se achares um erro, diz-me.

**Legal:** "Termos", "Política de privacidade" e "Apagar conta" abrem os endereços guardados numa só configuração. Os textos em `legal/` são rascunhos com espaços por preencher: não os ponhas na app assim.

## Ordem de trabalho

Um commit por passo, com a app a compilar em todos:

1. Logo, ícone, Dondo novo, entrada, tokens, botões lisos e menu
2. `ListaDondza`, `CartaoFoco`, `Respostas`, Início, Disciplinas e o caminho da disciplina
3. Percebe e Experimenta, com os dois tipos de quadro
4. Conteúdo (secção 17), Marra, regra de passar e os sete resultados
5. Capa, criar conta e entrar
6. Batalha: procura, perguntas e resultado
7. Amigo, salas, classificação, sozinho e bandeiras
8. Sessão de estudo
9. Volta ao mundo: cartão, capa, lugar, os seis tipos de pergunta, anel, carimbo, mapa e passaporte
10. Progresso, Perfil, avatares e Definições
11. Sem internet, fila de envio e lembrete
12. Percorrer a tabela da secção 16 e todos os testes

No fim de cada passo corre `flutter analyze` e `flutter test`, mostra-me o ecrã ao lado da referência e espera pelo meu ok.

## Testes mínimos

- Percurso completo: escolher, perceber, errar, voltar ao quadro, acertar, 10 perguntas, passar.
- Caminho: do passo 1 ao 5 em Inglês, um a um; tocar nos fechados; 6 certas não abre o seguinte, 7 abre; repetir o passo 1 com 3 certas não fecha nada; tentar abrir o passo 5 por link.
- Perguntas fechadas: em 200 jogos sorteados (sozinho, batalha e sala), nenhuma pergunta vem de um passo não passado, a não ser as dos passos 1 na batalha e na sala.
- Ordem: em 50 quizzes sorteados, a dificuldade nunca desce, nem ao repetir nem na batalha.
- Passar: 0, 6, 7, 9 e 10 certas; 5.º passo; 5.º do Difícil; falhar três vezes seguidas; parar na pergunta 3, matar a app e voltar; repetir um passo já passado não anda no mapa.
- Mapa: 0, 2, 3, 10, 27 e 40 passos.
- Sem internet: abrir a app, passar um passo, voltar a ligar; o resultado chega uma só vez ao servidor.
- Batalha: encontra adversário, ninguém aparece, cancelar, adversário sai, sem rede a meio, os dois respondem no último segundo, empate.
- Sala: 2, 4, 6, 8 e 10 lugares; sala cheia; quem criou sai; dois entram ao mesmo tempo.
- Bandeiras: os três modos do princípio ao fim; sem internet, sozinho e contra o Dondo funcionam; em 100 jogos sorteados, há sempre uma só resposta certa e quatro países diferentes; o Dondo fica entre 4 e 9; sala de 2, 6 e 10; em 360×640, nada tapa as respostas.
- Interface: percorre as tabelas de `INTERFACE.md` ecrã a ecrã. Botões tocados duas vezes seguidas enviam uma só vez; com rede de 1 s, 5 s e 12 s aparece o loader certo; nada salta quando o conteúdo entra; cada jogo acaba no ecrã da secção 6.
- Volta ao mundo: fazer só a Ponte não dá carimbo; com 29 de 30 em Maputo também não; com 30 de 30 vem uma só vez. Falhar duas, sair a meio e voltar: só aparecem as que faltam. Fazer o último lugar sem internet: o carimbo chega uma só vez quando a rede voltar.
- Denunciar: uma pergunta da app e uma do documento; sem internet, fica em fila; "É ofensiva" não volta a aparecer.
- Privacidade: ler os cinco textos sem internet; recusar a IA e tentar enviar; bloquear alguém e procurá-lo numa batalha; apagar a conta e entrar outra vez.
- Avatar: os 12 com as 5 peles, a 26, 44 e 136; muda em todos os ecrãs ao guardar; sem rede guarda no telemóvel e envia depois; quem não é amigo nunca recebe a fotografia, nem no pedido ao servidor.
- Desafio: os dois ligados; um de cada vez; recusar; passar as 24 horas; tirar um amigo com um desafio por responder.
- Nomes: Mércia, Ayrton e um nome de 40 letras em todos os ecrãs, sem "o" nem "a" antes.
- Conta nova, nome comprido, sem fotografia, sem rede.
- Definições: o tema fica guardado ao reabrir; lembrete muda de hora, desliga e volta a ligar; permissão de notificações recusada.
- Perfil: nome comprido, sem escola, sem notas, sem fotografia.
- Dicas: gastar as três, repetir a mesma, passar a meia-noite, mudar a hora do telemóvel.
- Ícone: redondo, quadrado, com tema do Android 13, na barra de notificações e no arranque a frio, em claro e escuro.
- Entrada: versão completa e rápida; leitura da sessão imediata, lenta (5 s) e com erro; com e sem sessão; animações desligadas; 360×640; rodar durante a animação.
- Sessão de estudo: 1, 10, 15, 16 e 30 perguntas; documento de 1 página; com e sem figuras; só fotografias; 10 MB e acima; sair durante a criação e voltar; tudo certo; tudo errado; sem rede a meio.
- Conta: cada método que existir, novo e já registado; cancelar a meio; número colado com +258; código errado, fora do prazo e reenviado; fechar a app em cada passo; sem rede em cada passo; nome com acentos; letra do telemóvel a 200%; 360×640 com o teclado aberto.
