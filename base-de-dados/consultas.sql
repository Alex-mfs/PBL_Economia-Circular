-- Catálogo: primeiras 10 categorias por ordem alfabética.
select distinct nome
from public.categoria_produto
order by nome
limit 10;

-- Nomes para as primeiras 10 sugestões de produtos.
select distinct nome
from public.produto
order by nome
limit 10;

-- Unidades usadas no catálogo para o formulário de registo.
select distinct unidade_padrao
from public.produto
order by unidade_padrao
limit 20;

-- Nomes dos produtos sem espaços nas extremidades e em minúsculas para pesquisa.
select id_produto, lower(trim(nome)) as nome_pesquisa
from public.produto
order by nome_pesquisa, id_produto;

-- Dias até à validade na casa 1. Valores negativos indicam lotes fora de prazo.
select id_alimento, data_validade, data_validade - current_date as dias_restantes
from public.alimento_registado
where id_habitacao = 1 and estado = 'disponivel' and quantidade > 0
order by data_validade, id_alimento;

-- Quantidade em gramas para os lotes da casa 1 registados em kg.
select id_alimento, round(quantidade * 1000) as quantidade_g
from public.alimento_registado
where id_habitacao = 1 and unidade = 'kg' and estado = 'disponivel' and quantidade > 0
order by id_alimento;

-- Quantos lotes da casa 1 expiram entre hoje e daqui a três dias?
select count(*) as lotes_a_expirar
from public.alimento_registado
where id_habitacao = 1 and estado = 'disponivel' and quantidade > 0
  and data_validade between current_date and current_date + 3;

-- Total consumido na casa 1 em kg nos últimos sete dias, incluindo hoje.
select coalesce(sum(m.quantidade), 0) as consumo_kg
from public.movimento_alimento m
inner join public.alimento_registado a on a.id_alimento = m.id_alimento
where a.id_habitacao = 1 and a.unidade = 'kg' and m.tipo_movimento = 'consumo'
  and m.data_movimento >= current_date - 6 and m.data_movimento <= now();
