-- ShipSense 360 V3.0 | Phase 7.7A
-- Read-only SQL reference for the validated historical snapshot.
-- Execute as shipsense_bi with psql --csv -q -v ON_ERROR_STOP=1.
-- Output: one aggregate row per scenario and applicable measure.
-- No raw order identifiers are exported.
\pset null NULL
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;

DO $$
BEGIN
    IF current_database() <> 'shipsense360'
       OR current_user <> 'shipsense_bi'
       OR current_setting('transaction_read_only') <> 'on'
       OR current_setting('transaction_isolation') <> 'repeatable read' THEN
        RAISE EXCEPTION 'Incorrect database, role or transaction settings.';
    END IF;
    IF (SELECT COUNT(order_id) FROM mart.vw_logistics_order_base) <> 65752
       OR (SELECT COUNT(order_id) FROM mart.vw_commercial_item_base) <> 180519 THEN
        RAISE EXCEPTION 'Unexpected snapshot row counts; review before reconciliation.';
    END IF;
    IF NOT EXISTS (
        SELECT order_id FROM mart.vw_commercial_item_base
        WHERE shipping_date >= DATE '2018-02-01'
          AND shipping_date < DATE '2018-03-01'
          AND product_key <> 0
    ) THEN
        RAISE EXCEPTION 'Representative February product is unavailable.';
    END IF;
    RAISE NOTICE 'Reference preconditions PASS (read-only reporting role and snapshot counts).';
END;
$$;

WITH product_keys AS (
    SELECT MIN(product_key) FILTER (WHERE product_key <> 0) AS sample_product,
           MIN(product_key) FILTER (
               WHERE product_key <> 0
                 AND shipping_date >= DATE '2018-02-01'
                 AND shipping_date < DATE '2018-03-01'
           ) AS february_product
    FROM mart.vw_commercial_item_base
),
scenarios AS (
    SELECT v.*,
           (v.product_key IS NOT NULL OR v.category_ids IS NOT NULL) AS product_filter
    FROM product_keys p
    CROSS JOIN LATERAL (VALUES
        ('S01', 'Unfiltered baseline', 'ORDER', NULL::date, NULL::date, NULL::text, NULL::text, NULL::text, NULL::text, NULL::bigint, NULL::text, NULL::text),
        ('S02', 'Second Class', 'ORDER', NULL, NULL, 'Second Class', NULL, NULL, NULL, NULL, NULL, NULL),
        ('S03', 'Europe', 'ORDER', NULL, NULL, NULL, 'Europe', NULL, NULL, NULL, NULL, NULL),
        ('S04', 'Western Europe', 'ORDER', NULL, NULL, NULL, NULL, 'Western Europe', NULL, NULL, NULL, NULL),
        ('S05', 'Consumer', 'ORDER', NULL, NULL, NULL, NULL, NULL, 'Consumer', NULL, NULL, NULL),
        ('S06', 'Representative product', 'ORDER', NULL, NULL, NULL, NULL, NULL, NULL, p.sample_product, NULL, NULL),
        ('S07', 'Electronics 13', 'ORDER', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '13', NULL),
        ('S08', 'Electronics 37', 'ORDER', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '37', NULL),
        ('S09', 'Both Electronics categories', 'ORDER', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '13,37', NULL),
        ('S10', 'January 2018 order date', 'ORDER', DATE '2018-01-01', DATE '2018-02-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
        ('S11', 'February 2018 shipping date', 'SHIPPING', DATE '2018-02-01', DATE '2018-03-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
        ('S12', 'February 2018 order date', 'ORDER', DATE '2018-02-01', DATE '2018-03-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
        ('S13', 'January Europe Standard Class Consumer', 'ORDER', DATE '2018-01-01', DATE '2018-02-01', 'Standard Class', 'Europe', NULL, 'Consumer', NULL, NULL, NULL),
        ('S14', 'Unknown product key', 'ORDER', NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL),
        ('S15', 'Shipping canceled outcome', 'ORDER', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Shipping canceled'),
        ('S16', 'February shipping and product', 'SHIPPING', DATE '2018-02-01', DATE '2018-03-01', NULL, NULL, NULL, NULL, p.february_product, NULL, NULL),
        ('S17', 'January 2018 shipping date', 'SHIPPING', DATE '2018-01-01', DATE '2018-02-01', NULL, NULL, NULL, NULL, NULL, NULL, NULL)
    ) v(scenario_id, scenario_name, date_role, date_from, date_to_exclusive,
        shipping_mode, market, order_region, customer_segment, product_key,
        category_ids, fulfillment_outcome)
),
-- Filter the item population using shared dimensions and product membership.
commercial AS MATERIALIZED (
    SELECT s.scenario_id, c.order_id, c.item_count, c.quantity,
           c.recorded_line_sales, c.recorded_discount_amount,
           c.recorded_net_amount, c.recorded_item_profit
    FROM scenarios s
    CROSS JOIN mart.vw_commercial_item_base c
    JOIN warehouse.dim_shipping_mode sm ON sm.shipping_mode_key = c.shipping_mode_key
    JOIN warehouse.dim_destination d ON d.destination_key = c.destination_key
    JOIN warehouse.dim_customer_segment cs ON cs.customer_segment_key = c.customer_segment_key
    JOIN warehouse.dim_fulfillment_outcome fo ON fo.fulfillment_outcome_key = c.fulfillment_outcome_key
    JOIN warehouse.dim_product p ON p.product_key = c.product_key
    WHERE (s.date_from IS NULL OR CASE WHEN s.date_role = 'SHIPPING' THEN c.shipping_date ELSE c.order_date END >= s.date_from)
      AND (s.date_to_exclusive IS NULL OR CASE WHEN s.date_role = 'SHIPPING' THEN c.shipping_date ELSE c.order_date END < s.date_to_exclusive)
      AND (s.shipping_mode IS NULL OR sm.shipping_mode = s.shipping_mode)
      AND (s.market IS NULL OR d.market = s.market)
      AND (s.order_region IS NULL OR d.order_region = s.order_region)
      AND (s.customer_segment IS NULL OR cs.customer_segment = s.customer_segment)
      AND (s.fulfillment_outcome IS NULL OR fo.delivery_status_source = s.fulfillment_outcome)
      AND (s.product_key IS NULL OR c.product_key = s.product_key)
      AND (s.category_ids IS NULL OR p.category_id = ANY(string_to_array(s.category_ids, ',')::bigint[]))
),
parent_orders AS (
    SELECT DISTINCT c.scenario_id, c.order_id
    FROM commercial c
    JOIN scenarios s ON s.scenario_id = c.scenario_id
    WHERE s.product_filter
),
commercial_agg AS (
    SELECT scenario_id,
           SUM(item_count) AS items,
           SUM(quantity) AS units,
           SUM(recorded_line_sales) AS sales,
           SUM(recorded_discount_amount) AS discounts,
           SUM(recorded_net_amount) AS net_amount,
           SUM(recorded_item_profit) AS profit,
           COUNT(DISTINCT order_id) AS distinct_orders,
           COALESCE(SUM(item_count) FILTER (WHERE recorded_item_profit < 0), 0) AS negative_items,
           COALESCE(SUM(recorded_item_profit) FILTER (WHERE recorded_item_profit > 0), 0) AS positive_profit,
           -COALESCE(SUM(recorded_item_profit) FILTER (WHERE recorded_item_profit < 0), 0) AS absolute_negative_profit
    FROM commercial
    GROUP BY scenario_id
),
-- Join only a distinct parent-order set, never raw item rows.
logistics_agg AS (
    SELECT s.scenario_id,
           SUM(l.order_count) AS orders,
           SUM(l.eligible_order_count) AS eligible,
           SUM(l.late_order_count) AS late,
           SUM(l.cancelled_order_count) AS cancelled,
           SUM(l.on_schedule_order_count) AS on_schedule,
           SUM(l.early_order_count) AS early,
           SUM(l.consistent_cancelled_order_count) AS consistent_cancelled,
           SUM(l.unknown_outcome_order_count) AS unknown_outcome,
           SUM(l.conflicting_outcome_order_count) AS conflicting_outcome,
           SUM(l.eligible_actual_shipping_days) AS actual_days,
           SUM(l.eligible_scheduled_shipping_days) AS scheduled_days,
           SUM(l.eligible_shipping_days_difference) AS difference_days,
           COALESCE(SUM(l.late_order_count) FILTER (WHERE l.eligible_shipping_days_difference >= 3), 0) AS severe_late,
           CASE WHEN SUM(l.eligible_order_count) > 0 THEN
               COALESCE(SUM(l.eligible_shipping_days_difference) FILTER (
                   WHERE l.late_order_count = 1 AND l.eligible_shipping_days_difference > 0
               ), 0)
           END AS positive_delay_days
    FROM scenarios s
    CROSS JOIN mart.vw_logistics_order_base l
    JOIN warehouse.dim_shipping_mode sm ON sm.shipping_mode_key = l.shipping_mode_key
    JOIN warehouse.dim_destination d ON d.destination_key = l.destination_key
    JOIN warehouse.dim_customer_segment cs ON cs.customer_segment_key = l.customer_segment_key
    JOIN warehouse.dim_fulfillment_outcome fo ON fo.fulfillment_outcome_key = l.fulfillment_outcome_key
    LEFT JOIN parent_orders po ON po.scenario_id = s.scenario_id AND po.order_id = l.order_id
    WHERE (s.date_from IS NULL OR CASE WHEN s.date_role = 'SHIPPING' THEN l.shipping_date ELSE l.order_date END >= s.date_from)
      AND (s.date_to_exclusive IS NULL OR CASE WHEN s.date_role = 'SHIPPING' THEN l.shipping_date ELSE l.order_date END < s.date_to_exclusive)
      AND (s.shipping_mode IS NULL OR sm.shipping_mode = s.shipping_mode)
      AND (s.market IS NULL OR d.market = s.market)
      AND (s.order_region IS NULL OR d.order_region = s.order_region)
      AND (s.customer_segment IS NULL OR cs.customer_segment = s.customer_segment)
      AND (s.fulfillment_outcome IS NULL OR fo.delivery_status_source = s.fulfillment_outcome)
      AND (NOT s.product_filter OR po.order_id IS NOT NULL)
    GROUP BY s.scenario_id
),
aggregates AS (
    SELECT s.*,
           COALESCE(l.orders, 0) AS orders,
           COALESCE(l.eligible, 0) AS eligible,
           COALESCE(l.late, 0) AS late,
           COALESCE(l.cancelled, 0) AS cancelled,
           COALESCE(l.on_schedule, 0) AS on_schedule,
           COALESCE(l.early, 0) AS early,
           COALESCE(l.consistent_cancelled, 0) AS consistent_cancelled,
           COALESCE(l.unknown_outcome, 0) AS unknown_outcome,
           COALESCE(l.conflicting_outcome, 0) AS conflicting_outcome,
           l.actual_days, l.scheduled_days, l.difference_days,
           COALESCE(l.severe_late, 0) AS severe_late,
           l.positive_delay_days,
           COALESCE(c.items, 0) AS items,
           c.units, c.sales, c.discounts, c.net_amount, c.profit,
           COALESCE(c.distinct_orders, 0) AS distinct_orders,
           COALESCE(c.negative_items, 0) AS negative_items,
           c.positive_profit, c.absolute_negative_profit
    FROM scenarios s
    LEFT JOIN logistics_agg l ON l.scenario_id = s.scenario_id
    LEFT JOIN commercial_agg c ON c.scenario_id = s.scenario_id
)
-- Export fractional rates (DAX scale), unrounded amounts, and explicit NULLs.
-- Only include measures implemented for each date/product context.
SELECT a.scenario_id, a.scenario_name, a.date_role,
       a.date_from, a.date_to_exclusive, a.shipping_mode, a.market,
       a.order_region, a.customer_segment, a.product_key, a.category_ids,
       a.fulfillment_outcome, m.metric_id,
       CASE
           WHEN a.date_role = 'SHIPPING' THEN 'Shipping Date - ' || m.base_name
           WHEN a.product_filter AND m.family = 'LOG_CORE' THEN 'Product-Aware ' || m.base_name
           ELSE m.base_name
       END AS measure_name,
       m.sql_value, m.abs_tolerance
FROM aggregates a
CROSS JOIN LATERAL (VALUES
    ('LOG-01', 'LOG_CORE', 'Total Orders', a.orders::double precision, 0::double precision),
    ('LOG-02', 'LOG_CORE', 'Eligible Orders', a.eligible::double precision, 0),
    ('LOG-03', 'LOG_CORE', 'Late Orders', a.late::double precision, 0),
    ('LOG-04', 'LOG_CORE', 'Late Fulfillment Rate', a.late::double precision / NULLIF(a.eligible, 0), 1e-9),
    ('LOG-05', 'LOG_CORE', 'Cancelled Orders', a.cancelled::double precision, 0),
    ('LOG-06', 'LOG_CORE', 'Cancellation Rate', a.cancelled::double precision / NULLIF(a.orders, 0), 1e-9),
    ('LOG-07', 'LOG_CORE', 'Average Actual Shipping Days', a.actual_days::double precision / NULLIF(a.eligible, 0), 1e-9),
    ('LOG-08', 'LOG_CORE', 'Average Scheduled Shipping Days', a.scheduled_days::double precision / NULLIF(a.eligible, 0), 1e-9),
    ('LOG-09', 'LOG_CORE', 'Average Shipping Days Difference', a.difference_days::double precision / NULLIF(a.eligible, 0), 1e-9),
    ('LOG-10', 'LOG_CORE', 'On-Schedule Rate', a.on_schedule::double precision / NULLIF(a.eligible, 0), 1e-9),
    ('LOG-11', 'LOG_CORE', 'Early Fulfillment Rate', a.early::double precision / NULLIF(a.eligible, 0), 1e-9),
    ('COM-01', 'COM_CORE', 'Total Order Items', a.items::double precision, 0),
    ('COM-02', 'COM_CORE', 'Total Quantity', a.units::double precision, 0),
    ('COM-03', 'COM_CORE', 'Recorded Line Sales', a.sales::double precision, 0.0001),
    ('COM-04', 'COM_CORE', 'Recorded Discount Amount', a.discounts::double precision, 0.0001),
    ('COM-05', 'COM_CORE', 'Recorded Net Amount', a.net_amount::double precision, 0.0001),
    ('COM-06', 'COM_CORE', 'Recorded Item Profit', a.profit::double precision, 0.0001),
    ('LOG-A01', 'LOG_ADV', 'On-Schedule Orders', a.on_schedule::double precision, 0),
    ('LOG-A02', 'LOG_ADV', 'Early Orders', a.early::double precision, 0),
    ('LOG-A03', 'LOG_ADV', 'Consistent Cancelled Orders', a.consistent_cancelled::double precision, 0),
    ('LOG-A04', 'LOG_ADV', 'Unknown Outcome Orders', a.unknown_outcome::double precision, 0),
    ('LOG-A05', 'LOG_ADV', 'Conflicting Outcome Orders', a.conflicting_outcome::double precision, 0),
    ('LOG-A06', 'LOG_ADV', 'Total Actual Shipping Days', a.actual_days::double precision, 0),
    ('LOG-A07', 'LOG_ADV', 'Total Scheduled Shipping Days', a.scheduled_days::double precision, 0),
    ('LOG-A08', 'LOG_ADV', 'Total Shipping Days Difference', a.difference_days::double precision, 0),
    ('LOG-A09', 'LOG_ADV', 'Severe Late Orders', a.severe_late::double precision, 0),
    ('LOG-A10', 'LOG_ADV', 'Positive Delay Days', a.positive_delay_days::double precision, 0),
    ('LOG-A11', 'LOG_ADV', 'Severe Late Share', a.severe_late::double precision / NULLIF(a.late, 0), 1e-9),
    ('COM-A01', 'COM_ADV', 'Distinct Commercial Orders', a.distinct_orders::double precision, 0),
    ('COM-A02', 'COM_ADV', 'Recorded Discount-to-Sales Ratio', a.discounts / NULLIF(a.sales, 0), 1e-9),
    ('COM-A03', 'COM_ADV', 'Recorded Profit-to-Net Ratio', a.profit / NULLIF(a.net_amount, 0), 1e-9),
    ('COM-A04', 'COM_ADV', 'Average Recorded Sales per Order', a.sales / NULLIF(a.distinct_orders, 0), 0.0001),
    ('COM-A05', 'COM_ADV', 'Average Recorded Profit per Order', a.profit / NULLIF(a.distinct_orders, 0), 0.0001),
    ('COM-A06', 'COM_ADV', 'Negative-Profit Items', a.negative_items::double precision, 0),
    ('COM-A07', 'COM_ADV', 'Negative-Profit Item Rate', a.negative_items::double precision / NULLIF(a.items, 0), 1e-9),
    ('COM-A08', 'COM_ADV', 'Positive Recorded Profit', a.positive_profit::double precision, 0.0001),
    ('COM-A09', 'COM_ADV', 'Absolute Negative Profit', a.absolute_negative_profit::double precision, 0.0001),
    ('COM-A10', 'COM_ADV', 'Positive Profit Offset Ratio', a.absolute_negative_profit / NULLIF(a.positive_profit, 0), 1e-9),
    ('COM-C01', 'COM_ADV', 'Items per Commercial Order', a.items::double precision / NULLIF(a.distinct_orders, 0), 1e-9),
    ('COM-C02', 'COM_ADV', 'Units per Commercial Order', a.units::double precision / NULLIF(a.distinct_orders, 0), 1e-9),
    ('COM-C03', 'COM_ADV', 'Units per Item', a.units::double precision / NULLIF(a.items, 0), 1e-9),
    ('COM-C04', 'COM_ADV', 'Recorded Sales per Unit', a.sales / NULLIF(a.units, 0), 0.0001)
) m(metric_id, family, base_name, sql_value, abs_tolerance)
WHERE (a.date_role = 'ORDER' OR m.family IN ('LOG_CORE', 'COM_CORE'))
  AND (NOT a.product_filter OR m.family <> 'LOG_ADV')
ORDER BY a.scenario_id, m.metric_id;

ROLLBACK;
