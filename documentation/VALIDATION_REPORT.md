# Validation report

**Project:** Wolf Analytics | Procurement & Supplier Performance Analytics  
**Reporting snapshot:** November 22, 2026  
**Review date:** December 4, 2026

## Offline review of supplied release files

The supplied archive was inspected and CSV values were independently reconciled in Python. The SQL seed literals were parsed and compared with the reference vendor and order CSVs. This is an offline review, not a fresh execution against SQL Server.

| Check | Result |
|---|---|
| SQL seed vendor rows match source | PASS - 8 |
| SQL seed order rows match source | PASS - 1,200 |
| Unique vendor and order IDs | PASS |
| All order vendor IDs exist in master | PASS |
| Valid quantities and nonnegative costs | PASS |
| Date chronology and delivery/status consistency | PASS |
| Vendor master source vs. SQL export | PASS - 32 fields |
| Purchase order source vs. SQL export | PASS - 12,000 fields |
| Scorecard source vs. SQL export | PASS - 112 fields |
| Independently recalculated supplier scorecard | PASS - all 8 rows |
| Independently recalculated Pareto output | PASS - all 4 rows |

Total reference-to-export comparison: **12,144 field values; zero differences after numeric normalization.**

## KPI reconciliation

| Measure | Verified result |
|---|---:|
| Total orders | 1,200 |
| Delivered | 1,119 |
| Open | 47 |
| Cancelled | 34 |
| On-time delivered | 976 |
| Late delivered | 143 |
| Overall on-time delivery | 87.22% |
| Suppliers meeting SLA | 1 / 8 |
| Received goods value | $5,044,279.05 |
| Overdue open | 27 |
| Non-overdue open | 20 |
| Overdue / open | 57.45% |
| Overdue / total | 2.25% |

Status reconciliation: 1,119 + 47 + 34 = 1,200. Open reconciliation: 27 + 20 = 47. Delivery reconciliation: 976 + 143 = 1,119.

## Monthly delivery reconciliation

| Month (2026) | Delivered | On time | On-time % |
|---|---:|---:|---:|
| May (partial) | 9 | 9 | 100.00% |
| June | 174 | 159 | 91.38% |
| July | 190 | 162 | 85.26% |
| August | 210 | 189 | 90.00% |
| September | 196 | 170 | 86.73% |
| October | 192 | 159 | 82.81% |
| November (partial) | 148 | 128 | 86.49% |

## Supplier issue reconciliation

187 delivered orders contain recorded issues, including nine orders with two issue reasons. This yields 196 occurrences after normalization.

| Category | Occurrences | Cumulative % |
|---|---:|---:|
| Carrier delay | 56 | 28.57% |
| Short shipment | 53 | 55.61% |
| Stockout | 53 | 82.65% |
| Processing delay | 34 | 100.00% |

The first three of four categories represent 82.65% of occurrences; this dataset does not demonstrate a literal 80/20 split.

## Local backup evidence

User-provided screenshots dated December 4, 2026 show:

- Full backup file `WolfAnalytics_Procurement_2026-12-04.bak`, displayed size 4,953 KB.
- A copy in the project backup folder.
- Successful SQL Server `RESTORE VERIFYONLY`: “The backup set on file 1 is valid.”
- Matching SHA-256 hashes between original and copied files in PowerShell.

This confirms backup verification and copy integrity as observed in the screenshots. It does not demonstrate a successful full restoration. External-drive backup and backup checksum configuration were not independently confirmed.

## Publication and review limitations

The four Tableau dashboards, navigation and profile thumbnail were visually checked in user-provided browser screenshots, including a logged-out session. Tooltip functionality was not independently exercised in this review. The Tableau workbook and backup files were not supplied for byte-level examination and are excluded from the public package.

The original T-SQL scripts and Python extraction script were read but not executed against a live SQL Server in this review. Script 12 was changed to use a configurable example path. No data or analytical formulas were changed. Python dependency range is a suggested installation requirement, not an exact record of the installed version.
