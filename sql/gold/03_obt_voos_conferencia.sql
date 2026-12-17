-- Resultado: 1014664 | 0 | 0
-- A OBT so acrescenta colunas: o total tem que ser igual ao da fato
SELECT
  COUNT(*) AS total_voos,
  count_if(nome_aeroporto_origem IS NULL) AS origem_sem_nome,
  count_if(nome_aeroporto_destino IS NULL) AS destino_sem_nome
FROM voebem.gold.obt_voos;
