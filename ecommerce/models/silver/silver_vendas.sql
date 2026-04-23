SELECT
  id_venda,
  data_venda,
  id_cliente,
  id_produto,
  canal_venda,
  quantidade,
  preco_unitario::NUMERIC(10,2) AS preco_venda,
  -- coluna calculada
  quantidade * preco_unitario::NUMERIC(10,2) AS total_venda,
  -- categorização de preço
  CASE
    WHEN preco_unitario::NUMERIC(10,2) < 100   THEN 'Barato'
    WHEN preco_unitario::NUMERIC(10,2) <= 500  THEN 'Médio'
    ELSE                                             'Caro'
  END AS faixa_preco,
  -- dimensões temporais
  DATE(data_venda::timestamp) AS data_venda_date,
  extract(year from data_venda::timestamp) AS ano_venda,
  extract(month from data_venda::timestamp) AS mes_venda,
  extract(day from data_venda::timestamp) AS dia_venda,
  extract(hour from data_venda::timestamp) AS hora_venda,
  extract(dow from data_venda::timestamp) AS dia_semana
FROM {{ ref('bronze_vendas') }}