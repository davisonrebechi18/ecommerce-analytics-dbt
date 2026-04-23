SELECT
    id_produto,
    nome_produto,
    categoria,
    marca,
    preco_atual,
    data_criacao,
    -- coluna calculada: segmentação de faixa de preço do produto
    CASE
        WHEN preco_atual > 1000 THEN 'PREMIUM'
        WHEN preco_atual > 500  THEN 'MEDIO'
        ELSE                         'BASICO'
    END AS faixa_preco
FROM {{ ref('bronze_produtos') }}
