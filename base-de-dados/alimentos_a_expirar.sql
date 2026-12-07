-- Alimentos que vencem entre hoje e o último dia indicado, inclusive.
-- Exemplo: select * from public.alimentos_a_expirar(1, 3);
create or replace function public.alimentos_a_expirar(
  p_habitacao bigint, p_dias integer
)
returns table (
  id_alimento bigint, nome text, data_validade date, dias_restantes integer
)
language sql stable security invoker
set search_path = ''
as $$
  select a.id_alimento::bigint, p.nome::text, a.data_validade,
         a.data_validade - current_date
  from public.alimento_registado a
  join public.produto p on p.id_produto = a.id_produto
  where a.id_habitacao = p_habitacao
    and a.estado = 'disponivel'
    and a.quantidade > 0
    and a.data_validade between current_date and current_date + p_dias
  order by a.data_validade, a.id_alimento;
$$;

revoke execute on function public.alimentos_a_expirar(bigint, integer) from public, anon;
grant execute on function public.alimentos_a_expirar(bigint, integer) to authenticated;
