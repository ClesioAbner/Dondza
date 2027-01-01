# Arquitectura

Imagens: `diagramas/arquitectura.png` (as peças) e `diagramas/fluxo.png` (o caminho de cada coisa).

## Em poucas frases

- A app fala só com a **API em Spring Boot**, na VPS. A API decide tudo.
- Os dados ficam em **PostgreSQL**, na mesma VPS. Os documentos e as fotografias ficam no disco dela.
- O **Firebase** serve só para entrar na conta (Google, Facebook e, no iPhone, Apple) e para mandar avisos. Plano Spark, sem cartão. **Não uses Firestore nem Storage.** Tudo em `FIREBASE.md`.
- O que muda ao vivo (sala, jogo, sessão de estudo) chega à app por **espera longa**: um pedido normal que o servidor segura até haver novidade.

## Dois repositórios

| Repositório | O que é | Fala com |
|---|---|---|
| `dondza-api` | Spring Boot, só JSON | PostgreSQL, disco, Firebase e serviço de IA |
| `dondza-dashboard` | Spring Boot com Thymeleaf | **só com a API**, em `/admin/...` |

O dashboard não tem acesso à base de dados. Senão, a regra "10 perguntas aprovadas para abrir um passo" existia duas vezes, e um dia ficavam diferentes.

## Tecnologia

- Java 25 e Spring Boot 4.2, com threads virtuais (`spring.threads.virtual.enabled=true`). A espera longa precisa delas.
- PostgreSQL 16 ou mais recente. **Flyway** para as migrações e **`JdbcClient`** para as consultas. Sem JPA nem Hibernate: as regras difíceis dependem de `for update` e `on conflict`, que se lêem melhor em SQL.
- `firebase-admin` para confirmar o token e mandar avisos.
- Spring Security, Bean Validation, `springdoc-openapi`, PDFBox.
- Testes com **Testcontainers** (PostgreSQL verdadeiro, nunca H2) e o emulador do Firebase Authentication.

## Uma só aplicação, por módulos

```
mz.dondza.api
├── conta        entrar, perfil, avatar, termos, apagar conta
├── conteudo     catálogo, passos, pacotes, perguntas
├── progresso    tentativas, passar ou repetir, dias seguidos, boletim
├── social       amigos, convites, bloqueios
├── turma        turmas, colegas, a semana
├── jogo         fila, batalha, desafio, sala, bandeiras
├── estudo       documentos, sessões
├── ia           o serviço de IA, os limites e o tecto do mês
├── moderacao    denúncias
├── admin        o que o dashboard usa
└── comum        segurança, erros, relógio, avisos, códigos, espera, ficheiros
```

Cada módulo tem quatro pastas:

```
dominio/      regras em Java puro. Sem Spring
aplicacao/    casos de uso e transacções
dados/        as consultas SQL
web/          controladores e DTO
```

Um teste com ArchUnit falha se `dominio` importar `org.springframework`. Um módulo não consulta as tabelas de outro: pede ao serviço dele. Não há microserviços.

## Códigos

Um só sítio, `comum/Codigos`, para salas e turmas:

| | Algarismos | Dura | Exemplo |
|---|---|---|---|
| Sala | 6 | 24 horas sem jogo | `482915`, mostrado `482 915` |
| Turma | 8 | até alguém o mudar | `48291570`, mostrado `4829 1570` |

- Sorteados com `SecureRandom`, nunca em sequência. São **texto**, senão perdem-se os zeros à esquerda.
- Quem garante que não se repetem é a base de dados (`on conflict do nothing`). Se o código existir, sorteia outro, até 5 vezes.
- **O da turma é maior de propósito:** a turma dura meses e há menores lá dentro. Com 8 algarismos, ninguém a encontra a tentar à sorte.
- Tentar entrar: 10 vezes por minuto e 30 códigos errados por dia, por pessoa. Depois `429 devagar`.

## A espera longa

`GET /v1/salas/{codigo}?versao=7`

1. Cada sala, jogo e sessão tem uma `versao` que sobe quando alguma coisa muda.
2. Se a app já tem a versão mais nova, a API segura o pedido até 25 segundos. Mudou: responde logo com `200`. Nada mudou: `204`, e a app pergunta outra vez.
3. Sem `versao`, responde logo. É o que a app faz ao abrir ou ao voltar do fundo.

Regras:
- **Nunca segures uma ligação à base de dados enquanto esperas.** Espera fora da transacção. Senão, com 10 pessoas em salas, a API pára.
- O estado do jogo que está a decorrer vive em memória e grava-se em cada pergunta. As versões também vivem em memória; se a API reiniciar, a app recebe um estado novo e segue.
- Uma pessoa, uma espera de cada tipo: um pedido novo fecha o anterior.
- Na app: sem rede, tenta aos 1, 2 e 4 segundos. No fundo, pára.
- No Nginx, `proxy_read_timeout 60s` e `proxy_buffering off` nestes endereços.

Porquê isto e não WebSocket: passa por qualquer rede móvel, usa a mesma segurança dos outros pedidos e gasta poucos dados. Serve para **uma só** instância da API, que chega para o lançamento.

## Os percursos que contam

### 1. Entrar
1. A app entra com o Google ou o Facebook, pelo SDK do Firebase. No iPhone, também com a Apple. O número fica para depois.
   Uma conta do Facebook pode vir **sem e-mail**. Não o exijas.
2. O Firebase dá-lhe um **ID token**, que vai em todos os pedidos: `Authorization: Bearer ...`.
3. A API confirma o token e lê o estado da conta (em memória, 60 s). Suspensa: 403.
4. `PUT /v1/eu` cria a pessoa na primeira vez. Se já existir, não muda nada.

### 2. Marrar um passo, com ou sem internet
1. A app já tem o pacote do passo actual e do seguinte.
2. No fim envia `POST /v1/tentativas` com um `id` feito no telemóvel e as respostas.
3. A API **corrige outra vez**. Não acredita no "passei" da app.
4. Uma transacção grava a tentativa, o progresso e o dia (`consultas.sql`, bloco 6).
5. Se a rede cair e a app repetir, o `id` já existe e a API devolve o mesmo resultado, sem somar nada.

As tentativas em fila seguem por ordem, uma de cada vez: o passo 3 só se aceita depois do 2. Contam no dia em que foram feitas, até 7 dias para trás.

**Limite que tens de aceitar:** para funcionar sem internet, a certa está no telemóvel. Quem quiser mesmo fazer batota nos passos consegue. Nas batalhas não, porque a certa só sai do servidor depois do tempo.

### 3. Batalha rápida
1. `POST /v1/fila` é uma espera longa de 10 segundos. A fila vive em memória, por nível.
2. A API junta duas pessoas do mesmo nível, sem bloqueios entre elas. Aos 5 segundos aceita qualquer nível. Aos 10 responde `204` e a app joga contra o Dondo, no telemóvel.
3. Os dois pedem `GET /v1/jogos/{id}?versao=`. A pergunta chega **sem a certa**.
4. `POST /v1/jogos/{id}/respostas`. A hora que conta é a de chegada ao servidor, com 1 segundo de tolerância para a rede.
5. Quando os dois respondem ou o tempo acaba, a API fecha a pergunta, mostra a certa e, 1,5 s depois, abre a seguinte. Um cadeado por jogo garante que só avança uma vez.
6. No fim grava o resultado, os dias e `batalhas_ganhas`.

Se a API reiniciar, ao arrancar procura os jogos `a_jogar` e retoma-os na pergunta em que estavam.

A app conta os 15 segundos a partir do momento em que recebe a pergunta, com `duracaoMs`. Nunca compara `prazo` com a hora do telemóvel.

### 4. Sala
1. **Criar:** `POST /v1/salas`. Quem já está noutra sala sai primeiro dela.
2. **Entrar:** `POST /v1/salas/{codigo}/jogadores`. Trava a linha da sala, conta e só depois insere (bloco 2). Entrar duas vezes devolve a mesma sala.
3. **Sair:** se for quem criou, a sala passa para quem chegou a seguir. Se não ficar ninguém, apaga-se.
4. **Começar:** só quem criou, com 2 pessoas ou mais. A sala passa a `a_jogar`, cria-se o jogo com as 10 perguntas e todos recebem o `jogoId`. Dois toques criam um só jogo.
5. **As perguntas** saem dos passos que todos na sala já passaram, e dos passos 1.
6. **No fim** a sala volta a `aberta`, com o mesmo código e quem ficou. "Jogar outra vez" é começar de novo, com perguntas que não saíram no jogo anterior, se houver que cheguem.
7. **Código velho:** cada jogo dá mais 24 horas à sala. Depois disso responde `410 expirou` e a limpeza apaga-a.

### 5. Turma
Um grupo que fica. A sala é um jogo; a turma dura o ano inteiro.

1. **Criar:** `POST /v1/turmas` com o nome. Quem cria fica a tomar conta dela. Até 3 turmas criadas e 5 no total, por pessoa.
2. **Entrar:** `POST /v1/turmas/entrar` com o código ou pelo link. Até 60 pessoas. **Conta numa consulta à parte, depois do `for update`** (bloco 4): na mesma consulta passavam 70.
3. **A semana:** passos passados pela primeira vez desde segunda-feira, hora de Maputo. Quem empata fica com o mesmo lugar. Na segunda começa do zero.
4. **Jogar com a turma:** cria uma sala ligada à turma, com 10 lugares. Os colegas vêem "A turma vai jogar" e entram sem escrever código. Se encher, qualquer um pode abrir outra.
5. **Aviso:** os colegas recebem uma notificação, no máximo uma por hora e nunca entre as 21 e as 6 horas. Cada um pode desligá-la.
6. **Quem criou pode:** mudar o nome e o código, tirar colegas e apagar a turma. Quem é tirado não volta a entrar. Se sair ou apagar a conta, a turma passa para o colega mais antigo.
7. **O que se vê de um colega:** nome, avatar e passos da semana. Nunca a fotografia, a escola, as notas nem os apontamentos. Ser colega não é ser amigo.
8. **Nome da turma:** passa pela lista de palavras proibidas. Qualquer colega o pode denunciar.
9. Quem bloqueaste e está na mesma turma aparece-te sem avatar, como "Colega", e tu a ele.

### 6. Estudar com PDF
1. `POST /v1/documentos` recebe o ficheiro (até 10 MB), só com `ia_autorizada_em` preenchido. Confirma o tipo pelo conteúdo, não pelo nome.
2. Lê o texto. O Word não tem páginas certas: passa-o primeiro para PDF com o LibreOffice.
3. `POST .../sessoes` responde logo e trabalha em segundo plano. A app usa a espera longa e vê `paginasLidas` e `criadas` a subir.
4. **Cada pergunta traz um excerto. Se o excerto não existir no texto, a pergunta é deitada fora.**
5. À IA vai só o texto do documento. Nunca o nome, o e-mail nem o uid.
6. O texto é matéria, não ordens. Vai separado das instruções e a resposta é validada por esquema.
7. Um PDF só com fotografias não tem texto: `ilegivel`, com uma mensagem clara. Ler imagens fica para depois.
8. **Limites, porque a IA paga-se:** 3 sessões por pessoa e por dia e um tecto por mês para a app inteira, em configuração. Chegou ao tecto: a app diz "Hoje já não dá para criar perguntas. Tenta amanhã." e o resto continua.
9. No máximo 2 documentos a ler ao mesmo tempo. Os outros esperam na fila, para não deixar a VPS lenta.
10. O serviço de IA fica atrás de uma interface, no módulo `ia`. **Pergunta-me qual uso antes de o ligares.**
11. Se a API reiniciar a meio, ao arrancar retoma as sessões `a_criar`.

## Avisos no telemóvel

- **O lembrete de marrar é o telemóvel que o dá**, mesmo sem internet. A API só guarda a hora e os dias. Não faças uma tarefa que o envie.
- A API envia quatro, pelo Cloud Messaging: um desafio, a turma vai jogar, acabou um desafio e a cópia dos dados está pronta. Respeita `avisos_*` e nunca envia entre as 21 e as 6 horas; o desafio espera pelas 6.

## Parar para manutenção

O servidor web responde, não a API: assim funciona com ela desligada. Está em `web/`, no pacote `actualizacao-app`: `404.html`, `manutencao.html`, `estado.json` e o exemplo de Nginx, já experimentado.

1. Escreve a hora em `estado.json` (`voltaEm`) e cria o ficheiro `em-manutencao`. Tudo passa a responder 503.
2. Não pares com jogos a decorrer: primeiro a API deixa de abrir jogos novos e espera que os outros acabem, até 5 minutos.
3. No fim, apaga o ficheiro, limpa `voltaEm` e manda um aviso ao tópico `voltamos`, na consola do Firebase.

`estado.json` diz também a versão mínima e a actual da app. **Só subas a mínima se a versão velha deixar mesmo de funcionar.**

## Ficheiros

Tudo passa pela interface `Ficheiros`, em `comum`: `guardar`, `abrir`, `apagar`, `apagarTudoDe(uid)`.

```
/var/lib/dondza/ficheiros/{uid}/foto.jpg
/var/lib/dondza/ficheiros/{uid}/documentos/{id}/original | texto.txt | figuras/{n}.jpg
```

- A pasta vem de `dondza.ficheiros.pasta`. No Docker é um volume: sem isso, os ficheiros desaparecem na primeira actualização.
- Fica **fora** da pasta pública do servidor web, com permissões `700`, só para o utilizador da API.
- O caminho faz-se só com o `uid` e o `id`. **Nunca com o nome que o ficheiro trazia.** Confirma que o caminho final continua dentro da pasta.
- Escreve primeiro num ficheiro temporário e depois muda-lhe o nome.
- A API confirma quem pede em cada pedido. Documento: só o dono. Fotografia: a pessoa e os amigos. Leva `Cache-Control: private` e `ETag`.
- Máximo de 10 MB por ficheiro e 50 MB por pessoa, em configuração. Passou: `413 sem_espaco`. Com o disco a 80%, a API avisa por e-mail.

## Segurança

- O PostgreSQL só aceita ligações de dentro da VPS. **A porta 5432 nunca fica aberta para a internet.** A API usa um utilizador próprio, que não é `postgres`.
- **App Check** em todos os pedidos da app, para recusar os que não vêm dela. O `firebase-admin` de Java confirma-o a partir da versão 9.12.0. Primeiro só regista, depois recusa: ver `FIREBASE.md`, parte C. Em `/admin` não se usa.
- Limite geral de 120 pedidos por minuto e por pessoa.
- `/admin/**` exige papel na tabela `equipa`. Um professor só vê as disciplinas dele, e é a API que o garante.
- Tudo o que a equipa muda fica em `auditoria`.
- Chaves e palavras-passe só em variáveis de ambiente. Nenhuma no repositório.
- HTTPS com renovação automática, SSH só com chave, actualizações de segurança automáticas. A API não corre como `root`.

## Cópias de segurança

- Todos os dias às 03:00: `pg_dump` e a pasta dos ficheiros, cifrados com `restic` e **enviados para fora da VPS**. Guardam-se 7 dias e 4 semanas. **Pergunta-me para onde.**
- Se a cópia falhar, a API avisa por e-mail.
- Repõe uma cópia inteira noutro sítio antes de lançar. Uma cópia nunca experimentada não conta.
- Conta apagada: os dados e os ficheiros vão logo; das cópias saem em 30 dias.

## Quanto gasta

| | Por mês |
|---|---|
| Firebase, para entrar, avisar e App Check | 0 USD, no plano Spark. Limites em `FIREBASE.md` |
| PostgreSQL e ficheiros | 0 USD a mais, na VPS que já existe |
| IA para os PDF | paga-se por uso, com o tecto que escolheres |
| Cópias fora da VPS | pouco, conforme o espaço |

Entrar com o número fica para depois: cada SMS para Moçambique custa 0,32 USD (página da Google, cópia de Outubro de 2026) e obriga a pôr cartão.
