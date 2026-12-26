-- Executar depois de despensa.sql. O email e a identidade vêm do Supabase Auth.
begin;

create function public.primeiro_acesso(p_nome text, p_casa text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  conta uuid := auth.uid();
  email_conta text;
  perfil bigint;
  casa bigint;
begin
  select email into email_conta from auth.users
  where id = conta and email_confirmed_at is not null;
  if nullif(trim(email_conta), '') is null then
    raise exception 'É necessária uma conta com email confirmado' using errcode = '42501';
  end if;

  if nullif(trim(p_nome), '') is null or nullif(trim(p_casa), '') is null then
    raise exception 'Indica o nome e a habitação' using errcode = '22023';
  end if;

  insert into public.utilizador (auth_id, nome, email)
  values (conta, trim(p_nome), email_conta)
  on conflict (auth_id) do nothing;

  -- Serializa dois pedidos simultâneos da mesma conta antes de criar a casa.
  select id_utilizador into strict perfil from public.utilizador
  where auth_id = conta for update;

  select id_habitacao into casa from public.membro_habitacao
  where id_utilizador = perfil
  order by aderiu_em, id_habitacao limit 1;

  if casa is null then
    insert into public.habitacao (nome, criada_por)
    values (trim(p_casa), perfil) returning id_habitacao into casa;

    insert into public.membro_habitacao (id_habitacao, id_utilizador, papel)
    values (casa, perfil, 'proprietario');

    insert into public.local_armazenamento (id_habitacao, nome, tipo)
    values (casa, 'Despensa', 'despensa');
  end if;

  return jsonb_build_object('id_utilizador', perfil, 'id_habitacao', casa);
end $$;

revoke execute on function public.primeiro_acesso(text,text) from public, anon;
grant execute on function public.primeiro_acesso(text,text) to authenticated;
commit;
