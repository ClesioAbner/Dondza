# Dondza: só as actualizações

A app Flutter já existe. Isto é o que mudou desde os lembretes:

1. páginas refeitas e novas: lembretes, avisos, perfil, jogar e estudar
2. entrar numa turma com confirmação
3. o tema escuro
4. a Volta ao mundo: capa, fotografias e perguntas
5. as páginas do site
6. os avatares: 36 em vez de 12

**Não mexas em mais nada.** Se já fizeste alguma destas partes a partir do pacote `actualizacao-app`, compara e muda só o que for diferente. O que aqui não aparece continua como está nos pacotes `actualizacao-app` e `volta-ao-mundo`. Se houver contradição, vale este.

## Antes de escrever código

1. Vê `0-fluxo.jpg`: mostra que ecrã abre qual. O anel laranja marca onde se toca; **não faz parte da app**.
2. Procura os ecrãs actuais e diz-me, parte a parte, o que já está feito e que ficheiros vais mudar.
3. Segue os padrões do projecto. Nenhum pacote novo sem o meu ok, excepto `flutter_local_notifications` e `timezone`.
4. Os pedidos ao servidor estão em `API.md`, no pacote `backend-dondza`. Se ainda não existirem, usa dados de exemplo atrás de uma interface e diz-me.
5. Se faltar alguma coisa, pergunta.

## 1. Páginas refeitas e novas

Estão em `ecras/lembretes`, `avisos`, `perfil`, `jogar` e `estudar`. Cada uma substitui o ecrã que já faz o mesmo papel. Onde a app só mostrava o Dondo ao centro com uma frase, entra a página nova. As ilustrações estão em `imagens/paginas/`, com a versão `_escuro`; não as desenhes. O resto (cartões, gráfico, lápis, avatares) é feito na app, com dados verdadeiros. **Nada nas imagens é fixo:** nomes, números e horas são exemplos.

### Lembretes
**Quem avisa é o telemóvel, não o servidor.** Funciona sem internet. Precisa de `flutter_local_notifications` e `timezone`: tens o meu ok para estes dois.

- **`1-depois-do-primeiro-passo`:** aparece uma só vez, depois do primeiro passo passado. **Só pede autorização ao telemóvel quando a pessoa toca em "Lembra-me às…".** "Agora não" fecha e não volta a perguntar; fica desligado em Definições.
- **`2-lembretes`:** a hora, os dias e "Avisa-me também". De segunda a sábado, à partida. Sem nenhum dia escolhido, o lembrete desliga-se. A frase por cima da hora muda com os dias: "Todos os dias", "Segunda a sexta", "Segunda, quarta e sexta".
- **"Quando mais marras"** vem de `GET /eu/horas`. Com menos de 7 dias de uso, mostra `2-lembretes-conta-nova`. A barra laranja é a hora mais usada, não a hora do lembrete.
- **`2-lembretes-avisos-desligados`:** quando o telemóvel tem os avisos do Dondza bloqueados. "Ligar os avisos" abre as definições do telemóvel. Confirma outra vez ao voltar.
- **`3-mudar-a-hora`:** de 5 em 5 minutos.
- **`4-no-ecra-bloqueado`** é só o aspecto do aviso. Tocar em "Marrar agora" abre o passo actual; "Daqui a 1 hora" repete uma vez.
- **Já fez a meta de hoje: hoje não há aviso.** Marca os próximos 7 avisos e refaz a conta quando acaba um quiz e quando a app abre ou fecha. O de hoje diz quantas faltam: "Edjo, faltam 4 perguntas". Os outros dias: "Edjo, vamos marrar? São 10 perguntas." Quem deixa de abrir a app deixa de receber ao fim de 7.
- Usa alarmes inexactos: não peças a permissão de alarme exacto. Volta a marcar depois de reiniciar o telemóvel e quando muda o fuso.
- Guarda também na conta (`PATCH /eu`), para um telemóvel novo os receber.

### Avisos
| Página | Quando aparece |
|---|---|
| `1-404` | link que não existe, sala já fechada ou ecrã que a app não conhece. "Escrever o código" abre Entrar numa sala |
| `2-manutencao` | a API responde `503 manutencao`. A app lê `estado.json` no meu endereço: com `voltaEm` no futuro mostra a hora ("Voltamos hoje às", "Voltamos amanhã às"); sem hora, `2-manutencao-sem-hora`. Tenta de 60 em 60 segundos e ao voltar à app, e fecha-se sozinha |
| `3-erro-nosso` | erro 500 ou erro que a app não esperava. **"A tua resposta está guardada" só aparece se estiver mesmo em fila**; senão: "Quem falhou foi o Dondza. Tenta outra vez." Usa `folha-erro.png` inteira |
| `4-versao-nova` | `estado.json` tem uma versão actual maior. "Mais tarde" cala durante 7 dias. **Abaixo da mínima, não há "Mais tarde"** e a página não se fecha. As três linhas vêm de `novidades`; o tamanho só aparece se vier em `tamanhoMB` |
| `5-sem-internet` | sem rede, num ecrã que precisa dela. Mostra o que está guardado no telemóvel. Sem nada guardado: "Ainda não tens passos guardados." e só "Tentar ligar outra vez". O cartão laranja só aparece com resultados por enviar |

- Manutenção e sem internet **não tapam o quiz**: quem está a meio de um passo guardado acaba-o.
- "Avisa-me quando voltar": subscreve o tópico `voltamos` no Cloud Messaging. Ao abrir depois, sai do tópico. Se os avisos estiverem bloqueados, não mostres o botão.
- `estado.json` lê-se ao abrir a app, no máximo uma vez por hora, sem atrasar o arranque. Se falhar, segue como se nada fosse.

### Perfil e definições
- **`1-definicoes`:** "Avisos" deixa de ser uma lista à parte. É uma linha, "Lembretes e avisos", que abre `2-lembretes`.
- **`2-meta-diaria`:** 5, 10, 20 ou 30. Os lápis são os do Progresso. Os minutos são os da pessoa (média por pergunta dos últimos 30 dias); sem dados, 35 segundos por pergunta. "Guardar" fica cinzento enquanto nada mudar.
- **`3-relatorio-do-dia`:** `GET /eu/dias/{dia}`. Um traço por pergunta até 10; com mais, uma barra. "Para amanhã" é o passo onde falhou mais: "Falhaste duas perguntas neste passo." Sem falhas: "Hoje acertaste tudo. Segue para o próximo passo." Meta feita: "Meta feita" e o botão passa a "Continuar a marrar". Sem respostas: "Hoje ainda não marraste."
- **`4-a-tua-conta`:** ligar o segundo método com `linkWithCredential`. **O último método não se pode desligar.** No iPhone, entra também a Apple. "Terminar sessão" pede confirmação e avisa se houver resultados por enviar.
- **`5-pessoas-bloqueadas`:** "Desbloquear" não pede confirmação; mostra "Desbloqueaste o Hélder" com "Anular", durante 5 segundos. Sem ninguém: `5-pessoas-bloqueadas-vazia`.
- **`6-os-teus-dados`:** sem e-mail na conta, o texto passa a "Avisamos-te aqui quando o ficheiro estiver pronto." Depois de pedir, o botão fica "Já pediste a cópia", cinzento.
- **`7-apagar-conta`:** os números são os da pessoa; os que forem zero não aparecem. "Apagar a minha conta" pede para entrar outra vez e confirma. "Só queres sossego?" abre os lembretes.
- **`8-ajuda`:** abre em "Ajuda", no Perfil, em vez de ir logo para o e-mail. uma pergunta aberta de cada vez. "Escreve-nos" abre o e-mail com a versão da app e o modelo do telemóvel já escritos.

### Jogar e Estudar
- **`1-sozinho-sem-passos`:** quem ainda não passou nenhum passo. Mostra os passos 1 das disciplinas que escolheu.
- **`2-desafio-recebido`:** `GET /amigos/{uid}/entre-nos`. Sem jogos entre os dois, "Entre vocês" não aparece. "Agora não" recusa sem avisar o outro.
- **`3-entrar-numa-sala`:** "Colar" só aparece com 6 algarismos copiados; no iPhone, usa o botão de colar do sistema. "A tua turma está a jogar" só aparece se houver uma sala da turma aberta.
- **`1-quem-le-o-documento`:** antes do primeiro documento, uma só vez. Substitui o texto antigo de autorização. O nome do serviço de IA vem de uma constante: pergunta-me.
- **`2-ficheiro-ilegivel`:** a fotografia de cima é a primeira página que a pessoa mandou, desfocada.

### Em todas
- Cabem em 360 × 640 e com a letra a 200%: a página desce, o botão principal fica fixo em baixo e a ilustração encolhe até metade antes de o texto passar para baixo do botão.
- As ilustrações não são lidas em voz alta. O gráfico das horas lê-se numa frase: "Marras mais às 18 horas."
- Um botão principal por página.

## 2. Entrar numa turma

`ecras/turmas/`. Ao oitavo algarismo, a app pede `GET /turmas/por-codigo/{codigo}` e mostra `4-entrar-confirmar`: **"É esta?"**, com o nome, quantas pessoas e quem criou. Só entra ao tocar em "Entrar na turma". O link do convite abre este mesmo ecrã, já com o código. Quem já lá está vai directo para a turma. Mensagens: "Não há nenhuma turma com este código." · "Esta turma já está cheia." · "Tentaste muitas vezes. Espera um pouco."

## 3. Tema escuro

Vê `ecras/0-escuro.jpg` e `ecras/escuro/`. **Estas cores substituem todas as cores do escuro que estão nos pacotes anteriores**, incluindo as do menu, das capas dos termos e do marcador. O tema claro não muda.

**A regra:** fundos quase pretos sem cor, um só verde, e laranja apenas no ponto que interessa em cada ecrã.

| Para quê | Cor |
|---|---|
| Fundo da página | `#111412` |
| Cartões, capas, menu, quadro | `#1B1F1C` |
| Botão secundário, linha da própria pessoa, separador activo, círculo atrás dos ícones | `#282E2A` |
| Folhas que sobem de baixo e diálogos | `#202521` |
| Contornos e linhas | `#2A302C` |
| Texto | `#F1F3F1` |
| Texto secundário | `#A3ABA5` |
| Coisas apagadas e por fazer | `#3B433D` |
| Botão principal, botão Jogar, interruptor ligado | `#2F7A55`, letra branca |
| Links, ícones e letras verdes | `#7CC79E` |
| Destaque | `#EA580C`; em letras, `#F0813F` |
| Errado e apagar, em letras | `#F28B82` |
| Botão de apagar | como no claro |
| Marcador dos termos | `#3F4741` |
| Fundo dos avatares | `#5A655D`, igual para todos |

- **As capas coloridas do claro (verde, menta, laranja) são todas `#1B1F1C` no escuro.** Sem faixa de capulana.
- No Progresso, o mar é o fundo da página, as províncias por fazer são `#2A302C`, as feitas `#2F7A55` e a actual `#EA580C`.
- Fotografias, o Dondo, os ícones das disciplinas, a bandeira e os logótipos do Google e do Facebook não mudam de cor.
- Põe estas cores num só sítio do tema. Nenhum ecrã escolhe cores com `if (escuro)`.
- "Automático" segue o telemóvel. Mudar de tema não perde o que a pessoa está a fazer.

## 4. Volta ao mundo

As regras do carimbo, dos lugares, das dicas e do passaporte não mudam. Mudam estas coisas:

- **`0-capa`:** fundo `#245C3F`, com três janelas de avião desenhadas na app. Na janela do meio, `v_bazaruto.jpg`; à esquerda `v_gize.jpg` e à direita `v_cahora.jpg`, quase todas fora do ecrã. **Fica até a pessoa tocar em "Embarcar". Nunca avança sozinha.** O X volta a Disciplinas. Aparece uma vez por sessão. Entrada: as janelas sobem 12 em 250 ms; com as animações desligadas, sem movimento. Sem créditos nem nomes de lugares na capa.

| Janela (ecrã de 393 × 852) | Valor |
|---|---|
| Do meio | x 62, y 226, 269 × 398, raio 118 |
| Dos lados | a mesma medida, em x −239 e x 363; cortam no limite do ecrã |
| Moldura | 17 de largura, de `#E9DFCD` a `#FBF5E9` e `#F1E8D8`, de cima para baixo |
| À volta | 9 em `#1F5238`, mais 1 em `#3A7857` |
| Estore | por cima da fotografia: 48 na do meio, 120 na da esquerda; de `#EFE6D5` a `#E2D7C2`, com um traço de 46 × 5 em `#C3B69D` |
| Botão | branco, letra `#245C3F` |

  Num ecrã mais baixo, encolhe as janelas, nunca o texto.

- **`1-entrada`:** a fotografia do cartão grande é a do lugar a seguir.
- **Fotografias:** apaga as de `imagens-novas/lugares/` e põe as de `imagens/lugares/`. Substitui `lugares.json` pelo de `dados/`. A antiga `volta-capa.jpg` já não se usa.
- **Tipo `perto`:** mostra a fotografia inteira, sem ampliar (`zoom` é sempre 1). Ao acertar, passa em 400 ms para a fotografia do lugar, que está em `imagemCerta`. Tira o código que ampliava.
- **"Que lugar é este?" só aparece quando a fotografia mostra o lugar.** Se mostra um animal, uma árvore ou um objecto, a pergunta é sobre isso e o tipo é `facto` (`3-pergunta-o-que-se-ve`). As fotografias já vêm no tamanho certo: enche o espaço com elas, sem ampliar mais. Se um dia juntares um lugar, segue esta regra.
- **`imagemCerta`** é um campo novo, só nas perguntas `perto`.
- As respostas já guardadas continuam a contar: os ids das perguntas são os mesmos.
- **Créditos:** a lista mudou. Usa `legal/creditos.html`. As fotografias só podem ser cortadas, nunca alteradas.
- `FOTOGRAFIAS-POR-TROCAR.md` é para mim, não para ti.

## 5. Páginas do site

`web/`: `404.html` e `manutencao.html` são ficheiros sozinhos, sem dependências, com claro e escuro. `estado.json` é lido por elas e pela app. `nginx-exemplo.conf` já foi experimentado. **Não entram no projecto Flutter.** São para a VPS; como se usam está em `ARQUITECTURA.md`, no pacote `backend-dondza`.

## 6. Avatares

Vê `ecras/0-avatares.jpg` e `ecras/avatar/`. São 36: 18 homens e 18 mulheres. Estão em `imagens/avatares/` e as cores em `dados/avatares.json`. Substituem os 12 e o ecrã de escolher; "Usar uma fotografia" e o resto das regras ficam iguais.

- **`1-o-teu-avatar`:** uma só página, com tudo à vista: o avatar grande, as 8 peles e os 36 avatares, que descem por baixo do botão "Guardar". **A pessoa só escolhe o avatar e a pele.** O cabelo, a roupa e o fundo vêm com cada avatar. Tira a escolha do fundo.
- Tocar num avatar ou numa pele muda logo o de cima. Na lista, cada avatar aparece com a pele dele (`pele` no JSON) e com o fundo `fundoDaLista`; só o escolhido mostra a pele que a pessoa escolheu. Depois de a pessoa tocar numa pele, essa fica, mesmo que mude de avatar. Antes disso, vale a de cada avatar.
- A página abre na linha do avatar guardado. Só guarda no botão "Guardar"; sair sem guardar não muda nada.
- **Ficheiros:** os SVG têm `{PELE}`, `{SOMBRA}` e `{FUNDO}`, como antes. Substitui os 12 antigos: têm os mesmos nomes. Desenha com o `flutter_svg` e guarda em memória os que já desenhaste. A lista constrói só os que se vêem.
- **As cores guardam-se por posição** e os números antigos não mudaram. `ordemPeles` diz só a ordem no ecrã.
- **Guarda `avatar` e `pele`.** O `fundo` passa a ser opcional: quem já o tinha fica com ele até escolher outro avatar; sem ele, usa o do avatar. Não apagues nada das contas.
- No escuro, o fundo é o do tema para todos. As cores da pessoa nunca mudam com o tema.
- O leitor de ecrã lê a `descricao` do avatar e da pele, e se está escolhido.

## Ordem e testes

Um commit por parte. Começa pelo tema escuro (3), depois 1, 2, 4, 6 e 5. No fim de cada uma, mostra-me os ecrãs no claro e no escuro.

- **Lembretes:** meta feita antes da hora; mudar a hora depois de ela passar; domingo; reiniciar o telemóvel; avisos bloqueados e ligados outra vez; dizer "Agora não"; terminar sessão apaga os avisos marcados; Android 13 ou mais recente e mais antigo.
- **Avisos:** API parada a meio de um quiz; `estado.json` em falta, vazio ou com uma hora que já passou; versão abaixo da mínima; sem internet sem nada guardado; link de sala fechada.
- **Páginas:** 360 × 640; letra a 200%; ecrã deitado; conta nova com tudo a zero; Facebook sem e-mail; nome com 40 letras.
- **Escuro:** abre todos os ecrãs, também os que não estão neste pacote. Texto com contraste de 4,5 ou mais. Mudar de tema com um diálogo aberto e com o teclado aberto.
- **Turmas:** código com zeros à esquerda; colar "4829 1570"; turma cheia; código antigo; ver a turma e não entrar.
- **Avatares:** os 36 com as 8 peles, a 26, 44 e 164; conta antiga com `fundo` e sem ele; conta sem avatar; trocar de avatar depois de escolher a pele; sair sem guardar; sem rede; claro e escuro; a lista desce sem prender num telemóvel fraco.
- **Volta ao mundo:** a capa fica aberta 1 minuto sem avançar; X e botão de voltar do Android; ecrã de 360 × 640 e tablet; cada pergunta mostra a fotografia certa; nenhuma ampliada; acertar numa `perto` mostra a fotografia do lugar; sem internet; quem já tinha perguntas certas não as perde.
