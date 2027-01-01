-- Tirar dúvidas. Quando chegar a altura, passa a ser a migração seguinte do Flyway.
alter table dias add column duvidas int not null default 0;
alter table denuncias drop constraint denuncias_tipo_check;
alter table denuncias add constraint denuncias_tipo_check check (tipo in ('pergunta','pergunta_ia','pessoa','turma','duvida','resposta'));

-- ───────── Tirar dúvidas ─────────
create table duvidas (
  id uuid primary key,                                     -- feito no telemóvel
  uid text not null references pessoas on delete cascade,
  disciplina text references disciplinas,                  -- nulo: não se percebeu qual é
  texto text not null check (char_length(texto) between 3 and 1000),   -- o exercício, já corrigido pela pessoa
  preso text check (char_length(preso) <= 300),            -- "Onde ficaste preso?"
  tem_foto boolean not null default false,
  estado text not null default 'a_explicar' check (estado in ('a_explicar','explicada','sem_certeza','falhou')),
  explicacao jsonb,                                        -- passos: conta e porquê; resultado; confirmacao
  treino jsonb,                                            -- os 2 exercícios parecidos, com a certa
  turma_id uuid references turmas on delete set null,      -- nulo: só a pessoa a vê
  pergunta text check (char_length(pergunta) <= 300),      -- o que perguntou à turma
  perguntada_em timestamptz, percebida_em timestamptz, vista_em timestamptz not null default now(),
  criada_em timestamptz not null default now(),
  check (turma_id is null or perguntada_em is not null)
);
create index on duvidas (uid, criada_em desc);
create index on duvidas (turma_id, perguntada_em desc) where turma_id is not null;
create index on duvidas (estado) where estado = 'a_explicar';
create table duvida_respostas (
  id uuid primary key, duvida_id uuid not null references duvidas on delete cascade,
  uid text not null references pessoas on delete cascade,
  texto text check (char_length(texto) <= 1000), tem_foto boolean not null default false,
  estado text not null default 'a_ver' check (estado in ('a_ver','visivel','recusada')),
  ajudou boolean not null default false,                   -- "Percebi com esta"
  criada_em timestamptz not null default now(),
  unique (duvida_id, uid),                                 -- uma resposta por colega
  check (texto is not null or tem_foto)
);
