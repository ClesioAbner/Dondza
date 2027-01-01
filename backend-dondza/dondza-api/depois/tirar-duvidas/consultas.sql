-- 1. AS DÚVIDAS DA TURMA. Primeiro as que ainda ninguém respondeu, depois as mais recentes. As percebidas ficam no fim.
--    Só para quem está na turma, e sem as de quem bloqueou ou foi bloqueado.
select d.id, d.texto, d.pergunta, d.disciplina, p.nome, p.avatar, d.percebida_em is not null as percebida,
       (select count(*) from duvida_respostas r where r.duvida_id = d.id and r.estado = 'visivel')::int as respostas
from duvidas d join pessoas p on p.uid = d.uid and p.estado = 'activa'
where d.turma_id = :turma
  and exists (select 1 from turma_pessoas t where t.turma_id = d.turma_id and t.uid = :uid)
  and not exists (select 1 from bloqueios b where (b.uid = :uid and b.bloqueado = d.uid) or (b.uid = d.uid and b.bloqueado = :uid))
order by percebida, (select count(*) from duvida_respostas r where r.duvida_id = d.id and r.estado = 'visivel') > 0,
         d.perguntada_em desc limit 30;

-- 2. GASTAR UMA DÚVIDA DO DIA. 0 linhas: já gastou as de hoje, 429 devagar.
insert into dias (uid, dia, duvidas) values (:uid, :dia, 1)
on conflict (uid, dia) do update set duvidas = dias.duvidas + 1 where dias.duvidas < :maximo;
