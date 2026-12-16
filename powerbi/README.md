# ShipSense 360 - Power BI Analytics

## 1. Overview

ShipSense 360 is an end-to-end supply chain intelligence
and business analytics platform.

The Power BI component provides descriptive and diagnostic
analytics using validated PostgreSQL data marts.

- Project version: V3.0
- Development phase: Phase 7 - Power BI and DAX
- Current checkpoint: Phase 7.15 validated and committed (`7a2b089`); Phase 8 technical regression passed.
- Next milestone: Phase 9 documentation and privacy review.

**Reading guide:** Sections below retain historical milestone evidence. The final Phase 7.12 replacement map, Phase 7.13 interaction results, Phase 7.14 performance assessment and Phase 7.15 regression supersede earlier pending-status statements. Public release remains restricted by repository privacy review.
- Storage mode: Import
- Architecture: Fact constellation
- Default reporting date: Order date

Statistical modelling, machine learning and forecasting
are outside the current project scope.

## 2. Project Structure

    powerbi/
    |-- README.md
    |-- reconcile_sql_dax.py
    |-- reconcile_sql_dax_extended.py
    |-- finalize_sql_dax_evidence.py
    |-- assets/
    |   |-- ShipSense360_Maritime_Background.png
    |   |-- world_countries_natural_earth_50m.json
    |   |-- NATURAL_EARTH_MAP_SOURCE.md
    |-- themes/
    |   |-- ShipSense360_Maritime_Premium.json
    |-- mappings/
    |   |-- P712_country_mapping.csv
    |-- dax/
    |   |-- P712_Map_Country_Key.dax
    |   |-- P712_Validate_Map_Coverage.dax
    |-- ShipSense360.pbip
    |-- ShipSense360.Report/
    |-- ShipSense360.SemanticModel/
        |-- definition/
        |   |-- model.tmdl
        |   |-- relationships.tmdl
        |   |-- tables/
        |-- DAXQueries/
        |-- TMDLScripts/

The mapping and standalone DAX paths are the Phase 7.12 reference artifacts. Natural Earth public-domain boundary data replaced the earlier prototype. See [boundary attribution](assets/NATURAL_EARTH_MAP_SOURCE.md); repository-wide publication clearance remains pending.

The semantic model definition directory contains the
authoritative applied model configuration.

DAXQueries contains reusable validation queries and
diagnostic scripts.

TMDLScripts contains implementation scripts used to
configure semantic model objects.

## 3. Data Architecture

    PostgreSQL Data Warehouse
              |
              v
       Validated Data Marts
              |
              v
        Power Query (M)
              |
              v
      Power BI Semantic Model
              |
              v
         DAX Measures
              |
              v
      Business Intelligence Reports

### Fact Tables

| Table | Grain | Rows |
|---|---|---:|
| FactLogistics | One row per order | 65752 |
| FactCommercial | One row per order item | 180519 |

### Source Views

- mart.vw_logistics_order_base
- mart.vw_commercial_item_base

### Dimension Tables

| Dimension | Rows |
|---|---:|
| DimDate | 1461 |
| DimShippingMode | 5 |
| DimCustomerSegment | 4 |
| DimFulfillmentOutcome | 5 |
| DimOrderStatus | 10 |
| DimDestination | 3773 |
| DimProduct | 119 |

Total model rows: 251648.

The calendar covers complete years from 2015-01-01
through 2018-12-31 without generating additional
business transactions.

## 4. Semantic Model Configuration

| Property | Value |
|---|---:|
| Fact tables | 2 |
| Dimension tables | 7 |
| Total tables | 9 |
| Model columns | 65 at Phase 7.7; 66 expected after Phase 7.12 |
| Hidden columns | 48 at Phase 7.7 |
| Visible columns | 17 at Phase 7.7; 18 expected after Phase 7.12 |
| Relationships | 15 |
| Active relationships | 13 |
| Inactive relationships | 2 |
| Hierarchies | 3 |
| Non-additive column configuration | 26 verified at Phase 7.4; new map key requires final metadata review |
| Core DAX measures | 17 |
| Additional DAX measures | 61 |
| Total DAX measures | 78 |

Phase 7.12 adds `DimDestination[Map Country Key]`, a text calculated
column with no summarization. Its mapping coverage was validated in
DAX. The revised full column inventory and unchanged relationship and
measure metadata must be confirmed in the final regression audit.
Historical import and model metadata tests retain their checkpoint-specific
expectations; review affected column-count assertions before rerunning them.

### Relationship Rules

- Use one-to-many dimensional relationships.
- Use single-direction filtering from dimensions to facts.
- Preserve separate order and order-item grains.
- Avoid direct fact-to-fact relationships.
- Use active order-date relationships by default.
- Use inactive shipping-date relationships for explicitly
  defined alternative date calculations.
- Connect DimProduct directly to FactCommercial only.

Product-filtered logistics calculations require
controlled distinct parent-order membership.

### Hierarchies

- Calendar: Year > Quarter > Month > Date
- Product: Department > Category > Product
- Geography: Market > Region > Country

## 5. Opening the Power BI Project

### Prerequisites

- Power BI Desktop with PBIP and TMDL support.
- A configured PostgreSQL instance.
- Successfully loaded and validated warehouse tables.
- Deployed logistics and commercial mart views.
- Configured read-only reporting credentials.

### Local Development Connection

| Property | Value |
|---|---|
| Server | localhost:5432 |
| Database | shipsense360 |
| Reporting role | shipsense_bi |
| Authentication | Database authentication |
| Storage mode | Import |

Credentials must be configured locally in Power BI.
Passwords must not be stored in Git.

The existing connection is intended for local development,
not production deployment.

### Open the Project

Open ShipSense360.pbip using Power BI Desktop.

Configure data source credentials when requested.

Do not apply historical TMDL implementation scripts
again merely to open an existing configured model.

If refreshing the project, ensure the PostgreSQL
warehouse and required mart views are available.

## 6. DAX Measures and Calculation Principles

The model contains 78 measures, including 17 core measures based on the
validated Phase 5 business KPI definitions.

| Measure Group | Count |
|---|---:|
| Logistics KPIs | 11 |
| Commercial KPIs | 6 |
| Total core | 17 |

All core measures use the Core KPIs display folder. The additional 61 measures extend the model with supporting logistics, delay severity, commercial efficiency, profitability diagnostics, controlled product filtering, shipping-date variants, contribution analysis, order composition and monthly comparisons.

| Display Folder | FactLogistics | FactCommercial | Total |
|---|---:|---:|---:|
| Core KPIs | 11 | 6 | 17 |
| Supporting KPIs | 8 | 0 | 8 |
| Delay Severity | 3 | 0 | 3 |
| Commercial Efficiency | 0 | 5 | 5 |
| Profitability Diagnostics | 0 | 5 | 5 |
| Product-Aware Logistics | 11 | 0 | 11 |
| Shipping Date KPIs | 11 | 6 | 17 |
| Contribution Analysis | 2 | 2 | 4 |
| Order Composition | 0 | 4 | 4 |
| Monthly Comparisons | 2 | 2 | 4 |
| Total | 48 | 30 | 78 |

The detailed DAX measure dictionary is available at:

    ../docs/data_dictionary/dax_measure_dictionary.md

### Calculation Principles

- Preserve analytical grain.
- Reuse validated fulfillment eligibility indicators.
- Use safe division for rates and averages.
- Preserve BLANK for undefined results.
- Recompute ratios from aggregate components.
- Preserve original financial precision.
- Do not assume a financial currency.
- Include cancelled commercial records by default.

## 7. Official DAX Validation Queries

Run these queries using Power BI DAX Query View.

| ID | Query File | Expected Result |
|---|---|---|
| 01 | 01_P73_Logistics_Import_Validation.dax | 20 checks pass |
| 02 | 02_P73_Commercial_Import_Validation.dax | 12 checks pass |
| 03 | 03_P73_Combined_Import_Validation.dax | 20 checks pass |
| 04 | 04_P74_Relationship_Inventory.dax | 15 relationships |
| 05 | 05_P74_Relationship_Validation.dax | 5 checks pass |
| 06 | 06_P74_Model_Metadata_Validation.dax | 14 checks pass |
| 07 | 07_P74_Summarization_Validation.dax | 26 configured columns |
| 08 | 08_P74_Referential_Integrity.dax | 17 checks pass |
| 09 | 09_P74_Filter_Propagation.dax | 18 checks pass |
| 10 | 10_P75_Core_KPI_Reconciliation.dax | 17 checks pass |
| 11 | 11_P75_Measure_Metadata_Validation.dax | 17 core metadata checks pass |
| 12 | 12_P76A_Advanced_Measure_Validation.dax | 21 numerical checks pass |
| 13 | 13_P76A_Measure_Inventory.dax | Inventory by home table and display folder; historical Phase 7.6A total 38, final model 78 |
| 14 | 14_P76A_Reconciliation_Identities.dax | 5 identity checks pass |
| 15 | 15_P76B_Filter_And_Date_Validation.dax | 14 numerical checks pass |
| 16 | 16_P76C_Contribution_And_Trend_Validation.dax | 22 numerical checks pass |
| 17 | 17_P76_Final_Measure_Metadata_Validation.dax | 78 metadata checks pass; no unexpected measures |
| 18 | 18_P77_DAX_Reference_Export.dax | 584 comparison records |
| 19 | 19_P77_Extended_DAX_Reference_Export.dax | 92 comparison records |

These queries are read-only validation scripts.

Expected values are specific to the validated historical
dataset snapshot and applicable semantic model checkpoint. Query 11 explicitly scopes the original 17 core names; query 17 covers the complete current measure inventory. Queries 18 and 19 export results, which must be compared with independently generated PostgreSQL references using the Python scripts.

Update the validation contracts when introducing an
approved dataset or semantic model revision.

## 8. Diagnostic DAX Queries

Diagnostic queries use prefixes 90 through 96.

| ID | Query File | Purpose |
|---|---|---|
| 90 | 90_P74_Summarization_Inventory.dax | Inspect non-additive columns |
| 91 | 91_P74_Failed_Summarization_Diagnostic.dax | Identify incorrect summarization settings |
| 92 | 92_P75_Measure_Count_Inventory.dax | Count measures by home table |
| 93 | 93_P75_Core_KPI_Smoke_Test.dax | Check dependent KPI calculations |
| 94 | 94_P75_View_Measure_Metadata_Diagnostic.dax | Inspect view metadata |
| 95 | 95_P75_Raw_Measure_Metadata.dax | Inspect raw measure metadata |
| 96 | 96_P75_Legacy_Format_Check.dax | Preserve historical metadata diagnostic |

Diagnostic queries are not additional acceptance tests.

Query 96 is retained for historical troubleshooting.
It may report incorrect formatting failures due to
the observed INFO.VIEW.MEASURES metadata discrepancy.

Use query 11 for official core measure metadata validation and query 17 for all 78 measures. Historical inventory diagnostics must not be interpreted as assertions about current measure counts.

## 9. TMDL Implementation Scripts

| ID | Script File | Purpose |
|---|---|---|
| 01 | 01_P74_Create_Relationships.tmdl | Configure 15 relationships |
| 02 | 02_P74_Create_Hierarchies.tmdl | Configure three hierarchies |
| 03 | 03_P75_Create_Core_Measures.tmdl | Create 17 core measures |
| 04 | 04_P76A_Create_Advanced_Measures.tmdl | Create 21 supporting, efficiency and profitability measures |
| 05 | 05_P76B_Create_Filter_And_Date_Measures.tmdl | Create 11 product-aware and 17 shipping-date measures |
| 06 | 06_P76C_Create_Contribution_And_Trend_Measures.tmdl | Create 12 contribution, composition and monthly measures |

These scripts document the implementation sequence.

They are already applied to the current semantic model.

Applying a createOrReplace script may modify existing
semantic model objects. Review the preview and relevant
dependencies before executing any implementation script.

## 10. Validation Evidence

### Previously Verified Checkpoints

| Validation Group | Result |
|---|---|
| Logistics import | 20/20 PASS |
| Commercial import | 12/12 PASS |
| Combined dimension and model import | 20/20 PASS |
| Relationship metadata validation | 5/5 PASS |
| Combined semantic model metadata | 14/14 PASS |
| Non-additive column configuration | 26/26 PASS |
| Referential integrity | 17/17 PASS |
| Filter propagation | 18/18 PASS |
| Core KPI baseline reconciliation | 17/17 PASS |
| Core measure metadata validation | 17/17 PASS |

The corrected combined metadata query and recovered
combined import query were executed successfully during
the script organization audit.

The original Phase 7.3 combined import query was
recovered from Git commit e6196e8.

The missing logistics import, commercial import,
relationship inventory and relationship validation
queries were reconstructed using verified checkpoint
definitions.

Reconstructed query versions must be verified separately
before claiming successful re-execution.

### Financial Reconciliation

- Absolute tolerance: 0.0001 source units.
- Maximum observed absolute difference:
  0.00002361088991165161.
- All core financial reconciliation checks passed.

### Phase 7.6 - Advanced Descriptive DAX

| Validation Group | Result |
|---|---|
| Advanced business measures | 21/21 PASS |
| Reconciliation identities | 5/5 PASS |
| Product and date filtering | 14/14 PASS |
| Contribution and trend calculations | 22/22 PASS |
| Total numerical checks | 62/62 PASS |
| Final measure metadata | 78/78 PASS |
| Core metadata regression | 17/17 PASS |

The metadata checks overlap. They are not independent numerical comparisons. Some Phase 7.6 baseline references use rounded EDA values. The subsequent Phase 7.7 comparison covers all current measure names using independent SQL references at the applicable tolerances. Phase 7.6 is committed locally as `04ea545`.

### Phase 7.7 - SQL-to-DAX Reconciliation

| Validation | Main | Extended | Combined |
|---|---:|---:|---:|
| Comparison records passed | 584/584 | 92/92 | 676/676 |
| Numeric comparisons passed | 491 | 52 | 543 |
| NULL/BLANK parity passed | 93 | 40 | 133 |
| Scenario IDs | 17 | 11 | 28 |
| Failed comparisons | 0 | 0 | 0 |

All 78 distinct measure names are covered. Maximum absolute financial differences were 0.000023620 and 0.000000059 source units, respectively; both are below 0.0001. Both Python comparison processes and the extended SQL process returned exit code 0. The main SQL process exit code was overwritten by a mistyped command; preconditions and the complete export were verified.

No measure definition required modification for these comparisons. Evidence finalization was completed and the Phase 7.7 checkpoint was committed locally as `cc68847`. See [reconciliation report](../reports/powerbi/sql_dax_reconciliation_report.md) and [scenario summary CSV](../reports/powerbi/sql_dax_reconciliation.csv).

## 11. Script Organization Audit

| Inventory | Phase 7.5 audited | Phase 7.6 verified | Phase 7.7 baseline |
|---|---:|---:|---:|
| Official validation/export queries | 11 | 17 | 19 |
| Diagnostic queries | 7 | 7 | 7 |
| Total DAX files | 18 | 24 | 26 |
| TMDL scripts | 3 | 6 | 6 |

Phase 7.5 automated prefix inventory passed with no missing or unexpected prefixes. Phase 7.6 filenames were verified. The two Phase 7.7 exports ran successfully and the reconciliation checkpoint was committed. Phase 7.12 introduces two standalone DAX files outside the historical query inventory (one calculated-column definition and one coverage validation script). A duplicate `Script 3.tmdl` and regenerated linguistic metadata have reappeared in the local working tree during report development; keep them separate from approved changes until final review. The current saved-file inventory must be rechecked during final validation.

Existing queries were assigned descriptive names.

Historical diagnostic queries were preserved.

No semantic model rebuild was required.

The inventory check validates file counts and naming
prefixes, not exhaustive script content correctness.

## 12. Implemented Report Pages

| Page | Business Purpose |
|---|---|
| Executive Overview | Overall operational and commercial KPIs |
| Shipping Performance | Fulfillment and shipping duration analysis |
| Commercial Intelligence | Recorded sales, discounts and profitability |
| Geographic Analysis | Market, regional and country comparisons |

All four pages have been implemented and reviewed visually.
Executive Overview, Shipping Performance and Commercial Intelligence
have local commits. Geographic Analysis is implemented with validated
country-mapping coverage; its final functional checks and Git checkpoint
remain pending. Full interaction testing and final acceptance are not complete.

## 13. Security and Repository Management

- Use dedicated least-privilege reporting credentials.
- Do not commit passwords or environment secrets.
- Do not commit raw datasets, customer information, detailed reconciliation exports, or singleton financial results.
- Exclude local Power BI data caches and machine-specific settings. The local reporting connection is loopback-only and is not production TLS deployment.
- Preserve reproducible PBIP model definitions.
- Review staged changes before committing.
- Complete historical repository privacy remediation
  before public release.

## 14. Known Limitations

- The data represents historical recorded activity.
- Shipping dates do not establish final customer receipt.
- Financial currency and accounting recognition are
  not independently established.
- Historical patterns do not establish causation.
- Representative SQL-to-DAX comparisons, including empty-population and zero-eligible-order cases, passed. Exhaustive combinations and future snapshots are not certified.
- Product-aware logistics wrappers cover the 11 core logistics measures, and shipping-date wrappers cover the 17 core KPIs. Supporting measures without such wrappers must not be used as though those filters apply.
- Contributions remove entire relevant dimension filters, not visual selection totals.
- A full calendar-month selection does not establish complete historical source coverage. The 2018 data is partial.
- Re-execution of some earlier reconstructed validation scripts remains unrecorded.
- All four report pages are implemented; full interaction testing, UAT and final report acceptance remain pending.
- Shape Map coverage is 158 of 164 active destinations and 65,388 of 65,752 orders at baseline. Six destinations have no drawable boundary in the current asset.
- Mapping-column coverage is validated; polygon tooltip matching and filtered coverage still require functional testing. The map subtitle reports baseline coverage only.
- Current custom boundary redistribution rights remain unresolved, including the embedded PBIP resource. Replace the asset with a clearly licensed alternative or establish rights before release.
- The new calculated column and affected model metadata checks require final regression review.
- Full refresh and performance testing remain pending.
- Public repository release remains restricted pending
  privacy review.

## 15. Supporting Documentation

- ../docs/data_dictionary/business_kpi_dictionary.md
- ../docs/data_dictionary/dax_measure_dictionary.md
- ../reports/powerbi/data_preparation_checkpoint.md
- ../reports/powerbi/relationship_validation.md
- ../reports/powerbi/advanced_measure_validation.md
- ../reports/powerbi/security_connectivity_checkpoint.md
- ../reports/powerbi/environment_checkpoint.md
- ../reports/powerbi/sql_dax_reconciliation_report.md
- ../reports/powerbi/sql_dax_reconciliation.csv (scenario-level evidence)
- ../docs/architecture/powerbi_architecture.md

## 16. Environment and Resource Configuration

| Property | Configuration |
|---|---|
| Desktop version at environment checkpoint | 2.160.1151.0 (64-bit, November 2026; developer-reported) |
| Operating system | Windows 11 |
| RAM | 8 GB |
| PostgreSQL | 18.4 |
| Python | 3.13.13, existing .venv |
| Semantic model culture | en-GB |
| Source query culture | en-GB |
| Maximum parallelism per refresh | 1 |
| Automatic date/time | Disabled |
| Automatic relationship detection | Disabled |
| Background previews | Disabled |

Use the existing PBIP project and dedicated reporting role. Avoid unnecessary parallel refreshes and full dataset copies. Full-refresh performance and memory measurements remain pending; system RAM measurements are not semantic model size measurements.

## 17. Power Query and Calendar Policy

The nine Import tables use explicit source projections and data types. Two facts use the validated mart base views; seven dimensions use the approved warehouse dimension columns. The 56 approved source columns became 65 model columns after eight calendar attributes and one product category label were derived. Phase 7.12 adds one DAX calculated column for geographic mapping, bringing the expected total to 66 pending the final metadata audit. The approved source projection remains unchanged. Do not import the other 16 aggregated mart views as additional facts.

The source calendar has 1,133 known contiguous dates and a reserved unknown date row. The BI calendar excludes the unknown row and extends through 2018-12-31, producing 1,461 contiguous days. No fact date is null in the validated snapshot. Use the actual date columns rather than assuming surrogate date keys encode YYYYMMDD. Order dates span 2015-01-01 through 2018-01-31; shipping dates span 2015-01-03 through 2018-02-06. Calendar extension does not generate activity. Keep 2018 coverage limitations visible.

Calendar attributes: Year, Quarter, Month Number, Month Name, Month Start, Year Month, Year Month Sort and Day. Sort Month Name by Month Number and Year Month by Year Month Sort. Mark DimDate using full_date. Distinguish the two Electronics category IDs 13 and 37 through category_label.

## 18. Product and Date Filter Semantics

- Use ordinary core logistics KPIs when a product filter is not intended to restrict orders.
- Use Product-Aware measures for logistics by product, category or department. The wrappers apply distinct parent-order membership with TREATAS and KEEPFILTERS when DimProduct is directly filtered; otherwise the ordinary measure is returned.
- Product-group order counts are non-additive. The combined Electronics categories contain 3,061 distinct orders rather than the sum of 1,113 and 1,994, because 46 orders overlap.
- Shipping Date variants use USERELATIONSHIP. Logistics variants switch both fact date relationships so product membership follows the same date role.
- Use explicit date-role labels in visuals. Do not mix order-date and shipping-date values without clear business intent.
- The physical fact constellation remains unchanged. No unrestricted bidirectional or direct fact-to-fact relationship is introduced.

## 19. Contribution and Monthly Comparison Policy

Contribution measures remove DimDestination or DimProduct from denominators while preserving remaining applicable context. They are not ALLSELECTED visual-selection percentages.

Monthly comparison measures use order date, require one complete selected calendar month and recorded activity, and return BLANK for absent previous-period activity or undefined comparisons. First-month, partial-month, empty and multiple-month cases were validated. Previous period calculation replaces the date context while retaining relevant non-date filters. These historical comparisons are descriptive, not forecasts.

## 20. Reproduce Phase 7.7 Reconciliation

Use the existing validated snapshot; do not redeploy marts or reload the warehouse. From the repository root in Windows CMD:

```cmd
psql -X -h localhost -p 5432 -U shipsense_bi -d shipsense360 -v ON_ERROR_STOP=1 --csv -q -P pager=off -f sql/queries/24_powerbi_sql_reference.sql -o "%TEMP%\shipsense360_p77_sql_reference.csv"
echo %ERRORLEVEL%
psql -X -h localhost -p 5432 -U shipsense_bi -d shipsense360 -v ON_ERROR_STOP=1 --csv -q -P pager=off -f sql/queries/25_powerbi_sql_extended_reference.sql -o "%TEMP%\shipsense360_p77_extended_sql.csv"
echo %ERRORLEVEL%
```

Run DAX queries 18 and 19 in DAX Query View and save the complete result grids with headers as UTF-8 tab-separated files at `%TEMP%\shipsense360_p77_dax_reference.tsv` and `%TEMP%\shipsense360_p77_extended_dax.tsv`. Run:

```cmd
.venv\Scripts\python.exe powerbi\reconcile_sql_dax.py
echo %ERRORLEVEL%
.venv\Scripts\python.exe powerbi\reconcile_sql_dax_extended.py
echo %ERRORLEVEL%
.venv\Scripts\python.exe powerbi\finalize_sql_dax_evidence.py
echo %ERRORLEVEL%
```

Stop on nonzero exit status; do not use stale results. Expected: 676 comparisons, 543 numeric and 133 NULL parity checks, 78 measure names and 28 scenario IDs. Exact counts and integer totals use tolerance 0; rates, ratios and non-financial averages use 1e-9; recorded financial amounts and financial efficiency amounts use 0.0001 source units. Both exports use fractional rates and explicit NULL markers. Python compares Decimal values, keyed by scenario and metric, and checks corresponding filter metadata.

## 21. Evidence Retention and Publication

The finalizer rechecks both exports against their detailed comparison files and creates the scenario-level `reports/powerbi/sql_dax_reconciliation.csv`. It archives six detailed files under a unique folder inside `%USERPROFILE%\ShipSense360-validation\phase7_7`, outside the repository. The Phase 7.7 finalizer completed successfully for the validated snapshot. For any subsequent reproduction, run the finalizer and verify its output before claiming a new evidence archive is complete. The repository summary excludes detailed KPI values, including singleton financial results. Keep the archive private; the path alone is not an access-control guarantee.

Never commit `.env`, raw/processed data, passwords, detailed private exports, `*.pbix`, `.pbi/cache.abf` or `.pbi/localSettings.json`. Review staged content, not just filenames. Historical repository privacy remediation and visibility review remain release gates. Do not push local Phase 7 changes until cleared.

## 22. Development Roadmap

| Milestone | Status |
|---|---|
| 7.1 Environment and architecture | Completed |
| 7.2 Connectivity and security | Completed |
| 7.3 Power Query preparation | Completed |
| 7.4 Semantic model | Completed |
| 7.5 Core DAX measures | Completed |
| 7.6 Advanced descriptive DAX | Completed; 04ea545 |
| 7.7 SQL-to-DAX reconciliation | Completed; cc68847 |
| 7.8 Report design and navigation | Implemented and committed; final polish pending |
| 7.9 Executive Overview | Implemented and committed |
| 7.10 Shipping Performance | Implemented and committed; f08edbf |
| 7.11 Commercial Intelligence | Implemented and committed; cd28bbf |
| 7.12 Geographic Analysis | Completed; 579e3d0, a5dd842 |
| 7.13 Report Interactivity | Completed; cad31b6; reset buttons deferred |
| 7.14 Performance Optimization | Completed; a49dea0 |
| 7.15 Final Power BI Validation | KPI regression passed 24/24; screenshots captured |

Phase 8 consolidates testing and validation. Phase 9 finalizes documentation and safe portfolio release. Statistical modelling, machine learning and forecasting remain separate projects.

## 23. Checkpoint and Handoff

Final Phase 7 checkpoint: `7a2b089`; Phase 8 integration checkpoint: `35416b3`. All four pages and final KPI regression are technically validated. The active page setting and regenerated linguistic metadata require separate final review. Do not push or publish until historical privacy remediation and repository safety verification are complete.


## Phase 7.8-7.9 - Maritime Report Design and Executive Overview

### Report Design

- Maritime Command Center visual identity.
- Custom dark navy Power BI theme.
- Decorative maritime background artwork.
- Consistent branding and vertical page navigation.
- Four report pages with reusable design elements.
- Native Power BI visuals.

### Executive Overview

The Executive Overview page contains:

- Six KPI cards:
  - Total Orders
  - Total Quantity
  - Recorded Line Sales
  - Late Fulfillment Rate
  - Cancellation Rate
  - Average Actual Shipping Days
- Four shared-dimension slicers.
- Monthly Order Volume line chart.
- Monthly Recorded Sales line chart.
- Eligible Fulfillment Mix donut chart.
- Orders by Market bar chart.
- Late Rate by Shipping Mode column chart.

### Validation and Repository Maintenance

- The existing 78 DAX measures remain unchanged.
- Fact table definitions and relationships remain unchanged.
- At the Phase 7.8-7.9 checkpoint, the duplicate core-measure TMDL script was verified and removed.
- Generated linguistic metadata was backed up outside
  the repository and restored to its previous version.
- Both artifacts reappeared during later report development and
  require a separate final repository review.
- The existing 26 DAX queries and six implementation
  TMDL scripts are preserved.

### Design Assets

- powerbi/themes/ShipSense360_Maritime_Premium.json
- powerbi/assets/ShipSense360_Maritime_Background.png

Maritime imagery is decorative and does not represent
observed vessel movements or actual shipping routes.

Full report interaction testing, refresh testing,
performance optimization and final portfolio screenshots
remain pending.

Previous checkpoint: cc68847


## Phase 7.10 - Shipping Performance

Implemented a dedicated logistics performance dashboard
using existing reconciled DAX measures.

Features:
- Four dimension slicers and six KPI cards.
- Monthly late fulfillment trends.
- Actual versus scheduled shipping duration.
- Late orders and severe delay comparisons.
- Cancellation analysis by shipping mode.
- Hierarchical regional fulfillment matrix.

Validated baseline results:
- Eligible orders: 62,897
- Late orders: 36,048
- Late fulfillment rate: 57.31%
- Severe late orders: 4,908
- Cancelled orders: 2,855
- Average shipping duration difference: 0.57 days

The dashboard uses the order-date reporting basis.
Severe late orders are a subset of late orders.
Historical fulfillment outcomes do not establish
confirmed final customer delivery or causation.


## Phase 7.11 - Commercial Intelligence

Implemented a commercial analytics dashboard using
validated order-item-level DAX measures.

Features:
- Four dimension slicers and six commercial KPI cards.
- Monthly recorded sales and net amount trends.
- Dynamic top five product categories by recorded sales.
- Customer segment sales comparison.
- Positive and absolute negative profit analysis.
- Hierarchical product performance matrix.

Validated baseline metrics:
- Recorded line sales: 36,784,735.01
- Recorded net amount: 33,054,402.38
- Recorded item profit: 3,966,902.97
- Recorded profit-to-net ratio: 12.00%
- Negative-profit item rate: 18.71%

Financial amounts are expressed in source units.
Product category labels distinguish duplicate category names.
Absolute negative profit represents the magnitude of losses.

The dashboard uses the order-date reporting basis.
Historical commercial results do not establish causation.

## Phase 7.12 - Geographic Analysis

### Dashboard implementation

Implemented geographic analytics using shared destination dimensions and
existing validated logistics and commercial DAX measures.

- Four slicers: Order Period, Market, Shipping Mode and Region.
- Six KPI cards: Total Orders, Recorded Line Sales, Recorded Item Profit,
  Late Fulfillment Rate, Cancellation Rate and Average Actual Shipping Days.
- Global Order Distribution using a custom TopoJSON Shape Map.
- Dynamic top ten destinations by order volume.
- Recorded Sales by Market and Late Rate by Market bar charts.
- Geographic Performance Matrix with Market > Region > Country drill-down.

Azure Maps was unavailable because of the organization's tenant-level
geographic data-processing restriction. A custom Shape Map was used as a
local development alternative. No tenant restriction was bypassed.

The map represents historical order destinations, not actual shipping routes,
vessel movements or customer coordinates.

### Validated baseline results

| KPI | Value |
|---|---:|
| Total orders | 65,752 |
| Recorded line sales | 36,784,735.01 |
| Recorded item profit | 3,966,902.97 |
| Late fulfillment rate | 57.31% |
| Cancellation rate | 4.34% |
| Average actual shipping days | 3.50 |

| Market | Total orders | Recorded sales (rounded, millions) | Late fulfillment rate |
|---|---:|---:|---:|
| Europe | 18,561 | 10.87 | 57.42% |
| Pacific Asia | 17,577 | 8.27 | 57.68% |
| LATAM | 17,181 | 10.28 | 56.90% |
| USCA | 8,579 | 5.07 | 57.52% |
| Africa | 3,854 | 2.29 | 56.55% |
| Total | 65,752 | 36.78 | 57.31% |

The market sales chart was corrected to match the matrix. The five markets
and matrix grand totals were visible in the final layout. The overall late
rate is calculated from eligible and late orders, not the unweighted mean
of market rates. Financial amounts are expressed in source units; the
report uses the order-date basis. Rounded market sales may not sum to the
rounded grand total.

### Country mapping implementation

The original `DimDestination[order_country]` values are preserved, including
Spanish country names. `DimDestination[Map Country Key]` uses a DAX SWITCH
mapping to return reviewed Alpha-3 geographic identifiers for drawable map
areas. Unmatched or unreviewed country names return BLANK(). No warehouse
or fact-table changes are required for this mapping.

| Mapping artifact | Recommended location |
|---|---|
| Reference CSV | `powerbi/mappings/P712_country_mapping.csv` |
| Calculated-column definition | `powerbi/dax/P712_Map_Country_Key.dax` |
| Read-only coverage validation | `powerbi/dax/P712_Validate_Map_Coverage.dax` |
| Custom map boundary asset (local only) | `powerbi/assets/world-countries-sans-antarctica.json` |

Confirm these paths against the actual local repository before committing.
The CSV is a reproducibility reference, not an imported model table.
The applied `DimDestination.tmdl` definition is authoritative.

To reproduce the calculated column in a model where it is absent, select
DimDestination > New column and paste the full expression beginning with
`Map Country Key =`. Exclude the introductory comments from the formula
bar to prevent them from being included in the column name. Set the data
type to Text, data category to Uncategorized and summarization to Don't
summarize. Do not recreate the column in an already configured model.

Shape Map configuration:

- Location: `DimDestination[Map Country Key]`.
- Color saturation: `FactLogistics[Total Orders]`.
- Tooltips: Recorded Line Sales, Late Fulfillment Rate and Eligible Orders.
- Visual-only filters: nonblank Map Country Key and Total Orders greater than zero.
- Keep all destinations and orders available to the other report visuals.

### Historical prototype map coverage validation (superseded)

The following table records the earlier boundary prototype only. The final Natural Earth replacement below achieved full baseline coverage.

The country inventory contained 164 active source destinations. The sum
of country-level order counts reconciled to the model's 65,752 orders.
The supplied custom boundary file has 179 drawable geographic areas.
The mapping validation was executed in Power BI DAX Query View and the
nine reported results matched their expected values.

| Validation | Expected and actual |
|---|---:|
| Active destinations | 164 |
| Mapped destinations | 158 |
| Unmapped destinations | 6 |
| Mapped orders | 65,388 |
| Unmapped orders | 364 |
| Model orders | 65,752 |
| Order reconciliation difference | 0 |
| Country coverage | 96.3415% |
| Order coverage | 99.4464% |

The six destinations without drawable boundaries are Barbados (BRB),
Bahrain (BHR), Guadeloupe (GLP), Hong Kong (HKG), Martinique (MTQ) and
Singapore (SGP). Their orders remain in all non-map analytics. Detailed
small-population validation outputs should remain private.

The map subtitle is:

> Baseline coverage: 158 of 164 destinations | 99.45% of orders

These are unfiltered baseline coverage values, not dynamic filtered
coverage. Nonblank mapping coverage does not by itself prove that every
polygon renders with the correct value. Actual tooltip matching and
cross-filter behavior must be checked separately.

### Historical prototype licensing issue (resolved by replacement)

The local custom map uses `world-countries-sans-antarctica.json` from the
Power-BI-Shape-Maps repository (2014 boundary data). Redistribution rights
for the upstream data are unresolved. The current map remains a local
prototype only. Do not publish the boundary file, embedded report resource,
or screenshots containing the map until the applicable rights are cleared
or a clearly licensed replacement is installed and revalidated.

A clearly licensed Natural Earth boundary dataset is a candidate replacement;
it has not yet been integrated. Recalculate country and order coverage after
any boundary replacement. Preserve source attribution and licence information.
Do not stage a report definition that references an omitted required boundary
resource: either retain a coherent private local checkpoint after review,
replace the asset, or defer the affected report checkpoint. No Git push is
authorized while licensing and repository privacy review remain unresolved.

### Historical Phase 7.12 acceptance checklist

- Verify map country tooltips against known order counts (United States,
  France and Mexico, for example).
- Verify all ten ranked country rows, slicers and the geographic hierarchy.
- Verify that map-only exclusions do not alter report-wide baseline totals.
- Review the applied calculated column, model metadata and existing DAX measures.
- Review map resource dependencies, licensing and staged repository contents.
- Complete the Phase 7.12 local checkpoint before Phase 7.13.

All four dashboard pages have been implemented. Report interactivity,
performance optimization, final Power BI regression testing, Phase 8 testing
and Phase 9 portfolio documentation and safe release remain pending.


### Final Geographic Mapping Validation (authoritative)

The original custom boundary asset was replaced with
Natural Earth Admin 0 Map Units, version 5.1.1,
at 1:50m scale.

The replacement boundary data is in the public domain.

| Metric | Original | Replacement |
|---|---:|---:|
| Active destinations | 164 | 164 |
| Mapped destinations | 158 | 164 |
| Unmapped destinations | 6 | 0 |
| Mapped orders | 65388 | 65752 |
| Unmapped orders | 364 | 0 |
| Country coverage | 96.34% | 100% |
| Order coverage | 99.45% | 100% |
| Order reconciliation difference | 0 | 0 |

All active destinations have matching geographic keys.

Original country labels, fact tables, relationships
and existing business KPI measures are preserved.

The map represents historical order destinations,
not observed shipping routes.

Small geographic territories may be difficult to
distinguish at world-map scale.

## Phase 7.13 - Report Interactivity

Implemented and validated interactive analytical
functionality across all four Power BI report pages.

### Navigation and Filtering

- Validated all 12 inter-page navigation paths.
- Passed all six basic slicer validation scenarios.
- Validated visual cross-filtering across all four pages.
- Preserved single-direction semantic model relationships.
- Verified empty filter contexts and baseline restoration.
- Excluded zero-order destinations from the Top 10 chart.

### Slicer Synchronization

| Slicer | Executive | Shipping | Commercial | Geographic |
|---|---|---|---|---|
| Market | Yes | Yes | Yes | Yes |
| Order Period | Yes | Yes | Yes | Yes |
| Shipping Mode | Yes | Yes | No | Yes |
| Customer Segment | Yes | Yes | Yes | No |
| Product Category | No | No | Local | No |
| Region | No | No | No | Local |

Synchronization groups:

- SS360_Market
- SS360_OrderPeriod
- SS360_ShippingMode
- SS360_CustomerSegment

Fourteen slicers participate in synchronization groups.
Product Category and Region remain page-specific.

### Hierarchy and Drill-through

Validated hierarchy expansion and collapse:

- Geography: Market > Region > Country
- Shipping: Market > Region > Shipping Mode
- Commercial: Department > Category > Product

All six hierarchy validation checks passed.
Grand totals remain consistent during hierarchy expansion.

Market-level drill-through from Executive Overview to
Geographic Analysis and Back navigation were validated.

Drill-through filters may persist after Back navigation
and require explicit clearing.

### Geographic Tooltip Validation

| Destination | Expected Orders | Status |
|---|---:|---|
| United States | 8270 | PASS |
| France | 4866 | PASS |
| Mexico | 4395 | PASS |
| Australia | 3798 | PASS |
| Germany | 3518 | PASS |
| United Kingdom | 2785 | PASS |

Representative tooltips on the remaining report pages
were also validated.

### Baseline Restoration

- Total orders: 65752
- Eligible orders: 62897
- Recorded line sales: 36784735.01
- Late fulfillment rate: 57.31%

All baseline KPI values were restored after testing.

### Known Limitation

Reset bookmarks operate when selected directly.
Reset Filters button actions require further investigation.

Non-functional reset buttons are hidden.
Button remediation remains deferred after Phase 7.15; direct bookmarks are the supported workaround.

### Validation Status

Manual report interaction checks were performed by
the project developer.

No new business KPI measures or relationship changes
were required for these interaction features.

Performance optimization and final report acceptance
remain pending.

## Phase 7.14 - Performance Assessment

- Four report pages benchmarked.
- 86 completed visual lifecycle events.
- 44 recorded DAX query events.
- Maximum DAX execution duration: 107 ms.
- Maximum visual duration: 1035 ms.
- Full data refresh: 24 seconds.
- Observed system RAM usage: 6.7 GB.
- Post-refresh KPI regression: PASS.

No additional optimization changes were justified
by the measured baseline workload.

Detailed evidence:
../reports/powerbi/performance_analysis.md

## Phase 7.15 - Final KPI Validation

All 24 dashboard KPI regression checks passed.

| Dashboard | Passed | Total |
|---|---:|---:|
| Executive Overview | 6 | 6 |
| Shipping Performance | 6 | 6 |
| Commercial Intelligence | 6 | 6 |
| Geographic Analysis | 6 | 6 |
| Total | 24 | 24 |

The report preserves the previously validated
SQL and DAX reconciliation results.

Known limitation:
Reset Filters button actions remain unresolved.
The buttons are hidden, and direct bookmark
selection remains available in Power BI Desktop.