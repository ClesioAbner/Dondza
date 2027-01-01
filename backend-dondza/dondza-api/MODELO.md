# Modelo de dados (PostgreSQL)

As tabelas estão em `base-de-dados/V1__inicio.sql`, prontas para o Flyway. As consultas difíceis estão em `base-de-dados/consultas.sql`. Imagem: `diagramas/modelo.png`.

**Já foi experimentado em PostgreSQL 16**, com a semente inteira e pedidos ao mesmo tempo: 30 pessoas a entrar numa sala de 10, 12 a entrar numa turma com 2 lugares, a mesma tentativa enviada 20 vezes, 5 pedidos do mesmo carimbo e apagar uma conta com jogos.

## Regras

1. **A base de dados é que garante o que não se pode repetir:** chaves primárias e `unique`, nunca só um `if` em Java.
2. **O `uid` do Firebase é o identificador da pessoa.** Não há outro.
3. Horas em `timestamptz`. Dias em `date`, na hora de Maputo (`Africa/Maputo`), calculados pela API.
4. **Para contar lugares:** primeiro `for update` na linha da sala ou da turma, depois a contagem **noutra** consulta.
5. Escritas ligadas vão na mesma transacção: tentativa, progresso e dia entram todos ou nenhum.
6. JSON só para o que se lê sempre inteiro (opções, quadro, perguntas de um jogo). O que se procura ou soma tem coluna.
7. Uma pergunta nunca se apaga, só se arquiva: há tentativas antigas que a citam.
8. Mudar uma tabela é uma migração nova. **Nunca edites a `V1` depois de lançar.**

## O que há

| Grupo | Tabelas |
|---|---|
| Conta | `pessoas`, `dispositivos`, `amizades`, `bloqueios`, `convites` |
| Conteúdo | `disciplinas`, `passos`, `perguntas`, `zonas`, `lugares` |
| Progresso | `tentativas`, `progresso`, `dias`, `lugares_certas`, `carimbos`, `bandeiras`, `perguntas_escondidas` |
| Turmas | `turmas`, `turma_pessoas`, `turma_tirados` |
| Jogo | `salas`, `sala_pessoas`, `jogos`, `jogo_pessoas`, `jogo_respostas`, `desafios` |
| Estudar | `documentos`, `sessoes`, `sessao_perguntas` |
| Equipa | `equipa`, `equipa_convites`, `denuncias`, `auditoria` |

## O que convém saber

- **`pessoas`:** o e-mail não se guarda aqui. Está no Firebase Authentication, e o Facebook pode não o dar.
- **`amizades`:** duas linhas por amizade, escritas na mesma transacção.
- **`passos.aberto`:** só com o quadro aprovado (a tabela recusa) e 10 perguntas aprovadas ou mais (confirma a API).
- **Pacote de um passo:** a API monta-o a partir de `passos` e das perguntas aprovadas, e guarda-o em memória por `versao`. Não tem tabela.
- **`perguntas.certa`** é um id (`a` a `d`), não uma posição: a app pode baralhar.
- **`dias.passos`:** só passos passados pela primeira vez. É daqui que sai a semana da turma.
- **`pessoas.lembrete`** guarda a hora e os dias para um telemóvel novo os receber. **Quem avisa é o telemóvel**, não a API.
- **Relatório do dia e "Quando mais marras"** saem de `tentativas` (blocos 8 e 9). Não têm tabela.
- **Dias seguidos:** contam-se em `dias`, com 10 respostas ou a meta da pessoa.
- **`sala_pessoas`:** a chave é a pessoa. Por isso ninguém está em duas salas.
- **`jogos.perguntas`** tem as certas. Nunca sai inteiro para a app.
- **`jogo_pessoas.uid`** fica nulo quando a conta é apagada: aparece "Conta apagada".
- **A fila** da batalha rápida vive em memória. Não tem tabela.

As bandeiras, os avatares e as frases de desafio continuam em ficheiros dentro da app e da API.

## O que se apaga sozinho

| O quê | Quando |
|---|---|
| Salas | 24 horas sem jogo |
| Convites | no fim do prazo |
| Jogos acabados | 90 dias; os resultados já estão somados |
| Turma vazia | logo que sai a última pessoa |
| Conta apagada | logo da base de dados e do disco; das cópias, em 30 dias |

A limpeza corre uma vez por hora (`consultas.sql`, bloco 11). A API recusa sempre o que passou do prazo, mesmo que ainda lá esteja.
