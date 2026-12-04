-- Wolf Analytics
-- Vendor Performance and Procurement Analytics
-- 05_Create_Vendor_Scorecard.sql

USE WolfAnalytics_Procurement;
GO

CREATE OR ALTER VIEW dbo.vw_vendor_scorecard AS

WITH vendor_summary AS (
    SELECT
        v.vendor_id,
        v.vendor_name,
        v.category,
        v.on_time_target,

        COUNT(p.order_id) AS total_orders,

        SUM(CASE WHEN p.status = 'Delivered'
            THEN 1 ELSE 0 END) AS delivered_orders,

        SUM(CASE WHEN p.status = 'Open'
            THEN 1 ELSE 0 END) AS open_orders,

        SUM(CASE WHEN p.status = 'Cancelled'
            THEN 1 ELSE 0 END) AS cancelled_orders,

        SUM(CASE WHEN p.status = 'Open'
            AND p.promised_date < '20261122'
            THEN 1 ELSE 0 END) AS overdue_open_orders,

        SUM(CASE WHEN p.status = 'Delivered'
            AND p.delivered_date <= p.promised_date
            THEN 1 ELSE 0 END) AS on_time_orders,

        SUM(CASE WHEN p.status = 'Delivered'
            THEN CAST(p.units_ordered AS BIGINT)
            ELSE 0 END) AS delivered_units_ordered,

        SUM(CASE WHEN p.status = 'Delivered'
            THEN CAST(p.units_received AS BIGINT)
            ELSE 0 END) AS delivered_units_received,

        SUM(COALESCE(CAST(p.units_received AS BIGINT)
            * p.unit_cost_cents, 0)) AS received_value_cents

    FROM dbo.vendors AS v

    LEFT JOIN dbo.purchase_orders AS p
        ON v.vendor_id = p.vendor_id

    GROUP BY
        v.vendor_id,
        v.vendor_name,
        v.category,
        v.on_time_target
)

SELECT
    vendor_id,
    vendor_name,
    category,
    total_orders,
    delivered_orders,
    open_orders,
    cancelled_orders,
    overdue_open_orders,
    on_time_orders,

    CAST(100.0 * on_time_orders
        / NULLIF(delivered_orders, 0)
        AS DECIMAL(6,2)) AS on_time_pct,

    CAST(100.0 * delivered_units_received
        / NULLIF(delivered_units_ordered, 0)
        AS DECIMAL(6,2)) AS unit_fill_pct,

    CAST(received_value_cents / 100.0
        AS DECIMAL(18,2)) AS received_value_usd,

    CAST(on_time_target * 100
        AS DECIMAL(6,2)) AS target_pct,

    CASE
        WHEN delivered_orders = 0
            THEN 'NO DATA'
        WHEN on_time_orders >=
            on_time_target * delivered_orders
            THEN 'MEETS TARGET'
        ELSE 'ACTION'
    END AS sla_status

FROM vendor_summary;
GO

-- Display the calculated vendor scorecard

SELECT *
FROM dbo.vw_vendor_scorecard
ORDER BY vendor_id;
GO