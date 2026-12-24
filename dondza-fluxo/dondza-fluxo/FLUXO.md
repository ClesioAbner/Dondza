# Fluxo da DONDZA

## Mapa geral

```mermaid
flowchart LR
  Splash --> Capa --> Walk[Apresentação] --> Login --> Registo --> Inicio[Início]
  Capa --> Login
  Inicio --> Disciplinas --> Jogo --> Revisao[Fim e revisão]
  Inicio --> Caminho --> Pergunta --> Resultado
  Inicio --> Estudar --> Quiz[Quiz do documento]
  Inicio --> Jogar --> Batalhas
  Jogar --> Sala
  Inicio --> Progresso
  Inicio --> Perfil --> Definicoes --> Apagar[Apagar conta]
```

## Percursos principais

### 1 · Entrada e registo

- **Primeira abertura:** Arranque (`Splash`) → Capa (`Capa`) → Apresentação 1 (`Walk1`) → Apresentação 2 (`Walk2`) → Apresentação 3 (`Walk3`) → Entrar (`Login`)
- **Registo (ex.: por telefone):** Número (`Numero`) → Código SMS (`Codigo`) → Perfil (`CriarPerfil`) → Classe (`Classe`) → Objectivo (`Objectivo`) → Dados (`Dados`)

### 2 · Início e aprendizagem

- **Preparação:** A preparar (`APreparar`) → Plano (`Plano`) → Início (`Home`)
- **Percurso de nível:** Início (`Home`) → Caminho (`T1`) → Pergunta (`Pergunta`) → Resultado (`Resultado`) → Subiu de nível (`Subiu`)

### 3 · Disciplinas e Geografia

- **Qualquer disciplina:** Início (`Home`) → 12 disciplinas (`Outras`) → Disciplina (`D_his`) → Jogo (`Q_his`) → Fim e revisão (`Q_his`)
- **Geografia: escolhe um dos modos:** Menu Geografia (`D_geo`) · Que bandeira é? (`GeoBandeira`) · Toca na bandeira (`GeoEscolhe`) · Que país é? (`GeoMapa`) · Monumentos (`GeoCultura`) · Perguntas (`Q_geo`)

### 4 · Jogar, duelos e salas

- **Batalha 1 contra 1:** Jogar (`Jogar`) → Batalhas (`Batalhas`) → Procurar (`Procurar`) → Duelo (`Duelo`) → Vitória (`VitoriaB`)
- **Sala com amigos:** Criar sala (`CriarSala`) → Entrar por código (`Codigo_Sala`) → Sala (`Sala`) → Pódio (`Podio`)
- **Duelo de bandeiras:** Batalhas (`Batalhas`) → 4 jogadores (`Duelo4`) → Classificação (`Duelo4`)

### 5 · Estudar com documentos

- **Do documento ao quiz:** Estudar (`Estudar`) → Consentimento (`Consentimento`) → Enviar PDF/DOCX (`Enviar`) → Opções (`Opcoes`) → A gerar (`Gerar`) → Escolha múltipla (`QuizDoc`) → Pergunta aberta (`Aberta`) → Fim (`FimEstudo`)
- **Desvios:** Reportar (`Reportar`) · Reportado (`Reportado`) · Ficheiro inválido (`ErroFicheiro`) · PDF sem texto (`ErroScan`)

### 6 · Progresso, perfil e conta

- **Progresso e perfil:** 7 dias (`Prog7`) · 30 dias (`Prog30`) · Perfil (`Perfil`) · Editar (`EditarPerfil`) · Definições (`Definicoes`) · Relatório (`Relatorio`)
- **Apagar conta:** Definições (`Definicoes`) → Confirmar (`ApagarConta`) → Conta apagada (`ContaApagada`)

### 7 · Estados

- **Vazio, sem rede, sem permissão:** Início vazio (`HomeVazio`) · Sem documentos (`EstudarVazio`) · Jogar vazio (`JogarVazio`) · Sem progresso (`ProgVazio`) · Sem ligação (`SemLigacao`) · Sem permissão (`SemPermissao`)
- **A carregar (skeletons):** Início (`SkHome`) · Caminho (`SkCaminho`) · Perfil (`SkPerfil`)

## Ligações de cada ecrã

Extraídas dos `href` dos protótipos. Ligações para o próprio ecrã omitidas.

| Ecrã | Vai para |
|---|---|
| APreparar | Dados, Plano |
| Aberta | Estudar, Reportar |
| ApagarConta | Definicoes, ContaApagada |
| Batalhas | Jogar, Duelo4, Procurar |
| Capa | Walk1, Login |
| Classe | Login, Objectivo, CriarPerfil |
| ClasseEditar | Perfil, EditarPerfil |
| Codigo | Numero, CriarPerfil |
| Codigo_Sala | CriarSala, Sala |
| Consentimento | QuizDoc, Aberta, Home, Estudar, Jogar, Prog7, Perfil, E29_Privacidade, Enviar |
| ContaApagada | Capa |
| CriarPerfil | Login, Classe, Objectivo |
| CriarSala | Jogar, Sala, Codigo_Sala |
| D_art | Outras, Q_art |
| D_fis | Outras, Q_fis |
| D_geo | Outras, GeoBandeira, GeoEscolhe, GeoMapa, GeoCultura, Q_geo, Duelo4 |
| D_ger | Outras, Q_ger |
| D_his | Outras, Q_his |
| D_hmu | Outras, Q_hmu |
| D_inf | Outras, Q_inf |
| D_ing | Outras, Q_ing |
| D_jog | Outras, Q_jog |
| D_mat | Outras, Q_mat |
| D_por | Outras, Q_por |
| D_qui | Outras, Q_qui |
| Dados | Objectivo, APreparar |
| Definicoes | Perfil, E27_Conta, E29_Privacidade, Login, ApagarConta |
| Duelo | Batalhas |
| Duelo4 | Batalhas |
| EditarPerfil | Perfil, ClasseEditar |
| Enviar | QuizDoc, Aberta, Consentimento, Home, Estudar, Jogar, Prog7, Perfil, Opcoes |
| ErroFicheiro | Estudar, Enviar |
| ErroScan | Estudar, Enviar |
| Estudar | QuizDoc, Aberta, Consentimento, Home, Jogar, Prog7, Perfil |
| EstudarVazio | Consentimento, Home, Estudar, Jogar, Prog7, Perfil |
| FimEstudo | Estudar, QuizDoc |
| GeoBandeira | D_geo |
| GeoCultura | D_geo |
| GeoEscolhe | D_geo |
| GeoMapa | D_geo |
| Gerar | Opcoes, QuizDoc, Estudar |
| Home | Perfil, T1, D_mat, D_por, D_fis, Outras, CriarSala, Duelo4, Estudar, Jogar, Prog7 |
| HomeVazio | Perfil, T1, D_mat, D_por, D_fis, Outras, CriarSala, Duelo4, Home, Estudar, Jogar, Prog7 |
| Jogador | CriarSala, Podio, Sala |
| Jogar | Praticar, Batalhas, CriarSala, Q01_Duvidas, Home, Estudar, Prog7, Perfil |
| JogarOk | Praticar, Batalhas, CriarSala, Q01_Duvidas, Home, Estudar, Jogar, Prog7, Perfil |
| JogarVazio | Praticar, Batalhas, CriarSala, Q01_Duvidas, Home, Estudar, Jogar, Prog7, Perfil |
| Login | Capa, CriarPerfil, Numero |
| Notificacao | Home, Subiu, T1, SemPermissao |
| Numero | Login, Codigo |
| Objectivo | CriarPerfil, Dados |
| Opcoes | Estudar, Gerar |
| Outras | Home, D_mat, D_por, D_ing, D_fis, D_qui, D_inf, D_geo, D_his, D_hmu, D_ger, D_art, D_jog, Duelo4 |
| Perfil | Definicoes, EditarPerfil, E22_Medalhas, R01_Ranking, Relatorio, Home, Estudar, Jogar, Prog7 |
| Pergunta | T1 |
| Permissoes | Home, Subiu, Resultado, Notificacao, T1 |
| Plano | Dados, Home |
| Podio | Sala, Jogar |
| Praticar | Batalhas, CriarSala, Q01_Duvidas, Home, Estudar, Jogar, Prog7, Perfil, JogarOk |
| Procurar | Batalhas, Duelo |
| Prog30 | Prog7, Home, Estudar, Jogar, Perfil |
| Prog7 | Prog30, Home, Estudar, Jogar, Perfil |
| ProgVazio | T1, Home, Estudar, Jogar, Prog7, Perfil |
| Q_art | D_art |
| Q_fis | D_fis |
| Q_geo | D_geo |
| Q_ger | D_ger |
| Q_his | D_his |
| Q_hmu | D_hmu |
| Q_inf | D_inf |
| Q_ing | D_ing |
| Q_jog | D_jog |
| Q_mat | D_mat |
| Q_por | D_por |
| Q_qui | D_qui |
| QuizDoc | Estudar, Reportar |
| Relatorio | Perfil, Prog7 |
| Reportado | QuizDoc, Aberta |
| Reportar | QuizDoc, Reportado |
| Resultado | Home, Permissoes |
| Sala | CriarSala, Jogador, Podio |
| SemLigacao | Home, Outras |
| SemPermissao | Definicoes, T1 |
| SkCaminho | T1 |
| SkHome | Home, Estudar, Jogar, Prog7, Perfil |
| SkPerfil | Perfil, Home, Estudar, Jogar, Prog7 |
| Splash | Capa |
| Subiu | Home, T2 |
| T1 | Home, T2, T3, Pergunta |
| T2 | Home, T1, T3, Pergunta |
| T3 | Home, T1, T2, Pergunta |
| VitoriaB | Jogar, Procurar |
| Walk1 | Capa, Login, Walk2 |
| Walk2 | Walk1, Login, Walk3 |
| Walk3 | Walk2, Login |
| WebApagar | — |

## Referenciados mas não incluídos

Pertencem ao desenho anterior e têm de ser redesenhados ou confirmados: E22_Medalhas, E27_Conta, E29_Privacidade, Q01_Duvidas, R01_Ranking.

## Regras dos jogos (os HTML são estáticos)

- Cada ronda sorteia até 10 perguntas do banco e ordena-as por nível.
- Escolher opção → Verificar → mostra certa/errada → Continuar.
- Fim: pontuação, lista de erros com a resposta certa e «Jogar outra vez».
- Duelo de bandeiras: 4 jogadores, 8 rondas, classificação no fim. No protótipo os adversários são simulados.
- Geografia: bandeira → país, país → bandeira, silhueta → país, monumentos e culturas.
