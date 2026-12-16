# ShipSense 360 - DAX Measure Dictionary

## 1. Document Control

| Attribute | Value |
|---|---|
| Project | ShipSense 360 |
| Project Version | V3.0 |
| Phase | 7.7 - SQL-to-DAX Reconciliation |
| Date | 2026-12-10 |
| Storage Mode | Import |
| Core Measures | 17 |
| Additional Measures | 61 |
| Total Measures | 78 |
| Home Tables | FactLogistics (48), FactCommercial (30) |
| Previous Local Commit | 04ea545 |
| Default Date Role | Order Date |
| Display Folders | Core KPIs and advanced analytical folders (Section 15) |
| Phase 7.5 Baseline | 17/17 PASS |
| Phase 7.6 Advanced Numerical Checks | 62/62 PASS |
| Final Measure Metadata | 78/78 PASS |
| Core Metadata Regression | 17/17 PASS |
| Phase 7.7 SQL-to-DAX Comparisons | 676/676 PASS |
| Phase 7.7 Evidence and Git | Finalization and local checkpoint pending |

## 2. Objective

Implement reusable DAX business measures based on the
validated Phase 5 KPI contracts while preserving
analytical grain, eligibility rules, financial precision
and consistent filter semantics.

## 3. Logistics Measures

Home table: FactLogistics

| KPI ID | Measure | Calculation | Format |
|---|---|---|---|
| LOG-01 | Total Orders | Sum of order_count, zero if empty | #,##0 |
| LOG-02 | Eligible Orders | Sum of eligible_order_count, zero if empty | #,##0 |
| LOG-03 | Late Orders | Sum of late_order_count, zero if empty | #,##0 |
| LOG-04 | Late Fulfillment Rate | Late Orders / Eligible Orders | 0.00% |
| LOG-05 | Cancelled Orders | Sum of cancelled_order_count, zero if empty | #,##0 |
| LOG-06 | Cancellation Rate | Cancelled Orders / Total Orders | 0.00% |
| LOG-07 | Average Actual Shipping Days | Eligible actual duration sum / Eligible Orders | 0.00 |
| LOG-08 | Average Scheduled Shipping Days | Eligible scheduled duration sum / Eligible Orders | 0.00 |
| LOG-09 | Average Shipping Days Difference | Eligible signed duration difference sum / Eligible Orders | 0.00 |
| LOG-10 | On-Schedule Rate | Eligible on-schedule count / Eligible Orders | 0.00% |
| LOG-11 | Early Fulfillment Rate | Eligible early count / Eligible Orders | 0.00% |

## 4. Commercial Measures

Home table: FactCommercial

| KPI ID | Measure | Calculation | Format |
|---|---|---|---|
| COM-01 | Total Order Items | Sum of item_count, zero if empty | #,##0 |
| COM-02 | Total Quantity | SUM(quantity) | #,##0 |
| COM-03 | Recorded Line Sales | SUM(recorded_line_sales) | #,##0.00 |
| COM-04 | Recorded Discount Amount | SUM(recorded_discount_amount) | #,##0.00 |
| COM-05 | Recorded Net Amount | SUM(recorded_net_amount) | #,##0.00 |
| COM-06 | Recorded Item Profit | SUM(recorded_item_profit) | #,##0.00 |

## 5. DAX Calculation Rules

### Logistics Population Rules

- Total orders include all recorded order-level rows.
- Eligible orders exclude consistently cancelled,
  unknown and conflicting fulfillment outcomes.
- Late, on-schedule and early fulfillment rates use
  eligible orders as the denominator.
- Cancellation rate uses total orders as the denominator.
- Duration averages use eligible orders only.
- Shipping duration difference is actual minus scheduled.
- Negative duration differences represent early shipping.
- Reuse validated eligibility indicators from SQL marts.

### Commercial Population Rules

- Preserve the original order-item grain.
- Include cancelled-order items by default.
- Retain negative recorded financial amounts.
- Aggregate each recorded item amount only once.
- Do not multiply recorded line sales by quantity again.
- Do not reconstruct financial amounts from reported rates.
- Do not assume a currency.
- Do not interpret recorded amounts as recognized revenue
  or realized accounting profit.

### Numerical and Empty-Population Rules

- Use COALESCE for count measures.
- Return zero for empty count populations.
- Preserve BLANK for empty quantity and financial sums.
- Use DIVIDE for denominator-based calculations.
- Return BLANK for undefined rates and averages.
- Recalculate rates from aggregate numerator and
  denominator components.
- Do not average subgroup rates without appropriate weights.
- Preserve original double-precision financial values.
- Apply rounding only for presentation or reconciliation.

## 6. Phase 7.5 SQL-to-DAX Baseline Reconciliation

| KPI ID | SQL Reference | Power BI Actual | Status |
|---|---:|---:|---|
| LOG-01 | 65752 | 65752 | PASS |
| LOG-02 | 62897 | 62897 | PASS |
| LOG-03 | 36048 | 36048 | PASS |
| LOG-04 | 57.3127% | 57.3127% | PASS |
| LOG-05 | 2855 | 2855 | PASS |
| LOG-06 | 4.3421% | 4.3421% | PASS |
| LOG-07 | 3.501518 | 3.501518 | PASS |
| LOG-08 | 2.935625 | 2.935625 | PASS |
| LOG-09 | 0.565893 | 0.565893 | PASS |
| LOG-10 | 18.6368% | 18.6368% | PASS |
| LOG-11 | 24.0504% | 24.0504% | PASS |
| COM-01 | 180519 | 180519 | PASS |
| COM-02 | 384079 | 384079 | PASS |
| COM-03 | 36784735.01340342 | 36784735.01337981 | PASS |
| COM-04 | 3730378.402592481 | 3730378.4025925547 | PASS |
| COM-05 | 33054402.38023793 | 33054402.380216822 | PASS |
| COM-06 | 3966902.9740503156 | 3966902.9740503593 | PASS |

### Financial Reconciliation Differences

| KPI ID | Difference | Absolute Tolerance | Status |
|---|---:|---:|---|
| COM-03 | -0.00002361088991165161 | 0.0001 | PASS |
| COM-04 | 7.35744833946228e-8 | 0.0001 | PASS |
| COM-05 | -0.000021107494831085205 | 0.0001 | PASS |
| COM-06 | 4.377216100692749e-8 | 0.0001 | PASS |

### Reconciliation Summary

- Logistics KPIs: 11/11 passed.
- Commercial KPIs: 6/6 passed.
- Total baseline reconciliation: 17/17 passed.
- Financial absolute tolerance: 0.0001 source units.
- Maximum observed absolute financial difference:
  0.00002361088991165161.
- All count measures reconciled exactly.
- All rounded rates and duration averages matched
  the SQL reference values.

Rates were converted to the SQL percentage scale
and rounded to four decimal places for comparison.

Duration averages were rounded to six decimal places
for comparison.

Underlying DAX measures retain numerical precision.

## 7. Phase 7.5 Core Measure Metadata Validation

| Property | Expected | Actual | Status |
|---|---:|---:|---|
| FactLogistics measures | 11 | 11 | PASS |
| FactCommercial measures | 6 | 6 | PASS |
| Total core measures | 17 | 17 | PASS |
| Visible measures | 17 | 17 | PASS |
| Correct display folders | 17 | 17 | PASS |
| Correct format strings | 17 | 17 | PASS |
| Measure error messages | 0 | 0 | PASS |

### Format Configuration

| Format Category | Format String | Measure Count | Status |
|---|---|---:|---|
| Whole numbers | #,##0 | 6 | PASS |
| Percentages | 0.00% | 4 | PASS |
| Duration averages | 0.00 | 3 | PASS |
| Commercial amounts | #,##0.00 | 4 | PASS |
| Total | | 17 | PASS |

All 17 original core measures are visible and organized within
the Core KPIs display folder. See Section 15 for the additional measure folders.

No currency symbol is assigned to commercial amounts.

## 8. Implementation Issues and Resolution

### TMDL Measure Reference Diagnostics

Core measures were created through TMDL scripting.

The TMDL editor initially reported nine unresolved
measure reference diagnostics.

Script application succeeded.

Subsequent validation confirmed that all 17 measures
were created and all dependent calculations evaluated
successfully.

The exact cause of the initial editor diagnostics
was not independently established.

### Measure Format Metadata Discrepancy

INFO.VIEW.MEASURES returned empty FormatString values
in the observed Power BI environment.

INFO.MEASURES returned the correct static format strings
for all 17 measures.

The formatting validation query was revised to use
INFO.MEASURES.

The corrected query also validated display folders,
measure visibility and error messages.

Corrected measure metadata validation: 17/17 PASS.

The exact cause of the metadata discrepancy has not
been established.

## 9. Phase 7.5 Core Validation Summary

| Validation Group | Passed | Failed | Total |
|---|---:|---:|---:|
| Core KPI baseline reconciliation | 17 | 0 | 17 |
| Corrected measure metadata validation | 17 | 0 | 17 |
| Total | 34 | 0 | 34 |

All final core KPI validation checks passed.

Intermediate diagnostic failures were investigated
and are documented in the implementation issues section.

## 10. Semantic Model Integration

The measures operate within the validated fact
constellation model.

- FactLogistics contains order-level calculations.
- FactCommercial contains order-item-level calculations.
- Shared dimensions filter both fact tables.
- DimProduct directly filters FactCommercial only.
- Order-date relationships are active by default.
- Shipping-date relationships are inactive by default.
- No direct fact-to-fact relationship is used.
- Raw fact columns remain hidden in report view.

Product-filtered logistics calculations must use
controlled distinct parent-order membership.

Alternative shipping-date calculations use USERELATIONSHIP. Both fact date roles are switched for shipping-date logistics wrappers so product membership remains consistent. See Section 15 for the implemented scope.

## 11. Reproducibility and Version Control

Power BI project entry point:

    powerbi/ShipSense360.pbip

Applied core and advanced measure definitions are stored in:

    powerbi/ShipSense360.SemanticModel/definition/tables/FactLogistics.tmdl
    powerbi/ShipSense360.SemanticModel/definition/tables/FactCommercial.tmdl

DAX validation queries are stored in:

    powerbi/ShipSense360.SemanticModel/DAXQueries/

TMDL implementation scripts are stored in:

    powerbi/ShipSense360.SemanticModel/TMDLScripts/

The actual semantic model definitions are the
authoritative implementation of the applied measures.

Saved editor scripts provide additional implementation
and validation evidence.

The Phase 7.5 script inventory audit and Phase 7.6 filename review are complete. The current target inventory is 26 DAX queries (19 official and seven diagnostic) and six TMDL scripts. The final Phase 7.7 saved-file inventory and staged review are pending.

## 12. Limitations

- The original Phase 7.5 baseline covers the unfiltered snapshot; Phase 7.7 adds representative filtered and empty-population comparisons for all current measures.
- Representative reconciliation is not exhaustive across all possible filter combinations, and future snapshots require revalidation.
- Product-aware logistics wrappers cover the 11 core logistics measures; shipping-date wrappers cover the 17 core KPIs. Other advanced measures do not automatically gain these behaviors.
- Contribution denominators remove the whole designated dimension, not the current visual selection.
- Full calendar selection does not prove complete data collection; historical 2018 coverage is partial.
- Full refresh and performance validation remain pending.
- Source timestamps do not establish confirmed final
  customer delivery.
- Financial currency and accounting recognition have
  not been independently established.
- Historical repository privacy restrictions remain
  outstanding.
- Re-execution evidence for some reconstructed Phase 7.3 and 7.4 queries remains unrecorded.
- Evidence finalization and staged review remain pending for Phase 7.7.

## 13. References

- Phase 5 Business KPI Dictionary
- sql/queries/09_kpi_reference_baseline.sql
- reports/sql_analytics/kpi_reference_baseline.csv
- reports/powerbi/data_preparation_checkpoint.md
- reports/powerbi/relationship_validation.md
- Power BI semantic model TMDL definitions
- reports/powerbi/advanced_measure_validation.md
- reports/powerbi/sql_dax_reconciliation_report.md
- reports/powerbi/sql_dax_reconciliation.csv (generated during finalization)

## 14. Next Milestone

Phase 7.6 advanced descriptive measures were implemented, validated and committed locally as `04ea545`. Phase 7.7 independent SQL-to-DAX comparisons have passed; finalize evidence and the local Git checkpoint before advancing to Phase 7.8 - Report Design and Navigation.

Statistical modelling, machine learning and forecasting remain outside the ShipSense 360 V3.0 scope.

## 15. Advanced Descriptive DAX Measures (Phase 7.6)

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

### 15.1 Supporting Logistics Measures

Home table: FactLogistics. Display folder: Supporting KPIs.

| ID | Measure | Calculation | Format |
|---|---|---|---|
| LOG-A01 | On-Schedule Orders | COALESCE(SUM(FactLogistics[on_schedule_order_count]), 0) | #,##0 |
| LOG-A02 | Early Orders | COALESCE(SUM(FactLogistics[early_order_count]), 0) | #,##0 |
| LOG-A03 | Consistent Cancelled Orders | COALESCE(SUM(FactLogistics[consistent_cancelled_order_count]), 0) | #,##0 |
| LOG-A04 | Unknown Outcome Orders | COALESCE(SUM(FactLogistics[unknown_outcome_order_count]), 0) | #,##0 |
| LOG-A05 | Conflicting Outcome Orders | COALESCE(SUM(FactLogistics[conflicting_outcome_order_count]), 0) | #,##0 |
| LOG-A06 | Total Actual Shipping Days | SUM(FactLogistics[eligible_actual_shipping_days]) | #,##0 |
| LOG-A07 | Total Scheduled Shipping Days | SUM(FactLogistics[eligible_scheduled_shipping_days]) | #,##0 |
| LOG-A08 | Total Shipping Days Difference | SUM(FactLogistics[eligible_shipping_days_difference]) | #,##0 |

Count measures return zero for empty populations. Eligible duration sums return BLANK when no qualifying duration values exist. Duration difference is signed actual minus scheduled.

### 15.2 Delay Severity

Home table: FactLogistics. Display folder: Delay Severity.

| ID | Measure | Calculation | Format |
|---|---|---|---|
| LOG-A09 | Severe Late Orders | CALCULATE([Late Orders], KEEPFILTERS(FactLogistics[eligible_shipping_days_difference] >= 3)) | #,##0 |
| LOG-A10 | Positive Delay Days | Sum eligible signed differences for late orders with positive differences; zero if eligible orders exist but none qualify, otherwise BLANK if no eligible orders | #,##0 |
| LOG-A11 | Severe Late Share | DIVIDE([Severe Late Orders], [Late Orders]) | 0.00% |

The severe threshold is three calendar days above schedule. Severe Late Share is a share of late orders, not all orders. The Positive Delay Days implementation is:

```dax
IF(
    [Eligible Orders] = 0,
    BLANK(),
    COALESCE(
        CALCULATE(
            [Total Shipping Days Difference],
            KEEPFILTERS(FactLogistics[late_order_count] = 1),
            KEEPFILTERS(FactLogistics[eligible_shipping_days_difference] > 0)
        ),
        0
    )
)
```

### 15.3 Commercial Efficiency

Home table: FactCommercial. Display folder: Commercial Efficiency.

| ID | Measure | Calculation | Format |
|---|---|---|---|
| COM-A01 | Distinct Commercial Orders | COALESCE(DISTINCTCOUNT(FactCommercial[order_id]), 0) | #,##0 |
| COM-A02 | Recorded Discount-to-Sales Ratio | DIVIDE([Recorded Discount Amount], [Recorded Line Sales]) | 0.00% |
| COM-A03 | Recorded Profit-to-Net Ratio | DIVIDE([Recorded Item Profit], [Recorded Net Amount]) | 0.00% |
| COM-A04 | Average Recorded Sales per Order | DIVIDE([Recorded Line Sales], [Distinct Commercial Orders]) | #,##0.00 |
| COM-A05 | Average Recorded Profit per Order | DIVIDE([Recorded Item Profit], [Distinct Commercial Orders]) | #,##0.00 |

Distinct orders follow the current commercial population. Financial measures represent recorded amounts only and do not imply an accounting currency or realized profit. Ratios are calculated from aggregate numerators and denominators, not averages of reported item-level rates.

### 15.4 Profitability Diagnostics

Home table: FactCommercial. Display folder: Profitability Diagnostics.

| ID | Measure | Calculation | Format |
|---|---|---|---|
| COM-A06 | Negative-Profit Items | CALCULATE([Total Order Items], KEEPFILTERS(FactCommercial[recorded_item_profit] < 0)) | #,##0 |
| COM-A07 | Negative-Profit Item Rate | DIVIDE([Negative-Profit Items], [Total Order Items]) | 0.00% |
| COM-A08 | Positive Recorded Profit | Sum positive recorded_item_profit values | #,##0.00 |
| COM-A09 | Absolute Negative Profit | Negate the sum of negative recorded_item_profit values | #,##0.00 |
| COM-A10 | Positive Profit Offset Ratio | DIVIDE([Absolute Negative Profit], [Positive Recorded Profit]) | 0.00% |

Positive Recorded Profit and Absolute Negative Profit return BLANK when the item population is empty. For a nonempty item population without matching positive or negative amounts, the relevant component is zero. Their implemented expressions are:

```dax
-- Positive Recorded Profit
IF(
    [Total Order Items] = 0,
    BLANK(),
    COALESCE(
        CALCULATE([Recorded Item Profit], KEEPFILTERS(FactCommercial[recorded_item_profit] > 0)),
        0
    )
)

-- Absolute Negative Profit
IF(
    [Total Order Items] = 0,
    BLANK(),
    -COALESCE(
        CALCULATE([Recorded Item Profit], KEEPFILTERS(FactCommercial[recorded_item_profit] < 0)),
        0
    )
)
```

Positive recorded profit minus absolute negative profit reconciles to recorded item profit, subject to numerical precision.

### 15.5 Product-Aware Logistics

Home table: FactLogistics. Display folder: Product-Aware Logistics. Each wrapper corresponds to one core logistics KPI and preserves its format.

| Measure | Core measure ID | Format |
|---|---|---|
| Product-Aware Total Orders | LOG-01 | #,##0 |
| Product-Aware Eligible Orders | LOG-02 | #,##0 |
| Product-Aware Late Orders | LOG-03 | #,##0 |
| Product-Aware Late Fulfillment Rate | LOG-04 | 0.00% |
| Product-Aware Cancelled Orders | LOG-05 | #,##0 |
| Product-Aware Cancellation Rate | LOG-06 | 0.00% |
| Product-Aware Average Actual Shipping Days | LOG-07 | 0.00 |
| Product-Aware Average Scheduled Shipping Days | LOG-08 | 0.00 |
| Product-Aware Average Shipping Days Difference | LOG-09 | 0.00 |
| Product-Aware On-Schedule Rate | LOG-10 | 0.00% |
| Product-Aware Early Fulfillment Rate | LOG-11 | 0.00% |

The ordinary dimension relationship filters FactCommercial only. The product-aware wrapper pattern is:

```dax
IF(
    ISFILTERED(DimProduct),
    CALCULATE(
        [Total Orders],
        KEEPFILTERS(
            TREATAS(DISTINCT(FactCommercial[order_id]), FactLogistics[order_id])
        )
    ),
    [Total Orders]
)
```

Apply the equivalent pattern to eligible, late and cancelled counts, duration averages, on-schedule rate and early fulfillment rate. Late fulfillment and cancellation rates are recomputed from the corresponding product-aware count measures using DIVIDE. This is a controlled virtual filter, not a physical fact-to-fact relationship. Product group counts are non-additive across overlapping parent orders. Direct filters on commercial fact columns are not a substitute for filtering DimProduct.

### 15.6 Alternative Shipping-Date KPIs

Display folder: Shipping Date KPIs. Logistics wrappers belong to FactLogistics and commercial wrappers belong to FactCommercial.

| Measure | Home table | Core measure ID | Format |
|---|---|---|---|
| Shipping Date - Total Orders | FactLogistics | LOG-01 | #,##0 |
| Shipping Date - Eligible Orders | FactLogistics | LOG-02 | #,##0 |
| Shipping Date - Late Orders | FactLogistics | LOG-03 | #,##0 |
| Shipping Date - Late Fulfillment Rate | FactLogistics | LOG-04 | 0.00% |
| Shipping Date - Cancelled Orders | FactLogistics | LOG-05 | #,##0 |
| Shipping Date - Cancellation Rate | FactLogistics | LOG-06 | 0.00% |
| Shipping Date - Average Actual Shipping Days | FactLogistics | LOG-07 | 0.00 |
| Shipping Date - Average Scheduled Shipping Days | FactLogistics | LOG-08 | 0.00 |
| Shipping Date - Average Shipping Days Difference | FactLogistics | LOG-09 | 0.00 |
| Shipping Date - On-Schedule Rate | FactLogistics | LOG-10 | 0.00% |
| Shipping Date - Early Fulfillment Rate | FactLogistics | LOG-11 | 0.00% |
| Shipping Date - Total Order Items | FactCommercial | COM-01 | #,##0 |
| Shipping Date - Total Quantity | FactCommercial | COM-02 | #,##0 |
| Shipping Date - Recorded Line Sales | FactCommercial | COM-03 | #,##0.00 |
| Shipping Date - Recorded Discount Amount | FactCommercial | COM-04 | #,##0.00 |
| Shipping Date - Recorded Net Amount | FactCommercial | COM-05 | #,##0.00 |
| Shipping Date - Recorded Item Profit | FactCommercial | COM-06 | #,##0.00 |

The logistics wrapper pattern switches both fact date relationships:

```dax
CALCULATE(
    [Product-Aware Total Orders],
    USERELATIONSHIP(FactLogistics[shipping_date], DimDate[full_date]),
    USERELATIONSHIP(FactCommercial[shipping_date], DimDate[full_date])
)
```

Late fulfillment and cancellation rates are recomputed from the corresponding shipping-date counts. The commercial wrapper pattern activates its own shipping-date relationship, for example:

```dax
CALCULATE(
    [Recorded Line Sales],
    USERELATIONSHIP(FactCommercial[shipping_date], DimDate[full_date])
)
```

Order-date relationships remain active by default. Both product and date filtering must be applied consistently. Only the 17 core KPIs have explicit shipping-date wrappers.

### 15.7 Contribution Analysis

Display folder: Contribution Analysis. Format: 0.00% for every measure.

| ID | Measure | Home table | Calculation |
|---|---|---|---|
| EXT-01 | Order Share of All Geographies | FactLogistics | DIVIDE([Product-Aware Total Orders], CALCULATE([Product-Aware Total Orders], REMOVEFILTERS(DimDestination))) |
| EXT-02 | Late Order Share of All Geographies | FactLogistics | DIVIDE([Product-Aware Late Orders], CALCULATE([Product-Aware Late Orders], REMOVEFILTERS(DimDestination))) |
| EXT-03 | Recorded Sales Share of All Products | FactCommercial | DIVIDE([Recorded Line Sales], CALCULATE([Recorded Line Sales], REMOVEFILTERS(DimProduct))) |
| EXT-04 | Recorded Sales Share of All Geographies | FactCommercial | DIVIDE([Recorded Line Sales], CALCULATE([Recorded Line Sales], REMOVEFILTERS(DimDestination))) |

The denominator removes the entire designated dimension and preserves other applicable context. It represents all relevant dimension members, not the visual's selected subtotal. Undefined or absent numerators/denominators return BLANK as implemented. Product-aware order shares may be non-additive across overlapping product populations.

### 15.8 Order Composition

Home table: FactCommercial. Display folder: Order Composition.

| ID | Measure | Calculation | Format |
|---|---|---|---|
| COM-C01 | Items per Commercial Order | DIVIDE([Total Order Items], [Distinct Commercial Orders]) | 0.00 |
| COM-C02 | Units per Commercial Order | DIVIDE([Total Quantity], [Distinct Commercial Orders]) | 0.00 |
| COM-C03 | Units per Item | DIVIDE([Total Quantity], [Total Order Items]) | 0.00 |
| COM-C04 | Recorded Sales per Unit | DIVIDE([Recorded Line Sales], [Total Quantity]) | #,##0.00 |

These ratios describe the selected commercial population, not a prediction or an assumed per-unit accounting price.

### 15.9 Monthly Comparisons

Display folder: Monthly Comparisons. All four measures use the order-date role.

| ID | Measure | Home table | Calculation | Format |
|---|---|---|---|---|
| EXT-05 | Previous Month Orders | FactLogistics | Product-aware orders in the preceding calendar month, subject to selection and activity guards | #,##0 |
| EXT-06 | Orders MoM Change | FactLogistics | DIVIDE([Product-Aware Total Orders] - [Previous Month Orders], [Previous Month Orders]) when previous orders are not BLANK | 0.00% |
| EXT-07 | Previous Month Recorded Sales | FactCommercial | Recorded line sales in the preceding calendar month, subject to selection and activity guards | #,##0.00 |
| EXT-08 | Recorded Sales MoM Change | FactCommercial | DIVIDE([Recorded Line Sales] - [Previous Month Recorded Sales], [Previous Month Recorded Sales]) when previous sales are not BLANK | 0.00% |

Both previous-month measures require exactly one complete selected calendar month using Month Start and the number of selected dates. The order comparison also requires current product-aware orders and positive previous orders; the sales comparison requires current item activity and an available previous recorded sales sum. Previous-period evaluation replaces date filters while retaining other applicable filters. A zero denominator remains undefined. Partial-month, multi-month, first-observed-month and empty current contexts are suppressed as applicable. Full calendar-month selection does not prove complete dataset coverage.

Example previous-order expression:

```dax
VAR CurrentMonth = SELECTEDVALUE(DimDate[Month Start])
RETURN
    IF(
        NOT ISBLANK(CurrentMonth),
        IF(
            COUNTROWS(VALUES(DimDate[full_date])) = DAY(EOMONTH(CurrentMonth, 0))
                && [Product-Aware Total Orders] > 0,
            VAR PreviousOrders =
                CALCULATE(
                    [Product-Aware Total Orders],
                    FILTER(
                        ALL(DimDate),
                        DimDate[full_date] >= EOMONTH(CurrentMonth, -2) + 1
                            && DimDate[full_date] < CurrentMonth
                    )
                )
            RETURN IF(PreviousOrders > 0, PreviousOrders)
        )
    )
```

### 15.10 Phase 7.6 validation evidence

| Validation | Result |
|---|---|
| Advanced business measures | 21/21 PASS |
| Reconciliation identities | 5/5 PASS |
| Controlled product and date filtering | 14/14 PASS |
| Contribution and historical comparisons | 22/22 PASS |
| Total advanced numerical checks | 62/62 PASS |
| Complete measure metadata | 78/78 PASS |
| Original core metadata regression | 17/17 PASS |

The final metadata check covers names, home tables, folders, static formats, visibility and reported errors; no unexpected measures were found. Phase 7.6 editor diagnostics were observed before successful TMDL application. Their exact cause was not established. Some advanced reference values use rounded EDA presentation precision. These numerical checks and metadata checks are separate from the independent Phase 7.7 comparisons.

Implementation references: TMDL scripts 04, 05 and 06; DAX queries 12 through 17 and revised query 11; `reports/powerbi/advanced_measure_validation.md`. Applied table definitions remain authoritative.

## 16. Phase 7.7 - Independent SQL-to-DAX Reconciliation

All 78 distinct measure names were evaluated against PostgreSQL under representative equivalent filter contexts. No existing measure definition required modification during this reconciliation.

| Validation | Main batch | Extended batch | Total |
|---|---:|---:|---:|
| Scenario IDs | 17 | 11 | 28 |
| Numeric comparisons passed | 491 | 52 | 543 |
| NULL/BLANK parity passed | 93 | 40 | 133 |
| Total passed | 584 | 92 | 676 |
| Failed | 0 | 0 | 0 |

The main batch covers 70 distinct measure names. The extended batch covers 12 names, including four previously tested core measures and eight additional contribution/monthly measures. Total distinct coverage is 78/78.

| Metric type | Absolute tolerance |
|---|---:|
| Counts, quantity, integer durations | 0 |
| Rates, ratios and non-financial averages | 0.000000001 |
| Financial amounts and financial efficiency amounts | 0.0001 |
| SQL NULL versus DAX BLANK | Exact parity |

Rates are compared on the fractional scale. Python validates matching scenario/metric keys, filter metadata, measure names and tolerances using Decimal values. Maximum absolute financial differences were 0.000023620 and 0.000000059 source units, within the approved tolerance. Both Python processes and extended SQL returned exit code 0. The main SQL exit status was overwritten by a mistyped command; its preconditions and complete export were verified.

Validated behavior includes unfiltered and shared dimension contexts, product and category membership, category overlap, alternative shipping dates, empty and nonempty combined filters, zero eligible-order populations, conditional aggregates, contribution denominators, previous-month calculations and partial/multiple-month BLANK behavior. The combined Electronics categories contain 3,061 distinct orders rather than 3,107, illustrating non-additivity. February 2018 has zero order-date orders and 248 shipping-date orders. The cancelled population has 2,855 orders and zero eligible orders, so its late fulfillment rate is undefined rather than zero. The nonempty combined Europe, Standard Class and Consumer context contains 5,744 orders, 5,515 eligible and 2,248 late orders.

Reproduction and evidence references:

- `sql/queries/24_powerbi_sql_reference.sql`
- `sql/queries/25_powerbi_sql_extended_reference.sql`
- `powerbi/ShipSense360.SemanticModel/DAXQueries/18_P77_DAX_Reference_Export.dax`
- `powerbi/ShipSense360.SemanticModel/DAXQueries/19_P77_Extended_DAX_Reference_Export.dax`
- `powerbi/reconcile_sql_dax.py`
- `powerbi/reconcile_sql_dax_extended.py`
- `powerbi/finalize_sql_dax_evidence.py`
- `reports/powerbi/sql_dax_reconciliation_report.md`
- `reports/powerbi/sql_dax_reconciliation.csv` (generated during finalization)

Retain the detailed comparison files outside the repository because some test populations contain only one order. The repository evidence is a scenario-level summary, not detailed financial results. Evidence finalization and local Git checkpoint are pending. Representative validation does not certify every possible filter context, future snapshot, full refresh, visual interaction or source data completeness. Historical repository privacy clearance is also outstanding.

Next milestone: Phase 7.8 - Report Design and Navigation.
