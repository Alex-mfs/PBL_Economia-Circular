-- Executar no SQL Editor depois de primeiro_acesso.sql.
begin;
insert into auth.users (id, email, email_confirmed_at) values
  ('3db05c61-a897-46dd-843f-040a1679333a', 'teste-inicial@example.invalid', now()),
  ('6304647b-b1b4-4cdc-b2e1-51f7721a073d', 'por-confirmar@example.invalid', null);

set local role authenticated;
do $$
declare
  primeira jsonb;
  casa bigint;
begin
  perform set_config('request.jwt.claim.sub','6304647b-b1b4-4cdc-b2e1-51f7721a073d',true);
  begin
    perform public.primeiro_acesso('Rita', 'Casa');
    raise exception 'Aceitou uma conta por confirmar';
  exception when insufficient_privilege then null;
  end;

  perform set_config('request.jwt.claim.sub','3db05c61-a897-46dd-843f-040a1679333a',true);
  begin
    perform public.primeiro_acesso('Rita', '  ');
    raise exception 'Aceitou uma casa sem nome';
  exception when invalid_parameter_value then null;
  end;

  primeira := public.primeiro_acesso(' Rita ', 'Casa da Rita');
  casa := (primeira->>'id_habitacao')::bigint;
  if primeira is distinct from public.primeiro_acesso('Rita', 'Outra casa')
     or (select count(*) from public.habitacao) <> 1
     or (select count(*) from public.local_armazenamento) <> 1 then
    raise exception 'Primeiro acesso duplicado';
  end if;
  if not exists (select from public.membro_habitacao
                 where id_habitacao = casa and papel = 'proprietario')
     or not exists (select from public.utilizador where nome = 'Rita'
                    and id_utilizador = (primeira->>'id_utilizador')::bigint)
     or exists (select from public.alimento_registado) then
    raise exception 'Perfil, permissões ou despensa incorretos';
  end if;
end $$;
select 'Primeiro acesso OK' as resultado;
rollback;
