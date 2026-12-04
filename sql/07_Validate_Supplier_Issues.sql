-- Wolf Analytics
-- Reported Supplier Issue Validation
-- 07_Validate_Supplier_Issues.sql

USE WolfAnalytics_Procurement;
GO

SELECT
    issue_reason,
    COUNT(DISTINCT order_id) AS affected_orders
FROM dbo.purchase_orders
WHERE status = 'Delivered'
    AND issue_reason IS NOT NULL
    AND TRIM(issue_reason) <> ''
GROUP BY issue_reason
ORDER BY affected_orders DESC;
GO