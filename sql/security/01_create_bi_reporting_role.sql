
-- ============================================================
-- Project: ShipSense 360
-- Phase: 7.2 - Connectivity and Security
-- Purpose: Provision the dedicated Power BI reporting role.
-- Database: shipsense360
-- PostgreSQL: 18.x
--
-- Execution policy:
--   Run only on a fresh environment after security preflight.
--   Execute as a PostgreSQL administrator using psql -f.
--   The warehouse and mart objects must already exist.
--   Do not execute against an existing reporting role.
--   Passwords must be entered interactively, never committed.
-- ============================================================

\set ON_ERROR_STOP on

BEGIN TRANSACTION READ WRITE;

-- 1. Validate the target database and role availability.

DO $$
BEGIN
    IF current_database() <> 'shipsense360' THEN
        RAISE EXCEPTION
            'Incorrect target database. Expected shipsense360.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM pg_roles
        WHERE rolname = 'shipsense_bi'
    ) THEN
        RAISE EXCEPTION
            'Reporting role already exists. Provisioning aborted.';
    END IF;
END;
$$;

-- 2. Create a restricted reporting role.

CREATE ROLE shipsense_bi
WITH
    LOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOINHERIT
    NOREPLICATION
    NOBYPASSRLS
    PASSWORD NULL;

-- 3. Configure password storage and prompt securely.

SET LOCAL password_encryption = 'scram-sha-256';

\password shipsense_bi

-- 4. Configure database-specific session defaults.
-- Read-only mode is a session default, not an access boundary.

ALTER ROLE shipsense_bi
IN DATABASE shipsense360
SET default_transaction_read_only TO on;

ALTER ROLE shipsense_bi
IN DATABASE shipsense360
SET search_path TO pg_catalog, mart, warehouse;

-- 5. Grant database and schema access.

GRANT CONNECT
ON DATABASE shipsense360
TO shipsense_bi;

GRANT USAGE
ON SCHEMA mart, warehouse
TO shipsense_bi;

-- 6. Logistics source: 20 approved columns.

GRANT SELECT (
    order_id,
    order_date,
    shipping_date,
    shipping_mode_key,
    destination_key,
    customer_segment_key,
    fulfillment_outcome_key,
    order_status_key,
    order_count,
    eligible_order_count,
    late_order_count,
    on_schedule_order_count,
    early_order_count,
    cancelled_order_count,
    consistent_cancelled_order_count,
    unknown_outcome_order_count,
    conflicting_outcome_order_count,
    eligible_actual_shipping_days,
    eligible_scheduled_shipping_days,
    eligible_shipping_days_difference
)
ON TABLE mart.vw_logistics_order_base
TO shipsense_bi;

-- 7. Commercial source: 16 approved columns.

GRANT SELECT (
    order_id,
    product_key,
    order_date,
    shipping_date,
    shipping_mode_key,
    destination_key,
    customer_segment_key,
    fulfillment_outcome_key,
    order_status_key,
    item_count,
    quantity,
    recorded_line_sales,
    recorded_discount_amount,
    recorded_net_amount,
    recorded_item_profit,
    reported_discount_rate
)
ON TABLE mart.vw_commercial_item_base
TO shipsense_bi;

-- 8. Dimension sources: 20 approved columns.

GRANT SELECT (
    full_date
)
ON TABLE warehouse.dim_date
TO shipsense_bi;

GRANT SELECT (
    destination_key,
    market,
    order_region,
    order_country
)
ON TABLE warehouse.dim_destination
TO shipsense_bi;

GRANT SELECT (
    product_key,
    product_id,
    product_name,
    category_id,
    category_name,
    department_id,
    department_name
)
ON TABLE warehouse.dim_product
TO shipsense_bi;

GRANT SELECT (
    shipping_mode_key,
    shipping_mode
)
ON TABLE warehouse.dim_shipping_mode
TO shipsense_bi;

GRANT SELECT (
    customer_segment_key,
    customer_segment
)
ON TABLE warehouse.dim_customer_segment
TO shipsense_bi;

GRANT SELECT (
    fulfillment_outcome_key,
    delivery_status_source
)
ON TABLE warehouse.dim_fulfillment_outcome
TO shipsense_bi;

GRANT SELECT (
    order_status_key,
    order_status_source
)
ON TABLE warehouse.dim_order_status
TO shipsense_bi;

-- 9. Validate provisioning before committing.

DO $$
DECLARE
    granted_column_count INTEGER;
    granted_object_count INTEGER;
BEGIN
    SELECT
        COUNT(*),
        COUNT(DISTINCT (table_schema, table_name))
    INTO
        granted_column_count,
        granted_object_count
    FROM information_schema.column_privileges
    WHERE grantee = 'shipsense_bi'
      AND privilege_type = 'SELECT';

    IF granted_column_count <> 56 THEN
        RAISE EXCEPTION
            'Expected 56 column grants, found %.',
            granted_column_count;
    END IF;

    IF granted_object_count <> 9 THEN
        RAISE EXCEPTION
            'Expected 9 approved objects, found %.',
            granted_object_count;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_authid
        WHERE rolname = 'shipsense_bi'
          AND rolpassword LIKE 'SCRAM-SHA-256$%'
    ) THEN
        RAISE EXCEPTION
            'SCRAM password configuration was not completed.';
    END IF;

    RAISE NOTICE
        'Provisioning checks passed: 56 columns across 9 objects.';
END;
$$;

COMMIT;

-- 10. Display the final role configuration.

SELECT
    rolname,
    rolcanlogin,
    rolsuper,
    rolcreatedb,
    rolcreaterole,
    rolinherit,
    rolreplication,
    rolbypassrls
FROM pg_roles
WHERE rolname = 'shipsense_bi';

-- End of provisioning script.
-- Complete effective-permission and login validation separately.
