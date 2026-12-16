# ShipSense 360 - SQL-to-DAX Reconciliation

## 1. Checkpoint

| Property | Value |
|---|---|
| Project version | V3.0 |
| Phase | 7.7 - SQL-to-DAX reconciliation |
| Validation date | 2026-12-10 |
| Previous commit | 04ea545 |
| Measure coverage | 78 distinct measure names |
| Scenario IDs | 28 |
| Reconciliation result | 676/676 PASS |
| Git checkpoint | Pending evidence finalization and staged review |

The objective is to compare independent PostgreSQL aggregates with the
existing Power BI measures using equivalent populations, date roles and
filter contexts. No warehouse rebuild or semantic model changes are needed.

## 2. Method

- PostgreSQL reference scripts use the existing validated mart base views,
  approved columns, dedicated reporting role and read-only repeatable-read
  transactions.
- DAX Query View evaluates the existing measures under matching contexts.
- Parent-order membership is distinct for product-aware logistics.
- Shipping-date variants use the existing inactive date relationships.
- Python validates exact scenario/metric keys, filter metadata, measure
  names, numerical tolerances and NULL/BLANK parity using Decimal values.
- Both reference exports use an explicit NULL marker and fractional rates.
- A zero count is distinct from an undefined or absent numeric result.

| Metric type | Absolute tolerance |
|---|---:|
| Counts, units and integer duration totals | 0 |
| Rates, ratios and non-financial averages | 0.000000001 |
| Recorded financial amounts and financial efficiency amounts | 0.0001 |
| SQL NULL / DAX BLANK | Exact parity |

## 3. Actual execution results

| Validation | Main | Extended | Total |
|---|---:|---:|---:|
| Scenario IDs | 17 | 11 | 28 |
| Numeric comparisons passed | 491 | 52 | 543 |
| NULL parity comparisons passed | 93 | 40 | 133 |
| Total passed | 584 | 92 | 676 |
| Failed | 0 | 0 | 0 |

- Both Python comparison processes returned exit code 0.
- The extended PostgreSQL script returned exit code 0.
- The main PostgreSQL reference preconditions passed and the complete
  584-record export was validated. Its process exit code was not captured
  because a subsequent mistyped command overwrote the CMD error level.
- The two supplied DAX exports contain 584 and 92 records respectively,
  spanning 78 distinct measure names in total.
- Maximum observed main financial difference: 0.000023620 source units.
- Maximum observed extended financial difference: 0.000000059 source units.
- Both maxima are below the approved absolute tolerance of 0.0001.

## 4. Scenario coverage

| ID | Context | Passed / total |
|---|---|---:|
| S01 | Unfiltered baseline | 42/42 |
| S02 | Second Class | 42/42 |
| S03 | Europe | 42/42 |
| S04 | Western Europe | 42/42 |
| S05 | Consumer | 42/42 |
| S06 | Representative product | 31/31 |
| S07 | Electronics category 13 | 31/31 |
| S08 | Electronics category 37 | 31/31 |
| S09 | Both Electronics categories | 31/31 |
| S10 | January 2018 order date | 42/42 |
| S11 | February 2018 shipping date | 17/17 |
| S12 | February 2018 order date | 42/42 |
| S13 | January, Europe, Standard Class, Consumer | 42/42 |
| S14 | Unknown product key | 31/31 |
| S15 | Shipping canceled outcome | 42/42 |
| S16 | February shipping date and representative product | 17/17 |
| S17 | January 2018 shipping date | 17/17 |
| S18 | Europe, Standard Class, Consumer | 12/12 |
| S19 | Europe, Consumer, both Electronics categories | 8/8 |
| S20 | January 2018 | 8/8 |
| S21 | October 2017 | 8/8 |
| S22 | First observed month | 8/8 |
| S23 | Empty February order month | 8/8 |
| S24 | Partial January month | 8/8 |
| S25 | December and January | 8/8 |
| S26 | Unknown product | 8/8 |
| S27 | January Consumer | 8/8 |
| S28 | Unfiltered | 8/8 |

The scenario IDs represent test cases, not necessarily unique populations;
several extended cases intentionally reuse earlier contexts for new measures.
The main batch covers 70 distinct measure names. The extended batch covers
12 distinct names, including four already tested core measures and eight
additional contribution and monthly comparison measures.

## 5. Representative verified behavior

- Product membership: category 13 contains 1,113 distinct orders and
  category 37 contains 1,994. Their union contains 3,061 distinct orders.
  The overlap of 46 orders demonstrates why category order counts are
  non-additive.
- Alternative dates: February 2018 has zero order-date orders and 248
  shipping-date orders. This confirms the importance of explicit date roles.
- Cancelled population: 2,855 total orders and zero eligible orders.
  The late fulfillment rate is undefined, while cancellation rate is 100%.
- Empty combined context S13 is correctly handled by both engines.
- Non-empty combined context S18 contains 5,744 orders, 5,515 eligible
  orders and 2,248 late orders. Four core KPI comparisons also pass.
- Contribution denominators preserve other applicable filters while removing
  the designated product or geography dimension filters.
- Previous-month measures and changes reconcile in observed full-month
  contexts. First-month, empty, partial-month and multi-month comparisons
  correctly return BLANK where required.
- Conditional aggregates preserve the implemented zero versus BLANK policy
  in the tested populations.

## 6. Reproduction

From the repository root in Windows CMD, run the read-only SQL references.
Enter the reporting password only at the local prompt.

```cmd
psql -X -h localhost -p 5432 -U shipsense_bi -d shipsense360 -v ON_ERROR_STOP=1 --csv -q -P pager=off -f sql/queries/24_powerbi_sql_reference.sql -o "%TEMP%\shipsense360_p77_sql_reference.csv"
echo %ERRORLEVEL%
psql -X -h localhost -p 5432 -U shipsense_bi -d shipsense360 -v ON_ERROR_STOP=1 --csv -q -P pager=off -f sql/queries/25_powerbi_sql_extended_reference.sql -o "%TEMP%\shipsense360_p77_extended_sql.csv"
echo %ERRORLEVEL%
```

In the existing PBIP model, run these saved DAX Query View queries:

- `18_P77_DAX_Reference_Export.dax`
- `19_P77_Extended_DAX_Reference_Export.dax`

Copy the complete result grids with headers into the following UTF-8
Tab-separated text files outside the repository:

- `%TEMP%\shipsense360_p77_dax_reference.tsv`
- `%TEMP%\shipsense360_p77_extended_dax.tsv`

Run the two independent comparison scripts and then finalize evidence.

```cmd
.venv\Scripts\python.exe powerbi\reconcile_sql_dax.py
echo %ERRORLEVEL%
.venv\Scripts\python.exe powerbi\reconcile_sql_dax_extended.py
echo %ERRORLEVEL%
.venv\Scripts\python.exe powerbi\finalize_sql_dax_evidence.py
echo %ERRORLEVEL%
```

Do not use stale evidence if any command fails. The expected comparison
counts apply to the validated historical snapshot and current measure scope.

## 7. Evidence and privacy policy

The two detailed reconciliation CSV files record SQL values, DAX values,
absolute tolerances, signed differences, comparison types and status.
The finalization script re-evaluates the existing local exports, checks
that the detailed evidence matches, and verifies the 676 comparison keys,
28 scenario IDs, 78 distinct measure names and expected comparison counts.
It copies six input and evidence files to a unique local archive directory
under `%USERPROFILE%\ShipSense360-validation\phase7_7` outside the repository.

The repository evidence file is `reports/powerbi/sql_dax_reconciliation.csv`,
which contains a 28-row scenario-level summary without individual financial
or order-level results. Detailed exports include a singleton test population
and are intentionally excluded from version control and public artifacts.
Keep the local archive private; its creation is not an access-control or
historical privacy audit. Do not publish the archive or upload credentials.

The finalization script was checked using synthetic matching SQL fixtures
and the supplied DAX exports, including rejection of modified evidence.
The synthetic fixtures are not database validation evidence. Local execution
of the finalization script and staged review are required before committing.

## 8. Limitations and handoff

- Every current measure is covered by at least one representative comparison;
  not all possible filter combinations are exhaustively tested.
- Matching exported aggregate values do not prove every source row or future
  snapshot is correct. Full refresh and report interaction tests remain due.
- The comparisons use the validated historical mart definitions, not a new
  independent audit of raw data semantics.
- Data collection completeness, currency and final customer receipt are not
  independently established. Findings are descriptive, not causal.
- Some earlier reconstructed validation-query re-execution results remain
  unrecorded. Historical repository privacy clearance remains outstanding.
- No public release is authorized by these checks.

Next milestone: Phase 7.8 - report design and navigation, followed by the
four dashboard pages, interactivity, optimization and final BI validation.
