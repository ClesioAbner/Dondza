# Dondza: fase 2

**Não faças nada disto agora.** Fica aqui guardado para depois do lançamento. As perguntas usam o componente `Respostas` da versão 1. Onde as imagens mostram botões ou respostas de outra forma, valem as regras da versão 1. As dicas seguem a regra da secção 11 da versão 1.

O jogo das bandeiras já existe desde a versão 1 (secção 6.1): aqui só se juntam as perguntas de cultura e os carimbos.

## 10. Bandeiras: cultura e carimbos

Junta-se ao jogo da versão 1, nos três modos. Os carimbos vão para o passaporte que já existe (`9-volta-ao-mundo/9-passaporte`), que passa a contar todos os países do jogo das bandeiras em vez de 16.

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
- **Nunca digas que são provas oficiais.** O aviso do `1-exames-…` fica sempre visível: o Dondza não pertence ao INECE nem ao Ministério.
- No Início, "Exames" fica ao lado de "Desafia a tua turma". Em Disciplinas, um cartão verde por cima da lista.
- `dados/exames.json` tem as disciplinas por classe e o modelo de uma pergunta. **Só abre depois de haver perguntas revistas por professores.**
- Testes: entregar com perguntas em falta; tempo a acabar; sair e voltar 10 minutos depois; mudar a hora do telemóvel; notas 0, 9, 10 e 20.
