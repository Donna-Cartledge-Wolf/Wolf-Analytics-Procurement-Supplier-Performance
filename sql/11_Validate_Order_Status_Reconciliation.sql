USE WolfAnalytics_Procurement;
GO

SELECT
    status,
    COUNT(*) AS order_count,
    CAST(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER ()
        AS DECIMAL(6,2)
    ) AS percentage_of_total

FROM dbo.purchase_orders

GROUP BY status

ORDER BY order_count DESC;
GO