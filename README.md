<p align="center">
  <img src="images/Wolf_Analytics_Logo_LinkedIn_GitHub.png"
       alt="Wolf Analytics Logo"
       width="160">
</p>

# Wolf Analytics | Procurement & Supplier Performance Analytics

**SQL Server · T-SQL · Python · Tableau · Supplier quality and continuous improvement**

An independent business intelligence demonstration for a fictional veterinary supply network. This project connects relational database design, source-data validation, procurement analytics and executive reporting to support supplier oversight and operational decision making.

**[Explore the four interactive dashboards on Tableau Public](https://public.tableau.com/app/profile/donna.cartledge.wolf/viz/WolfAnalyticsProcurementSupplierPerformanceAnalytics/01-ExecutiveOverview)**

Reporting snapshot: **November 22, 2026**. All records and suppliers are synthetic; no actual client or employer data are represented.

## Executive summary

| Metric | Result |
|---|---:|
| Purchase orders | 1,200 |
| Received goods value | $5,044,279.05 |
| Overall on-time delivery | 87.22% |
| Delivery SLA target | 95.00% |
| Suppliers meeting SLA | 1 of 8 |
| Open purchase orders | 47 |
| Overdue open orders | 27 (57.45% of open orders) |

## Business insights and recommended actions

- **Delivery reliability:** Overall on-time delivery is 7.78 percentage points below the 95% target. Seven of eight suppliers fall short. Investigate vendor-specific causes and establish corrective-action milestones.
- **Operational backlog:** Birch and Willow account for 12 of 27 overdue open orders. Prioritize follow-up and validate revised delivery commitments.
- **Supplier exposure:** Pine and Fern combine below-target delivery performance with above-median received goods value. Consider risk-based supplier reviews, mitigation plans and alternatives where appropriate.
- **Fulfillment:** Supplier unit fill rates range from 98.59% to 99.93%. High fill rates do not necessarily imply timely deliveries; manage the two metrics separately.
- **Continuous improvement:** Carrier delay, short shipment and stockout account for 162 of 196 normalized issue occurrences (82.65%). Prioritize investigation of these categories; the recorded reasons do not establish root causes.

May and November are partial reporting months. May has only nine delivered orders, so its 100% on-time rate should be interpreted with caution.

## Technical workflow

```mermaid
flowchart LR
    A[Synthetic reference CSVs] --> B[SQL Server relational tables]
    B --> C[T-SQL scorecard and validation]
    A --> D[Python reference comparison]
    C --> D
    D --> E[Validated CSV extracts]
    B --> F[SQL Pareto export]
    E --> G[Tableau dashboards]
    F --> G
```

The project uses a vendor master and purchase order (PO) transaction table linked by vendor ID. SQL constraints protect keys, quantities, dates and status values. The scorecard view aggregates supplier performance, and separate SQL queries reconcile monthly delivery, reported issues, executive KPIs and order status.

Python compares SQL results against reference CSVs by primary key and normalized field values before exporting Tableau-ready data. The Pareto export is produced separately using T-SQL.

## Interactive dashboard suite

| Dashboard | Analytical content |
|---|---|
| 01 – Executive Overview | Six KPI cards, supplier on-time delivery, monthly delivery trend |
| 02 – Procurement & Fulfillment | Received goods value and unit fill rate by supplier |
| 03 – Supplier Risk Management | Open and overdue order backlog, supplier risk matrix |
| 04 – Supplier Quality Analysis | Reported issue combinations and normalized Pareto analysis |

The four dashboards use coordinated branding, a fixed 1200 × 800 layout, reference lines and contextual tooltips. The public workbook can be viewed without signing in.

### Dashboard previews

![Executive Procurement Overview](images/01_Executive_Overview.png)

**Additional dashboard previews:**

- [Procurement & Fulfillment](images/02_Procurement_Fulfillment.png)
- [Supplier Risk Management](images/03_Supplier_Risk_Management.png)
- [Supplier Quality Analysis](images/04_Supplier_Quality_Analysis.png)

These static previews are cropped from the published Tableau dashboards. Use the Tableau Public link above to explore the interactive workbook.

## Quality assurance and data integrity

The repository contains 12 numbered SQL scripts, including an optional backup verification script, and one Python SQL extraction/validation script. The reference files and supplied SQL CSV exports agree across **12,144 field values**, after numeric normalization. Independent offline recalculation also reproduces the supplier scorecard, Pareto and headline KPIs.

The local development database was backed up on December 4, 2026. SQL Server `RESTORE VERIFYONLY` returned a valid backup message, and PowerShell SHA-256 comparison confirmed matching hashes for the original and copied backup. The backup itself is not distributed. A full test restoration was not performed.

See [validation report](documentation/VALIDATION_REPORT.md) for the scope and limitations of these checks.

## Repository structure

```text
data/           Synthetic inputs and reference scorecard
sql/            Database creation, seed, scorecard and QC queries
python/         SQL extraction and reference validation
outputs/        Supplied SQL CSV exports for visualization
documentation/ Data dictionary, methodology and validation report
requirements.txt
CHANGELOG.md
.gitignore
```

## Reproduce the analysis

### Prerequisites

- Microsoft SQL Server (developed on SQL Server Express 17.x) and SSMS or an equivalent T-SQL client.
- Python 3 with `pyodbc` and Microsoft ODBC Driver 18 for SQL Server.
- Tableau Public or Tableau Desktop, if recreating the visualizations.

### Instructions

1. Use a **new, dedicated local development database**. Run SQL scripts `01` through `05` in order. Script 01 creates `WolfAnalytics_Procurement`; do not run the initialization scripts against an existing production database. Script 03 refuses to seed nonempty tables.
2. Run SQL scripts `06` through `11` to inspect monthly performance, issue counts, Pareto, executive metrics and order-status reconciliation. Script 04 should return no exception rows.
3. From the repository root, install the Python dependency:
   ```bash
   python -m pip install -r requirements.txt
   ```
4. The Python script defaults to the local `.\SQLEXPRESS` instance with Windows authentication; adjust `CONNECTION_STRING` if needed. Its certificate-trust setting is for a local demonstration only; use a verified certificate for production.
5. Run:
   ```bash
   python python/01_Extract_Validate_SQL.py
   ```
   After successful validation, this writes `vendors_sql.csv`, `purchase_orders_sql.csv` and `vendor_scorecard_sql.csv` into `outputs/`.
6. Execute SQL script `09` and save its result with column headers as `outputs/supplier_issue_pareto_sql.csv`. Confirm the exported values against the supplied output.
7. Use the output CSV files in Tableau to reproduce the analyses described in the [methodology](documentation/METHODOLOGY.md). The interactive workbook is available through the Tableau Public link; the packaged workbook is not distributed here.
8. Optional: create a local database backup and update the example path in script `12` before running backup verification. This step is not required to reproduce the analytics.

## Documentation

- [Data dictionary](documentation/DATA_DICTIONARY.md)
- [Analytical methodology](documentation/METHODOLOGY.md)
- [Validation report](documentation/VALIDATION_REPORT.md)
- [Change history](CHANGELOG.md)

## Author

Donna Cartledge Wolf, PhD | Wolf Analytics

Independent scientific and business data analytics portfolio project. Synthetic (mock) demonstration data only. Findings illustrate decision support techniques rather than actual supplier performance or realized business improvements.
