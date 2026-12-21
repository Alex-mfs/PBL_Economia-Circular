-- Inventário disponível da habitação 1. Substituir o ID para consultar outra casa.
-- Requer as tabelas produto e alimento_registado do modelo relacional.
SELECT a.id_alimento, p.nome, a.quantidade, a.unidade, a.data_validade,
       a.data_validade - CURRENT_DATE AS dias_restantes
FROM alimento_registado AS a
JOIN produto AS p ON p.id_produto = a.id_produto
WHERE a.id_habitacao = 1
  AND a.estado = 'disponivel'
  AND a.quantidade > 0
ORDER BY a.data_validade, a.id_alimento;
