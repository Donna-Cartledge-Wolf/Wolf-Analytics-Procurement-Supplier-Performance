-- Wolf Analytics
-- Supplier Issue Normalization
-- 08_Normalize_Supplier_Issues.sql

USE WolfAnalytics_Procurement;
GO

SELECT
    LOWER(TRIM(s.value)) AS issue_category,
    COUNT(*) AS issue_occurrences

FROM dbo.purchase_orders AS p

CROSS APPLY STRING_SPLIT(p.issue_reason, ';') AS s

WHERE p.status = 'Delivered'
    AND TRIM(s.value) <> ''

GROUP BY LOWER(TRIM(s.value))

ORDER BY
    issue_occurrences DESC,
    issue_category;
GO