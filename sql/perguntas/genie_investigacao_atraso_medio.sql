-- Por que o Genie respondeu 50,1 min para MANAUS - GUARULHOS, se a P1b da 15,67?
-- Hipotese: ele fez a media so com os voos que atrasaram (atraso > 0).
-- Resultado (confirmou a hipotese):
--   GUARULHOS - MANAUS: media_todos 21,26 | media_so_atrasados 29,91
--   MANAUS - GUARULHOS: media_todos 15,67 | media_so_atrasados 50,06
SELECT
  rota_municipios,
  ROUND(AVG(atraso_partida_min), 2) AS media_todos,
  ROUND(AVG(CASE WHEN atraso_partida_min > 0 THEN atraso_partida_min END), 2) AS media_so_atrasados
FROM voebem.gold.obt_voos
WHERE escopo_voo = 'Domestico'
  AND rota_icao IN ('SBEG - SBGR', 'SBGR - SBEG')
GROUP BY 1;
