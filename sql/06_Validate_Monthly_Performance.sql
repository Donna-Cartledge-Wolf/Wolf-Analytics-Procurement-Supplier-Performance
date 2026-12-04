-- Wolf Analytics
-- Monthly Delivery Performance Validation
-- 06_Validate_Monthly_Performance.sql

USE WolfAnalytics_Procurement;
GO

SELECT
    YEAR(delivered_date) AS delivery_year,
    MONTH(delivered_date) AS delivery_month,

    COUNT(*) AS delivered_orders,

    SUM(CASE
        WHEN delivered_date <= promised_date
        THEN 1 ELSE 0
    END) AS on_time_orders,

    CAST(
        100.0 * SUM(CASE
            WHEN delivered_date <= promised_date
            THEN 1 ELSE 0
        END) / COUNT(*)
        AS DECIMAL(6,2)
    ) AS on_time_pct,

    MIN(delivered_date) AS first_delivery,
    MAX(delivered_date) AS last_delivery

FROM dbo.purchase_orders

WHERE status = 'Delivered'
    AND delivered_date IS NOT NULL

GROUP BY
    YEAR(delivered_date),
    MONTH(delivered_date)

ORDER BY
    delivery_year,
    delivery_month;
GO