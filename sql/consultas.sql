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
