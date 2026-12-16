# ShipSense 360 — Technical and Business Report

**Version:** 3.0 | **Evidence checkpoint:** 16 December 2026
**Project type:** Individual portfolio project; fictional retail supply chain business scenario
**Status:** Core technical validation completed within the recorded test scope; public release clearance pending.

## 1. Executive summary

ShipSense 360 transforms historical DataCo supply chain records into validated logistics and commercial analytics. The solution combines Python ETL, a PostgreSQL dimensional warehouse, SQL analytical marts, descriptive Python EDA and four Power BI report pages. It preserves separate order and order-item grains and reconciles calculations across analytical tools.

The verified snapshot contains 65,752 orders, 180,519 order items and 384,079 recorded units. Among 62,897 eligible orders, 36,048 exceeded scheduled shipping duration (57.3127%). Commercial analysis records 36.78 million in line sales and 3.97 million in item profit, in unverified source amount units. These observations support targeted investigation, not forecasts, confirmed root causes or estimated savings.

## 2. Background and design rationale

- **Supply chain performance.** ASCM's SCOR model distinguishes reliability from responsiveness [1]. This motivates monitoring delay frequency, severity and duration separately. ShipSense metrics are source-specific shipping indicators, not certified SCOR metrics or verified final-delivery performance.
- **Dimensional modelling.** Kimball's grain guidance recommends keeping different measurement grains separate [2]. The warehouse therefore separates fulfillment orders from commercial items and uses shared conformed dimensions. Microsoft Power BI guidance supports dimensional filtering and summarization [3]; the BI model avoids direct fact-to-fact relationships.
- **Data quality.** The UK Government Data Quality Framework distinguishes dimensions including completeness, uniqueness, validity, consistency and accuracy [4]. The project's validation checks cover required fields, unique business keys, format and cross-record consistency. They cannot establish external source accuracy or complete historical capture.
- **Reliable data processing.** PostgreSQL transactions support atomic updates and rollback [5]. ShipSense commits data and successful audit status together, retains failure audit information separately, and uses source checksums and unique constraints to prevent duplicate loading.
- **Decision support.** Consistent KPI definitions and independently reconciled filter contexts make the same historical measures interpretable across SQL, Python and DAX. Interactive dashboards complement rather than replace the detailed analytical evidence.

## 3. Technical implementation

```mermaid
flowchart TD
    A[DataCo CSV and source dictionary] --> B[Python ingestion and SHA-256]
    B --> C[Approved-column PostgreSQL staging]
    B --> D[Batch audit and replay controls]
    C --> E[Transformation and quality gates]
    R[Validated Parquet references] --> E
    E --> F[Seven dimensions and two fact tables]
    F --> G[Source-to-target reconciliation]
    G --> H[Committed warehouse]
    H --> I[Logistics and commercial marts]
    I --> J[SQL business queries]
    I --> K[Python descriptive EDA]
    I --> L[Power BI Import model and DAX]
    H --> L
    J --> M[Cross-tool KPI validation]
    K --> M
    L --> M
    M --> N[Business insights and four report pages]
```

| Layer | Verified implementation |
|---|---|
| Ingestion | 180,519 rows; 31 of 53 source fields approved for staging |
| Warehouse | Two facts, seven dimensions, 246,271 fact rows |
| Logistics mart | One order per row; eight views including base |
| Commercial mart | One item per row; ten views including base |
| SQL portfolio | 13 business questions, 16 result sets, 26 retained indexes |
| EDA | 34 figures, 28 documented insights |
| Power BI | Nine source-backed tables, 251,648 imported model rows, 15 relationships, 78 explicit measures, four pages |
| Security | Dedicated local read-only BI role, explicit projections, local credentials and ignored data caches |

The date dimension uses order date by default and an explicit alternative shipping-date role. Product filters naturally affect the item fact; product-aware order measures use distinct parent-order membership rather than counting items. Financial amounts are retained as recorded, including cancelled-order items and negative item profits. Unknown or conflicting fulfillment outcomes are excluded from eligible fulfillment measures; cancellations use all orders as the denominator.

## 4. Verified KPI baseline

| Measure | Value |
|---|---:|
| Orders | 65,752 |
| Order items | 180,519 |
| Quantity | 384,079 |
| Eligible orders | 62,897 |
| Late orders | 36,048 |
| Late fulfillment rate | 57.3127% |
| Cancelled orders | 2,855 |
| Cancellation rate | 4.3421% |
| Severe late orders (at least three calendar days) | 4,908 |
| Mean actual shipping duration (eligible) | 3.501518 days |
| Mean scheduled shipping duration (eligible) | 2.935625 days |
| Recorded line sales | 36,784,735.01 |
| Recorded discounts | 3,730,378.40 |
| Recorded net amount | 33,054,402.38 |
| Recorded item profit | 3,966,902.97 |
| Recorded profit-to-net ratio | 12.0011% |
| Negative-profit items | 33,784 (18.7149%) |

Financial figures are rounded for display and do not establish currency, recognized revenue or audited accounting profit.

## 5. Findings and recommended investigation priorities

| Observed finding | Recommended management investigation |
|---|---|
| First Class: 9,602 of 9,602 eligible orders late (100%) | Review source status labels, scheduled durations and service definitions before attributing delays to operations. |
| Standard Class: 14,995 late orders (41.60% of all late orders) | Examine high-volume fulfillment processes and delay contribution alongside its lower late rate. |
| Second Class: all 4,908 severe late orders | Examine the recorded three- and four-day delay patterns and scheduling processes. |
| Negative-profit items offset 49.4691% of positive recorded profit | Review product mix, discounts and recorded cost/profit semantics; do not treat the magnitude as recoverable losses. |
| Eight of 118 products account for 84.7233% of sales | Monitor concentration and investigate commercial exposure alongside product profitability. |
| September 2017 to January 2018: sales fell 71.0039% while orders rose 23.2153% | Investigate the transition to single-item and single-unit orders, source coverage and product mix. |
| Europe contributes the largest recorded sales and late-order volume among markets | Prioritize high-volume regional reviews while considering denominator sizes and avoiding geographic causal claims. |

These are qualitative priorities. No intervention was implemented or evaluated, no cost saving is claimed and no future outcome is predicted.

## 6. Validation and observed performance

| Evidence | Result |
|---|---|
| Original committed load (Phase 4) | 27/27 reconciliation checks; 194.46 s observed pipeline duration |
| Original checksum replay | Skipped; no new audit batches or facts; stable keys |
| Historical incremental simulation (Phase 4) | Three committed partitions; 140.27 s including verification; all replays skipped |
| Phase 8 required Python tests | 154/154 passed across multiple executions; optional incremental rerun deferred |
| Warehouse acceptance and post-test counts | PASS; 65,752 orders and 180,519 items; zero residual test databases |
| SQL–Python KPI reconciliation | 4,853/4,853 passed |
| SQL–DAX KPI reconciliation | 676/676 passed across 28 scenarios and 78 measures |
| Final report KPI cards | 24/24 passed (developer-reported) |
| Simulated UAT | 18/18 criteria supported by prior evidence; no independent external sign-off |

An isolated PostgreSQL fixture creates disposable databases from version-controlled schema scripts. Test-local database guards are adapted in memory; original SQL remains unchanged. Real database recovery tests validate synthetic committed transactions, rollback, interruption detection, session locks, replay and key stability; parts of the source and ETL execution are mocked. These do not constitute a new full historical end-to-end run.

A controlled SQL experiment reduced median execution time for one representative query from 265.530 ms to 215.477 ms (18.85%) with equivalent results. Power BI recorded a 24-second full refresh, maximum visual duration of 1,035 ms and maximum DAX duration of 107 ms in local measurements. No controlled BI before/after speedup, concurrent workload test or production SLA is claimed.

## 7. Limitations and release readiness

- Historical data is not a live operational feed. Order dates end in January 2018, with shipping dates through early February; 2018 is partial and coverage does not establish complete source capture.
- Shipment timestamps do not establish final customer receipt. The source currency, geography and accounting semantics have not been independently verified.
- Correlations and descriptive differences do not establish causation. IQR flags are investigation signals, not confirmed errors; all records are retained.
- A fresh full-source installation and rebuild was not repeated in Phase 8. The earlier historical incremental simulation was validated but its optional rerun was deferred. Dependency consistency passed; the requirements file is not a complete version lock.
- Reset Filters buttons remain hidden; direct bookmarks provide a documented workaround. Power BI Service and production deployment were not validated.
- Simulated business stakeholders are fictional. No independent stakeholder or professional industry approval is claimed.
- Statistical inference, modelling, forecasting, ML, FastAPI and Streamlit are outside V3.0 scope.
- Keep the development repository private pending historical individual-order exposure remediation, generated BI metadata review and publication safety verification. Current-file sanitization does not erase previous commits or copies.

## 8. Evidence and reproduction paths

Read the [main README](../README.md) for setup and the [business requirements](../docs/business_analysis/business_requirements.md) for acceptance traceability. Technical detail is maintained in the [warehouse architecture](../docs/architecture/warehouse_architecture.md), [ETL runbook](../docs/etl/etl_runbook.md), [SQL runbook](../docs/architecture/sql_analytics_runbook.md) and [Power BI guide](../powerbi/README.md).

Supporting evidence: [SQL business analysis](sql_analytics/business_sql_analysis.md), [SQL performance](sql_analytics/sql_performance_analysis.md), [EDA findings](eda/eda_findings.md), [EDA insight register](eda/insight_log.md), [SQL–DAX reconciliation](powerbi/sql_dax_reconciliation_report.md), [BI performance](powerbi/performance_analysis.md), [Phase 8 QA](testing/phase8_validation_report.md). Raw data, credentials and local execution artifacts are not intended for publication.

## 9. References and attribution

Background sources below were consulted for the final documentation review on 16 December 2026. They explain design principles, not independent certification of the project's results.

1. ASCM. [SCOR Digital Standard — Performance](https://scor.ascm.org/performance/introduction).
2. Kimball Group. [Grain — Dimensional Modeling Techniques](https://www.kimballgroup.com/data-warehouse-business-intelligence-resources/kimball-techniques/dimensional-modeling-techniques/grain/).
3. Microsoft Learn. [Understand star schema and the importance for Power BI](https://learn.microsoft.com/en-us/power-bi/guidance/star-schema).
4. UK Government. [The Government Data Quality Framework: guidance](https://www.gov.uk/government/publications/the-government-data-quality-framework/the-government-data-quality-framework-guidance).
5. PostgreSQL Global Development Group. [PostgreSQL 18 documentation: Transactions](https://www.postgresql.org/docs/18/tutorial-transactions.html).
6. Constante, F., Silva, F., & Pereira, A. (2019). *DataCo SMART SUPPLY CHAIN FOR BIG DATA ANALYSIS*. Mendeley Data, V5. [DOI: 10.17632/8gx2fvg2k6.5](https://doi.org/10.17632/8gx2fvg2k6.5). Primary dataset; comply with the provider's applicable terms and exclude raw data from Git.
7. Natural Earth. [Terms of Use](https://www.naturalearthdata.com/about/terms-of-use/). Public-domain geographic boundary data; project-specific map processing and attribution are documented in the Power BI assets.

ShipSense 360 is an individual learning and portfolio implementation. No affiliation with the dataset provider or referenced organizations is claimed.
