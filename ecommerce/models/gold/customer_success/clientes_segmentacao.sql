-- ============================================
-- CAMADA GOLD: Data Mart Customer Success
-- ============================================
-- Pergunta de negócio: Quais são meus melhores clientes?

WITH receita_por_cliente AS (
    SELECT
        v.id_cliente,
        c.nome_cliente,
        c.estado,
        SUM(v.total_venda)              AS receita_total,
        COUNT(DISTINCT v.id_venda)      AS total_compras,
        AVG(v.total_venda)              AS ticket_medio,
        MIN(v.data_venda_date)          AS primeira_compra,
        MAX(v.data_venda_date)          AS ultima_compra
    FROM {{ ref('silver_vendas') }} v
    LEFT JOIN {{ ref('silver_clientes') }} c
        ON v.id_cliente = c.id_cliente
    GROUP BY v.id_cliente, c.nome_cliente, c.estado
)

SELECT
    id_cliente                          AS cliente_id,
    nome_cliente,
    estado,
    receita_total,
    total_compras,
    ROUND(ticket_medio::NUMERIC, 2)     AS ticket_medio,
    primeira_compra,
    ultima_compra,
    -- segmentação de clientes baseada em thresholds configuráveis
    CASE
        WHEN receita_total >= {{ var('segmentacao_vip_threshold', 10000) }}      THEN 'VIP'
        WHEN receita_total >= {{ var('segmentacao_top_tier_threshold', 5000) }}  THEN 'TOP_TIER'
        ELSE                                                                          'REGULAR'
    END AS segmento_cliente,
    -- ranking por receita total gerada
    ROW_NUMBER() OVER (ORDER BY receita_total DESC) AS ranking_receita
FROM receita_por_cliente
ORDER BY receita_total DESC
