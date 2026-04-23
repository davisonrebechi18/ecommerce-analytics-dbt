SELECT
    id_produto,
    nome_concorrente,
    preco_concorrente,
    data_coleta,
    -- coluna calculada: data sem hora para facilitar joins e filtros por data
    DATE(data_coleta::timestamp) AS data_coleta_date
FROM {{ ref('bronze_preco_competidores') }}
