
# ShipSense 360 - Advanced DAX Measure Validation

## 1. Document Control

| Attribute | Value |
|---|---|
| Project Version | V3.0 |
| Phase | 7.6 - Advanced Descriptive DAX |
| Validation Date | 2026-12-10 |
| Previous Git Checkpoint | 939cd4e |
| Existing Core Measures | 17 |
| Additional Measures | 61 |
| Total Measures | 78 |
| Numerical Validation | PASS |
| Final Metadata Validation | PASS |

## 2. Objective

Extend the validated core business measures with
descriptive operational and commercial analytics,
controlled product filtering, alternative date roles,
contribution analysis and historical period comparisons.

Preserve the existing fact grains, physical relationships,
business KPI contracts and financial precision.

## 3. Implementation Inventory

| Measure Group | Count |
|---|---:|
| Core KPIs | 17 |
| Supporting KPIs | 8 |
| Delay Severity | 3 |
| Commercial Efficiency | 5 |
| Profitability Diagnostics | 5 |
| Product-Aware Logistics | 11 |
| Shipping Date KPIs | 17 |
| Contribution Analysis | 4 |
| Order Composition | 4 |
| Monthly Comparisons | 4 |
| Total | 78 |

Home table distribution:

- FactLogistics: 48 measures.
- FactCommercial: 30 measures.

## 4. Phase 7.6A - Advanced Business Measures

### Supporting Logistics

| Measure | Validated Result |
|---|---:|
| On-Schedule Orders | 11722 |
| Early Orders | 15127 |
| Consistent Cancelled Orders | 2855 |
| Unknown Outcome Orders | 0 |
| Conflicting Outcome Orders | 0 |
| Total Actual Shipping Days | 220235 |
| Total Scheduled Shipping Days | 184642 |
| Total Shipping Days Difference | 35593 |

### Delay Severity

| Measure | Validated Result |
|---|---:|
| Severe Late Orders | 4908 |
| Positive Delay Days | 58330 |
| Severe Late Share | 13.6152% |

Severe late orders are eligible late orders exceeding
the scheduled shipping duration by at least three
calendar days.

Severe Late Share uses late orders as its denominator.

### Commercial Efficiency and Profitability

| Measure | Validated Result |
|---|---:|
| Distinct Commercial Orders | 65752 |
| Recorded Discount-to-Sales Ratio | 10.1411% |
| Recorded Profit-to-Net Ratio | 12.0011% |
| Average Recorded Sales per Order | 559.4466 |
| Average Recorded Profit per Order | 60.3313 |
| Negative-Profit Items | 33784 |
| Negative-Profit Item Rate | 18.7149% |
| Positive Recorded Profit | 7850450.3198 |
| Absolute Negative Profit | 3883547.3458 |
| Positive Profit Offset Ratio | 49.4691% |

Financial values are expressed in source amount units.

Displayed financial components and ratios use the
reference EDA presentation precision.

### Reconciliation Identities

| Check | Result |
|---|---|
| Order population partition | PASS |
| Eligible outcome partition | PASS |
| Shipping duration reconciliation | PASS |
| Eligible fulfillment rate total | PASS |
| Recorded profit decomposition | PASS |

Observed profit decomposition difference:

    -5.3551048040390015e-8

Approved financial tolerance:

    0.0001

Advanced measure validation: 21/21 PASS.

Reconciliation identities: 5/5 PASS.

## 5. Phase 7.6B - Controlled Product and Date Filtering

### Product Membership

DimProduct directly filters FactCommercial only.

Product-aware logistics measures use DISTINCT order
identifiers from the filtered commercial fact and
TREATAS to apply parent-order membership to FactLogistics.

KEEPFILTERS preserves existing applicable filters.

No direct fact-to-fact relationship or unrestricted
bidirectional filtering is introduced.

Product-level distinct order counts are non-additive
across overlapping product populations.

### Alternative Date Roles

Order date remains the default reporting date.

Shipping-date measures use USERELATIONSHIP to activate
the existing inactive shipping-date relationships.

Product-aware shipping-date logistics calculations
switch the date role on both fact tables.

### Validation Results

| Validation | Actual | Expected | Status |
|---|---:|---:|---|
| Product-filtered orders | 63 | 63 | PASS |
| Product-filtered eligible orders | 62 | 62 | PASS |
| Product-filtered late orders | 37 | 37 | PASS |
| Product-filtered late rate | 0.5967741935483871 | 0.5967741935483871 | PASS |
| Unfiltered product-aware orders | 65752 | 65752 | PASS |
| Ordinary logistics product isolation | 65752 | 65752 | PASS |
| February 2018 order-date orders | 0 | 0 | PASS |
| February 2018 shipping-date orders | 248 | 248 | PASS |
| February 2018 shipping-date items | 248 | 248 | PASS |
| February 2018 shipping-date sales | 52550.661759260016 | 52550.661759260016 | PASS |
| Combined product and shipping-date orders | 1 | 1 | PASS |
| Empty product population count | 0 | 0 | PASS |
| Empty product population rate is BLANK | True | True | PASS |
| Empty order-date amount is BLANK | True | True | PASS |

Total: 14/14 PASS.

These representative checks compare measure results
with direct fact-column filters and verified reference
counts within the imported semantic model.

## 6. Phase 7.6C - Contribution and Historical Trends

### Contribution Analysis

Contribution measures remove the relevant product or
destination dimension filters from the denominator
while preserving other applicable filters.

These measures represent shares of all dimension
members within the remaining filter context.

### Order Composition

| Measure | Validated Result |
|---|---:|
| Items per Commercial Order | 2.745452609806546 |
| Units per Commercial Order | 5.841328020440443 |
| Units per Item | 2.127637533999191 |
| Recorded Sales per Unit | 95.77387728404783 |

### Historical Monthly Comparison

| Measure | Validated Result |
|---|---:|
| December 2017 Orders | 2124 |
| January 2018 Orders | 2123 |
| January Orders MoM Change | -0.0470809793% |
| December 2017 Recorded Sales | 503910.8173430205 |
| January Recorded Sales MoM Change | -34.1847597348% |

Order volume remained nearly unchanged while recorded
sales declined substantially between these months.

This is a descriptive historical observation and
does not establish a causal explanation.

### Monthly Comparison Rules

- Use the order-date reporting basis.
- Require exactly one full calendar month in context.
- Require recorded activity in the current period.
- Return BLANK for unavailable previous-period values.
- Return BLANK for undefined change rates.
- Suppress partial-month and multi-month comparisons.

A full calendar selection does not independently
establish complete historical observation coverage.

### Additional Validation

- Unfiltered contribution shares: PASS.
- Filtered product and geographic shares: PASS.
- Order composition measures: PASS.
- Previous-month values and changes: PASS.
- First observed month BLANK behavior: PASS.
- Empty observed period BLANK behavior: PASS.
- Partial-month BLANK behavior: PASS.
- Multiple-month BLANK behavior: PASS.
- November 2017 to January 2018 order composition: PASS.

Total: 22/22 PASS.

## 7. Final Validation Summary

| Validation Group | Passed | Failed |
|---|---:|---:|
| Advanced business measures | 21 | 0 |
| Reconciliation identities | 5 | 0 |
| Product and date filtering | 14 | 0 |
| Contribution and trends | 22 | 0 |
| Total numerical checks | 62 | 0 |

### Final Measure Metadata

| Property | Result |
|---|---:|
| Expected measures | 78 |
| Actual measures | 78 |
| Passed measures | 78 |
| Failed measures | 0 |
| Unexpected measures | 0 |

Final metadata validation: PASS.

The metadata checks cover measure names, home tables,
display folders, static format strings, visibility
and reported measure error messages.

Numerical and metadata validations represent different
test scopes and are not independent SQL comparisons.

## 8. Implementation Diagnostics

The Phase 7.6A TMDL editor reported seven unresolved
measure reference diagnostics.

TMDL script application succeeded.

All subsequent advanced measure calculations and
reconciliation identities passed.

The exact cause of the initial editor diagnostics
was not independently established.

## 9. Reproducible Script Inventory

### TMDL Implementation Scripts

- 04_P76A_Create_Advanced_Measures.tmdl
- 05_P76B_Create_Filter_And_Date_Measures.tmdl
- 06_P76C_Create_Contribution_And_Trend_Measures.tmdl

### DAX Validation Queries

- 12_P76A_Advanced_Measure_Validation.dax
- 13_P76A_Measure_Inventory.dax
- 14_P76A_Reconciliation_Identities.dax
- 15_P76B_Filter_And_Date_Validation.dax
- 16_P76C_Contribution_And_Trend_Validation.dax
- 17_P76_Final_Measure_Metadata_Validation.dax

### Total Saved Inventory

- Official DAX queries: 17.
- Diagnostic DAX queries: 7.
- Total DAX queries: 24.
- TMDL implementation scripts: 6.

All expected filenames were observed in the final
Phase 7.6 directory listing.

## 10. Analytical Limitations

- Representative internal DAX validation does not
  establish exhaustive SQL-to-DAX reconciliation.
- Selected advanced financial checks use rounded
  reference EDA values.
- Conditional amount and delay measures return zero
  for applicable populations without qualifying
  records and BLANK for empty relevant populations.
- The conditional aggregate semantics require
  explicit SQL reconciliation.
- Product-aware wrappers cover the 11 core logistics
  KPIs rather than every supporting logistics measure.
- Shipping-date wrappers cover the 17 core KPIs.
- Contributions remove entire relevant dimension
  filters rather than using visual selection totals.
- Historical data collection completeness is not
  independently established.
- Financial currency and accounting recognition are
  not independently established.
- Shipping dates do not confirm final customer delivery.
- Full-model refresh and performance testing remain
  pending.
- Historical repository privacy review remains pending.
- Some reconstructed Phase 7.3 and 7.4 validation query
  re-execution results have not been separately recorded.
