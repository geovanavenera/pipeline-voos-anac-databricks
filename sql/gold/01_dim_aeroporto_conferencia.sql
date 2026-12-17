-- Resultado: 396 | 396 | 234 | 16
-- total = codigos_unicos: um aeroporto por linha, o join nao duplica voos
-- 234 fora do cadastro = 218 estrangeiros + 16 com codigo brasileiro
SELECT
  COUNT(*) AS total,
  COUNT(DISTINCT icao_aeroporto) AS codigos_unicos,
  count_if(NOT no_cadastro_anac) AS fora_do_cadastro,
  count_if(NOT no_cadastro_anac AND pais_aeroporto = 'Brasil') AS brasil_fora_do_cadastro
FROM voebem.gold.dim_aeroporto;
