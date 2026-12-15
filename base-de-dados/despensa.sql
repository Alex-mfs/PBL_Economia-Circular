-- Supabase: executar uma vez numa base vazia, antes de alimentos_a_expirar.sql.
begin;

create table public.utilizador (
  id_utilizador bigint generated always as identity primary key,
  auth_id uuid unique references auth.users(id) on delete set null,
  nome text not null,
  email text not null unique,
  alertas_ativos boolean not null default true,
  antecedencia_alertas_dias integer not null default 3 check (antecedencia_alertas_dias >= 0),
  idioma_preferido text not null default 'pt',
  criado_em timestamptz not null default now()
);

create table public.habitacao (
  id_habitacao bigint generated always as identity primary key,
  nome text not null,
  morada text,
  descricao text,
  criada_por bigint not null references public.utilizador,
  criada_em timestamptz not null default now()
);

create table public.membro_habitacao (
  id_habitacao bigint references public.habitacao,
  id_utilizador bigint references public.utilizador,
  papel text not null check (papel in ('proprietario','membro')),
  aderiu_em timestamptz not null default now(),
  primary key (id_habitacao, id_utilizador)
);

create table public.local_armazenamento (
  id_local bigint generated always as identity primary key,
  id_habitacao bigint not null references public.habitacao,
  nome text not null,
  tipo text not null check (tipo in ('frigorifico','despensa','congelador','outro')),
  unique (id_habitacao, id_local)
);

create table public.categoria_produto (
  id_categoria bigint generated always as identity primary key,
  nome text not null unique
);

create table public.produto (
  id_produto bigint generated always as identity primary key,
  id_categoria bigint not null references public.categoria_produto,
  nome text not null,
  codigo_barras text unique,
  unidade_padrao text not null
);

create table public.alimento_registado (
  id_alimento bigint generated always as identity primary key,
  id_habitacao bigint not null references public.habitacao,
  id_local bigint,
  id_produto bigint not null references public.produto,
  id_registado_por bigint not null references public.utilizador,
  quantidade numeric(10,2) not null check (quantidade between 0 and 99999999.99),
  unidade text not null,
  data_validade date not null,
  estado text not null default 'disponivel' check (estado in ('disponivel','consumido','descartado')),
  registado_em timestamptz not null default now(),
  foreign key (id_habitacao, id_local) references public.local_armazenamento(id_habitacao, id_local)
);

create table public.movimento_alimento (
  id_movimento bigint generated always as identity primary key,
  id_utilizador bigint not null references public.utilizador,
  id_alimento bigint not null references public.alimento_registado,
  tipo_movimento text not null check (tipo_movimento in ('consumo','desperdicio','ajuste')),
  quantidade numeric(10,2) not null check (quantidade between 0.01 and 99999999.99),
  data_movimento timestamptz not null default now()
);

-- Cada conta vê o seu perfil, as suas participações e a despensa das respetivas casas.
alter table public.utilizador enable row level security;
alter table public.habitacao enable row level security;
alter table public.membro_habitacao enable row level security;
alter table public.local_armazenamento enable row level security;
alter table public.categoria_produto enable row level security;
alter table public.produto enable row level security;
alter table public.alimento_registado enable row level security;
alter table public.movimento_alimento enable row level security;

grant select on public.utilizador, public.habitacao, public.membro_habitacao,
  public.local_armazenamento, public.categoria_produto, public.produto,
  public.alimento_registado, public.movimento_alimento to authenticated;

create policy perfil on public.utilizador for select to authenticated
  using (auth_id = (select auth.uid()));
create policy participacoes on public.membro_habitacao for select to authenticated
  using (id_utilizador in (select id_utilizador from public.utilizador));
create policy casas on public.habitacao for select to authenticated
  using (id_habitacao in (select id_habitacao from public.membro_habitacao));
create policy locais on public.local_armazenamento for select to authenticated
  using (id_habitacao in (select id_habitacao from public.membro_habitacao));
create policy lotes on public.alimento_registado for select to authenticated
  using (id_habitacao in (select id_habitacao from public.membro_habitacao));
create policy historico on public.movimento_alimento for select to authenticated
  using (id_alimento in (select id_alimento from public.alimento_registado));
create policy categorias on public.categoria_produto for select to authenticated using (true);
create policy produtos on public.produto for select to authenticated using (true);

-- A identidade vem da sessão. A atualização e o movimento fazem parte da mesma transação.
create function public.registar_consumo(p_habitacao bigint, p_alimento bigint, p_quantidade numeric)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  utilizador_atual bigint;
  restante numeric;
  movimento public.movimento_alimento;
begin
  if p_quantidade is null or p_quantidade not between 0.01 and 99999999.99
     or p_quantidade <> round(p_quantidade, 2) then
    raise exception 'Quantidade inválida' using errcode = '22023';
  end if;

  select u.id_utilizador into utilizador_atual
  from public.utilizador u join public.membro_habitacao m using (id_utilizador)
  where u.auth_id = auth.uid() and m.id_habitacao = p_habitacao;
  if not found then
    raise exception 'Sem acesso à habitação' using errcode = '42501';
  end if;

  update public.alimento_registado
  set quantidade = quantidade - p_quantidade,
      estado = case when quantidade = p_quantidade then 'consumido' else 'disponivel' end
  where id_alimento = p_alimento and id_habitacao = p_habitacao
    and estado = 'disponivel' and quantidade >= p_quantidade
  returning quantidade into restante;
  if not found then
    raise exception 'Lote indisponível ou quantidade insuficiente';
  end if;

  insert into public.movimento_alimento (id_utilizador, id_alimento, tipo_movimento, quantidade)
  values (utilizador_atual, p_alimento, 'consumo', p_quantidade)
  returning * into movimento;
  return to_jsonb(movimento) || jsonb_build_object('restante', restante);
end $$;

revoke execute on function public.registar_consumo(bigint,bigint,numeric) from public, anon;
grant execute on function public.registar_consumo(bigint,bigint,numeric) to authenticated;

-- Dados fictícios sem contas de acesso. Cada casa tem dois membros e dois lotes.
insert into public.utilizador (nome, email)
select 'Pessoa ' || i, 'pessoa' || i || '@example.invalid' from generate_series(1,20) i;
insert into public.habitacao (nome, criada_por)
select 'Casa ' || i, i from generate_series(1,20) i;
insert into public.membro_habitacao (id_habitacao, id_utilizador, papel)
select i, i, 'proprietario' from generate_series(1,20) i
union all select i, i % 20 + 1, 'membro' from generate_series(1,20) i;
insert into public.local_armazenamento (id_habitacao, nome, tipo)
select i, 'Despensa', 'despensa' from generate_series(1,20) i;
insert into public.categoria_produto (nome) values ('Cereais'), ('Leguminosas'), ('Massas'), ('Frutos secos');
insert into public.produto (id_categoria, nome, unidade_padrao)
select categoria, nome, 'kg' from (values
  (1,'Arroz'),(1,'Aveia'),(1,'Milho'),(1,'Trigo'),(1,'Cevada'),
  (2,'Grão'),(2,'Feijão'),(2,'Lentilhas'),(2,'Ervilhas'),(2,'Favas'),
  (3,'Esparguete'),(3,'Fusilli'),(3,'Penne'),(3,'Macarrão'),(3,'Letras'),
  (4,'Nozes'),(4,'Amêndoas'),(4,'Avelãs'),(4,'Cajus'),(4,'Pinhões')
) as produtos(categoria,nome);
insert into public.alimento_registado
  (id_habitacao,id_local,id_produto,id_registado_por,quantidade,unidade,data_validade)
select i, i, i, i, 0.75, 'kg', current_date + 2 from generate_series(1,20) i
union all select i, i, i % 20 + 1, i, 1, 'kg', current_date + 30 from generate_series(1,20) i;
insert into public.movimento_alimento (id_utilizador,id_alimento,tipo_movimento,quantidade)
select id_registado_por,id_alimento,'consumo',0.25 from public.alimento_registado where quantidade = 0.75;
commit;
