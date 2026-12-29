# Dondza: fase 2

**Não faças nada disto agora.** Fica aqui guardado para depois do lançamento. As perguntas usam o componente `Respostas` da versão 1. Onde as imagens mostram botões ou respostas de outra forma, valem as regras da versão 1. As dicas seguem a regra da secção 11 da versão 1.

Em Disciplinas entra a linha "Volta ao mundo". O jogo das bandeiras já existe desde a versão 1 (secção 6.1): aqui só se juntam as perguntas de cultura e os carimbos.

## 9. Volta ao mundo

O objectivo é aprender sem ter de escolher nada: **um só botão grande por ecrã**.

`Volta ao mundo → Continuar → lugar → 5 perguntas → Já conheces → Continuar`

**Uma regra só: Moçambique fica no mapa, os outros países ficam no passaporte.** Os lugares de cá nunca dão carimbo. O mapa do Progresso é outra coisa: pinta-se com passos e não mostra lugares.

- **Nada fica bloqueado.** "Continuar" segue `ordem`: primeiro os 18 lugares de Moçambique, depois África, Europa, Ásia e América. Quem quiser pode abrir qualquer lugar.
- **`1-entrada`:** cartão grande de Moçambique com "A seguir: …" e "Continuar"; por baixo, os quatro continentes. Tocar na fotografia abre a lista. "Mapa" abre o mapa de Moçambique. O passaporte está ao lado de "Resto do mundo", com o número de carimbos.
- **`2-lugar`:** um só ecrã para os 34. Fotografia, três factos e "Responder a 5 perguntas". O crédito da fotografia fica visível.
- **`3-pergunta`:** usa o widget de pergunta que já existe, com fotografia. A primeira é sempre "Que lugar é este?". Não mostres o nome do lugar no título.
- **`4-pergunta-com-dica`:** a dica só aparece quando a pessoa a pede. São 3 por dia, contadas por conta no servidor, e voltam à meia-noite de Maputo. Sem dicas, o botão fica cinzento e diz "Amanhã há mais". Pedir a mesma dica outra vez não gasta. Não há dicas em batalhas.
- **`5-ja-conheces`:** com 3 ou mais certas num lugar de Moçambique. A fotografia cai no sítio dela no mapa (350 ms). Num lugar de outro país, usa `3-carimbado` da secção 10, com o carimbo desse país. Com menos de 3 certas, o Dondo anima e o botão diz "Ver o lugar outra vez"; nada se perde. "Continuar" abre logo o lugar indicado em "A seguir".
- **`6-mocambique-…`:** um só ecrã com quatro separadores. Abre no separador do lugar a seguir, que tem o contorno laranja. O visto verde marca os que já conhece.
- **`7-mundo-…`:** o mesmo widget, com os quatro continentes.
- **`8-mapa-…`:** abre no botão "Mapa". Usa os contornos da secção 5, só a verde. Cada lugar conhecido é uma fotografia redonda; o seguinte tem o contorno laranja; os outros são pontos vazios. Tocar numa fotografia mostra o nome e o lugar no cartão de baixo. Os cinco lugares da cidade de Maputo são uma só fotografia com o número de conhecidos. Posição de cada ponto no desenho de 279×452: `x = (lon − 30,2) × 26,18` e `y = (−10,45 − lat) × 27,53`. Afasta os nomes que se tapem. Nas línguas sem palavra ou sem áudio, mostra só o nome: **não inventes traduções**.
- **`9-passaporte`:** só outros países, um carimbo por país, ganho aqui ou nas Bandeiras. Moçambique não entra. "45 países" é o número de bandeiras estrangeiras na app: conta-as, não o escrevas. Se já fizeste o passaporte de Moçambique com o pacote anterior, apaga-o. Os lugares feitos passam para o mapa, nada se perde.

As fotografias são de lugares reais e só podem ser cortadas, nunca alteradas. Mete em Definições, dentro de "Privacidade e dados", uma linha "Créditos das fotografias" com o autor e a licença de cada uma (`credito`). As que dizem CC BY ou CC BY-SA obrigam a isso.

Nas fotografias que dizem "Magnific", o ficheiro do pacote serve para já. Antes de publicar, eu troco-as pelo original com o número indicado.

Os textos têm `revisto: false`. Em modo de produção, mostra só os lugares com `revisto: true`; em desenvolvimento, mostra todos.

## 10. Bandeiras: cultura e carimbos

Junta-se ao jogo da versão 1, nos três modos.

1. `1-bandeira`: de que país é? Quem acerta passa à pergunta de cultura.
2. `2-cultura`: uma pergunta sobre esse país, que vale o carimbo. Vem de `bandeiras-cultura.json`. Se o país não tiver pergunta, salta para a bandeira seguinte.
3. `3-carimbado`: carimbo e uma curiosidade. Quem falhar também vê a curiosidade, sem carimbo.

A pontuação e o servidor da batalha não mudam: a pergunta de cultura dá só o carimbo.

`4-a-nossa-bandeira`: quando sai a bandeira de Moçambique, salta-se "De que país é?" e faz-se logo a pergunta de cultura (`codigo: mz`). Não dá carimbo: mostra só a curiosidade. `5-lugar-de-mocambique` é a pergunta com fotografia nas batalhas misturadas, com lugares de `lugares.json`: usa o mesmo widget.


## Exames

Simulação do exame da 9.ª e da 12.ª classe. Ecrãs em `ecras/14-exames/`.

- **`1-exames-…`:** abre na última classe escolhida. À direita, a última nota. Um exame a meio diz "a meio" e o tempo que falta. Disciplina sem perguntas que cheguem: "Em breve", sem seta.
- **`2-antes-de-comecar`:** 20 perguntas, 60 minutos, nota no fim. Os números vêm de `exames.json`.
- **`3-pergunta`:** pode saltar, voltar atrás e mudar a resposta. Não diz se está certa. O tempo continua a contar se sair da app: guarda a hora de fim, não um contador. A 5 minutos do fim, o tempo fica laranja e avisa uma vez (`3-faltam-5-minutos`). O X abre `3-sair`.
- **`4-antes-de-entregar`:** abre em "Ver todas" e na última pergunta. Se não faltar nenhuma, o título é "Está tudo respondido" e o botão "Entregar". No fim do tempo entrega sozinho.
- **`5-nota-…`:** 1 valor por certa, de 0 a 20. 10 ou mais: "Tinhas passado". O botão principal leva ao tema mais fraco. "Ver as respostas" abre `6-ver-as-respostas`.
- As perguntas são distribuídas pelos temas da matriz. Não repitas as do exame anterior enquanto houver outras.
- **Nunca digas que são provas oficiais.** O aviso do `1-exames-…` fica sempre visível: a Dondza não pertence ao INECE nem ao Ministério.
- No Início, "Exames" fica ao lado de "Desafia a tua turma". Em Disciplinas, um cartão verde por cima da lista.
- `dados/exames.json` tem as disciplinas por classe e o modelo de uma pergunta. **Só abre depois de haver perguntas revistas por professores.**
- Testes: entregar com perguntas em falta; tempo a acabar; sair e voltar 10 minutos depois; mudar a hora do telemóvel; notas 0, 9, 10 e 20.
