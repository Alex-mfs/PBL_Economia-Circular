-- Executar depois de despensa.sql (#11). As quantidades são para a receita inteira.
begin;

create table public.receita (
  id_receita bigint generated always as identity primary key,
  id_autor bigint not null references public.utilizador,
  titulo text not null check (trim(titulo) <> ''),
  descricao text,
  preparacao text not null check (trim(preparacao) <> ''),
  tempo_minutos integer not null check (tempo_minutos > 0),
  doses integer not null check (doses > 0),
  publicada boolean not null default false,
  criada_em timestamptz not null default now()
);

create table public.ingrediente_receita (
  id_receita bigint references public.receita on delete cascade,
  id_produto bigint references public.produto,
  quantidade numeric(10,2) not null check (quantidade between 0.01 and 99999999.99),
  unidade text not null check (trim(unidade) <> ''),
  primary key (id_receita, id_produto)
);

alter table public.receita enable row level security;
alter table public.ingrediente_receita enable row level security;
grant select on public.receita, public.ingrediente_receita to authenticated;
create policy receitas_visiveis on public.receita for select to authenticated
  using (publicada or id_autor in (select id_utilizador from public.utilizador));
create policy ingredientes_visiveis on public.ingrediente_receita for select to authenticated
  using (id_receita in (select id_receita from public.receita));

-- Somar primeiro os lotes do mesmo produto e unidade para não contar ingredientes em duplicado.
create function public.sugerir_receitas(p_habitacao bigint, p_dias integer)
returns table (id_receita bigint, titulo text, primeira_validade date,
               ingredientes_disponiveis bigint, total_ingredientes bigint)
language sql stable security invoker set search_path = '' as $$
  with stock as (
    select a.id_produto, a.unidade, sum(a.quantidade) as quantidade,
           min(a.data_validade) as validade
    from public.alimento_registado a
    where a.id_habitacao = p_habitacao and a.estado = 'disponivel'
      and a.quantidade > 0 and a.data_validade >= current_date
    group by a.id_produto, a.unidade
  )
  select r.id_receita, r.titulo, min(s.validade),
         count(*) filter (where s.quantidade >= i.quantidade), count(*)
  from public.receita r
  join public.ingrediente_receita i on i.id_receita = r.id_receita
  left join stock s on s.id_produto = i.id_produto and s.unidade = i.unidade
  where r.publicada
  group by r.id_receita, r.titulo
  having min(s.validade) - current_date <= p_dias
  order by min(s.validade), count(*) filter (where s.quantidade >= i.quantidade) desc, r.id_receita;
$$;

revoke execute on function public.sugerir_receitas(bigint,integer) from public, anon;
grant execute on function public.sugerir_receitas(bigint,integer) to authenticated;

-- Exemplos para as 20 contas fictícias e os produtos de despensa.sql.
create temporary table exemplos on commit drop as
select * from (values
  (1,'Arroz de lentilhas',1,8,30,'Cozer as lentilhas e juntar ao arroz cozido.'),
  (2,'Papas de aveia com nozes',2,16,10,'Cozer a aveia em água e polvilhar com nozes picadas.'),
  (3,'Salada de milho e feijão',3,7,15,'Escorrer o milho e o feijão cozidos e misturar.'),
  (4,'Trigo com ervilhas',4,9,40,'Cozer o trigo e juntar as ervilhas nos últimos minutos.'),
  (5,'Sopa de cevada e grão',5,6,40,'Cozer a cevada em caldo e acrescentar o grão cozido.'),
  (6,'Pasta de grão e caju',6,19,10,'Triturar o grão cozido com os cajus e um pouco de água.'),
  (7,'Arroz de feijão',1,7,25,'Juntar o feijão cozido ao arroz a meio da cozedura.'),
  (8,'Penne com lentilhas',13,8,30,'Cozer a massa e envolver nas lentilhas estufadas.'),
  (9,'Fusilli com ervilhas',12,9,15,'Juntar as ervilhas à massa nos últimos minutos e escorrer.'),
  (10,'Salada de favas e milho',10,3,20,'Cozer as favas, deixar arrefecer e juntar milho cozido.'),
  (11,'Esparguete com pinhões',11,20,15,'Tostar os pinhões e juntar ao esparguete cozido.'),
  (12,'Fusilli com nozes',12,16,15,'Envolver a massa cozida nas nozes trituradas.'),
  (13,'Penne com favas',13,10,25,'Cozer as favas e misturar com a massa escorrida.'),
  (14,'Macarrão com feijão',14,7,20,'Cozer o macarrão no caldo do feijão e juntar o feijão cozido.'),
  (15,'Sopa de letras com ervilhas',15,9,15,'Cozer as ervilhas em caldo e acrescentar as letras.'),
  (16,'Aveia com amêndoas',2,17,10,'Cozer a aveia e juntar as amêndoas laminadas.'),
  (17,'Arroz de amêndoas',1,17,20,'Tostar as amêndoas e envolver no arroz cozido.'),
  (18,'Aveia com avelãs',2,18,10,'Cozer a aveia em água e terminar com avelãs picadas.'),
  (19,'Arroz com cajus',1,19,20,'Juntar os cajus tostados ao arroz cozido.'),
  (20,'Grão com pinhões',6,20,10,'Saltear o grão cozido e acrescentar os pinhões tostados.')
) as e(autor,titulo,principal,extra,minutos,preparacao);

insert into public.receita (id_autor,titulo,preparacao,tempo_minutos,doses,publicada)
select autor,titulo,preparacao,minutos,2,true from exemplos;

insert into public.ingrediente_receita (id_receita,id_produto,quantidade,unidade)
select r.id_receita, i.produto, i.quantidade, 'kg'
from exemplos e join public.receita r on r.id_autor = e.autor and r.titulo = e.titulo
cross join lateral (values (e.principal,0.16), (e.extra,0.05)) i(produto,quantidade);
commit;
