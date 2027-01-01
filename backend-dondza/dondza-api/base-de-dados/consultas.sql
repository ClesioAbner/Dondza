-- As consultas onde é fácil errar. Já foram experimentadas em PostgreSQL 16, com pedidos ao mesmo tempo.
-- Os :nomes são parâmetros do JdbcClient. Cada bloco corre numa só transacção.

-- 1. CRIAR UMA SALA. A API sorteia o código com SecureRandom e escreve-o com zeros à esquerda.
--    0 linhas: o código já existia. Sorteia outro, até 5 vezes. (Antes, tira a pessoa da sala antiga: bloco 3.)
insert into salas (codigo, dono, lugares, conteudo, turma_id, expira_em)
values (:codigo, :uid, :lugares, :conteudo, :turma, now() + interval '24 hours')
on conflict (codigo) do nothing;
insert into sala_pessoas (uid, codigo) values (:uid, :codigo);

-- 2. ENTRAR NUMA SALA. O "for update" faz esperar: duas pessoas nunca ficam com o último lugar.
select * from salas where codigo = :codigo and expira_em > now() for update;      -- nada: 404 nao_existe
select count(*) from sala_pessoas where codigo = :codigo;                         -- = lugares: 409 sala_cheia
select exists (select 1 from bloqueios b join sala_pessoas s on s.codigo = :codigo
               where (b.uid = s.uid and b.bloqueado = :uid) or (b.uid = :uid and b.bloqueado = s.uid));   -- sim: 404
insert into sala_pessoas (uid, codigo) values (:uid, :codigo)
on conflict (uid) do update set codigo = excluded.codigo, entrou_em = clock_timestamp()
where sala_pessoas.codigo <> excluded.codigo;                                     -- já lá estava: não muda nada

-- 3. SAIR DE UMA SALA. Se era quem criou, passa para quem chegou a seguir. Sem ninguém, apaga-se.
select dono from salas where codigo = :codigo for update;
delete from sala_pessoas where uid = :uid and codigo = :codigo;
update salas set dono = (select uid from sala_pessoas where codigo = :codigo order by entrou_em limit 1)
where codigo = :codigo and dono = :uid and exists (select 1 from sala_pessoas where codigo = :codigo);
delete from salas where codigo = :codigo and not exists (select 1 from sala_pessoas where codigo = :codigo);

-- 4. ENTRAR NUMA TURMA. Máximo de 60. Quem foi tirado recebe 404, como se o código não existisse.
--    A contagem é uma consulta à parte, DEPOIS do "for update". Na mesma consulta, conta o que havia antes de esperar.
select id from turmas t where codigo = :codigo
  and not exists (select 1 from turma_tirados x where x.turma_id = t.id and x.uid = :uid) for update of t;
select count(*) from turma_pessoas where turma_id = :turma;                       -- = 60: 409 turma_cheia
insert into turma_pessoas (turma_id, uid) values (:turma, :uid) on conflict do nothing;

-- 5. A SEMANA DA TURMA. Quem empata fica com o mesmo lugar: 1, 2, 3, 3, 5.
--    Entre duas pessoas em que uma bloqueou a outra não vai uid, nome nem avatar: a app escreve "Colega".
select case when x.tapado then null else p.uid end as uid, case when x.tapado then null else p.nome end as nome,
       case when x.tapado then null else p.avatar end as avatar, coalesce(sum(d.passos), 0)::int as passos,
       rank() over (order by coalesce(sum(d.passos), 0) desc)::int as lugar
from turma_pessoas t join pessoas p on p.uid = t.uid and p.estado = 'activa'
cross join lateral (select exists (select 1 from bloqueios b where (b.uid = :uid and b.bloqueado = p.uid)
                                   or (b.uid = p.uid and b.bloqueado = :uid)) as tapado) x
left join dias d on d.uid = p.uid and d.dia between :segunda and :hoje
where t.turma_id = :turma
group by p.uid, p.nome, p.avatar, x.tapado order by passos desc, x.tapado, p.nome_busca, p.uid;

-- 6. RECEBER UM PASSO. 0 linhas na primeira: já tinha chegado. Devolve o resultado guardado e não soma nada.
insert into tentativas (id, uid, modo, passo_id, versao, certas, total, passou, respostas, dia, comecada_em, terminada_em)
values (:id, :uid, 'passo', :passo, :versao, :certas, :total, :passou, :respostas::jsonb, :dia, :comecada, :terminada)
on conflict (id) do nothing;
insert into progresso (uid, passo_id) values (:uid, :passo) on conflict do nothing;
select passou_em is null and :passou as primeira_vez from progresso where uid = :uid and passo_id = :passo for update;
update progresso set tentativas = tentativas + 1, melhor = greatest(melhor, :certas),
       passou_em = coalesce(passou_em, case when :passou then now() end)
where uid = :uid and passo_id = :passo;
insert into dias (uid, dia, respondidas, certas, passos) values (:uid, :dia, :total, :certas, :primeira)
on conflict (uid, dia) do update set respondidas = dias.respondidas + excluded.respondidas,
       certas = dias.certas + excluded.certas, passos = dias.passos + excluded.passos;

-- 7. CARIMBO DA VOLTA AO MUNDO. Dá-se quando todas as perguntas de todos os lugares da zona estão certas.
insert into carimbos (uid, zona)
select :uid, :zona
where not exists (select 1 from lugares l where l.zona = :zona
                  and (select count(*) from lugares_certas c where c.uid = :uid and c.lugar_id = l.id)
                      < jsonb_array_length(l.dados -> 'perguntas'))
on conflict do nothing;                                                           -- 1 linha: carimbo novo

-- 8. QUANDO MAIS MARRAS: respostas por hora do dia, na hora de Maputo, nos últimos 30 dias.
--    A app só mostra o gráfico quando a segunda consulta der 7 ou mais.
select extract(hour from terminada_em at time zone 'Africa/Maputo')::int as hora, sum(total)::int as respostas
from tentativas where uid = :uid and dia > cast(:hoje as date) - 30 group by 1 order by 1;
select coalesce(cast(:hoje as date) - min(dia) + 1, 0) as dias from tentativas where uid = :uid;

-- 9. RELATÓRIO DO DIA: por disciplina; os minutos do dia; e o passo onde falhou mais (nada: não falhou).
--    Uma tentativa conta no máximo 20 minutos: a pessoa pode ter deixado o telemóvel aberto.
select a.disciplina, count(*)::int as total, count(*) filter (where (r.v ->> 'certa')::boolean)::int as certas
from tentativas t cross join lateral jsonb_array_elements(t.respostas) r(v)
join perguntas q on q.id = r.v ->> 'pergunta' join passos a on a.id = q.passo_id
where t.uid = :uid and t.dia = :hoje group by a.disciplina order by total desc, a.disciplina;
select coalesce(ceil(sum(least(extract(epoch from terminada_em - comecada_em), 1200)) / 60), 0)::int as minutos
from tentativas where uid = :uid and dia = :hoje;
select q.passo_id, count(*)::int as falhadas
from tentativas t cross join lateral jsonb_array_elements(t.respostas) r(v) join perguntas q on q.id = r.v ->> 'pergunta'
where t.uid = :uid and t.dia = :hoje and not (r.v ->> 'certa')::boolean
group by q.passo_id order by falhadas desc, q.passo_id limit 1;

-- 10. ENTRE VOCÊS: batalhas e desafios acabados entre dois amigos, nos 90 dias que se guardam.
select count(*)::int as batalhas, count(*) filter (where eu.certas > ele.certas)::int as minhas,
       count(*) filter (where ele.certas > eu.certas)::int as dele
from jogos j join jogo_pessoas eu on eu.jogo_id = j.id and eu.uid = :uid
join jogo_pessoas ele on ele.jogo_id = j.id and ele.uid = :amigo
where j.estado = 'terminado' and j.tipo in ('batalha','desafio');
select eu.certas as minhas, ele.certas as dele, j.terminado_em
from jogos j join jogo_pessoas eu on eu.jogo_id = j.id and eu.uid = :uid
join jogo_pessoas ele on ele.jogo_id = j.id and ele.uid = :amigo
where j.estado = 'terminado' and j.tipo in ('batalha','desafio') order by j.terminado_em desc limit 1;

-- 11. LIMPEZA, uma vez por hora.
delete from salas where expira_em < now() and estado = 'aberta';
delete from convites where expira_em < now();
delete from equipa_convites where expira_em < now();
update desafios set estado = 'expirado' where estado in ('pendente','aceite') and expira_em < now();
delete from jogos where terminado_em < now() - interval '90 days';
