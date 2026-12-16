-- ShipSense 360 V3.0 | Phase 7.7C extended reconciliation
-- Read-only: contribution, historical comparisons and non-empty shared filters.
-- Output: 92 aggregate rows. No raw order identifiers are exported.
\pset null NULL
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
DO $$
BEGIN
    IF current_database() <> 'shipsense360' OR current_user <> 'shipsense_bi'
       OR current_setting('transaction_read_only') <> 'on'
       OR current_setting('transaction_isolation') <> 'repeatable read' THEN
        RAISE EXCEPTION 'Incorrect database, reporting role or transaction settings.';
    END IF;
    IF (SELECT COUNT(order_id) FROM mart.vw_logistics_order_base) <> 65752
       OR (SELECT COUNT(order_id) FROM mart.vw_commercial_item_base) <> 180519 THEN
        RAISE EXCEPTION 'Unexpected snapshot counts.';
    END IF;
    RAISE NOTICE 'Extended reference preconditions PASS.';
END;
$$;
WITH scenarios(scenario_id, scenario_name, date_role, date_from, date_to_exclusive,
               shipping_mode, market, order_region, customer_segment, product_key,
               category_ids, fulfillment_outcome) AS (VALUES
        ('S18', 'Europe Standard Class Consumer', 'ORDER', NULL::date, NULL::date, 'Standard Class', 'Europe', NULL::text, 'Consumer', NULL::bigint, NULL::text, NULL::text),
        ('S19', 'Europe Consumer Electronics categories', 'ORDER', NULL::date, NULL::date, NULL::text, 'Europe', NULL::text, 'Consumer', NULL::bigint, '13,37', NULL::text),
        ('S20', 'January 2018', 'ORDER', DATE '2018-01-01', DATE '2018-02-01', NULL::text, NULL::text, NULL::text, NULL::text, NULL::bigint, NULL::text, NULL::text),
        ('S21', 'October 2017', 'ORDER', DATE '2017-10-01', DATE '2017-11-01', NULL::text, NULL::text, NULL::text, NULL::text, NULL::bigint, NULL::text, NULL::text),
        ('S22', 'First observed month', 'ORDER', DATE '2015-01-01', DATE '2015-02-01', NULL::text, NULL::text, NULL::text, NULL::text, NULL::bigint, NULL::text, NULL::text),
        ('S23', 'Empty February order month', 'ORDER', DATE '2018-02-01', DATE '2018-03-01', NULL::text, NULL::text, NULL::text, NULL::text, NULL::bigint, NULL::text, NULL::text),
        ('S24', 'Partial January month', 'ORDER', DATE '2018-01-01', DATE '2018-01-16', NULL::text, NULL::text, NULL::text, NULL::text, NULL::bigint, NULL::text, NULL::text),
        ('S25', 'December and January', 'ORDER', DATE '2017-12-01', DATE '2018-02-01', NULL::text, NULL::text, NULL::text, NULL::text, NULL::bigint, NULL::text, NULL::text),
        ('S26', 'Unknown product', 'ORDER', NULL::date, NULL::date, NULL::text, NULL::text, NULL::text, NULL::text, 0::bigint, NULL::text, NULL::text),
        ('S27', 'January Consumer', 'ORDER', DATE '2018-01-01', DATE '2018-02-01', NULL::text, NULL::text, NULL::text, 'Consumer', NULL::bigint, NULL::text, NULL::text),
        ('S28', 'Unfiltered', 'ORDER', NULL::date, NULL::date, NULL::text, NULL::text, NULL::text, NULL::text, NULL::bigint, NULL::text, NULL::text)
),
-- Materialize narrow projections once, not a cross-joined fact population.
c_base AS MATERIALIZED (
    SELECT c.order_id, c.order_date, c.item_count, c.recorded_line_sales,
           c.product_key, p.category_id, sm.shipping_mode, d.market,
           d.order_region, cs.customer_segment
    FROM mart.vw_commercial_item_base c
    JOIN warehouse.dim_product p ON p.product_key = c.product_key
    JOIN warehouse.dim_shipping_mode sm ON sm.shipping_mode_key = c.shipping_mode_key
    JOIN warehouse.dim_destination d ON d.destination_key = c.destination_key
    JOIN warehouse.dim_customer_segment cs ON cs.customer_segment_key = c.customer_segment_key
),
l_base AS MATERIALIZED (
    SELECT l.order_id, l.order_date, l.order_count, l.eligible_order_count,
           l.late_order_count, sm.shipping_mode, d.market, d.order_region,
           cs.customer_segment
    FROM mart.vw_logistics_order_base l
    JOIN warehouse.dim_shipping_mode sm ON sm.shipping_mode_key = l.shipping_mode_key
    JOIN warehouse.dim_destination d ON d.destination_key = l.destination_key
    JOIN warehouse.dim_customer_segment cs ON cs.customer_segment_key = l.customer_segment_key
),
periods AS (
    SELECT s.*, 'CURRENT' AS period, date_from AS lo, date_to_exclusive AS hi
    FROM scenarios s
    UNION ALL
    SELECT s.*, 'PREVIOUS', (date_from - INTERVAL '1 month')::date, date_from
    FROM scenarios s
    WHERE date_from = date_trunc('month', date_from)::date
      AND date_to_exclusive = (date_from + INTERVAL '1 month')::date
),
aggregates AS MATERIALIZED (
    SELECT s.scenario_id, s.period, a.*
    FROM periods s
    CROSS JOIN LATERAL (
        WITH c_scope AS MATERIALIZED (
            SELECT c.order_id, c.item_count, c.recorded_line_sales,
                   ((s.product_key IS NULL OR c.product_key = s.product_key)
                    AND (s.category_ids IS NULL OR c.category_id = ANY(string_to_array(s.category_ids, ',')::bigint[]))) AS product_ok,
                   ((s.market IS NULL OR c.market = s.market)
                    AND (s.order_region IS NULL OR c.order_region = s.order_region)) AS geo_ok
            FROM c_base c
            WHERE (s.lo IS NULL OR c.order_date >= s.lo)
              AND (s.hi IS NULL OR c.order_date < s.hi)
              AND (s.shipping_mode IS NULL OR c.shipping_mode = s.shipping_mode)
              AND (s.customer_segment IS NULL OR c.customer_segment = s.customer_segment)
        ),
        ca AS (
            SELECT COALESCE(SUM(item_count) FILTER (WHERE product_ok AND geo_ok),0) AS items,
                   SUM(recorded_line_sales) FILTER (WHERE product_ok AND geo_ok) AS sales,
                   SUM(recorded_line_sales) FILTER (WHERE geo_ok) AS all_product_sales,
                   SUM(recorded_line_sales) FILTER (WHERE product_ok) AS all_geo_sales
            FROM c_scope
        ),
        -- Keep one parent row per order; separate geographic numerator membership.
        parents AS (
            SELECT order_id, BOOL_OR(geo_ok) AS geo_member
            FROM c_scope
            WHERE product_ok AND (s.product_key IS NOT NULL OR s.category_ids IS NOT NULL)
            GROUP BY order_id
        ),
        la AS (
            SELECT COALESCE(SUM(l.order_count) FILTER (WHERE
                       (s.market IS NULL OR l.market = s.market)
                       AND (s.order_region IS NULL OR l.order_region = s.order_region)
                       AND ((s.product_key IS NULL AND s.category_ids IS NULL) OR p.geo_member)),0) AS orders,
                   COALESCE(SUM(l.eligible_order_count) FILTER (WHERE
                       (s.market IS NULL OR l.market = s.market)
                       AND (s.order_region IS NULL OR l.order_region = s.order_region)
                       AND ((s.product_key IS NULL AND s.category_ids IS NULL) OR p.geo_member)),0) AS eligible,
                   COALESCE(SUM(l.late_order_count) FILTER (WHERE
                       (s.market IS NULL OR l.market = s.market)
                       AND (s.order_region IS NULL OR l.order_region = s.order_region)
                       AND ((s.product_key IS NULL AND s.category_ids IS NULL) OR p.geo_member)),0) AS late,
                   COALESCE(SUM(l.order_count),0) AS all_geo_orders,
                   COALESCE(SUM(l.late_order_count),0) AS all_geo_late
            FROM l_base l
            LEFT JOIN parents p ON p.order_id = l.order_id
            WHERE (s.lo IS NULL OR l.order_date >= s.lo)
              AND (s.hi IS NULL OR l.order_date < s.hi)
              AND (s.shipping_mode IS NULL OR l.shipping_mode = s.shipping_mode)
              AND (s.customer_segment IS NULL OR l.customer_segment = s.customer_segment)
              AND ((s.product_key IS NULL AND s.category_ids IS NULL) OR p.order_id IS NOT NULL)
        )
        SELECT ca.*, la.* FROM ca CROSS JOIN la
    ) a
),
results AS (
    SELECT s.*, c.items, c.sales, c.all_product_sales, c.all_geo_sales,
           c.orders, c.eligible, c.late, c.all_geo_orders, c.all_geo_late,
           CASE WHEN c.orders > 0 AND p.orders > 0 THEN p.orders END AS previous_orders,
           CASE WHEN c.items > 0 THEN p.sales END AS previous_sales
    FROM scenarios s
    JOIN aggregates c ON c.scenario_id = s.scenario_id AND c.period = 'CURRENT'
    LEFT JOIN aggregates p ON p.scenario_id = s.scenario_id AND p.period = 'PREVIOUS'
)
SELECT r.scenario_id, r.scenario_name, r.date_role, r.date_from, r.date_to_exclusive,
       r.shipping_mode, r.market, r.order_region, r.customer_segment, r.product_key,
       r.category_ids, r.fulfillment_outcome,
       v.metric_id, v.measure_name, v.sql_value, v.abs_tolerance
FROM results r
CROSS JOIN LATERAL (VALUES
        ('EXT-01', 'Order Share of All Geographies', (orders::double precision / NULLIF(all_geo_orders,0))::double precision, 0.000000001::numeric),
        ('EXT-02', 'Late Order Share of All Geographies', (late::double precision / NULLIF(all_geo_late,0))::double precision, 0.000000001::numeric),
        ('EXT-03', 'Recorded Sales Share of All Products', (sales / NULLIF(all_product_sales,0))::double precision, 0.000000001::numeric),
        ('EXT-04', 'Recorded Sales Share of All Geographies', (sales / NULLIF(all_geo_sales,0))::double precision, 0.000000001::numeric),
        ('EXT-05', 'Previous Month Orders', (previous_orders)::double precision, 0::numeric),
        ('EXT-06', 'Orders MoM Change', ((orders - previous_orders)::double precision / NULLIF(previous_orders,0))::double precision, 0.000000001::numeric),
        ('EXT-07', 'Previous Month Recorded Sales', (previous_sales)::double precision, 0.0001::numeric),
        ('EXT-08', 'Recorded Sales MoM Change', ((sales - previous_sales) / NULLIF(previous_sales,0))::double precision, 0.000000001::numeric),
        ('LOG-01', 'Total Orders', (orders)::double precision, 0::numeric),
        ('LOG-02', 'Eligible Orders', (eligible)::double precision, 0::numeric),
        ('LOG-03', 'Late Orders', (late)::double precision, 0::numeric),
        ('COM-03', 'Recorded Line Sales', (sales)::double precision, 0.0001::numeric)
) v(metric_id, measure_name, sql_value, abs_tolerance)
WHERE v.metric_id LIKE 'EXT-%' OR r.scenario_id = 'S18'
ORDER BY r.scenario_id, v.metric_id;
ROLLBACK;
