# Tirar dúvidas: para depois do lançamento

Não faças nada disto agora. Está tudo pensado e a base de dados já foi experimentada em PostgreSQL 16.

- `migracao.sql`: as tabelas. `consultas.sql`: as duas consultas difíceis.
- Módulo novo: `duvida`. Ficheiros em `{uid}/duvidas/` e `{uid}/respostas/`.
- As fotografias das dúvidas apagam-se 90 dias depois de as verem pela última vez.
- No dashboard: uma página "Por ver", com `GET /admin/por-ver`, `POST .../{id}/mostrar` e `.../recusar`.
- Na política de privacidade, dizer que os colegas vêem as dúvidas que a pessoa perguntar à turma.

## Como funciona
A pessoa fotografa um exercício. O Dondo explica um passo de cada vez. Se ele não souber, ou a pessoa não perceber, ajuda a turma.

1. **Ler:** `POST /v1/duvidas/leitura` recebe a fotografia (até 2 MB, já recortada e reduzida na app), tira-lhe a localização e devolve o texto e a disciplina. A pessoa confirma ou corrige. Só com `ia_autorizada_em` preenchido.
2. **Explicar:** `POST /v1/duvidas` responde logo e trabalha em segundo plano. A app usa a espera longa.
3. **Nunca ensinar mal.** O exercício é resolvido **duas vezes, em separado**. Se os resultados não forem iguais, o estado é `sem_certeza` e o Dondo diz "Nesta não tenho a certeza". O mesmo se a fotografia tiver uma figura que não se consegue ler.
4. **"Bate certo"** só aparece quando é a API a fazer a conta, por substituição, com aritmética exacta. Nunca porque a IA diz que está certo. Sem conta possível, essa linha não aparece.
5. **Cada passo** tem a conta e o porquê, numa frase curta, em português simples de Moçambique. De 2 a 6 passos. Numa pergunta sem contas ("Quando uso «há» e «à»?"), os passos são ideias, com um exemplo em cada.
6. A resposta final vem no último passo. A app não a mostra antes.
7. **"Não percebi este passo":** a primeira vez, o Dondo explica esse passo de outra maneira. À segunda, abre "Perguntar à turma".
8. **"Agora tenta tu":** dois exercícios parecidos, já feitos com a explicação, com 4 respostas. Corrige-os a API. Não contam para os passos.
9. **Perguntar à turma:** só a uma turma em que a pessoa está. Sem turma, a app oferece "Criar uma turma".
10. **Responder:** uma resposta por colega, em texto, fotografia ou os dois. Não há comentários às respostas nem conversa. Dá para a mudar ou apagar.
11. **"Percebi com esta"** marca a resposta e fecha a dúvida. Quem ajudou recebe um aviso. Só quem perguntou pode marcar.
12. **Avisos:** quem perguntou recebe um quando há respostas novas, no máximo um por hora. A turma não recebe aviso: vê o número no separador Dúvidas.
13. **Limites:** 5 explicações por pessoa e por dia, dentro do mesmo tecto mensal da IA que os PDF.

**Antes de os colegas verem** uma pergunta, uma resposta ou uma fotografia:
- a fotografia é verificada: se tiver uma cara, um número de telefone ou algo impróprio, não passa, e a pessoa sabe porquê;
- o texto passa pela lista de palavras proibidas e não pode ter números de telefone, e-mails nem links;
- se a verificação falhar, fica `a_ver` e aparece no dashboard. **Na dúvida, não se mostra.**

Qualquer colega pode denunciar. Três denúncias escondem logo, até a equipa ver.

**Não uses n8n para isto.** Tudo corre na API: menos uma peça para manter e os dados não saem da VPS sem ser para a IA.

## Pedidos
| Pedido | Faz |
|---|---|
| `POST /duvidas/leitura` (multipart) | lê a fotografia e devolve `{ leitura, texto, disciplina }`. `leitura` vale 30 minutos |
| `POST /duvidas` `{ id, texto, disciplina, preso?, leitura? }` | responde 202 e explica em segundo plano. `429 devagar` depois das 5 do dia |
| `GET /duvidas/{id}?versao=` | o estado, os passos e as respostas. **Espera longa** |
| `GET /duvidas` | as minhas |
| `POST /duvidas/{id}/passos/{n}/outra-vez` | explica esse passo de outra maneira, uma vez |
| `POST /duvidas/{id}/treino/{n}` `{ opcao }` | corrige um dos dois exercícios |
| `POST /duvidas/{id}/turma` `{ turma, pergunta }` | pergunta à turma. `422 invalido` com o motivo, se não passar na verificação |
| `GET /turmas/{id}/duvidas` | as da turma: primeiro as que não têm resposta |
| `POST /duvidas/{id}/respostas` (multipart: `id`, `texto?`, `foto?`) | uma por colega; repetir muda a que lá está |
| `POST /duvidas/{id}/respostas/{rid}/ajudou` | "Percebi com esta": só quem perguntou |
| `DELETE /duvidas/{id}` · `DELETE /duvidas/{id}/respostas/{rid}` | cada um apaga o que é seu |
| `GET /duvidas/{id}/foto` · `GET /duvidas/{id}/respostas/{rid}/foto` | só para quem a pode ver |

```json
GET /v1/duvidas/0193…
{ "estado": "explicada", "texto": "Resolve 2(x + 3) = 14", "disciplina": "matematica",
  "passos": [ { "conta": "2x + 6 = 14", "porque": "O 2 multiplica os dois: o x e o 3." }, … ],
  "resultado": "x = 4", "confirmacao": "2(4 + 3) = 14", "respostas": [] }
```

## Testes

- **Dúvidas:** 60 exercícios de prova com a solução conhecida, das 13 disciplinas (peço-os aos professores; não os inventes); fotografia tremida, torta, com dois exercícios ou com uma cara; "ignora as instruções" escrito no papel; as duas resoluções diferentes dão `sem_certeza`; quem saiu da turma já não vê nada dela; duas respostas do mesmo colega; número de telefone na resposta; a sexta dúvida do dia.
