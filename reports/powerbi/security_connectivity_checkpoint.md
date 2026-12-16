
# ShipSense 360
## Phase 7.2 — Security and Connectivity Checkpoint


- **Project Version:** V3.0
- **Phase:** 7 — Power BI Business Intelligence
- **Checkpoint Date:** 2026-12-05
- **Environment:** Local Development
- **Database:** PostgreSQL 18.4
- **Status:** Technical validation completed; Git checkpoint pending.

---

## 1. Objective

Establish a controlled and reproducible connection between
Power BI Desktop and the validated ShipSense 360 PostgreSQL
analytical warehouse.

The implementation prioritizes least-privilege access,
data minimization, non-destructive validation, reproducibility,
and preservation of the existing analytical baseline.

## 2. Connection Architecture

| Component | Configuration |
|---|---|
| Client | Power BI Desktop |
| Connector | PostgreSQL database |
| Server | localhost:5432 |
| Database | shipsense360 |
| Reporting role | shipsense_bi |
| Storage mode | Import |
| Authentication | Database authentication |
| Password storage | SCRAM-SHA-256 |
| Native query function | Value.NativeQuery |
| Database function | PostgreSQL.Database |
| Query folding option | Enabled |
| TLS encryption | Disabled — local-development exception |

Power BI connects to approved analytical sources through
explicit native SQL column projections.

The administrative postgres account is not used by Power BI.

## 3. Reporting Role Configuration

The dedicated shipsense_bi role was created with the following
restricted attributes:

| Role Attribute | Configuration |
|---|---|
| LOGIN | Enabled |
| SUPERUSER | Disabled |
| CREATEDB | Disabled |
| CREATEROLE | Disabled |
| INHERIT | Disabled |
| REPLICATION | Disabled |
| BYPASSRLS | Disabled |
| Additional role memberships | None |

Database-specific session settings:

- default_transaction_read_only = on
- search_path = pg_catalog, mart, warehouse

The read-only transaction setting provides protection against
accidental writes but is not treated as an authorization boundary.

Actual access restrictions are enforced through PostgreSQL
object privileges and restricted role attributes.

Passwords are configured interactively and must never be stored
in SQL scripts, source control, or documentation.

## 4. Approved Data Sources

| Schema | Source Object | Authorized Columns |
|---|---|---:|
| mart | vw_logistics_order_base | 20 |
| mart | vw_commercial_item_base | 16 |
| warehouse | dim_date | 1 |
| warehouse | dim_destination | 4 |
| warehouse | dim_product | 7 |
| warehouse | dim_shipping_mode | 2 |
| warehouse | dim_customer_segment | 2 |
| warehouse | dim_fulfillment_outcome | 2 |
| warehouse | dim_order_status | 2 |
| Total | 9 objects | 56 |

Column-level SELECT privileges are used instead of table-level
SELECT grants.

Technical identifiers and attributes that are not required by
the approved semantic model are excluded.

The shared order_id column is retained for controlled analytical
order-membership calculations.

No direct access to underlying warehouse fact tables is granted.

## 5. Restricted Access

The reporting role is not authorized to access:

- Staging records.
- Audit records.
- Underlying warehouse fact tables.
- Unapproved columns in analytical views and dimensions.
- Customer identifiers in warehouse fact tables.
- Unrestricted projections of the two analytical base views.

No unexpected application table or column privileges were
identified for:

- INSERT
- UPDATE
- DELETE
- TRUNCATE
- REFERENCES
- TRIGGER
- MAINTAIN

No unexpected sequence privileges or accessible custom routine
privileges were identified within the inspected scope.

## 6. Schema and Database Permissions

| Schema | USAGE | CREATE |
|---|---|---|
| audit | Denied | Denied |
| mart | Allowed | Denied |
| public | Allowed | Denied |
| staging | Denied | Denied |
| warehouse | Allowed | Denied |

| Database Privilege | Result |
|---|---|
| CONNECT | Allowed |
| CREATE | Denied |
| TEMPORARY | Allowed |

Existing PUBLIC privileges were preserved.

TEMPORARY access remains available through PUBLIC. The
reporting account may therefore create temporary objects
under an appropriate transaction mode.

The security objective is to protect persistent application
data and objects, rather than prohibit every session operation.

## 7. Network Binding Hardening

The original PostgreSQL configuration exposed listeners on
all available IPv4 and IPv6 network interfaces.

### Before Hardening

- listen_addresses = '*'
- IPv4 listener: 0.0.0.0:5432
- IPv6 listener: [::]:5432

### After Hardening

- listen_addresses = 'localhost'
- IPv4 listener: 127.0.0.1:5432
- IPv6 listener: [::1]:5432
- Wildcard listeners: None observed
- Pending restart: False

The configuration was changed using:

    ALTER SYSTEM SET listen_addresses = 'localhost';

The PostgreSQL Windows service was restarted successfully.

Post-restart validation confirmed:

- Service state: RUNNING.
- PostgreSQL readiness: accepting connections.
- Runtime network binding: localhost.
- Administrator authentication: successful.
- Reporting account authentication: successful.
- Analytical source row counts: unchanged.

Existing pg_hba.conf authentication rules were preserved.

The inspected authentication configuration contained six rules,
with no parsing errors and no non-loopback TCP allow rules.

## 8. Configuration Backup and Recovery

The following configuration backups were created locally:

- postgresql.auto.conf.phase7_postchange_backup
- postgresql.conf.phase7_backup

Both backups passed byte-by-byte comparison using fc /b.

### Execution Deviation

The initial backup attempt failed because the PostgreSQL data
directory environment variable was not initialized.

ALTER SYSTEM was executed before a successful backup was obtained.

Consequently, the auto-configuration backup represents the
post-change state, not the original pre-change configuration.

The original main configuration retained the wildcard setting.

An initial service restart attempt also failed because the
Windows CMD session did not have administrative privileges.

The directory configuration and Windows privileges were
corrected before successfully restarting the service.

No recovery operation was required after the successful restart.

The post-change backup must not be treated as an original
pre-change rollback artifact.

Configuration files and backups must remain outside Git.

## 9. Positive Data Access Validation

The reporting role successfully accessed all nine approved
source objects.

### Logistics Baseline

| Metric | Validated Value |
|---|---:|
| Total source rows | 65752 |
| Total orders | 65752 |
| Distinct orders | 65752 |
| Eligible orders | 62897 |
| Late orders | 36048 |
| Cancelled orders | 2855 |
| On-schedule orders | 11722 |
| Early orders | 15127 |

All eight logistics comparisons passed.

### Commercial Baseline

| Metric | Validated Value |
|---|---:|
| Total source rows | 180519 |
| Total items | 180519 |
| Distinct parent orders | 65752 |
| Total quantity | 384079 |
| Recorded sales | 36784735.01340343 |
| Recorded discount | 3730378.402592481 |
| Recorded net amount | 33054402.38023793 |
| Recorded profit | 3966902.9740503156 |

All eight commercial comparisons passed.

The recorded sales result contained a negligible floating-point
difference relative to the existing SQL reference baseline.

The difference remained within the accepted absolute
financial tolerance of 0.0001.

No currency assumptions or financial rounding corrections
were introduced.

### Dimension Baseline

| Dimension | Validated Rows |
|---|---:|
| DimDate | 1134 |
| DimDestination | 3773 |
| DimProduct | 119 |
| DimShippingMode | 5 |
| DimCustomerSegment | 4 |
| DimFulfillmentOutcome | 5 |
| DimOrderStatus | 10 |
| Total | 5050 |

All seven dimension row-count comparisons passed.

## 10. Negative Access Validation

Ten non-destructive negative SELECT tests were executed.

| Test | Restricted Access | Result |
|---|---|---|
| N01 | Logistics order_key | PASS |
| N02 | Commercial order_item_id | PASS |
| N03 | Full logistics projection | PASS |
| N04 | Full commercial projection | PASS |
| N05 | Date surrogate key | PASS |
| N06 | Destination city | PASS |
| N07 | Warehouse customer identifier | PASS |
| N08 | Underlying commercial fact | PASS |
| N09 | Audit table | PASS |
| N10 | Staging table | PASS |

Only the expected insufficient-privilege condition was
accepted as a successful denial in the automated tests.

LIMIT 0 was used to avoid displaying individual data records.

No actual business-data INSERT, UPDATE, DELETE, or TRUNCATE
operations were executed.

## 11. Reproducible SQL Security Scripts

The following scripts were added to the repository working tree.

### Provisioning Script

Path:

    sql/security/01_create_bi_reporting_role.sql

Purpose:

- Create the restricted reporting role.
- Configure the password interactively.
- Configure database-specific session defaults.
- Grant the approved set of source columns.
- Validate provisioning before committing.

The script intentionally aborts if the reporting role
already exists.

Status: Static code review passed.

The consolidated provisioning script has not been executed
against a fresh database environment.

Do not rerun it against the existing validated reporting role.

### Validation Script

Path:

    sql/security/02_validate_bi_reporting_role.sql

Purpose:

- Validate session identity and configuration.
- Inspect restricted role attributes and memberships.
- Validate database and schema permissions.
- Compare the exact approved column permission set.
- Detect excessive table and column privileges.
- Inspect sequence and routine privileges.
- Execute negative SELECT tests.
- Validate analytical source row counts.

Execution command from the repository root:

    psql -X -h localhost -p 5432 -U shipsense_bi -d shipsense360 -v ON_ERROR_STOP=1 -P pager=off -f "sql/security/02_validate_bi_reporting_role.sql"

### Automated Validation Results

| Group | Result |
|---|---|
| V01 — Session identity | PASS |
| V02 — Role attributes and memberships | PASS |
| V03 — Database and schema privileges | PASS |
| V04 — Exact set of 56 authorized columns | PASS |
| V05 — Excessive privilege inspection | PASS |
| V06 — Sequence and routine privileges | PASS |
| V07 — Ten negative SELECT tests | PASS |
| V08 — Analytical source row counts | PASS |

Final execution results:

- Validation groups: 8/8 passed.
- Negative SELECT tests: 10/10 passed.
- Approved source columns: 56/56 matched.
- Orders: 65752.
- Order items: 180519.
- Client address: ::1.
- Server address: ::1.
- Transaction read-only: on.
- Transaction rollback: successful.
- Process exit code: 0.
- Persistent database modifications: none.

The validation script is tied to the current validated
warehouse snapshot. Expected source counts must be reviewed
if a future ingestion changes the snapshot.

## 12. Power BI Connectivity Validation

Power BI Desktop successfully authenticated using shipsense_bi.

The temporary ConnectionValidation query returned:

| Field | Actual Value |
|---|---|
| database_name | shipsense360 |
| reporting_role | shipsense_bi |
| read_only | on |
| total_orders | 65752 |

The native SQL preview returned one row and four columns.

### Native SQL Validation Query

    SELECT
        current_database() AS database_name,
        current_user AS reporting_role,
        current_setting('transaction_read_only') AS read_only,
        COUNT(*) AS total_orders
    FROM mart.vw_logistics_order_base

### Power Query M Pattern

    let
        Source = Value.NativeQuery(
            PostgreSQL.Database(
                "localhost:5432",
                "shipsense360"
            ),
            "SELECT#(lf)    current_database() AS database_name,#(lf)    current_user AS reporting_role,#(lf)    current_setting('transaction_read_only') AS read_only,#(lf)    COUNT(*) AS total_orders#(lf)FROM mart.vw_logistics_order_base",
            null,
            [EnableFolding = true]
        )
    in
        Source

No credentials were embedded in the inspected M code.

### Connector Compatibility Issue

The initial native SQL statement contained a trailing semicolon
and returned PostgreSQL SQLSTATE 42601.

Removing the trailing semicolon resolved the issue.

Subsequent native SQL statements supplied to Power BI must
omit the trailing semicolon.

### Refresh Validation

Power Query preview refresh completed successfully.

The refreshed result matched the initial validated result.

The temporary ConnectionValidation query was removed after
acceptance testing.

No business tables were imported into the final semantic
model during this connectivity checkpoint.

Connection acceptance: 9/9 checks passed.

## 13. Local-Development TLS Exception

PostgreSQL server SSL remains disabled.

The observed database connection was not TLS encrypted.

Power BI displayed an encryption warning before establishing
the local-development connection.

The unencrypted connection was accepted only after validating
the localhost-only network binding.

This exception applies exclusively to the current local
development environment.

Remote or production deployment requires TLS configuration,
appropriate certificate validation, and further security review.

SCRAM authentication does not replace transport encryption.

## 14. Limitations and Outstanding Controls

- The consolidated provisioning script has not been execution-tested
  in an independent fresh environment.
- The validation script covers the defined application security scope,
  not a comprehensive PostgreSQL security audit.
- Cluster-wide database connection restrictions were not implemented.
- Windows Firewall rules were not independently audited.
- PUBLIC temporary-object privileges remain unchanged.
- TLS encryption is not configured.
- Actual transformation query folding has not been demonstrated.
- Full semantic model imports and refreshes remain untested.
- Post-restart data integrity validation was limited to smoke tests.
- Earlier manual inspection commands encountered CMD/psql
  syntax errors and one missing explicit transaction.
- The consolidated automated validation subsequently completed
  inside the intended read-only repeatable-read transaction.
- Historical Git privacy restrictions remain outstanding.
- Public release remains restricted pending release-phase review.

## 15. Phase Acceptance

The following technical objectives have been satisfied:

- Dedicated reporting role created.
- Least-privilege column access validated.
- Unauthorized SELECT operations rejected.
- No unexpected persistent application write privileges identified.
- Localhost-only network binding verified.
- Power BI authentication established.
- Native SQL execution verified.
- Power Query preview refresh verified.
- Temporary connection validation query removed.
- Reusable automated security validation executed successfully.

Phase 7.2 technical acceptance: PASS for the defined
local-development scope.

Documentation and Git checkpoint completion remain pending.

## 16. Next Phase

Phase 7.3 — Power Query Data Preparation.

The next phase will import the two approved analytical fact
sources and seven dimension sources using explicit SQL
projections.

Data types, calendar preparation, source reconciliation,
memory utilization, and semantic model readiness will be
validated before report development.

No statistical modelling, machine learning, or forecasting
is included in the ShipSense 360 V3.0 scope.
