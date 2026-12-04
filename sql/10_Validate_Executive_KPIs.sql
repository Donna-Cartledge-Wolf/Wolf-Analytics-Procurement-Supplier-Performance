-- Wolf Analytics
-- Executive Procurement KPI Validation
-- 10_Validate_Executive_KPIs.sql

USE WolfAnalytics_Procurement;
GO

SELECT
    SUM(total_orders) AS total_purchase_orders,

    SUM(received_value_usd) AS received_goods_value,

    SUM(delivered_orders) AS total_delivered_orders,

    SUM(on_time_orders) AS total_on_time_orders,

    CAST(
        100.0 * SUM(on_time_orders)
        / NULLIF(SUM(delivered_orders), 0)
        AS DECIMAL(6,2)
    ) AS overall_on_time_pct,

    COUNT(DISTINCT vendor_id) AS total_suppliers,

    COUNT(DISTINCT CASE
        WHEN sla_status = 'MEETS TARGET'
        THEN vendor_id
    END) AS suppliers_meeting_sla,

    SUM(open_orders) AS total_open_orders,

    SUM(overdue_open_orders) AS total_overdue_orders

FROM dbo.vw_vendor_scorecard;
GO