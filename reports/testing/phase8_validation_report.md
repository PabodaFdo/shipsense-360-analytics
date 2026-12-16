

\# ShipSense 360 - Testing and Quality Assurance



\## 1. Validation Overview



Validation date: 2026-12-16



Project scope: Version 3.0



Objective:

Verify data quality, ETL reliability, warehouse

integrity, analytical accuracy and report

functionality before portfolio release.



\## 2. Test Environment



\- Windows 11

\- Python 3.13.13

\- PostgreSQL 18.4

\- Pytest 9.2.0

\- Power BI Desktop

\- 8 GB RAM



\## 3. Automated Python Testing



| Category | Passed | Required |

|---|---:|---:|

| Offline testing | 118 | 118 |

| Batch management integration | 9 | 9 |

| Dimension integration | 4 | 4 |

| Order fact integration | 4 | 4 |

| Item fact integration | 7 | 7 |

| Staging integration | 4 | 4 |

| Reconciliation integration | 6 | 6 |

| Pipeline recovery and replay | 2 | 2 |

| Total required | 154 | 154 |



Required test pass rate: 100%.



The results are consolidated from multiple test

executions rather than one uninterrupted run.



One optional full historical incremental simulation

test was deferred under the revised project scope.



\## 4. Database Test Isolation



A shared Pytest fixture provisions disposable

PostgreSQL databases using the six existing

warehouse initialization scripts.



Safety controls include:



\- Local PostgreSQL connection restriction.

\- Strict generated database name validation.

\- Explicit connection target verification.

\- In-memory adaptation of SQL database guards.

\- Initial warehouse state verification.

\- Rollback-protected integration transactions.

\- Automatic disposable database cleanup.



Original production SQL scripts and application

configuration remain unchanged.



Remaining temporary test databases: 0.



\## 5. Defects Identified and Resolved



| Issue | Resolution |

|---|---|

| Tests depended on an empty main warehouse | Isolated database provisioning |

| Incremental test fixture import failed | Shared fixture discovery |

| Schema database guards rejected test databases | In-memory guard adaptation |

| Reconciliation guard prevented the intended assertion | Test-local acceptance block adaptation |



Existing production database safety guards

were retained.



\## 6. Recovery and Repeat-load Validation



\- Failed batch audit retained: PASS.

\- Unsuccessful data changes rolled back: PASS.

\- Interrupted batch detected: PASS.

\- Explicit recovery completed: PASS.

\- Successful commits persisted across sessions: PASS.

\- Identical checksum replay skipped: PASS.

\- Duplicate fact insertion prevented: PASS.

\- Dimension and fact surrogate keys preserved: PASS.

\- Successful batch protected from recovery: PASS.

\- Independent session locking: PASS.



Committed recovery tests use a synthetic source

with two orders and three order items.



The tests exercise real PostgreSQL persistence,

transaction handling and replay behavior.



\## 7. Warehouse Integrity Regression



Original database: shipsense360.



SQL acceptance block:

sql/tests/08\_reconcile\_warehouse\_data.sql



Execution mode:

Repeatable-read, read-only transaction.



Result: PASS.



| Metric | Expected | Actual | Result |

|---|---:|---:|---|

| Order facts | 65752 | 65752 | PASS |

| Order item facts | 180519 | 180519 | PASS |

| Remaining test databases | 0 | 0 | PASS |



\## 8. Analytics Regression



| KPI | Expected | Actual | Result |

|---|---:|---:|---|

| Total orders | 65752 | 65752 | PASS |

| Eligible orders | 62897 | 62897 | PASS |

| Late orders | 36048 | 36048 | PASS |

| Cancelled orders | 2855 | 2855 | PASS |

| Order items | 180519 | 180519 | PASS |

| Quantity | 384079 | 384079 | PASS |

| Recorded line sales | 36784735.01 | 36784735.01 | PASS |

| Recorded item profit | 3966902.97 | 3966902.97 | PASS |



Financial amounts retain recorded source semantics

and are not assumed to represent recognized revenue.



\## 9. Previous Analytical Validation Evidence



| Validation | Result |

|---|---|

| Phase 5 mart and SQL validation | Passed |

| Phase 6 SQL-Python comparisons | 4853/4853 passed |

| Phase 7 SQL-DAX comparisons | 676/676 passed |

| Final dashboard KPI regression | 24/24 passed |

| Dashboard screenshots | Four captured |

| Power BI full refresh | 24 seconds; successful |

| Maximum recorded DAX duration | 107 ms |

| Maximum recorded visual duration | 1035 ms |



Previously verified evidence is reused rather than

repeating unchanged analytical workloads.



\## 10. Git Checkpoints



| Commit | Purpose |

|---|---|

| cc68847 | SQL-DAX reconciliation |

| cad31b6 | Interactive report navigation |

| a49dea0 | Power BI performance assessment |

| 7a2b089 | Final KPI validation and screenshots |

| 35416b3 | Isolated integration and recovery testing |



\## 11. Evidence Management



Detailed local evidence includes:



\- pytest\_offline.xml

\- pytest\_integration.xml

\- pytest\_remaining.xml

\- Power BI Performance Analyzer exports



Raw execution artifacts remain outside the

public repository because they may contain

local paths, hostnames or query details.



The integration XML includes an earlier failed

reconciliation assertion. The corrected assertion

subsequently passed in pytest\_remaining.xml.



\## 12. Known Limitations



\- Full historical incremental simulation deferred.

\- Integration and recovery tests use synthetic data.

\- A fresh full-source rebuild was not repeated

&#x20; during this final QA regression.

\- Performance measurements represent a local

&#x20; baseline workload.

\- Reset Filters buttons remain hidden.

&#x20; Direct bookmark selection remains available.

\- User acceptance testing is simulated.

\- No external stakeholder approval is claimed.

\- No statistical modelling, forecasting or

&#x20; machine learning is included.



\## 13. Final Acceptance



Automated Python testing: PASS.



ETL integration and recovery: PASS.



Duplicate-load prevention: PASS.



Warehouse SQL acceptance: PASS.



Analytics regression: PASS.



Dashboard KPI validation: PASS.



Reproducibility documentation: Pending final review.



Simulated UAT: PASS (18/18 criteria).

Acceptance was assessed using previously validated
SQL, EDA, Power BI and ETL evidence.

No external stakeholder approval is claimed.



Release privacy audit: Pending.



Overall release acceptance remains pending until

the remaining documentation and privacy checks

are completed.
