-- P5b: em quais rotas o voo perde tempo no ar? (minimo de 2.000 voos)
-- Conferido: CAMPO GRANDE - GUARULHOS em 1o, com -4,17 min
SELECT
  rota_municipios,
  rota_icao,
  COUNT(*)                                                                   AS voos,
  ROUND(AVG(atraso_partida_min), 2)                                          AS atraso_saida_min,
  ROUND(AVG(atraso_chegada_min), 2)                                          AS atraso_chegada_min,
  ROUND(AVG(minutos_recuperados), 2)                                         AS recuperados_medio_min
FROM voebem.gold.obt_voos
WHERE minutos_recuperados IS NOT NULL
GROUP BY 1, 2
HAVING COUNT(*) >= 2000
ORDER BY recuperados_medio_min ASC
LIMIT 10
