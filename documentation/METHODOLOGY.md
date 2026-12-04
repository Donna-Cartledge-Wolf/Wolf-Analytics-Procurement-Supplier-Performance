# Analytical methodology

## SQL workflow

| Script | Purpose |
|---|---|
| 01_Create_Database.sql | Create dedicated project database |
| 02_Create_Tables.sql | Define vendor and order tables, keys and constraints |
| 03_Load_Source_Data.sql | Transactional seed of 8 vendors and 1,200 orders; rejects nonempty tables |
| 04_Validate_Source_Data.sql | Detect duplicate IDs, invalid relationships, quantities, dates and status inconsistencies |
| 05_Create_Vendor_Scorecard.sql | Join vendors to orders; aggregate operational metrics in a reusable view |
| 06_Validate_Monthly_Performance.sql | Aggregate delivered orders by actual delivery month |
| 07_Validate_Supplier_Issues.sql | Count distinct affected delivered orders by recorded issue combination |
| 08_Normalize_Supplier_Issues.sql | Split semicolon-separated issue reasons, trim and lowercase |
| 09_Supplier_Issue_Pareto.sql | Compute category shares and cumulative percentages using window functions |
| 10_Validate_Executive_KPIs.sql | Reconcile totals and weighted delivery performance |
| 11_Validate_Order_Status_Reconciliation.sql | Reconcile mutually exclusive order statuses |
| 12_Verify_Database_Backup.sql | Optional verification of an existing local backup; path must be configured |

## Python extraction and validation

`01_Extract_Validate_SQL.py` uses pyodbc to connect to the local SQL Server instance with Windows authentication. It compares headers, expected row counts, unique IDs, matching key sets and typed field values against reference CSVs. Decimal formatting differences are normalized. It exports three datasets only after the comparisons pass. A failed run must not be inferred to be successful merely because old outputs exist.

## KPI and visualization logic

- Total orders: count all purchase orders, regardless of status.
- Received goods value: sum units received × cost in cents, converted to USD.
- Overall on-time delivery: 976 / 1,119 = 87.22%; not an unweighted average of supplier percentages.
- Suppliers meeting SLA: count suppliers at or above their own target; all eight targets are 95%.
- Open orders: count status Open. Overdue: Open and promised date earlier than snapshot. Overdue fraction: 27 / 47.
- Monthly delivery performance: delivered orders only, grouped by actual delivery month. May and November are partial periods.
- Supplier unit fill rate: delivered units received / delivered units ordered. The dot plot uses an expanded scale (98–100%) to show differences.
- Supplier risk matrix: received goods value vs. on-time performance, with the median received value ($633,324.08) and 95% SLA as reference lines. High-value, low-reliability suppliers merit attention. These axes are risk-screening proxies, not a comprehensive risk rating.
- Reported issues: delivered orders with nonblank issue reason, counted once per recorded combination.
- Pareto: split multi-issue combinations into separate category occurrences. Sort by count descending and category alphabetically for ties. Use an 80% cumulative reference line. Do not treat counts as confirmed root causes.

## Scope limitations

The snapshot is fixed, not a live data feed. The model has one row per purchase order, not separate line items or delivery events. It does not estimate lost sales, customer harm, financial losses, or realized savings. Received goods value is not necessarily invoiced spend. No causal claims or actual supplier judgments are made.
