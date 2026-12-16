# ShipSense 360

**Supply Chain Intelligence & Business Analytics Platform**

![Python](https://img.shields.io/badge/Python-3.13-3776AB?logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-4169E1?logo=postgresql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-DAX-F2C811?logo=powerbi&logoColor=black)
![Release](https://img.shields.io/badge/Version-3.0-16803C)

An end-to-end portfolio project that transforms historical supply chain data into reliable logistics, commercial and geographic insights. It integrates Python ETL, a PostgreSQL dimensional warehouse, SQL analytics, exploratory data analysis and interactive Power BI dashboards within a fictional global retail business scenario.

[Dashboard gallery](#dashboard-gallery) · [Architecture](#architecture) · [Business findings](#business-findings) · [Getting started](#getting-started) · [Documentation](#documentation)

## Project at a glance

| Data processed | Analytics delivered | Quality assurance |
| :--- | :--- | :--- |
| **65,752** unique orders | **18** SQL mart views | **154** required Python tests passed |
| **180,519** order items | **78** DAX measures | **4,853** SQL–Python checks passed |
| **384,079** recorded units | **4** Power BI pages | **676** SQL–DAX checks passed |

## Dashboard gallery

Four interactive Power BI pages support management decisions across fulfillment, commercial performance and geography. Click any screenshot to view it at full size.

| Executive Overview | Shipping Performance |
| :---: | :---: |
| [![Executive Overview dashboard](screenshots/powerbi/01_executive_overview.png)](screenshots/powerbi/01_executive_overview.png) | [![Shipping Performance dashboard](screenshots/powerbi/02_shipping_performance.png)](screenshots/powerbi/02_shipping_performance.png) |
| **Commercial Intelligence** | **Geographic Analysis** |
| [![Commercial Intelligence dashboard](screenshots/powerbi/03_commercial_intelligence.png)](screenshots/powerbi/03_commercial_intelligence.png) | [![Geographic Analysis dashboard](screenshots/powerbi/04_geographic_analysis.png)](screenshots/powerbi/04_geographic_analysis.png) |

The report includes synchronized slicers where applicable, navigation, hierarchies, market drill-through and a custom geographic map. See the [Power BI guide](powerbi/README.md) for the semantic model, setup and documented reset-bookmark workaround.

## Business objectives

- Monitor order volumes, late fulfillment, cancellations and shipping duration.
- Compare shipping modes, markets and regions to identify investigation priorities.
- Analyze recorded sales, discounts, profitability, product concentration and customer segments.
- Deliver consistent KPIs across SQL, Python and Power BI using validated data and documented definitions.

## Architecture

```mermaid
flowchart TD
    A[DataCo CSV and source dictionary] --> B[Python ETL and validation]
    B --> C[PostgreSQL staging]
    C --> D[Dimensional warehouse]
    D --> E[Logistics and commercial marts]
    E --> F[SQL business analytics]
    E --> G[Python EDA]
    E --> H[Power BI and DAX]
    D --> H
    F --> I[Reconciled KPIs and business insights]
    G --> I
    H --> I
```

| Layer | Implementation |
| --- | --- |
| Data engineering | Approved-column ingestion, SHA-256 checksums, batch auditing, transactional loading, duplicate prevention and recovery |
| Data warehouse | Two fact tables at distinct order and order-item grains, seven dimensions, constraints and surrogate keys |
| SQL analytics | Logistics and commercial marts, CTEs, window functions, KPI contracts and query performance analysis |
| Python analytics | Pandas, NumPy, Matplotlib, 34 analytical figures and 28 documented insights |
| Business intelligence | Nine imported tables, 15 relationships, 78 DAX measures and a read-only PostgreSQL reporting role |
| Business analysis | Requirements, stakeholder register, process diagrams, traceability, simulated UAT and evidence-based recommendations |

[Warehouse design and star schema](docs/architecture/warehouse_architecture.md) · [ETL architecture](docs/architecture/etl_architecture.md) · [Power BI architecture](docs/architecture/powerbi_architecture.md)

## Business findings

| Historical KPI | Verified value |
| --- | ---: |
| Recorded line sales | 36.78 million |
| Recorded item profit | 3.97 million |
| Late fulfillment rate | 57.31% |
| Cancellation rate | 4.34% |
| Average actual shipping duration | 3.50 days |

The late rate uses 62,897 eligible orders; cancellations use all 65,752 orders. Financial values are in source amount units, not an independently verified currency.

| Observation | Recommended investigation |
| --- | --- |
| First Class recorded a 100% late rate among 9,602 eligible orders. | Review service definitions, schedules and source status labels. |
| Standard Class accounted for 41.60% of all late orders. | Prioritize high-volume fulfillment processes alongside delay rates. |
| Eight of 118 products accounted for 84.72% of recorded sales. | Monitor sales concentration and product profitability. |
| 18.71% of order items had negative recorded profit. | Investigate product mix, discounts and recorded profitability semantics. |

These findings are descriptive, not causal or predictive. Explore the [SQL business analysis](reports/sql_analytics/business_sql_analysis.md), [EDA findings](reports/eda/eda_findings.md) and [technical and business report](reports/technical/shipsense360_technical_business_report.md).

## Testing and validation

| Validation | Recorded result |
| --- | ---: |
| Required Python tests | 154/154 PASS |
| SQL–Python KPI reconciliation | 4,853/4,853 PASS |
| SQL–DAX reconciliation | 676/676 PASS |
| Dashboard KPI cards | 24/24 PASS |
| Final Power BI smoke test | 5/5 PASS |
| Evidence-based simulated UAT | 18/18 supported |

The Python test total combines multiple recorded executions, including isolated PostgreSQL integration and recovery tests. Duplicate-load prevention and warehouse acceptance were verified. The optional historical incremental simulation passed in Phase 4; its Phase 8 rerun was deferred. Simulated UAT does not represent external stakeholder sign-off.

[Full QA evidence](reports/testing/phase8_validation_report.md) · [SQL–DAX reconciliation](reports/powerbi/sql_dax_reconciliation_report.md) · [SQL performance](reports/sql_analytics/sql_performance_analysis.md) · [BI performance](reports/powerbi/performance_analysis.md)

## Getting started

The verified local environment uses Python 3.13.13, PostgreSQL 18.4 and Power BI Desktop. The following instructions use Windows CMD.

```cmd
git clone https://github.com/PabodaFdo/shipsense-360-analytics.git
cd shipsense-360-analytics
python -m venv .venv
.venv\Scripts\activate
python -m pip install -r requirements.txt
python -m pip check
```

1. Download the [DataCo dataset](https://doi.org/10.17632/8gx2fvg2k6.5) and its variable-description CSV. Place them in `data/raw/` as described in the [data guide](data/README.md).
2. Run [data profiling](notebooks/data_profiling.ipynb) to regenerate the local validated Parquet references in `data/processed/`.
3. Configure a local PostgreSQL database named `shipsense360` and create a local `.env` from [.env.example](.env.example). Never commit real credentials.
4. Initialize the empty warehouse, validate it, run the ETL dry run and authorize the permanent load only after validation.
5. Deploy the SQL marts, reproduce [Python EDA](notebooks/eda.ipynb), and configure the Power BI reporting role before opening [ShipSense360.pbip](powerbi/ShipSense360.pbip) and refreshing the model.

<details>
<summary><strong>Warehouse initialization and ETL commands (fresh database only)</strong></summary>

Create the empty `shipsense360` database before applying the scripts below. Do not run initialization or empty-warehouse tests against an existing populated warehouse. Stop on any error.

```cmd
if not exist data\raw mkdir data\raw
if not exist data\processed mkdir data\processed
if not exist .env copy .env.example .env
```

Edit `.env` locally. After profiling and reference generation, execute the following with `psql` on PATH and your local administrative account:

```cmd
psql -h localhost -p 5432 -U postgres -d shipsense360 -v ON_ERROR_STOP=1 -f sql/schemas/01_create_schemas.sql
psql -h localhost -p 5432 -U postgres -d shipsense360 -v ON_ERROR_STOP=1 -f sql/staging/02_create_staging_tables.sql
psql -h localhost -p 5432 -U postgres -d shipsense360 -v ON_ERROR_STOP=1 -f sql/dimensions/03_create_dimensions.sql
psql -h localhost -p 5432 -U postgres -d shipsense360 -v ON_ERROR_STOP=1 -f sql/dimensions/04_insert_unknown_members.sql
psql -h localhost -p 5432 -U postgres -d shipsense360 -v ON_ERROR_STOP=1 -f sql/facts/05_create_fact_tables.sql
psql -h localhost -p 5432 -U postgres -d shipsense360 -v ON_ERROR_STOP=1 -f sql/facts/06_create_indexes.sql
psql -h localhost -p 5432 -U postgres -d shipsense360 -v ON_ERROR_STOP=1 -f sql/tests/07_validate_warehouse_structure.sql
python -m src.ingestion.extract
python -m src.etl.pipeline
```

The default pipeline execution is a dry run. Confirm `DRY_RUN_SUCCEEDED` and the expected rollback before continuing:

```cmd
python -m src.etl.pipeline --commit
python -m src.validation.committed_load
```

Follow the [ETL runbook](docs/etl/etl_runbook.md) for recovery and replay, the [SQL runbook](docs/architecture/sql_analytics_runbook.md) for mart deployment, and the [Power BI guide](powerbi/README.md) for local reporting credentials and refresh. Never reset a populated warehouse merely to reproduce a report.

</details>

<details>
<summary><strong>Run the default offline tests</strong></summary>

```cmd
set "SHIPSENSE_RUN_DB_TESTS=0"
set "SHIPSENSE_RUN_RECOVERY_TESTS=0"
set "SHIPSENSE_RUN_INCREMENTAL_TESTS=0"
python -m pytest -q -ra
```

Expected default coverage: 118 passed and 37 skipped. For integration and recovery tests, follow the [QA report](reports/testing/phase8_validation_report.md) and [ETL runbook](docs/etl/etl_runbook.md) for disposable local database prerequisites.

</details>

## Repository structure

```text
shipsense-360-analytics/
├── config/       ETL configuration and source contracts
├── data/         Dataset preparation guide
├── docs/         Architecture, requirements and dictionaries
├── notebooks/    Profiling, warehouse design and EDA
├── powerbi/      PBIP report, semantic model and DAX
├── reports/      Findings, reconciliation and testing evidence
├── screenshots/  Dashboard gallery
├── sql/          Warehouse, marts, queries and validation
├── src/          Python ingestion, ETL, warehouse and validation
└── tests/        Automated test suite
```

## Documentation

| Area | Key resources |
| --- | --- |
| Project summary | [Technical and business report](reports/technical/shipsense360_technical_business_report.md) |
| Business analysis | [Problem statement](docs/business_analysis/problem_statement.md) · [Business requirements and UAT](docs/business_analysis/business_requirements.md) |
| Engineering | [ETL runbook](docs/etl/etl_runbook.md) · [Warehouse architecture](docs/architecture/warehouse_architecture.md) |
| Analytics | [SQL runbook](docs/architecture/sql_analytics_runbook.md) · [EDA runbook](docs/architecture/eda_runbook.md) · [Insight log](reports/eda/insight_log.md) |
| Metric definitions | [Data dictionary](docs/data_dictionary/core_data_dictionary.csv) · [Business KPI dictionary](docs/data_dictionary/business_kpi_dictionary.md) · [DAX dictionary](docs/data_dictionary/dax_measure_dictionary.md) |
| BI and testing | [Power BI guide](powerbi/README.md) · [Phase 8 QA report](reports/testing/phase8_validation_report.md) |

## Dataset and attribution

Constante, F., Silva, F., & Pereira, A. (2019). *DataCo SMART SUPPLY CHAIN FOR BIG DATA ANALYSIS*, Mendeley Data, V5. [DOI: 10.17632/8gx2fvg2k6.5](https://doi.org/10.17632/8gx2fvg2k6.5).

The original source contains 180,519 records and 53 columns, with 31 approved for staging. Order dates span January 2015 to January 2018; the shipping calendar extends into February 2018. Geographic boundaries are provided by Natural Earth; see the [map attribution](powerbi/assets/NATURAL_EARTH_MAP_SOURCE.md). Research references are included in the technical report.

## Scope and responsible use

- This is an individual portfolio implementation, not a live production platform. Shipping/fulfillment indicators do not establish final customer delivery.
- Historical coverage is partial for 2018, and source currency and external accounting accuracy have not been independently verified.
- The required technical checks passed within the documented scope; a fresh full-source rebuild was not repeated in final QA. Power BI Service deployment was not tested.
- Raw datasets, credentials and local caches are excluded. Profiling and warehouse-design notebook outputs were cleared for portfolio privacy. This independent release excludes the original development Git history; it does not erase previously distributed copies.
- Statistical inference, machine learning, forecasting and predictive application deployment are outside V3.0 scope.

---

**ShipSense 360 · V3.0** — Data engineering, analytics, business intelligence and business analysis in one reproducible data-to-decision workflow.
