-- Executar numa base PostgreSQL vazia, a partir da raiz do repositório:
-- psql -X -v ON_ERROR_STOP=1 -d pbl_teste -f base-de-dados/teste_alertas.sql
BEGIN;
DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'anon') THEN
    CREATE ROLE anon;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'authenticated') THEN
    CREATE ROLE authenticated;
  END IF;
END $$;

CREATE TABLE public.produto (id_produto bigint PRIMARY KEY, nome text);
CREATE TABLE public.alimento_registado (
  id_alimento bigint PRIMARY KEY, id_produto bigint REFERENCES public.produto,
  id_habitacao bigint, estado text, quantidade numeric, data_validade date
);
\ir alimentos_a_expirar.sql

INSERT INTO public.produto VALUES (1, 'Leite');
INSERT INTO public.alimento_registado VALUES
  (1, 1, 1, 'disponivel', 1, current_date - 1),
  (2, 1, 1, 'disponivel', 1, current_date),
  (4, 1, 1, 'disponivel', 1, current_date + 3),
  (3, 1, 1, 'disponivel', 1, current_date + 3),
  (5, 1, 1, 'disponivel', 1, current_date + 4),
  (6, 1, 2, 'disponivel', 1, current_date),
  (7, 1, 1, 'consumido', 1, current_date),
  (8, 1, 1, 'descartado', 1, current_date),
  (9, 1, 1, 'disponivel', 0, current_date);

DO $$
BEGIN
  IF ARRAY(SELECT id_alimento FROM public.alimentos_a_expirar(1, 3))
      <> ARRAY[2, 3, 4]::bigint[] THEN
    RAISE EXCEPTION 'Esperados os lotes 2, 3 e 4 na casa 1';
  END IF;
  IF ARRAY(SELECT dias_restantes FROM public.alimentos_a_expirar(2, 0))
      <> ARRAY[0] THEN
    RAISE EXCEPTION 'Esperado um lote a expirar hoje na casa 2';
  END IF;
  IF EXISTS (SELECT FROM public.alimentos_a_expirar(99, 3)) THEN
    RAISE EXCEPTION 'A casa 99 devia estar vazia';
  END IF;
END $$;
ROLLBACK;
