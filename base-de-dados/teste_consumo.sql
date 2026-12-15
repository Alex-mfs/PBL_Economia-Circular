-- Executar após criar a despensa. A conta de teste só existe até ao rollback.
begin;
insert into auth.users (id) values ('a12f9aaf-8071-48f1-a22c-f7a6e2ab7891');
update public.utilizador set auth_id = 'a12f9aaf-8071-48f1-a22c-f7a6e2ab7891'
where email = 'pessoa1@example.invalid' and auth_id is null;
select set_config('request.jwt.claim.sub','a12f9aaf-8071-48f1-a22c-f7a6e2ab7891',true);
set local role authenticated;
do $$
declare
  lote bigint;
  resultado jsonb;
begin
  if (select count(*) from public.habitacao) <> 2
     or exists (select from public.alimento_registado where id_habitacao = 2) then
    raise exception 'Falha no acesso por habitação';
  end if;
  select id_alimento into strict lote from public.alimento_registado
    where id_habitacao = 1 and quantidade = 0.75;
  resultado := public.registar_consumo(1,lote,0.25);
  if (resultado->>'restante')::numeric <> 0.50 then raise exception 'Saldo incorreto'; end if;
  begin
    perform public.registar_consumo(2,lote,0.10);
    raise exception 'Aceitou outra casa';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.registar_consumo(1,lote,0.51);
    raise exception 'Aceitou excesso' using errcode = '23514';
  exception when raise_exception then null;
  end;
  begin
    perform public.registar_consumo(1,lote,0.001);
    raise exception 'Aceitou três casas decimais';
  exception when invalid_parameter_value then null;
  end;
  perform public.registar_consumo(1,lote,0.50);
  if not exists (select from public.alimento_registado where id_alimento = lote
                 and estado = 'consumido' and quantidade = 0)
     or (select count(*) from public.movimento_alimento where id_alimento = lote) <> 3 then
    raise exception 'Estado ou histórico incorreto';
  end if;
end $$;
select 'Consumo e acessos OK' as resultado;
rollback;
