# Business Requirements — ShipSense 360 V3.0

## 1. Business requirements document (BRD)

**Context:** Fictional global retail supply chain company; historical DataCo snapshot.
**Objective:** Provide trusted descriptive and diagnostic decision support at order and item grain.
**Scope:** Data ingestion, validated warehouse, two marts, SQL, Python EDA, four Power BI pages and documented investigation priorities.
**Excluded:** Predictions, statistical inference, forecasting, ML, APIs, live CDC and production deployment.

## 2. Stakeholder register

| Simulated stakeholder | Need | Responsibility in scenario |
|---|---|---|
| Executive manager | Strategic KPIs and trends | Review priorities |
| Logistics manager | Delay, cancellation and duration comparisons | Investigate fulfillment |
| Commercial manager | Recorded sales, quantity, discounts and profit | Investigate commercial patterns |
| Regional manager | Market, region and country comparisons | Review geographic differences |
| Business analyst / reviewer | Reliable definitions, evidence and workflows | Assess acceptance and limitations |
| Data engineer | Repeatable, safe data loading | Maintain validation and audit controls |

All roles are fictional. The project developer performed technical checks; simulated acceptance is a review of existing evidence, not external sign-off.

## 3. Functional requirements, user stories and acceptance

| ID | User story / requirement | Acceptance criterion |
|---|---|---|
| BR-01 | As a logistics manager, compare shipping modes | Count orders once; late rate uses eligible orders. Four eligible, one late = 25%. |
| BR-02 | As an executive, monitor orders, quantities, sales and trends | Baseline 65,752 orders, 384,079 units; monthly order-date charts; recorded sales 36,784,735.01 source units. |
| BR-03 | As a logistics manager, compare durations, cancellation and severity | Actual and scheduled averages use eligible orders; cancellation rate uses all orders; severe delay threshold explicitly defined. |
| BR-04 | As a commercial manager, compare products, categories, segments and profit | Item-grain totals reconcile; preserve recorded discounts, negative profits and cancelled items; no currency assumption. |
| BR-05 | As a regional manager, investigate destination performance | Market-region-country hierarchy, top destinations and mapped order coverage reconcile to the baseline. |
| BR-06 | As a report reviewer, filter and navigate reports | Slicers, synchronized groups, navigation, hierarchy expansion and market drill-through work; direct reset bookmarks available. |
| BR-07 | As a data engineer, repeat and recover ETL safely | Checksum replay inserts no duplicates; failure rollback retains audit; recovery rejects successful batches. |
| BR-08 | As a business analyst, trace reported measures and recommendations | SQL, Python and DAX reconcile under equivalent filters; dictionaries, evidence and limitations are available. |

The previous BR-02 prediction requirement is superseded by the V3.0 scope.

## 4. Non-functional requirements

| ID | Requirement | Acceptance / evidence |
|---|---|---|
| NFR-01 | Data integrity | Unique grains, valid foreign keys, source reconciliation and explicit eligibility rules. |
| NFR-02 | Reliability | Required automated tests pass; rollback, locking and replay verified. |
| NFR-03 | Local usability | Four report pages operate on the existing 8 GB laptop; record refresh and visual timings without claiming production SLAs. |
| NFR-04 | Security and privacy | Dedicated BI read-only role; local secrets and data excluded; public release requires historical privacy remediation. |
| NFR-05 | Reproducibility | Versioned SQL, configuration template, dependencies and runbooks; report remaining fresh-build limitations. |

## 5. Conceptual As-Is and To-Be workflows

The As-Is process is an assumed scenario, not an observed client process.

```mermaid
flowchart LR
    A[Historical CSV records] --> B[Separate manual summaries]
    B --> C[Inconsistent grains and definitions]
    C --> D[Fragmented business review]
```

```mermaid
flowchart LR
    A[Historical CSV] --> B[Validated ETL and audit]
    B --> C[Order and item facts]
    C --> D[Logistics and commercial marts]
    D --> E[SQL and Python reconciliation]
    D --> F[Power BI semantic model]
    E --> G[Evidence-based business review]
    F --> G
```

## 6. Use cases

| Use case | Actor | Preconditions | Main flow | Expected outcome |
|---|---|---|---|---|
| UC-01 Monitor fulfillment | Logistics manager | Validated report loaded | Select period and mode; compare eligible rates, delay counts and severity | Identify historical investigation priorities |
| UC-02 Review commercial performance | Commercial manager | Validated item mart | Filter segment/category; compare recorded sales and profit | Identify concentrations without causal claims |
| UC-03 Explore geography | Regional manager | Validated map mapping | Select market; expand region/country; inspect counts | Compare destinations and clear filters when needed |
| UC-04 Verify pipeline | Data engineer | Local test prerequisites | Provision isolated database; execute tests; inspect audit and cleanup | Validate safe transactions and repeatability |
| UC-05 Reconcile KPIs | Analyst | Matching snapshot and filters | Compare SQL/Python/DAX results and NULL semantics | Detect inconsistent reporting |

## 7. Requirements traceability and simulated UAT

Evidence is drawn from earlier validated implementation checkpoints, not a new independent user test.

| UAT | Requirement | Evidence / observed result | Assessment |
|---|---|---|---|
| 01 | BR-02 | Order and quantity baselines | PASS |
| 02 | BR-02 | Monthly sales and order trends | PASS |
| 03 | BR-01,03 | Late and cancellation KPI checks | PASS |
| 04 | BR-01 | Shipping mode comparisons | PASS |
| 05 | BR-03 | Actual/scheduled duration validation | PASS |
| 06 | BR-03 | Regional delay volume and severity EDA | PASS |
| 07 | BR-04 | Category and segment summaries | PASS |
| 08 | BR-04 | Recorded discount and profit reconciliation | PASS |
| 09 | BR-04 | Negative-profit analysis | PASS |
| 10 | BR-05 | Geographic hierarchy validation | PASS |
| 11 | BR-05 | 164/164 destinations mapped | PASS |
| 12 | BR-05 | Country-level order comparisons | PASS |
| 13 | BR-06 | Slicer synchronization checks | PASS |
| 14 | BR-06 | Navigation and drill-through checks | PASS with documented reset workaround |
| 15 | BR-08 | 676/676 SQL–DAX comparisons | PASS |
| 16 | NFR-03 | Successful local full refresh, 24 seconds | PASS |
| 17 | BR-07 | Committed recovery and replay tests | PASS |
| 18 | BR-08 | KPI/DAX dictionaries and limitations | PASS |

Assessment: 18/18 criteria supported by existing evidence, including the documented navigation/reset workaround. No external approval or independent UAT session is claimed. NFR-04 public release and NFR-05 complete fresh-environment reproduction remain separate review gates.

Evidence: [SQL validation](../../reports/sql_analytics/mart_integration_validation.md), [EDA findings](../../reports/eda/eda_findings.md), [Power BI](../../powerbi/README.md), [SQL–DAX reconciliation](../../reports/powerbi/sql_dax_reconciliation_report.md), [QA report](../../reports/testing/phase8_validation_report.md), [KPI dictionary](../data_dictionary/business_kpi_dictionary.md) and [DAX dictionary](../data_dictionary/dax_measure_dictionary.md).

## 8. Risk register

| Risk | Impact | Mitigation / status |
|---|---|---|
| Order/item fan-out | Inflated counts | Separate grains; distinct parent membership; tested |
| Ambiguous shipment labels | Misleading service performance | Explicit eligibility and calendar duration; documented |
| Unverified financial units | Incorrect accounting interpretation | Preserve recorded values; no currency or revenue assumption |
| Partial 2018 coverage | Misleading comparisons | Comparable periods and blank semantics |
| Historical privacy exposure | Sensitive public publication | Keep private; remediate history and verify before release |
| Limited local resources | Refresh and analysis constraints | Narrow imports; sequential workloads; measured local baseline |
| Reset button behavior | Persistent filters | Hidden buttons; direct bookmarks and explicit clearing |
| Dependency drift | Different fresh-install behavior | Record tested versions; no fresh-install claim from pip check alone |

## 9. Business recommendations

Investigate First Class scheduling/source definitions (9,602/9,602 eligible late), Second Class severity (all 4,908 severe late orders), and Standard Class late-order volume (14,995). Review recorded profit concentration (33,784 negative-profit items), product sales concentration (eight products contribute 84.7233% of sales), and the late-2017 order composition shift before deciding operational interventions.

These are historical investigation priorities, not verified causes, predictions or quantified savings. See the [insight register](../../reports/eda/insight_log.md) for evidence and limitations.
