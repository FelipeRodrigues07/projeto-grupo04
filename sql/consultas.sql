-- Consultas SQL do projeto (Grupo 4 - PRF)
-- Banco: dados/projeto.db (gerado pelo notebooks/02_etl_sql.ipynb)
-- Tabelas: acidentes (1 linha/acidente), municipios (1 linha/município), frota (1 linha/município)
-- Chave de junção entre as três: cod_ibge

-- Consulta 1: qualidade de dados (duplicidades, nulos e chaves órfãs)
SELECT
    (SELECT COUNT(*) - COUNT(DISTINCT id) FROM acidentes)                         AS ids_duplicados,
    (SELECT COUNT(*) FROM acidentes WHERE cod_ibge IS NULL)                       AS acidentes_sem_cod_ibge,
    (SELECT COUNT(*) FROM frota WHERE cod_ibge IS NULL)                           AS frota_sem_cod_ibge,
    (SELECT COUNT(*) FROM acidentes a
       LEFT JOIN municipios m ON a.cod_ibge = m.cod_ibge
      WHERE m.cod_ibge IS NULL)                                                   AS acidentes_orfaos;


-- Consulta 2: JOIN entre as 3 tabelas — ranking de mortes por habitante e por veículo
SELECT
    m.municipio_ibge,
    m.uf,
    COUNT(a.id)                                            AS acidentes,
    SUM(a.mortos)                                           AS mortos,
    m.populacao_2025,
    f.frota_total,
    ROUND(SUM(a.mortos) * 100000.0 / m.populacao_2025, 2)   AS mortos_100mil_hab,
    ROUND(SUM(a.mortos) * 1000.0 / f.frota_total, 3)        AS mortos_1000_veiculos
FROM acidentes a
JOIN municipios m ON a.cod_ibge = m.cod_ibge
JOIN frota f      ON a.cod_ibge = f.cod_ibge
GROUP BY m.cod_ibge
HAVING mortos > 0
ORDER BY mortos_1000_veiculos DESC
LIMIT 10;


-- Consulta 3: acidentes e mortos por UF, com taxa de letalidade
SELECT
    uf,
    COUNT(*)                                   AS acidentes,
    SUM(mortos)                                AS mortos,
    ROUND(SUM(mortos) * 100.0 / COUNT(*), 2)    AS letalidade_pct
FROM acidentes
GROUP BY uf
ORDER BY mortos DESC
LIMIT 10;


-- Consulta 4: condição meteorológica + fase do dia nos acidentes com morte
SELECT
    condicao_metereologica,
    fase_dia,
    COUNT(*)      AS acidentes_com_morte,
    SUM(mortos)   AS mortos
FROM acidentes
WHERE mortos > 0
GROUP BY condicao_metereologica, fase_dia
ORDER BY mortos DESC
LIMIT 10;


-- Consulta 5: CASE WHEN — letalidade por faixa de horário
SELECT
    CASE
        WHEN hora BETWEEN 0 AND 5  THEN '1. Madrugada (0h-5h)'
        WHEN hora BETWEEN 6 AND 11 THEN '2. Manhã (6h-11h)'
        WHEN hora BETWEEN 12 AND 17 THEN '3. Tarde (12h-17h)'
        ELSE '4. Noite (18h-23h)'
    END AS faixa_horaria,
    COUNT(*)                                   AS acidentes,
    SUM(mortos)                                AS mortos,
    ROUND(SUM(mortos) * 100.0 / COUNT(*), 2)    AS letalidade_pct
FROM acidentes
GROUP BY faixa_horaria
ORDER BY faixa_horaria;


-- Consulta 6: strftime — acidentes e mortos por mês (sazonalidade)
SELECT
    strftime('%Y-%m', data_inversa) AS ano_mes,
    COUNT(*)      AS acidentes,
    SUM(mortos)   AS mortos
FROM acidentes
GROUP BY ano_mes
ORDER BY ano_mes;


-- Consulta 7: CTE + subquery — municípios acima da letalidade média nacional
WITH letalidade_municipio AS (
    SELECT
        cod_ibge,
        COUNT(*)                            AS acidentes,
        SUM(mortos)                         AS mortos,
        SUM(mortos) * 100.0 / COUNT(*)      AS letalidade_pct
    FROM acidentes
    GROUP BY cod_ibge
    HAVING acidentes >= 30
)
SELECT
    m.municipio_ibge,
    m.uf,
    lm.acidentes,
    lm.mortos,
    ROUND(lm.letalidade_pct, 2) AS letalidade_pct
FROM letalidade_municipio lm
JOIN municipios m ON m.cod_ibge = lm.cod_ibge
WHERE lm.letalidade_pct > (SELECT SUM(mortos) * 100.0 / COUNT(*) FROM acidentes)
ORDER BY letalidade_pct DESC
LIMIT 10;


-- Consulta 8: função de janela — município mais letal de cada UF
WITH mortos_por_municipio AS (
    SELECT
        m.uf,
        m.municipio_ibge,
        SUM(a.mortos) AS mortos,
        RANK() OVER (PARTITION BY m.uf ORDER BY SUM(a.mortos) DESC) AS posicao_na_uf
    FROM acidentes a
    JOIN municipios m ON a.cod_ibge = m.cod_ibge
    GROUP BY m.cod_ibge
)
SELECT uf, municipio_ibge, mortos
FROM mortos_por_municipio
WHERE posicao_na_uf = 1
ORDER BY mortos DESC
LIMIT 10;


-- Consulta 9: VIEW final — resumo por município (acidentes x municipios x frota)
DROP VIEW IF EXISTS vw_resumo_municipio;

CREATE VIEW vw_resumo_municipio AS
SELECT
    m.cod_ibge,
    m.municipio_ibge,
    m.uf,
    m.populacao_2025,
    f.frota_total,
    COUNT(a.id)                                            AS acidentes,
    SUM(a.mortos)                                           AS mortos,
    ROUND(SUM(a.mortos) * 100000.0 / m.populacao_2025, 2)   AS mortos_100mil_hab,
    ROUND(SUM(a.mortos) * 1000.0 / f.frota_total, 3)        AS mortos_1000_veiculos
FROM acidentes a
JOIN municipios m ON a.cod_ibge = m.cod_ibge
JOIN frota f      ON a.cod_ibge = f.cod_ibge
GROUP BY m.cod_ibge;

-- Uso da view:
SELECT * FROM vw_resumo_municipio ORDER BY mortos DESC LIMIT 10;
