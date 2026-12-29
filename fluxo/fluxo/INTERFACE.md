# Dondza: regras da interface

Valem em todos os ecrãs, novos e antigos. Se uma imagem de `ecras/` disser outra coisa, diz-me.

## 1. Ninguém se perde

**Os primeiros minutos** (`0-primeiros-minutos`): Capa → conta → nome → Início → caminho → quadro → pergunta → passou. Em cada ecrã há **um só botão cheio**, que é sempre o passo a seguir.

- Cada ecrã responde a três coisas sem ler nada: **onde estou** (título), **o que faço** (botão cheio), **como saio** (seta ou X).
- **Seta** volta ao ecrã anterior. **X** sai de uma actividade (quiz, batalha, resultado) e nunca aparece ao lado da seta.
- Do Início a uma pergunta: 2 toques. De qualquer separador ao Início: 1 toque.
- O botão diz o que vai acontecer: "Começar o passo 3", nunca "OK" nem "Continuar" sozinho.
- **Sem tutorial, sem dicas a apontar e sem janelas ao abrir a app.** Um só pedido por sessão (avatar, lembrete ou avaliação), e nunca a meio de um quiz.
- Cada separador lembra-se do sítio onde a pessoa estava. Tocar no separador activo volta ao topo.
- Ecrã vazio: uma frase e uma só acção. Erro: diz o que aconteceu e o que fazer, sem códigos.
- O que se apaga pede confirmação, e o botão diz o nome da acção ("Apagar a minha conta"), nunca "Sim".

**Teste com pessoas, antes de lançar:** 5 estudantes que nunca viram a app, sem ajuda. Pede: criar conta; acabar o passo 1 de Inglês; desafiar alguém; jogar às bandeiras contra o Dondo; mudar o avatar. Se 2 ou mais pararem no mesmo sítio, esse ecrã muda.

## 2. Botões

| Tipo | Aspecto | Onde |
|---|---|---|
| Principal | verde `#336A4C`, 56 de altura, raio 18, texto 16/700 branco | um por ecrã, em baixo |
| Em fundo verde | branco com texto `#245C3F` | cartões e Capa |
| Secundário | só texto verde, 48 de altura | por baixo do principal, no máximo um |
| Que apaga | `#B42318` com texto branco | só em Apagar a conta |
| Apagado | `#DDE4DC` com texto `#4D574F` | falta escolher ou preencher |

- **Ao tocar:** escurece 8% e encolhe para 0,98 em 90 ms; volta em 120 ms. Conta quando o dedo levanta.
- **Enquanto envia:** o texto dá lugar a uma roda de 24, com a mesma largura, e o botão não aceita segundo toque (`0-carregar`).
- **Sempre no mesmo sítio:** 24 de lado e 28 em baixo, mais a área segura. Com segunda opção, essa fica nos 28 e o principal 6 acima dela. O dedo encontra o botão sem procurar. Com o teclado aberto, fica 16 acima dele.
- Área de toque mínima de 48×48 e 8 entre dois alvos, também nas ligações dentro do texto ("Termos", "Mandar outro código"): o texto é pequeno, a área não. Só ícone ou interruptor: tem sempre nome para o leitor de ecrã.
- Vibração leve ao errar e ao mudar a régua; média ao passar um passo. Nenhuma nos outros toques.

## 3. Animações

Servem para mostrar o que mudou. Nada mexe sem razão e **nenhuma obriga a esperar**: um toque salta para o fim.

| O quê | Tempo | Como |
|---|---|---|
| Ecrã seguinte | 280 ms | entra da direita 24 px e aparece; voltar é o contrário |
| Mudar de separador | 150 ms | só aparece; a aba do menu desliza em 220 ms |
| Folha de baixo | 260 ms a abrir, 200 ms a fechar | sobe; fecha a arrastar, no fundo escuro ou com o botão voltar |
| Escolher uma resposta | 120 ms | muda a cor |
| Certa ou errada | 220 ms | sobe o painel; a errada abana 5 px, uma vez |
| Dondo no caminho | 1,2 s | anda até ao passo seguinte (secção 2.1 do PROMPT) |
| Números do resultado | 600 ms | contam até ao valor; os traços enchem um a um, 40 ms cada |
| Papelinhos | 1,2 s, uma vez | só ao passar um passo, ao ganhar e com tudo certo |
| Batalha encontrada | 250 ms | os avatares entram dos lados, depois 3, 2, 1 |
| Listas | nenhuma | aparecem já no sítio |

- Curvas: `easeOutCubic` a entrar, `easeInCubic` a sair. Sem saltos de mola.
- Só `transform` e `opacity`. 60 fps num telemóvel com 2 GB de memória; se não chegar, tira a animação.
- Com as animações desligadas no telemóvel, tudo aparece no estado final. Papelinhos e respiração do Dondo desaparecem.

## 4. Scroll

| Ecrã | O que mexe | O que fica parado |
|---|---|---|
| Início, Jogar, Progresso, Perfil | a página toda | menu de baixo |
| Disciplinas, Definições, Privacidade e termos | a lista | título e seta |
| Caminho | a estrada, se não couber; abre no passo actual | separadores do nível e botão |
| Percebe, Experimenta | nada: cabe sempre. Em ecrãs baixos encolhe o quadro | tudo |
| Pergunta | enunciado e respostas, só se não couberem | barra de cima e "Confirmar" |
| Resultado | a parte de baixo | topo colorido e botões |
| Sala, classificação | a lista de pessoas | código, números e botão |
| Estudar | a página toda | menu |
| Política, termos e regras | o texto | título e seta |

- Um só scroll por ecrã, sempre na vertical. Na horizontal, só a fila de amigos, com o último cortado a meio para se perceber que há mais.
- A lista acaba 24 px acima do botão ou do menu. Quando há mais por baixo, a margem esbate-se em 26 px.
- O topo fica branco com uma linha fina ao passar dos 8 px.
- Puxar para actualizar: só em Início, Jogar, Estudar e na sala.
- Ao voltar atrás, a lista está onde estava. O teclado nunca tapa o campo; arrastar fecha-o.

## 5. Loaders: sim, mas poucos

Vê `0-carregar`. **O que está no telemóvel abre logo, sem loader:** Percebe, Experimenta, perguntas, caminho, bandeiras e definições.

| Situação | O que se vê |
|---|---|
| Menos de 300 ms | nada; não pisques um loader |
| Início, Perfil, Progresso, listas e classificação sem cópia guardada | esqueleto com a forma do ecrã |
| Os mesmos ecrãs, já com cópia | a cópia logo, e actualiza sem avisar |
| Tocar num botão que envia | roda dentro do botão |
| Mais de 8 segundos | "A internet está lenta. Ainda estamos a tentar." e "Tentar outra vez" |
| Criar perguntas do documento | progresso verdadeiro (secção 11 do PROMPT) |
| Procurar adversário | a barra de 10 segundos |
| Arranque da app | a entrada animada, sem loader por cima |

- Esqueleto: `#E3EAE4`, parado ou com um brilho lento de 1,4 s. Nunca uma roda no meio de um ecrã vazio.
- O conteúdo entra em 150 ms e **nada salta de sítio**: o esqueleto tem as medidas verdadeiras.
- Imagens: o espaço já lá está, com a cor de fundo. Se falharem, fica o fundo com a primeira letra.
- Nunca inventes percentagens.

## 6. Depois de cada jogo

Vê `0-depois-de-cada-jogo`. O resultado aparece 600 ms depois da última resposta, sem ecrã pelo meio.

| Acabou | Ecrã | Botão cheio | Segunda opção | X e voltar |
|---|---|---|---|---|
| Passo, 7 ou mais | `13-…/5-passaste` | Ir para o passo seguinte (o Dondo anda no caminho) | Rever as que falhei | caminho |
| Passo, menos de 7 | `13-…/6-ainda-nao` | Tentar outra vez | Ver o quadro primeiro | caminho |
| 5.º passo | `13-…/7` ou `9` | nível seguinte ou outra disciplina | Voltar ao Início | caminho |
| Sozinho | `6-jogar/11-sozinho-resultado` | Jogar outra vez, com a mesma escolha | Rever as que falhei | Jogar |
| Batalha rápida, ganhou | `9-ganhaste` | Jogar outra vez, procura outra pessoa | Voltar a Jogar | Jogar |
| Batalha rápida, perdeu | `9-perdeste` | Quero desforra | Rever as que falhei | Jogar |
| Batalha rápida, empate | `9-empate` | Desempatar | Voltar a Jogar | Jogar |
| Contra o Dondo | os mesmos três, com "Treino com o Dondo" | Jogar outra vez | Voltar a Jogar | Jogar |
| Desafio, os dois jogaram | os mesmos três | Quero desforra | Voltar a Jogar | Jogar |
| Desafio, falta o outro | `5-falta-o-amigo` | Jogar com outra pessoa | Voltar ao Início | Início |
| Sala | `10-classificacao-da-sala` | Jogar outra vez, na mesma sala | Sair da sala | pergunta se quer sair |
| Bandeiras, sozinho | `12-…/4-resultado-sozinho` | Jogar outra vez | Voltar às bandeiras | Bandeiras |
| Bandeiras, Dondo | `12-…/5-…` | Jogar outra vez ou Quero desforra | Rever as que falhei | Bandeiras |
| Documento | `11-…/11-resultado` | Marrar as que falhei | Nova sessão | Estudar |

- Acertou tudo: "Rever as que falhei" desaparece e fica a opção de voltar.
- Saiu a meio de um passo: guarda. Saiu a meio de uma batalha: perde. Saiu a meio do Sozinho ou das bandeiras: não conta, sem perguntar nada.
- A avaliação da loja só se pede depois de passar o 5.º passo de uma disciplina, com a janela oficial, no máximo 3 vezes por ano. Nunca depois de falhar.

## 7. Imagens: onde são precisas

| Ecrã | Imagem |
|---|---|
| Capa e conta | a fotografia de sempre (`capa_acacias.jpg`) |
| Início | Dondo no cartão, ícones das disciplinas, a fotografia de sempre em "Desafia a tua turma" |
| Percebe | o quadro e o Dondo |
| Experimenta | só quando ajuda a responder: bandeira, mapa, planta, tabuleiro |
| Perguntas | só se a pergunta não se perceber sem ela |
| Batalha e sala | só os avatares |
| Resultado | uma pose do Dondo |
| Documento | só figuras do documento da pessoa |
| Vazio e erro | uma pose do Dondo |
| Definições, políticas, formulários e folhas | **nenhuma** |

- Uma imagem grande por ecrã. Não ponhas imagens para encher espaço.
- Não acrescentes fotografias novas. As que entrarem são de lugares e pessoas verdadeiras, com autorização.
- WebP, até 150 KB cada, com `cacheWidth`. O download da app não passa de 40 MB.

## 8. Moderna e sem cara de IA

- Fundo liso. Sem degradês (só o topo do Perfil fica como está hoje), sem brilhos, sem vidro fosco, sem sombras grandes e sem cartões dentro de cartões.
- Um verde, um laranja. O laranja é só para o passo actual, o tempo e o adversário.
- Alinhado à esquerda. Ao centro, só Encontrámos e Desafio recebido.
- Sem emojis na interface. Sem três cartões iguais lado a lado. Sem frases de motivação genéricas.
- Letra Inter: título 24 a 38/800, texto 16 a 17, apoio 14 a 15. Nunca menos de 13, menos no menu (12) e nos nomes do mapa (12,5).

## 9. Android e iPhone

O mesmo desenho nos dois. Muda só o que cada sistema pede:

| | Android | iPhone |
|---|---|---|
| Voltar | gesto do sistema, com a animação prevista (`PopScope`) | arrastar da margem esquerda |
| Por baixo das barras | desenha de ponta a ponta e respeita os espaços | respeita a ilha e a barra de baixo |
| Entrar | Google, Facebook, número | **mais** "Continuar com a Apple", em primeiro (`12-conta/1-criar-conta-iphone`) |
| Partilhar, escolher ficheiro e fotografia | janela do sistema | janela do sistema |
| Notificações | pede só depois de "Sim, lembra-me" | igual |
| Vibração | `HapticFeedback` | `HapticFeedback` |

Testa em 360×640, 393×852 e 430×932; com letra a 130%; só na vertical.
