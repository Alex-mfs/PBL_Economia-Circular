-- O teste cria uma sessão e lotes temporários em duas casas.
begin;
insert into auth.users (id) values ('53b56114-8a43-46ce-a59e-fcdfb195b610');
update public.utilizador set auth_id = '53b56114-8a43-46ce-a59e-fcdfb195b610'
where email = 'pessoa1@example.invalid' and auth_id is null;
select set_config('request.jwt.claim.sub','53b56114-8a43-46ce-a59e-fcdfb195b610',true);

update public.alimento_registado set data_validade = current_date - 1 where id_habitacao = 1;
insert into public.alimento_registado
  (id_habitacao,id_produto,id_registado_por,quantidade,unidade,data_validade,estado)
values (1,1,1,0.10,'kg',current_date,'disponivel'),
       (1,1,1,0.06,'kg',current_date + 5,'disponivel'),
       (1,8,1,1,'kg',current_date - 1,'disponivel'),
       (1,8,1,1,'kg',current_date,'consumido'),
       (1,8,1,1,'g',current_date,'disponivel'),
       (2,1,2,1,'kg',current_date,'disponivel');

update public.receita set publicada = false where titulo = 'Arroz de feijão';
set local role authenticated;
do $$
begin
  if not exists (
    select from public.sugerir_receitas(1,0)
    where titulo = 'Arroz de lentilhas' and primeira_validade = current_date
      and ingredientes_disponiveis = 1 and total_ingredientes = 2
  ) then raise exception 'Contagem de ingredientes incorreta'; end if;

  if exists (select from public.sugerir_receitas(1,0) where titulo = 'Arroz de feijão')
    then raise exception 'Receita em rascunho'; end if;
  if exists (select from public.sugerir_receitas(2,0))
    then raise exception 'Acesso a outra casa'; end if;
end $$;
select * from public.sugerir_receitas(1,0);
rollback;
