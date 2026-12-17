-- Resultado: 1014664 | 41 | 29140 | 819236 | 195428
SELECT
  COUNT(*) AS total_voos,
  (SELECT COUNT(*) FROM voebem.silver.vra) - COUNT(*) AS duplicatas_removidas,
  count_if(voo_cancelado) AS cancelados,
  count_if(escopo_voo = 'Domestico') AS domesticos,
  count_if(escopo_voo = 'Internacional') AS internacionais
FROM voebem.gold.fato_voos;
