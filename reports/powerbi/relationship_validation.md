
# ShipSense 360
## Phase 7.4 - Semantic Model and Relationship Validation

- Project Version: V3.0
- Checkpoint Date: 2026-12-09
- Status: Semantic model validation passed
- Storage Mode: Import
- Model Architecture: Fact Constellation
- Previous Git Checkpoint: e6196e8

## 1. Objective

Implement and validate a reusable analytical semantic
model that preserves logistics and commercial fact grain,
supports shared dimensional filtering, and enables
consistent business KPI calculations.

## 2. Model Inventory

| Property | Value |
|---|---:|
| Fact tables | 2 |
| Dimension tables | 7 |
| Total tables | 9 |
| Total imported rows | 251648 |
| Total columns | 65 |
| Hidden columns | 48 |
| Visible columns | 17 |
| Total relationships | 15 |
| Active relationships | 13 |
| Inactive relationships | 2 |
| Hierarchies | 3 |
| Non-additive columns configured | 26 |

## 3. Fact Table Grain

### FactLogistics

- Grain: One row per order.
- Rows: 65752.
- Purpose: Order fulfillment and shipping analysis.

### FactCommercial

- Grain: One row per order item.
- Rows: 180519.
- Purpose: Sales, discounts, quantity and profit analysis.

The facts remain separate to prevent grain-related
duplication and double counting.

## 4. Relationship Architecture

| Dimension | FactLogistics | FactCommercial |
|---|---|---|
| DimDate - Order Date | Active | Active |
| DimDate - Shipping Date | Inactive | Inactive |
| DimShippingMode | Active | Active |
| DimCustomerSegment | Active | Active |
| DimFulfillmentOutcome | Active | Active |
| DimOrderStatus | Active | Active |
| DimDestination | Active | Active |
| DimProduct | Not connected | Active |

Relationship configuration:

- Cardinality: Many-to-one from fact to dimension.
- Cross-filter direction: Single.
- Filter propagation: Dimension to fact.
- Default date role: Order date.
- Alternative date role: Shipping date.
- No direct fact-to-fact relationship.
- All 15 relationship states: Ready.

Shipping-date calculations use USERELATIONSHIP.

Product-filtered logistics measures will use controlled
distinct parent-order membership rather than a direct
fact relationship.

## 5. Date Table Configuration

DimDate is configured as the dedicated date table.

- Date column: full_date.
- Calendar start: 2015-01-01.
- Calendar end: 2018-12-31.
- Calendar rows: 1461.
- Unique nonblank dates: 1461.
- Month Name sorted by Month Number.
- Year Month sorted by Year Month Sort.

The calendar covers complete years without generating
additional business transactions.

## 6. Hierarchies

### Calendar Hierarchy

Year > Quarter > Month Name > full_date

### Product Hierarchy

department_name > category_label > product_name

### Geographic Hierarchy

market > order_region > order_country

The order_country column uses the Country data category.

Market and region remain business-defined groupings.

## 7. Column Visibility

| Table | Hidden Columns |
|---|---:|
| FactLogistics | 20 |
| FactCommercial | 16 |
| DimShippingMode | 1 |
| DimCustomerSegment | 1 |
| DimFulfillmentOutcome | 1 |
| DimOrderStatus | 1 |
| DimDestination | 1 |
| DimProduct | 5 |
| DimDate | 2 |
| Total | 48 |

Raw fact columns and technical dimension identifiers
are hidden to support measure-driven reporting.

Column hiding is not a security mechanism.

Original columns, data types and relationships remain
available to DAX calculations.

## 8. Summarization Configuration

The following non-additive column groups were
configured with Don't summarize.

| Column Group | Count |
|---|---:|
| FactLogistics identifiers and keys | 6 |
| FactCommercial identifiers and keys | 7 |
| Shared dimension keys | 5 |
| Product identifiers and keys | 4 |
| Calendar numeric attributes | 4 |
| Total | 26 |

Final live model validation:

- Target columns: 26.
- Matched metadata rows: 26.
- Don't summarize columns: 26.
- Difference: 0.
- Status: PASS.

Native Power BI column properties were used to finalize
the summarization settings.

## 9. Referential Integrity Validation

| Validation Group | Checks | Passed |
|---|---:|---:|
| Logistics relationships | 7 | 7 |
| Commercial relationships | 8 | 8 |
| Cross-fact order membership | 2 | 2 |
| Total | 17 | 17 |

All unmatched distinct key counts were zero.

All commercial parent order IDs were present in
FactLogistics.

All logistics order IDs were represented in
FactCommercial.

## 10. Filter Propagation Validation

| Validation Check | Actual | Expected | Status |
|---|---:|---:|---|
| COM - Active Order Date | 2123 | 2123 | PASS |
| COM - Destination Filter | 31 | 31 | PASS |
| COM - Empty Order Date Period | 0 | 0 | PASS |
| COM - Inactive Shipping Date | 248 | 248 | PASS |
| COM - Order Status Filter | 3692 | 3692 | PASS |
| COM - Outcome Filter | 41592 | 41592 | PASS |
| COM - Product Filter | 64 | 64 | PASS |
| COM - Segment Filter | 93504 | 93504 | PASS |
| COM - Shipping Mode Filter | 27814 | 27814 | PASS |
| LOG - Active Order Date | 2123 | 2123 | PASS |
| LOG - Destination Filter | 9 | 9 | PASS |
| LOG - Empty Order Date Period | 0 | 0 | PASS |
| LOG - Inactive Shipping Date | 248 | 248 | PASS |
| LOG - Order Status Filter | 1367 | 1367 | PASS |
| LOG - Outcome Filter | 15127 | 15127 | PASS |
| LOG - Product Filter Isolation | 65752 | 65752 | PASS |
| LOG - Segment Filter | 34119 | 34119 | PASS |
| LOG - Shipping Mode Filter | 10079 | 10079 | PASS |

All 18 filter propagation checks passed.

All numerical differences were zero.

Dimension-based filter results matched independently
calculated direct fact-column filter results or
documented reference expectations.

## 11. Implementation Issues and Resolution

### Power BI Rendering Error

A rendering error occurred during manual multi-column
visibility configuration.

The existing project was recovered without rebuilding
the semantic model.

Remaining visibility properties were configured through
targeted TMDL file changes using a temporary Python
utility with dry-run validation and backups.

Final hidden column validation: 48 of 48 passed.

The exact rendering error cause was not established.

### Summarization Persistence Issue

External TMDL summarization edits did not produce the
expected settings in the reopened live model.

Updating automatic summarization annotations alone
did not resolve the issue.

The remaining columns were configured through native
Power BI column properties in small batches.

Final live model validation: 26 of 26 passed.

## 12. Validation Summary

| Validation Group | Passed | Total |
|---|---:|---:|
| Relationship metadata and fact row counts | 5 | 5 |
| Combined model metadata, including corrected summarization check | 14 | 14 |
| Referential integrity | 17 | 17 |
| Filter propagation | 18 | 18 |
| Total | 54 | 54 |

The combined metadata result incorporates the later
successful summarization validation.

Intermediate failed attempts are documented in the
implementation issues section.

## 13. Limitations

- Filter tests use representative dimension keys.
- Tests do not establish exhaustive row-level equality.
- Full SQL-to-DAX KPI reconciliation remains pending.
- Full-model refresh persistence remains to be tested.
- Final memory and report performance remain unmeasured.
- The precise cause of the external summarization
  persistence issue remains unconfirmed.
- Historical repository privacy restrictions remain
  outstanding.
