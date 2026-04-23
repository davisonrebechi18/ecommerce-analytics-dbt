-- ============================================
-- CAMADA GOLD: KPI - Crescimento de Vendas Mês a Mês
-- ============================================
-- Conceito: Análise de evolução temporal acumulada
-- Objetivo: Mostrar crescimento mensal de receita, volume e ticket médio

WITH vendas_mes AS (
    SELECT
        ano_venda,
        mes_venda,
        -- período legível ex: 2024-01
        TO_CHAR(
            TO_DATE(ano_venda::TEXT || '-' || LPAD(mes_venda::TEXT, 2, '0'), 'YYYY-MM'),
            'YYYY-MM'
        ) AS periodo,
        SUM(receita_total)            AS receita_mes,
        SUM(quantidade_total)         AS quantidade_mes,
        SUM(total_vendas)             AS num_vendas_mes,
        SUM(total_clientes_unicos)    AS clientes_unicos_mes,
        AVG(ticket_medio)             AS ticket_medio_mes
    FROM {{ ref('vendas_temporais') }}
    GROUP BY ano_venda, mes_venda
),

vendas_com_lag AS (
    SELECT
        *,
        -- receita do mês anterior
        LAG(receita_mes) OVER (ORDER BY ano_venda, mes_venda) AS receita_mes_anterior,
        -- receita acumulada
        SUM(receita_mes) OVER (ORDER BY ano_venda, mes_venda
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS receita_acumulada,
        -- quantidade acumulada
        SUM(quantidade_mes) OVER (ORDER BY ano_venda, mes_venda
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS quantidade_acumulada
    FROM vendas_mes
)

SELECT
    ano_venda,
    mes_venda,
    periodo,
    receita_mes,
    receita_mes_anterior,
    -- crescimento % mês a mês
    CASE
        WHEN receita_mes_anterior IS NULL OR receita_mes_anterior = 0 THEN NULL
        ELSE ROUND(
            ((receita_mes - receita_mes_anterior) / receita_mes_anterior) * 100,
            2
        )
    END AS crescimento_pct_mom,
    -- indicador de tendência
    CASE
        WHEN receita_mes_anterior IS NULL THEN '—'
        WHEN receita_mes > receita_mes_anterior THEN '↑ Crescimento'
        WHEN receita_mes < receita_mes_anterior THEN '↓ Queda'
        ELSE '→ Estável'
    END AS tendencia,
    receita_acumulada,
    quantidade_mes,
    quantidade_acumulada,
    num_vendas_mes,
    clientes_unicos_mes,
    ROUND(ticket_medio_mes::NUMERIC, 2) AS ticket_medio_mes
FROM vendas_com_lag
ORDER BY ano_venda, mes_venda
