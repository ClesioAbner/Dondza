# API v1

JSON em UTF-8. Todos os pedidos levam `Authorization: Bearer <ID token>` e `X-Firebase-AppCheck: <token>`; em `/admin` vai o cookie de sessão da equipa. Os caminhos começam por `/v1`. Datas ISO 8601 em UTC.

**Erros:** `application/problem+json` com `status`, `codigo` e `mensagem`. A app decide pelo `codigo`; a `mensagem` já vem em português simples.
`401 sem_sessao` · `403 conta_suspensa` · `403 passo_fechado` · `404 nao_existe` · `409 sala_cheia` · `409 sala_a_jogar` · `409 turma_cheia` · `409 ja_respondeste` · `409 mudou_entretanto` · `410 expirou` · `413 sem_espaco` · `422 invalido` · `429 devagar` · `503 ia_no_limite` · `503 manutencao` (dado pelo servidor web, com a API parada)

**Listas:** `?limite=30&depois=<cursor>`. Nunca por número de página.

## Conta
| Pedido | Faz |
|---|---|
| `PUT /eu` | cria a conta na primeira entrada: `nome`, `versaoTermos` |
| `GET /eu` | perfil, definições, `criadaEm`, formas de entrar e contagens: passos, batalhas, ganhas, amigos, turmas, documentos |
| `PATCH /eu` | nome, classe, escola, cidade, avatar, meta, `lembrete` (`"18:00"` ou `null`), `lembreteDias` (1 a 7), `avisosDesafios`, `avisosTurmas`, `avisosResultados` |
| `GET /eu/horas` | "Quando mais marras": respostas por hora e há quantos dias marra (bloco 8) |
| `PUT /eu/foto` · `DELETE /eu/foto` | fotografia até 200 KB; tira os dados de localização |
| `GET /pessoas/{uid}/foto` | a imagem, só para o próprio e os amigos. Para os outros, `404` |
| `PUT /eu/autorizacao-ia` · `DELETE ...` | aceitar ou desligar a leitura por IA |
| `PUT /eu/dispositivos/{id}` | guarda o token dos avisos |
| `POST /eu/copia-dos-dados` | prepara o ficheiro e avisa quando estiver pronto |
| `DELETE /eu` | apaga a conta. O token tem de ter menos de 5 minutos |

## Conteúdo
| Pedido | Faz |
|---|---|
| `GET /catalogo` | disciplinas, passos e versões. Responde 304 se nada mudou (`ETag`) |
| `GET /pacotes/{disciplina}/{nivel}/{passo}` | o quadro e as perguntas. Passo fechado: 403 |

## Progresso
| Pedido | Faz |
|---|---|
| `GET /eu/progresso` | passos, boletim, viagem, a semana, os lugares e os carimbos |
| `POST /tentativas` | envia um quiz. Repetir com o mesmo `id` devolve o mesmo resultado |
| `POST /tentativas` com `"modo": "lugar", "lugar": "ilha"` | Volta ao mundo: envia as respostas dadas, também se sair a meio. Devolve `certas` do lugar, `lugarFeito`, `carimbo` (a zona, ou `null`). Não conta para passos nem para a viagem |
| `GET /eu/dias?de=&ate=` | os lápis da semana |
| `GET /eu/dias/{dia}` | o relatório: respondidas, certas, minutos, por disciplina e o passo onde falhou mais (bloco 9) |

```json
POST /v1/tentativas
{ "id": "0193f0c2-…", "modo": "passo", "disciplina": "ingles", "nivel": 1, "passo": 2,
  "pacoteVersao": 4, "comecadaEm": "…", "terminadaEm": "…",
  "respostas": [ { "pergunta": "ingles-1-2-03", "opcao": "b" } ] }

200 { "certas": 8, "total": 10, "passou": true, "passoActual": { "nivel": 1, "passo": 3 },
      "diasSeguidos": 4, "passosFeitos": 12 }
```

## Amigos
| Pedido | Faz |
|---|---|
| `GET /amigos` | lista com avatar, fotografia e último resultado |
| `POST /convites` · `POST /convites/{codigo}/aceitar` | link de amizade |
| `DELETE /amigos/{uid}` | tira dos dois lados |
| `GET /amigos/{uid}/entre-nos` | batalhas entre os dois nos últimos 90 dias e o último resultado (bloco 10) |
| `GET /bloqueios` · `PUT /bloqueios/{uid}` · `DELETE ...` | |

## Jogar
| Pedido | Faz |
|---|---|
| `POST /fila` · `DELETE /fila` | procurar (espera até 10 s; `204`: ninguém apareceu) e cancelar |
| `GET /salas/{codigo}?versao=` | a sala, só para quem está nela. **Espera longa** |
| `POST /salas` `{ lugares, conteudo, turma? }` | o servidor sorteia o código e devolve `{ codigo, link }`. `lugares`: de 2 a 10 |
| `POST /salas/{codigo}/jogadores` · `DELETE .../eu` | entrar e sair. Erros ao entrar: `404 nao_existe`, `409 sala_cheia`, `409 sala_a_jogar`, `410 expirou`, `429 devagar` |
| `PATCH /salas/{codigo}` | só quem criou |
| `POST /salas/{codigo}/comecar` | só quem criou, com 2 pessoas ou mais. Serve também para "Jogar outra vez" |
| `POST /desafios` `{ para, frase }` | |
| `POST /desafios/{id}/aceitar` · `.../recusar` | recusar não avisa o outro |
| `GET /desafios` | por responder e à espera, com a frase, quem mandou e `expiraEm` |
| `POST /jogos/{id}/respostas` `{ numero, opcao }` | num desafio devolve já a certa e a pergunta seguinte |
| `GET /jogos/{id}?versao=` | a pergunta, os lugares e, no fim de cada uma, a certa. **Espera longa** |
| `POST /jogos/{id}/sair` | conta como derrota |

**Espera longa:** `versao` é a última que a app tem. A API responde `200` quando houver uma mais nova, ou `204` ao fim de 25 s. Sem `versao`, responde logo. Tempo limite na app: 35 s.

## Turmas
| Pedido | Faz |
|---|---|
| `GET /turmas` | as minhas: nome, quantas pessoas, três avatares e se há sala aberta |
| `POST /turmas` `{ nome }` | cria e devolve `{ id, codigo, link }`. De 2 a 30 letras |
| `GET /turmas/{id}` | nome, código, quem toma conta, a semana e a sala aberta |
| `GET /turmas/por-codigo/{codigo}` | antes de entrar: nome, quantas pessoas, quem criou e três avatares. Não mete ninguém lá dentro. Tem os mesmos erros e **conta para o mesmo limite de tentativas** que `entrar` |
| `POST /turmas/entrar` `{ codigo }` | 8 algarismos. Erros: `404 nao_existe`, `409 turma_cheia`, `429 devagar` |
| `DELETE /turmas/{id}/eu` | sair |
| `PATCH /turmas/{id}` `{ nome }` · `POST /turmas/{id}/codigo` | só quem criou: mudar o nome; sortear outro código |
| `DELETE /turmas/{id}/colegas/{uid}` · `DELETE /turmas/{id}` | só quem criou: tirar um colega; apagar a turma |

Na semana, quem bloqueaste (ou te bloqueou) vem com `uid`, `nome` e `avatar` a `null`. Qualquer pessoa da turma pode ver o código e convidar. "Jogar com a turma" é `POST /salas` com `turma`.

```json
GET /v1/turmas/0193…
{ "nome": "12.ª B", "codigo": "48291570", "souEuQueTomoConta": true, "pessoas": 28,
  "semana": [ { "uid": "…", "nome": "Mércia", "avatar": {…}, "passos": 9, "lugar": 1 } ],
  "sala": { "codigo": "482915", "dono": "Ayrton", "dentro": 4, "lugares": 10 } }
```

## Estudar
| Pedido | Faz |
|---|---|
| `POST /documentos` (multipart) · `GET /documentos` · `DELETE /documentos/{id}` | ficheiro até 10 MB, 50 MB por pessoa |
| `GET /documentos/{id}/figuras/{n}` | uma imagem do documento, só para o dono |
| `POST /documentos/{id}/sessoes` `{ quantas, como }` | responde 202 e trabalha em segundo plano |
| `GET /documentos/{id}/sessoes/{sid}?versao=` | páginas lidas, perguntas prontas e, no fim, a sessão. **Espera longa** |
| `POST .../sessoes/{sid}/respostas` | a escrita é comparada por ideias |
| `POST .../respostas/{pergunta}/contestar` | "Não concordo": conta como certa |
| `POST /dicas` | gasta uma das 3 do dia |

## Denunciar
`POST /denuncias` `{ id, tipo, alvo, motivo }`. O `id` vem da app: sem internet fica em fila e segue uma vez.

## `/admin` (só para o dashboard)
| Pedido | Quem |
|---|---|
| `POST /admin/sessao` `{ idToken }`: devolve o cookie de sessão | equipa |
| `GET /admin/resumo` | administrador |
| `GET /admin/perguntas?texto=&disciplina=&nivel=&passo=&estado=` | professor, nas disciplinas dele |
| `POST /admin/perguntas` · `PATCH .../{id}` · `.../aprovar` · `.../arquivar` · `GET .../historico` | professor |
| `POST /admin/perguntas/importar?confirmar=false` | professor. Primeiro mostra os erros, depois grava como "Por rever" |
| `GET, PATCH /admin/passos/{id}` · `POST .../aprovar-quadro` | professor |
| `GET /admin/utilizadores` · `GET .../{uid}` · `.../suspender` · `.../reactivar` · `DELETE .../{uid}` | administrador |
| `GET /admin/denuncias` · `POST .../{id}/resolver` | administrador; o professor vê as das perguntas dele |
| `GET /admin/equipa` · `POST /admin/equipa/convites` · `PATCH .../{uid}` | administrador |
