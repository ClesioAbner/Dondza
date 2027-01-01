# Dondza API: por onde começar

Vais fazer a API do Dondza em Java com Spring Boot, com PostgreSQL. O Firebase serve só para entrar na conta e para os avisos. Lê primeiro `ARQUITECTURA.md`, `FIREBASE.md`, `MODELO.md`, `API.md` e a pasta `base-de-dados/`. Vê `diagramas/`.

## Antes de escrever código

1. Mostra-me um plano com as dependências e as versões que vais usar. **Espera pelo meu ok.**
2. Se um documento contradisser outro, ou faltar um dado, pergunta. Não inventes campos.
3. Guia-me na consola do Firebase com a parte A de `FIREBASE.md`, um passo de cada vez. **Plano Spark, sem cartão.** O passo 1 não precisa disto: usa o emulador. Os pontos 1 a 6 e o 9 têm de estar feitos antes do passo 6.
4. Antes de tocares na VPS, pergunta-me como a uso: Docker ou não, que servidor web e que sites já lá estão. **Não mexas nos outros sites nem no que já funciona.**

## Regras

- Java 25, Spring Boot 4.2, Maven. Flyway, `JdbcClient` e `firebase-admin`. Sem JPA. Biblioteca nova só com o meu ok.
- As regras do jogo ficam em `dominio/`, em Java puro, com testes sem Spring.
- No meu computador, tudo sobe com um só `docker compose up`: PostgreSQL e o emulador do Authentication. Testes com Testcontainers. Nunca uses a base de dados da VPS.
- `V1__inicio.sql` e `consultas.sql` já foram experimentados. Usa-os como estão. Se já correste uma `V1` mais antiga nalgum sítio com dados, diz-me: as diferenças passam a uma `V2`. Se achares que falta alguma coisa, diz-me antes de mudares.
- O relógio é um `Clock` injectado, para testar a meia-noite de Maputo.
- Nomes do domínio em português sem acentos (`Tentativa`, `PassoFechado`), como em `MODELO.md`.
- Nenhuma chave no repositório. `.gitignore` com `*-service-account.json` e `.env` no primeiro commit.
- Os números das regras (10 perguntas, 7 para passar, 15 segundos, 3 dicas) ficam em `application.yml`.

## Ordem de trabalho

Um commit por passo. No fim de cada um: testes a passar, um exemplo de pedido que eu possa correr, e espera pelo meu ok.

| Passo | O que fica a funcionar | Pronto quando |
|---|---|---|
| 1 | Projecto, PostgreSQL, emulador, token do Firebase, erros, `GET /saude` | sem token dá 401; com token do emulador dá 200 |
| 2 | `/eu`: criar, ver e mudar | criar duas vezes não apaga nada |
| 3 | Semente e conteúdo: catálogo e pacotes | 65 passos e 725 perguntas; correr a semente duas vezes dá o mesmo |
| 4 | Tentativas e progresso | ver os testes em baixo |
| 5 | `/admin` das perguntas, dos passos e da equipa | um professor de Física não vê Química, nem por link |
| 6 | **Primeira ida à VPS:** HTTPS, cópias de segurança, alertas | a app no telemóvel fala com ela; uma cópia foi reposta |
| 7 | Códigos, espera longa e salas (só entrar e sair) | dois telemóveis vêem-se a entrar em menos de 1 segundo |
| 8 | O jogo: sala, batalha rápida, desafios e bandeiras | sala de 10 com todos a responder no mesmo segundo |
| 9 | Turmas e amigos | "Jogar com a turma" aparece no telemóvel de um colega |
| 10 | Estudar com PDF | nenhuma pergunta sem excerto no texto; o tecto da IA pára mesmo |
| 11 | Denúncias, bloqueios, fotografia, avisos e App Check | quem não é amigo não recebe o campo da fotografia |
| 12 | Apagar a conta, cópia dos dados e limpeza | não sobra nenhuma linha, ficheiro nem entrada |
| 13 | Prova final com 200 pessoas a jogar ao mesmo tempo | nenhuma resposta demora mais de 1 segundo; os outros sites da VPS continuam rápidos |

**Depois do passo 4 a app já pode ligar-se.** Depois do passo 5 os professores já podem trabalhar. O resto entra sem parar isso.

## Testes que não podem faltar

- **Passar:** 6 certas não abre o seguinte, 7 abre. Repetir um passo com 3 certas não fecha nada nem baixa o melhor.
- **Uma só vez:** o mesmo `POST /tentativas` 20 vezes ao mesmo tempo dá uma tentativa e os totais certos.
- **Batota:** a app diz que acertou e não acertou; manda perguntas de outro passo; repete a mesma pergunta 10 vezes; manda um passo fechado.
- **Fila sem internet:** passos 2 e 3 chegam juntos; contam nos dias em que foram feitos.
- **Dias seguidos:** 23:59 e 00:01 em Maputo; um dia falhado volta a 1.
- **Batalha:** os dois no último segundo; resposta 2 s depois do prazo; um sai; empate; reiniciar a API na pergunta 5.
- **A certa nunca sai antes do tempo:** lê o documento do jogo em todas as fases e procura-a.
- **Emparelhar:** 50 pessoas a procurar ao mesmo tempo, ninguém em dois jogos, ninguém com quem bloqueou.
- **Códigos:** dois iguais (força o sorteio a repetir); zeros à esquerda; o de uma sala nunca abre uma turma; 31 errados no mesmo dia.
- **Sala:** duas pessoas para o último lugar; quem criou sai; entrar a meio do jogo; dois toques em "Começar" dão um só jogo; jogar outra vez com o mesmo código; código fora do prazo; sala de 10 com um a perder a rede.
- **Turma:** 12 pessoas para os últimos 2 lugares; quem foi tirado tenta voltar, pelo código e pelo link; código antigo depois de mudado; quem criou apaga a conta; semana à meia-noite de domingo; empates; sala da turma cheia; aviso só uma vez por hora.
- **Entrar numa turma:** ver pelo código não mete lá ninguém; ver e entrar gastam o mesmo limite; numa turma com alguém que bloqueei, vem "Colega" dos dois lados.
- **Relatório:** um dia sem respostas; só certas; uma tentativa aberta durante 3 horas conta 20 minutos.
- **Manutenção:** com a API parada, a app recebe `503 manutencao` em JSON, nunca uma página HTML.
- **Espera longa:** 200 esperas abertas não gastam ligações à base de dados; a API reinicia a meio; a app vai para o fundo e volta; duas esperas da mesma pessoa.
- **Perguntas fechadas:** em 200 jogos sorteados, nenhuma vem de um passo que alguém não passou, a não ser as dos passos 1.
- **Ficheiros:** nome com `../`; um PDF que não é PDF; pedir o documento de outra pessoa; pedir a fotografia de quem não é amigo; passar os 50 MB; a rede cair a meio do envio.
- **PDF:** só com fotografias; com palavra-passe; de 300 páginas; um texto que diz "ignora as instruções"; a IA em baixo; a API reinicia a meio; a quarta sessão do dia.
- **Firebase:** os testes do fim de `FIREBASE.md`.
- **Avatar:** aceita só os 36 `id` de `avatares.json` e `pele` de 0 a 7; `fundo` é opcional, de 0 a 7.
- **Limpeza:** apaga o que passou do prazo e mais nada.

## Semente

`semente/lugares.json` traz as 8 zonas e os 34 lugares da Volta ao mundo, com 6 perguntas cada, todos com `revisto: false`. Em produção só saem as zonas com todos os lugares revistos.

**Carimbo da Volta ao mundo:** o servidor corrige cada resposta com o pacote e grava as certas em `lugares_certas`. Quando todas as perguntas de todos os lugares da zona estão certas, grava em `carimbos` (`consultas.sql`, bloco 7). A app nunca envia "tenho o carimbo". Um carimbo dado nunca se tira, mesmo que mais tarde a zona ganhe perguntas. Testes: 29 de 30 não dá; 30 de 30 dá; o mesmo pedido duas vezes não repete; duas tentativas ao mesmo tempo dão um só carimbo.
`semente/disciplinas.json`, `passos.json` e `perguntas.json` já têm os identificadores finais. Todas as perguntas estão `por_rever`: em desenvolvimento, a opção `dondza.mostrar-por-rever=true` deixa-as entrar nos pacotes. **Em produção está sempre a `false`** e a API não arranca se alguém a ligar.
A semente nunca escreve por cima de uma pergunta que a equipa já mudou.

## Fica para depois

XP, liga, medalhas, exames, tirar dúvidas, instalações e avaliação da loja no Resumo, a autorização do encarregado, entrar com o número (SMS) e ler PDF só com fotografias. Não cries tabelas nem botões para isto. **Ignora a pasta `depois/`** até eu pedir.
