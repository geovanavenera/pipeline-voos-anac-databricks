-- Quem sao os 16 aeroportos com codigo brasileiro fora do cadastro da ANAC?
-- Conta os voos que sairam ou chegaram em cada um (esperado: 16 linhas)
SELECT
  d.icao_aeroporto,
  COUNT(*) AS voos
FROM voebem.gold.dim_aeroporto d
JOIN voebem.silver.vra v
  ON d.icao_aeroporto IN (v.icao_origem, v.icao_destino)
WHERE d.pais_aeroporto = 'Brasil'
  AND NOT d.no_cadastro_anac
GROUP BY d.icao_aeroporto
ORDER BY voos DESC;
