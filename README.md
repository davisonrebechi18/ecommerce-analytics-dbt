# 🛒 E-commerce Analytics — Camada Analítica com dbt + PostgreSQL

![dbt](https://img.shields.io/badge/dbt-1.11-FF694B?style=flat-square&logo=dbt&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Supabase-4169E1?style=flat-square&logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.13-3776AB?style=flat-square&logo=python&logoColor=white)
![Status](https://img.shields.io/badge/Status-Em%20desenvolvimento-yellow?style=flat-square)

---

## 📐 Arquitetura

[![Arquitetura Medalhão — E-commerce Analytics](assets/architecture.png)](https://excalidraw.com/#json=XPkzy_KBaTNQHNU1ek3dY,aGL-p65872auxgFQqX-zbw)

Este projeto implementa uma camada analítica completa para um e-commerce, estruturando dados brutos em informações prontas para análise e tomada de decisão.

A solução utiliza **dbt + PostgreSQL** e segue a **Arquitetura Medalhão** (Bronze → Silver → Gold) para organizar, transformar e disponibilizar os dados de forma escalável, auditável e orientada a negócio.

O pipeline transforma dados transacionais (vendas, clientes, produtos e preços de concorrentes) em KPIs e data marts voltados para áreas estratégicas como Sales, Customer Success e Pricing.

## 🎯 Objetivo

O objetivo principal é converter dados operacionais em insights acionáveis, garantindo:

- Confiabilidade dos dados através de camadas bem definidas (contrato, limpeza e consumo)
- Padronização das transformações usando dbt
- Facilidade de análise com modelos prontos para consumo
- Escalabilidade para evolução do pipeline
- Flexibilidade de negócio com regras parametrizáveis (ex: segmentação de clientes)

Na prática, o projeto responde perguntas como:

- Como está a evolução de receita ao longo do tempo?
- Quais clientes geram mais valor (segmentação)?
- Nosso preço está competitivo em relação ao mercado?
- Qual o crescimento mês a mês (MoM)?

## O que esse projeto entrega
- Pipeline analítico estruturado em camadas (Bronze, Silver, Gold)
- Modelos organizados por domínio de negócio
- Data marts prontos para dashboards e análises
- Métricas consolidadas como:

Receita
- Ticket médio
- Crescimento mensal
- Segmentação de clientes
- Competitividade de preços

---

## 🛠️ Stack Tecnológica

| Tecnologia | Uso |
|---|---|
| **dbt Core 1.11** | Transformação e modelagem dos dados |
| **PostgreSQL (Supabase)** | Banco de dados analítico |
| **Python 3.13** | Ambiente virtual e execução do dbt |
| **SQL** | Linguagem de transformação dos modelos |

---

## 🗄️ Fontes de Dados (Raw)

Quatro tabelas no schema `public` do PostgreSQL:

| Tabela | Descrição | Registros |
|---|---|---|
| `vendas` | Transações de venda (id, data, cliente, produto, canal, qtd, preço) | ~3.020 |
| `clientes` | Cadastro de clientes (nome, estado, país, data_cadastro) | ~50 |
| `produtos` | Catálogo de produtos (nome, categoria, marca, preço_atual) | ~215 |
| `preco_competidores` | Preços coletados de concorrentes por produto | ~728 |

---

## 📁 Estrutura do Projeto

```
ecommerce/
├── dbt_project.yml
├── models/
│   ├── _sources.yml
│   ├── bronze/
│   │   ├── bronze_vendas.sql
│   │   ├── bronze_clientes.sql
│   │   ├── bronze_produtos.sql
│   │   └── bronze_preco_competidores.sql
│   ├── silver/
│   │   ├── silver_vendas.sql
│   │   ├── silver_clientes.sql
│   │   ├── silver_produtos.sql
│   │   └── silver_preco_competidores.sql
│   └── gold/
│       ├── sales/
│       │   ├── vendas_temporais.sql
│       │   └── vendas_crescimento_mensal.sql
│       ├── customer_success/
│       │   └── clientes_segmentacao.sql
│       └── pricing/
│           └── precos_competitividade.sql
```

---

## 🥉 Camada Bronze — Contrato do Dado

**Materialização:** `view` | **Schema:** `public_bronze`

> Cópia exata das tabelas raw. Sem transformações. Serve como contrato e ponto de auditoria.

| Modelo | Fonte |
|---|---|
| `bronze_vendas` | `raw.vendas` |
| `bronze_clientes` | `raw.clientes` |
| `bronze_produtos` | `raw.produtos` |
| `bronze_preco_competidores` | `raw.preco_competidores` |

---

## 🥈 Camada Silver — Dado Limpo e Enriquecido

**Materialização:** `table` | **Schema:** `public_silver`

> Mantém todas as colunas do bronze e adiciona colunas calculadas. Sem JOINs, sem filtros, sem perda de registros.

| Modelo | Colunas Calculadas |
|---|---|
| `silver_vendas` | `total_venda`, `faixa_preco`, `data_venda_date`, `ano_venda`, `mes_venda`, `dia_venda`, `hora_venda`, `dia_semana` |
| `silver_clientes` | pass-through |
| `silver_produtos` | `faixa_preco` (BASICO / MEDIO / PREMIUM) |
| `silver_preco_competidores` | `data_coleta_date` |

---

## 🥇 Camada Gold — KPIs e Data Marts

**Materialização:** `table`

### 📊 Data Mart: Sales (`public_gold_sales`)

| Modelo | Descrição |
|---|---|
| `vendas_temporais` | Receita, volume e ticket médio agrupados por dia/hora |
| `vendas_crescimento_mensal` | Crescimento MoM com receita acumulada, variação % e tendência (↑/↓) |

### 👥 Data Mart: Customer Success (`public_gold_cs`)

| Modelo | Descrição |
|---|---|
| `clientes_segmentacao` | Segmentação de clientes em **VIP** (≥ R$10k), **TOP_TIER** (≥ R$5k) e **REGULAR**, com ranking por receita |

### 💰 Data Mart: Pricing (`public_gold_pricing`)

| Modelo | Descrição |
|---|---|
| `precos_competitividade` | Comparação do nosso preço vs. concorrentes: classificação em `MAIS_CARO_QUE_TODOS`, `MAIS_BARATO_QUE_TODOS`, `ACIMA_DA_MEDIA`, `ABAIXO_DA_MEDIA`, `NA_MEDIA` |

---

## 📊 Lineage dos Modelos

```
raw.vendas ──────────────► bronze_vendas ──► silver_vendas ──┬──► vendas_temporais ──► vendas_crescimento_mensal
                                                              └──► clientes_segmentacao
                                                              └──► vendas_por_produto (CTE)

raw.clientes ────────────► bronze_clientes ──► silver_clientes ──► clientes_segmentacao

raw.produtos ────────────► bronze_produtos ──► silver_produtos ──► precos_competitividade

raw.preco_competidores ──► bronze_preco_competidores ──► silver_preco_competidores ──► precos_competitividade
```

---

## ⚙️ Como Executar

### 1. Pré-requisitos

- Python 3.10+
- Acesso a um banco PostgreSQL (testado com Supabase)

### 2. Configurar ambiente

```bash
# Criar ambiente virtual
python -m venv .venv
source .venv/bin/activate

# Instalar dbt com adapter PostgreSQL
pip install dbt-postgres
```

### 3. Configurar conexão

Crie ou edite `~/.dbt/profiles.yml`:

```yaml
ecommerce:
  outputs:
    dev:
      type: postgres
      host: SEU_HOST.pooler.supabase.com
      port: 5432
      dbname: postgres
      user: postgres.SEU_PROJECT_REF
      pass: SUA_SENHA
      schema: public
      threads: 1
      sslmode: require
  target: dev
```

### 4. Executar

```bash
cd ecommerce

# Validar conexão e configuração
dbt debug

# Rodar todos os modelos
dbt run

# Rodar apenas uma camada
dbt run --select bronze
dbt run --select silver
dbt run --select gold

# Rodar apenas um modelo específico
dbt run --select vendas_temporais

# Rodar modelo + todos os seus dependentes (downstream)
dbt run --select +vendas_crescimento_mensal
```

---

## 🔧 Variáveis de Negócio

Configuráveis em `dbt_project.yml` sem alterar código SQL:

| Variável | Padrão | Uso |
|---|---|---|
| `segmentacao_vip_threshold` | `10000` | Receita mínima para segmento VIP |
| `segmentacao_top_tier_threshold` | `5000` | Receita mínima para segmento TOP_TIER |

Para sobrescrever na execução:

```bash
dbt run --vars '{"segmentacao_vip_threshold": 15000}'
```

---

## 📈 Resultados

Pipeline com **12 modelos** executado com sucesso:

```
PASS=12  WARN=0  ERROR=0  SKIP=0  TOTAL=12
```

| Camada | Modelos | Registros Processados |
|---|---|---|
| Bronze | 4 views | — |
| Silver | 4 tables | 3.020 + 50 + 215 + 728 |
| Gold | 4 tables | 50 + 215 + 507 + 2 |

---

## 🧠 Conceitos Aplicados

- ✅ **Arquitetura Medalhão** (Bronze / Silver / Gold)
- ✅ **dbt materializations** (view e table)
- ✅ **Lineage e dependências** com `ref()` e `source()`
- ✅ **Window Functions** (`ROW_NUMBER`, `LAG`, `SUM OVER`)
- ✅ **CTEs** para modularidade e legibilidade
- ✅ **Variáveis de negócio** configuráveis (`{{ var() }}`)
- ✅ **Tipagem explícita** com `::NUMERIC(10,2)` para valores monetários
- ✅ **CASE WHEN** para segmentações e classificações
- ✅ **LEFT JOIN** garantindo integridade dos dados

---

## 👤 Autor

**Davison Rebechi**  
[LinkedIn](https://linkedin.com/in/davisonrebechi/) • [GitHub](https://github.com/davisonrebechi18)

---

*Projeto desenvolvido como parte da Jornada de Dados 🚀*
