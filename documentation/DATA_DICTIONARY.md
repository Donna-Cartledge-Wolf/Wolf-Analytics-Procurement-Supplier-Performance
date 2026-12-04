# Data dictionary

Snapshot: 2026-11-22. Source files use UTF-8 CSV; blank delivery dates and issue reasons map to SQL NULL. The data represent fictional vendors and transactions.

## Vendor master — `data/vendors.csv`, `dbo.vendors`

| Field | SQL type | Meaning |
|---|---|---|
| vendor_id | INT | Unique supplier identifier; primary key |
| vendor_name | NVARCHAR(100) | Fictional supplier name |
| category | NVARCHAR(50) | Supplier product category |
| on_time_target | DECIMAL(5,4) | SLA target as a fraction, 0–1; 0.95 in this dataset |

## Purchase orders — `data/purchase_orders.csv`, `dbo.purchase_orders`

| Field | SQL type | Meaning |
|---|---|---|
| order_id | INT | Unique purchase order identifier; primary key |
| vendor_id | INT | Foreign key to vendor master |
| order_date | DATE | Order placement date |
| promised_date | DATE | Promised delivery date |
| delivered_date | DATE, nullable | Actual delivery date; blank for non-delivered orders |
| units_ordered | INT | Positive quantity ordered |
| units_received | INT | Quantity received, between zero and quantity ordered |
| unit_cost_cents | INT | Nonnegative unit cost in US cents |
| status | NVARCHAR(20) | Delivered, Open or Cancelled |
| issue_reason | NVARCHAR(100), nullable | Recorded issue reason or status-related explanation; multiple issues may be separated by semicolons |

## Supplier scorecard — `data/vendor_scorecard.csv`, `dbo.vw_vendor_scorecard`, `outputs/vendor_scorecard_sql.csv`

| Field | Definition |
|---|---|
| vendor_id, vendor_name, category | Vendor identity and classification |
| total_orders | All purchase orders for vendor |
| delivered_orders | Count with Delivered status |
| open_orders | Count with Open status |
| cancelled_orders | Count with Cancelled status |
| overdue_open_orders | Open orders with promised date strictly before 2026-11-22 |
| on_time_orders | Delivered orders with delivery date on or before promised date |
| on_time_pct | 100 × on-time orders / delivered orders |
| unit_fill_pct | 100 × delivered units received / delivered units ordered |
| received_value_usd | Sum of units received × unit cost in cents / 100 across all orders |
| target_pct | 100 × vendor SLA target |
| sla_status | MEETS TARGET, ACTION or NO DATA based on unrounded delivery performance |

Percent fields are percentage points (e.g., 95.00, not 0.95); convert to fractions before applying Tableau's percentage formatting if needed. Ratios with zero denominators are NULL.

## Pareto output — `outputs/supplier_issue_pareto_sql.csv`

| Field | Definition |
|---|---|
| issue_category | Lowercase, trimmed issue token from delivered orders |
| issue_occurrences | Number of nonblank tokens in category |
| total_occurrences | Total tokens across all categories |
| issue_pct | Category occurrences / total × 100 |
| cumulative_occurrences | Running sum ordered by descending frequency, then category name |
| cumulative_pct | Running sum / total × 100 |

The other two SQL exports (`vendors_sql.csv`, `purchase_orders_sql.csv`) have the same columns as their source counterparts.
