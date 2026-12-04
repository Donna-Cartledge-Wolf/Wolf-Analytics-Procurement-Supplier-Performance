-- Wolf Analytics
-- Supplier Issue Pareto Analysis
-- 09_Supplier_Issue_Pareto.sql

USE WolfAnalytics_Procurement;
GO

WITH issue_summary AS (

    SELECT
        LOWER(TRIM(s.value)) AS issue_category,
        COUNT(*) AS issue_occurrences

    FROM dbo.purchase_orders AS p

    CROSS APPLY STRING_SPLIT(p.issue_reason, ';') AS s

    WHERE p.status = 'Delivered'
        AND TRIM(s.value) <> ''

    GROUP BY LOWER(TRIM(s.value))
)

SELECT
    issue_category,
    issue_occurrences,

    SUM(issue_occurrences) OVER ()
        AS total_occurrences,

    CAST(
        100.0 * issue_occurrences
        / SUM(issue_occurrences) OVER ()
        AS DECIMAL(6,2)
    ) AS issue_pct,

    SUM(issue_occurrences) OVER (
        ORDER BY issue_occurrences DESC, issue_category
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_occurrences,

    CAST(
        100.0 * SUM(issue_occurrences) OVER (
            ORDER BY issue_occurrences DESC, issue_category
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        )
        / SUM(issue_occurrences) OVER ()
        AS DECIMAL(6,2)
    ) AS cumulative_pct

FROM issue_summary

ORDER BY issue_occurrences DESC, issue_category;
GO