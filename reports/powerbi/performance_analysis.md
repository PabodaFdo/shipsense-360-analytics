

\# Power BI Performance Analysis



\## Project



ShipSense 360 - Supply Chain Intelligence \&

Business Analytics Platform



\## Validation Date



2026-12-16



\## Objective



Evaluate report responsiveness, DAX query execution,

visual processing and full data refresh performance

on the existing development environment.



\## Environment



\- Operating system: Windows 11

\- Installed memory: 8 GB RAM

\- Database: PostgreSQL

\- BI platform: Power BI Desktop

\- Storage mode: Import

\- Report pages: 4

\- Visual definitions: 90

\- DAX measures: 78

\- Fact tables: 2

\- Dimension tables: 7



\## Methodology



Performance Analyzer recordings were captured

individually for all four report pages using

Refresh visuals under the baseline filter context.



JSON exports were analyzed using Python to calculate

completed visual lifecycle event durations and

operation-level timing summaries.



A separate full data refresh was manually timed.



\## Visual Performance Results



All durations are expressed in milliseconds.



| Page | Events | Visual events | Median | Maximum |

|---|---:|---:|---:|---:|

| Executive Overview | 234 | 21 | 691 | 855 |

| Shipping Performance | 244 | 22 | 279 | 469 |

| Commercial Intelligence | 234 | 21 | 359 | 443 |

| Geographic Analysis | 245 | 22 | 423.5 | 1035 |



Total recorded events: 957



Completed visual lifecycle events: 86



\## DAX Query Performance



| Page | Query events | Median ms | Maximum ms |

|---|---:|---:|---:|

| Executive Overview | 11 | 67 | 107 |

| Shipping Performance | 11 | 14 | 32 |

| Commercial Intelligence | 11 | 11 | 67 |

| Geographic Analysis | 11 | 13 | 36 |



Total recorded DAX query events: 44



Maximum observed DAX execution duration: 107 ms.



\## Slowest Visuals



| Page | Visual | Duration ms |

|---|---|---:|

| Executive | Monthly Order Volume | 855 |

| Shipping | Regional Fulfillment Performance | 469 |

| Commercial | Product Performance Matrix | 443 |

| Geographic | Global Order Distribution | 1035 |



The geographic map was the slowest observed visual.



A resource loading event of 298 ms was recorded

on the geographic page. Resource loading and

visual processing are relevant areas for further

investigation if responsiveness deteriorates.



The measurements do not isolate a definitive

root cause.



\## Full Data Refresh



| Metric | Result |

|---|---|

| Refresh duration | 24 seconds |

| Refresh status | Successful |

| Observed system RAM usage | 6.7 GB |

| Installed RAM | 8 GB |

| Approximate memory utilization | 83.75% |



Memory usage represents an observed system-level

reading rather than measured peak memory or

Power BI process-specific consumption.



\## Post-Refresh Regression



| KPI | Expected | Status |

|---|---:|---|

| Total Orders | 65752 | PASS |

| Recorded Line Sales | 36.78M | PASS |

| Late Fulfillment Rate | 57.31% | PASS |



\## Optimization Assessment



The current report demonstrated acceptable

baseline responsiveness on the development laptop.



Existing optimization decisions include:



\- Import-mode analytical storage.

\- Separate order and order-item fact grains.

\- Shared dimensions.

\- Single-direction relationships.

\- Restricted source-column selection.

\- Disabled automatic date/time tables.

\- Conservative refresh parallelism.

\- Reusable DAX measures.

\- Aggregated analytical visuals.

\- Top N destination filtering.



No additional model restructuring or DAX rewriting

was justified by the observed results.



The existing geographic boundary resource was

retained to preserve validated destination coverage.



\## Limitations



\- Measurements represent one recorded baseline

&#x20; refresh per page.

\- Cold-cache and warm-cache benchmarks were not

&#x20; separately controlled.

\- Filtered workload performance was not benchmarked

&#x20; systematically.

\- Concurrent-user and Power BI Service performance

&#x20; were not evaluated.

\- Individual visual durations are not equivalent

&#x20; to total page loading time.

\- No measured before-and-after optimization

&#x20; improvement is claimed.

\- Raw performance exports remain outside the

&#x20; repository to protect query and filter details.



\## Conclusion



Baseline performance assessment: PASS.



Full data refresh: PASS.



Post-refresh KPI regression: PASS.



No additional performance remediation is required

for the current local baseline workload based on

the available evidence.



Future optimization should be driven by measured

performance regressions or increased workload.
