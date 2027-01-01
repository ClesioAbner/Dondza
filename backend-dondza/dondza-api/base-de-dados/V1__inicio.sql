-- Dondza, PostgreSQL 16 ou mais recente. Primeira migração do Flyway.
-- Dias: na hora de Maputo, calculados pela API. Horas: timestamptz.

-- ───────── Conta ─────────
create table pessoas (
  uid              text primary key,                       -- o do Firebase Authentication
  nome             text not null check (char_length(nome) between 2 and 40),
  nome_busca       text not null,                          -- sem acentos e em minúsculas
  estado           text not null default 'activa' check (estado in ('activa','suspensa','a_apagar')),
  metodo           text not null check (metodo in ('google','facebook','apple','telefone')),
  avatar           jsonb,                                  -- { id, pele, fundo }; fundo é opcional; nulo: primeira letra
  foto_versao      int not null default 0,                 -- 0: sem fotografia
  classe           text, escola text, cidade text,
  meta_diaria      int not null default 10 check (meta_diaria between 1 and 200),
  lembrete         time,                                   -- nulo: desligado. Quem avisa é o telemóvel
  lembrete_dias    int[] not null default '{1,2,3,4,5,6}'  -- 1 é segunda-feira, 7 é domingo
                   check (lembrete_dias <@ '{1,2,3,4,5,6,7}'),
  avisos_desafios  boolean not null default true,
  avisos_turmas    boolean not null default true,
  avisos_resultados boolean not null default false,        -- quando acaba um desafio
  ia_autorizada_em timestamptz,                            -- nulo: nenhum documento vai à IA
  termos_versao    text not null,
  termos_aceites_em timestamptz not null,
  nivel_jogo       int not null default 1 check (nivel_jogo between 1 and 3),
  batalhas_ganhas  int not null default 0,
  versao_app       text,
  criada_em        timestamptz not null default now(),
  vista_em         timestamptz not null default now()
);
create index on pessoas (nome_busca text_pattern_ops);

create table dispositivos (
  id text primary key, uid text not null references pessoas on delete cascade,
  token text not null, plataforma text not null check (plataforma in ('android','ios')),
  modelo text, sistema text, visto_em timestamptz not null default now()
);
create index on dispositivos (uid);

create table amizades (                                    -- duas linhas por amizade
  uid text not null references pessoas on delete cascade,
  amigo text not null references pessoas on delete cascade,
  origem text not null check (origem in ('convite','sala')),
  desde timestamptz not null default now(),
  primary key (uid, amigo), check (uid <> amigo)
);
create index on amizades (amigo);

create table bloqueios (
  uid text not null references pessoas on delete cascade,
  bloqueado text not null references pessoas on delete cascade,
  desde timestamptz not null default now(),
  primary key (uid, bloqueado), check (uid <> bloqueado)
);
create index on bloqueios (bloqueado);

create table convites (
  codigo text primary key, de text not null references pessoas on delete cascade,
  criado_em timestamptz not null default now(), expira_em timestamptz not null
);
create index on convites (de);
create index on convites (expira_em);

-- ───────── Conteúdo ─────────
create table disciplinas (id text primary key, nome text not null, imagem text not null, ordem int not null unique);

create table passos (
  id text primary key,                                     -- ingles_1-5
  disciplina text not null references disciplinas,
  nivel int not null check (nivel between 1 and 3),
  passo int not null check (passo between 1 and 5),
  assunto text not null, dondo text, fala text,
  quadro jsonb not null default '{}',                      -- imagem ou linhas, descrição, experimenta, visual
  quadro_aprovado boolean not null default false,
  aberto boolean not null default false,
  versao int not null default 1,                           -- sobe quando muda o que a app recebe
  unique (disciplina, nivel, passo),
  check (not aberto or quadro_aprovado)
);

create table perguntas (
  id text primary key,                                     -- ingles-1-5-07
  passo_id text not null references passos,
  texto text not null, opcoes jsonb not null, certa text not null check (certa in ('a','b','c','d')),
  explicacao text, imagem text,
  dificuldade int not null check (dificuldade between 1 and 3),
  estado text not null default 'por_rever' check (estado in ('por_rever','aprovada','arquivada')),
  respondidas int not null default 0, acertos int not null default 0,
  revista_por text, revista_em timestamptz, alterada_por text, alterada_em timestamptz,
  versao int not null default 1,                           -- dois professores ao mesmo tempo: 409
  check (jsonb_array_length(opcoes) = 4), check (acertos <= respondidas)
);
create index on perguntas (passo_id, estado);

create table zonas (id text primary key, nome text not null, seccao text not null, ordem int not null);
create table lugares (
  id text primary key, zona text not null references zonas, ordem int not null,
  revisto boolean not null default false, dados jsonb not null     -- textos, imagens e as 6 perguntas
);
create index on lugares (zona);

-- ───────── Progresso ─────────
create table tentativas (
  id uuid primary key,                                     -- feito no telemóvel: enviar duas vezes não conta duas
  uid text not null references pessoas on delete cascade,
  modo text not null check (modo in ('passo','sozinho','treino','bandeiras','lugar')),
  passo_id text references passos, lugar_id text references lugares, versao int,
  certas int not null, total int not null check (total > 0 and certas between 0 and total),
  passou boolean not null default false,
  respostas jsonb not null,                                -- [{ pergunta, opcao, certa }]
  dia date not null, comecada_em timestamptz not null, terminada_em timestamptz not null,
  recebida_em timestamptz not null default now(),
  check (modo <> 'passo' or passo_id is not null), check (modo <> 'lugar' or lugar_id is not null)
);
create index on tentativas (uid, dia desc);

create table progresso (
  uid text not null references pessoas on delete cascade, passo_id text not null references passos,
  melhor int not null default 0, tentativas int not null default 0, passou_em timestamptz,
  primary key (uid, passo_id)
);

create table dias (                                        -- uma linha por pessoa e por dia
  uid text not null references pessoas on delete cascade, dia date not null,
  respondidas int not null default 0, certas int not null default 0,
  passos int not null default 0,                           -- passos passados pela primeira vez nesse dia
  dicas int not null default 0 check (dicas <= 3), sessoes_ia int not null default 0,
  primary key (uid, dia)
);

create table lugares_certas (
  uid text not null references pessoas on delete cascade,
  lugar_id text not null references lugares, pergunta text not null,
  primary key (uid, pergunta)
);
create table carimbos (
  uid text not null references pessoas on delete cascade, zona text not null references zonas,
  dado_em timestamptz not null default now(), primary key (uid, zona)
);
create table bandeiras (
  uid text not null references pessoas on delete cascade, codigo text not null,
  acertos int not null default 0, primary key (uid, codigo)
);
create table perguntas_escondidas (
  uid text not null references pessoas on delete cascade, pergunta text not null, primary key (uid, pergunta)
);

-- ───────── Turmas ─────────
create table turmas (
  id uuid primary key default gen_random_uuid(),
  nome text not null check (char_length(nome) between 2 and 30),
  codigo char(8) not null unique check (codigo ~ '^[0-9]{8}$'),
  dono text references pessoas on delete set null,         -- a API passa a turma antes de apagar a conta
  criada_em timestamptz not null default now(), avisada_em timestamptz
);
create index on turmas (dono);
create table turma_pessoas (
  turma_id uuid not null references turmas on delete cascade,
  uid text not null references pessoas on delete cascade,
  entrou_em timestamptz not null default now(), primary key (turma_id, uid)
);
create index on turma_pessoas (uid);
create table turma_tirados (                               -- quem foi tirado não volta a entrar
  turma_id uuid not null references turmas on delete cascade,
  uid text not null references pessoas on delete cascade, primary key (turma_id, uid)
);

-- ───────── Salas e jogos ─────────
create table salas (
  codigo char(6) primary key check (codigo ~ '^[0-9]{6}$'),
  dono text not null references pessoas on delete cascade,
  lugares int not null check (lugares in (2,4,6,8,10)),
  conteudo text not null default 'perguntas' check (conteudo in ('perguntas','bandeiras')),
  estado text not null default 'aberta' check (estado in ('aberta','a_jogar')),
  turma_id uuid references turmas on delete set null,      -- aparece aos colegas da turma
  jogo_id uuid, criada_em timestamptz not null default now(), expira_em timestamptz not null
);
create index on salas (expira_em);
create index on salas (turma_id) where turma_id is not null;
create table sala_pessoas (
  uid text primary key references pessoas on delete cascade,       -- uma sala por pessoa
  codigo char(6) not null references salas on delete cascade,
  entrou_em timestamptz not null default clock_timestamp()
);
create index on sala_pessoas (codigo, entrou_em);

create table jogos (
  id uuid primary key default gen_random_uuid(),
  tipo text not null check (tipo in ('batalha','desafio','sala')),
  conteudo text not null check (conteudo in ('perguntas','bandeiras')),
  estado text not null default 'a_jogar' check (estado in ('a_jogar','terminado','cancelado')),
  perguntas jsonb not null,                                -- as 10, com a certa. Nunca sai inteiro para a app
  numero int not null default 1 check (numero between 1 and 10),
  prazo timestamptz, criado_em timestamptz not null default now(), terminado_em timestamptz
);
create index on jogos (estado) where estado = 'a_jogar';
create table jogo_pessoas (
  jogo_id uuid not null references jogos on delete cascade, ordem int not null,
  uid text references pessoas on delete set null,          -- conta apagada: fica a linha sem dono
  certas int not null default 0, saiu boolean not null default false, acabou boolean not null default false,
  primary key (jogo_id, ordem), unique (jogo_id, uid)
);
create index on jogo_pessoas (uid);
create table jogo_respostas (
  jogo_id uuid not null references jogos on delete cascade, numero int not null check (numero between 1 and 10),
  ordem int not null, opcao text, certa boolean not null, recebida_em timestamptz not null default now(),
  primary key (jogo_id, numero, ordem),                    -- responder duas vezes é impossível
  foreign key (jogo_id, ordem) references jogo_pessoas on delete cascade
);
create table desafios (
  id uuid primary key default gen_random_uuid(),
  de text not null references pessoas on delete cascade, para text not null references pessoas on delete cascade,
  frase int not null, jogo_id uuid references jogos on delete set null,
  estado text not null default 'pendente' check (estado in ('pendente','aceite','recusado','expirado','terminado')),
  criado_em timestamptz not null default now(), expira_em timestamptz not null, check (de <> para)
);
create unique index um_desafio_de_cada_vez on desafios (de, para) where estado = 'pendente';
create index on desafios (para, estado);

-- ───────── Estudar com PDF ─────────
create table documentos (
  id uuid primary key default gen_random_uuid(), uid text not null references pessoas on delete cascade,
  nome text not null, tipo text not null check (tipo in ('pdf','docx')), tamanho int not null check (tamanho <= 10485760),
  paginas int, max_perguntas int,
  estado text not null default 'a_ler' check (estado in ('a_ler','pronto','ilegivel','falhou')), motivo text,
  ultima_percentagem int, criado_em timestamptz not null default now()
);
create index on documentos (uid, criado_em desc);
create table sessoes (
  id uuid primary key default gen_random_uuid(), documento_id uuid not null references documentos on delete cascade,
  quantas int not null check (quantas between 1 and 30),
  como text not null check (como in ('escolher','escrever','as_duas')),
  estado text not null default 'a_criar' check (estado in ('a_criar','pronta','falhou','terminada')),
  paginas_lidas int not null default 0, criadas int not null default 0, criada_em timestamptz not null default now()
);
create index on sessoes (documento_id);
create index on sessoes (estado) where estado = 'a_criar';
create table sessao_perguntas (
  sessao_id uuid not null references sessoes on delete cascade, numero int not null,
  dados jsonb not null,                                    -- tipo, pergunta, opcoes, certa, ideias, pagina, excerto, figura
  resposta text, certa boolean, contestada boolean not null default false,
  primary key (sessao_id, numero)
);

-- ───────── Equipa ─────────
create table equipa (
  uid text primary key, nome text not null, email text not null unique,
  papel text not null check (papel in ('administrador','professor')), disciplinas text[] not null default '{}',
  estado text not null default 'activo' check (estado in ('activo','parado')), visto_em timestamptz
);
create table equipa_convites (
  id uuid primary key default gen_random_uuid(), email text not null,
  papel text not null check (papel in ('administrador','professor')), disciplinas text[] not null default '{}',
  expira_em timestamptz not null
);
create table denuncias (
  id uuid primary key,                                     -- feito no telemóvel
  tipo text not null check (tipo in ('pergunta','pergunta_ia','pessoa','turma')),
  de text references pessoas on delete set null, alvo text not null, motivo text not null,
  copia text,                                              -- o texto nesse momento; nunca o documento da pessoa
  estado text not null default 'aberta' check (estado in ('aberta','resolvida','recusada')),
  criada_em timestamptz not null default now(), tratada_por text, tratada_em timestamptz
);
create index on denuncias (estado, criada_em);
create table auditoria (
  id bigint generated always as identity primary key, quem text not null, accao text not null,
  entidade text not null, entidade_id text not null, antes jsonb, depois jsonb, em timestamptz not null default now()
);
create index on auditoria (entidade, entidade_id);
