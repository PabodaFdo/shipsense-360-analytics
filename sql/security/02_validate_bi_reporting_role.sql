
-- ============================================================
-- Project: ShipSense 360
-- Phase: 7.2 - Connectivity and Security
-- Purpose: Validate the dedicated BI reporting role.
-- PostgreSQL: 18.x
--
-- Execution policy:
--   Execute using psql as shipsense_bi.
--   Requires the validated ShipSense 360 warehouse snapshot.
--   No persistent data or permission modifications.
--   Stop immediately on unexpected validation failures.
-- ============================================================

\set ON_ERROR_STOP on
\pset pager off

BEGIN TRANSACTION
    ISOLATION LEVEL REPEATABLE READ
    READ ONLY;

-- V01. Validate session identity and configuration.

DO $$
BEGIN
    IF current_database() <> 'shipsense360'
       OR current_user <> 'shipsense_bi'
       OR session_user <> 'shipsense_bi'
       OR current_setting('is_superuser') <> 'off'
       OR current_setting('default_transaction_read_only') <> 'on'
       OR current_setting('transaction_read_only') <> 'on'
       OR current_setting('search_path') <> 'pg_catalog, mart, warehouse'
    THEN
        RAISE EXCEPTION
            'V01 FAIL: Unexpected session configuration.';
    END IF;

    RAISE NOTICE 'V01 PASS: Session identity and configuration.';
END;
$$;

-- V02. Validate role attributes and memberships.

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_roles
        WHERE rolname = current_user
          AND rolcanlogin
          AND NOT rolsuper
          AND NOT rolcreatedb
          AND NOT rolcreaterole
          AND NOT rolinherit
          AND NOT rolreplication
          AND NOT rolbypassrls
    ) THEN
        RAISE EXCEPTION
            'V02 FAIL: Unexpected role attributes.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM pg_auth_members AS m
        JOIN pg_roles AS r
            ON m.member = r.oid
        WHERE r.rolname = current_user
    ) THEN
        RAISE EXCEPTION
            'V02 FAIL: Unexpected role membership.';
    END IF;

    RAISE NOTICE 'V02 PASS: Restricted role attributes and memberships.';
END;
$$;

-- V03. Validate database and schema permissions.

DO $$
BEGIN
    IF NOT has_database_privilege(
        current_user, current_database(), 'CONNECT'
    )
    OR has_database_privilege(
        current_user, current_database(), 'CREATE'
    )
    OR NOT has_database_privilege(
        current_user, current_database(), 'TEMPORARY'
    ) THEN
        RAISE EXCEPTION
            'V03 FAIL: Unexpected database privileges.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM (
            VALUES
                ('audit', false),
                ('mart', true),
                ('public', true),
                ('staging', false),
                ('warehouse', true)
        ) AS expected(schema_name, expected_usage)
        LEFT JOIN pg_namespace AS n
            ON n.nspname = expected.schema_name
        WHERE n.oid IS NULL
           OR has_schema_privilege(
               current_user, n.oid, 'USAGE'
           ) IS DISTINCT FROM expected.expected_usage
    ) THEN
        RAISE EXCEPTION
            'V03 FAIL: Unexpected schema usage privileges.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM pg_namespace
        WHERE LEFT(nspname, 3) <> 'pg_'
          AND nspname <> 'information_schema'
          AND has_schema_privilege(
              current_user, oid, 'CREATE'
          )
    ) THEN
        RAISE EXCEPTION
            'V03 FAIL: Unexpected schema CREATE privilege.';
    END IF;

    RAISE NOTICE 'V03 PASS: Database and schema privileges.';
END;
$$;

-- V04. Validate the exact approved column set.
-- Compare expected and actual effective SELECT permissions.

DO $$
DECLARE
    mismatch_count INTEGER;
BEGIN
    WITH expected_objects AS (
        SELECT *
        FROM (
            VALUES
                (
                    'mart',
                    'vw_logistics_order_base',
                    'order_id order_date shipping_date
                     shipping_mode_key destination_key
                     customer_segment_key fulfillment_outcome_key
                     order_status_key order_count eligible_order_count
                     late_order_count on_schedule_order_count
                     early_order_count cancelled_order_count
                     consistent_cancelled_order_count
                     unknown_outcome_order_count
                     conflicting_outcome_order_count
                     eligible_actual_shipping_days
                     eligible_scheduled_shipping_days
                     eligible_shipping_days_difference'
                ),
                (
                    'mart',
                    'vw_commercial_item_base',
                    'order_id product_key order_date shipping_date
                     shipping_mode_key destination_key
                     customer_segment_key fulfillment_outcome_key
                     order_status_key item_count quantity
                     recorded_line_sales recorded_discount_amount
                     recorded_net_amount recorded_item_profit
                     reported_discount_rate'
                ),
                (
                    'warehouse',
                    'dim_date',
                    'full_date'
                ),
                (
                    'warehouse',
                    'dim_destination',
                    'destination_key market order_region order_country'
                ),
                (
                    'warehouse',
                    'dim_product',
                    'product_key product_id product_name
                     category_id category_name
                     department_id department_name'
                ),
                (
                    'warehouse',
                    'dim_shipping_mode',
                    'shipping_mode_key shipping_mode'
                ),
                (
                    'warehouse',
                    'dim_customer_segment',
                    'customer_segment_key customer_segment'
                ),
                (
                    'warehouse',
                    'dim_fulfillment_outcome',
                    'fulfillment_outcome_key delivery_status_source'
                ),
                (
                    'warehouse',
                    'dim_order_status',
                    'order_status_key order_status_source'
                )
        ) AS v(schema_name, object_name, column_list)
    ),
    expected_columns AS (
        SELECT
            e.schema_name,
            e.object_name,
            cols.column_name
        FROM expected_objects AS e
        CROSS JOIN LATERAL regexp_split_to_table(
            trim(e.column_list),
            '[[:space:]]+'
        ) AS cols(column_name)
    ),
    actual_columns AS (
        SELECT
            n.nspname::text AS schema_name,
            c.relname::text AS object_name,
            a.attname::text AS column_name
        FROM pg_class AS c
        JOIN pg_namespace AS n
            ON c.relnamespace = n.oid
        JOIN pg_attribute AS a
            ON a.attrelid = c.oid
        WHERE LEFT(n.nspname, 3) <> 'pg_'
          AND n.nspname <> 'information_schema'
          AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
          AND a.attnum > 0
          AND NOT a.attisdropped
          AND has_schema_privilege(
              current_user, n.oid, 'USAGE'
          )
          AND has_column_privilege(
              current_user, c.oid, a.attnum, 'SELECT'
          )
    ),
    missing_columns AS (
        SELECT * FROM expected_columns
        EXCEPT
        SELECT * FROM actual_columns
    ),
    unexpected_columns AS (
        SELECT * FROM actual_columns
        EXCEPT
        SELECT * FROM expected_columns
    )
    SELECT
        (SELECT COUNT(*) FROM missing_columns)
        +
        (SELECT COUNT(*) FROM unexpected_columns)
    INTO mismatch_count;

    IF mismatch_count <> 0 THEN
        RAISE EXCEPTION
            'V04 FAIL: % column permission mismatches.',
            mismatch_count;
    END IF;

    RAISE NOTICE 'V04 PASS: Exact approved set of 56 columns.';
END;
$$;

-- V05. Validate absence of excessive table privileges.

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM pg_class AS c
        JOIN pg_namespace AS n
            ON c.relnamespace = n.oid
        WHERE LEFT(n.nspname, 3) <> 'pg_'
          AND n.nspname <> 'information_schema'
          AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
          AND (
              has_table_privilege(
                  current_user,
                  c.oid,
                  'SELECT, INSERT, UPDATE, DELETE, TRUNCATE,
                   REFERENCES, TRIGGER, MAINTAIN'
              )
              OR has_any_column_privilege(
                  current_user,
                  c.oid,
                  'INSERT, UPDATE, REFERENCES'
              )
          )
    ) THEN
        RAISE EXCEPTION
            'V05 FAIL: Excessive table or column privileges.';
    END IF;

    RAISE NOTICE 'V05 PASS: No excessive table or column privileges.';
END;
$$;

-- V06. Validate sequence and custom routine permissions.

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM pg_class AS c
        JOIN pg_namespace AS n
            ON c.relnamespace = n.oid
        WHERE c.relkind = 'S'
          AND LEFT(n.nspname, 3) <> 'pg_'
          AND n.nspname <> 'information_schema'
          AND has_sequence_privilege(
              current_user,
              c.oid,
              'USAGE, SELECT, UPDATE'
          )
    ) THEN
        RAISE EXCEPTION
            'V06 FAIL: Unexpected sequence privileges.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM pg_proc AS p
        JOIN pg_namespace AS n
            ON p.pronamespace = n.oid
        WHERE LEFT(n.nspname, 3) <> 'pg_'
          AND n.nspname <> 'information_schema'
          AND has_schema_privilege(
              current_user, n.oid, 'USAGE'
          )
          AND has_function_privilege(
              current_user, p.oid, 'EXECUTE'
          )
    ) THEN
        RAISE EXCEPTION
            'V06 FAIL: Unexpected custom routine access.';
    END IF;

    RAISE NOTICE 'V06 PASS: Sequence and routine privileges.';
END;
$$;

-- V07. Execute non-destructive negative SELECT tests.
-- Only SQLSTATE 42501 is accepted as a successful denial.

DO $$
DECLARE
    test_record RECORD;
    passed_count INTEGER := 0;
BEGIN
    FOR test_record IN
        SELECT *
        FROM (
            VALUES
                ('N01',
                 'SELECT order_key FROM mart.vw_logistics_order_base LIMIT 0'),
                ('N02',
                 'SELECT order_item_id FROM mart.vw_commercial_item_base LIMIT 0'),
                ('N03',
                 'SELECT * FROM mart.vw_logistics_order_base LIMIT 0'),
                ('N04',
                 'SELECT * FROM mart.vw_commercial_item_base LIMIT 0'),
                ('N05',
                 'SELECT date_key FROM warehouse.dim_date LIMIT 0'),
                ('N06',
                 'SELECT order_city FROM warehouse.dim_destination LIMIT 0'),
                ('N07',
                 'SELECT customer_id FROM warehouse.fact_order_fulfillment LIMIT 0'),
                ('N08',
                 'SELECT order_item_id FROM warehouse.fact_order_item LIMIT 0'),
                ('N09',
                 'SELECT 1 FROM audit.etl_batch LIMIT 0'),
                ('N10',
                 'SELECT 1 FROM staging.dataco_raw LIMIT 0')
        ) AS tests(test_id, sql_statement)
    LOOP
        BEGIN
            EXECUTE test_record.sql_statement;

            RAISE EXCEPTION
                '% FAIL: Unauthorized query succeeded.',
                test_record.test_id;

        EXCEPTION
            WHEN insufficient_privilege THEN
                passed_count := passed_count + 1;

                RAISE NOTICE
                    '% PASS: Permission denied.',
                    test_record.test_id;
        END;
    END LOOP;

    IF passed_count <> 10 THEN
        RAISE EXCEPTION
            'V07 FAIL: Expected 10 successful denial tests.';
    END IF;

    RAISE NOTICE 'V07 PASS: 10/10 negative SELECT tests.';
END;
$$;

-- V08. Validate snapshot-level source row counts.

DO $$
DECLARE
    logistics_rows BIGINT;
    commercial_rows BIGINT;
BEGIN
    SELECT COUNT(*)
    INTO logistics_rows
    FROM mart.vw_logistics_order_base;

    SELECT COUNT(*)
    INTO commercial_rows
    FROM mart.vw_commercial_item_base;

    IF logistics_rows <> 65752
       OR commercial_rows <> 180519
    THEN
        RAISE EXCEPTION
            'V08 FAIL: Unexpected snapshot counts. Orders: %, Items: %.',
            logistics_rows,
            commercial_rows;
    END IF;

    RAISE NOTICE
        'V08 PASS: % orders and % order items.',
        logistics_rows,
        commercial_rows;
END;
$$;

-- Record connection metadata without exposing credentials.

SELECT
    current_database() AS database_name,
    current_user AS reporting_role,
    inet_client_addr() AS client_address,
    inet_server_addr() AS server_address,
    current_setting('transaction_read_only') AS read_only;

SELECT
    ssl AS connection_encrypted,
    version AS tls_version
FROM pg_stat_ssl
WHERE pid = pg_backend_pid();

ROLLBACK;

\echo 'PASS: All 8 BI security validation groups completed.'
\echo 'No persistent database modifications performed.'

-- End of validation script.
