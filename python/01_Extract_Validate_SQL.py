"""Wolf Analytics | Procurement analytics: validate SQL data and export Tableau CSVs.

Run after SQL scripts 01 through 05. Save this file in the project's python folder.
Uses Windows Authentication and a trusted local development server certificate.
For production, use a properly verified server certificate instead.
"""

import csv
from contextlib import closing
from datetime import date
from decimal import Decimal
from pathlib import Path
import sys

import pyodbc

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / 'data'
OUTPUTS = ROOT / 'outputs'
CONNECTION_STRING = (
    r'DRIVER={ODBC Driver 18 for SQL Server};SERVER=.\SQLEXPRESS;'
    'DATABASE=WolfAnalytics_Procurement;Trusted_Connection=yes;'
    'Encrypt=yes;TrustServerCertificate=yes;'
)

INTEGER_COLUMNS = {
    'vendor_id', 'order_id', 'units_ordered', 'units_received',
    'unit_cost_cents', 'total_orders', 'delivered_orders', 'open_orders',
    'cancelled_orders', 'overdue_open_orders', 'on_time_orders',
}
DECIMAL_COLUMNS = {
    'on_time_target', 'on_time_pct', 'unit_fill_pct',
    'received_value_usd', 'target_pct',
}
DATE_COLUMNS = {'order_date', 'promised_date', 'delivered_date'}
NULLABLE_COLUMNS = {'delivered_date', 'issue_reason', 'on_time_pct', 'unit_fill_pct'}


def normalize(column, value):
    """Compare typed values without treating 95.0 and 95.00 as different."""
    if value is None or value == '':
        if column not in NULLABLE_COLUMNS:
            raise ValueError(f'Unexpected missing value in {column}')
        return None
    if column in INTEGER_COLUMNS:
        return int(value)
    if column in DECIMAL_COLUMNS:
        return Decimal(str(value))
    if column in DATE_COLUMNS:
        return date.fromisoformat(str(value))
    return str(value)


def read_reference(filename):
    with (DATA / filename).open(encoding='utf-8-sig', newline='') as file:
        reader = csv.DictReader(file)
        return list(reader.fieldnames or []), list(reader)


def read_query(connection, query):
    with closing(connection.cursor()) as cursor:
        cursor.execute(query)
        columns = [item[0] for item in cursor.description]
        rows = [dict(zip(columns, row)) for row in cursor.fetchall()]
    return columns, rows


def index_rows(rows, key, label):
    result = {}
    for row in rows:
        identifier = normalize(key, row[key])
        if identifier in result:
            raise ValueError(f'{label}: duplicate {key}={identifier}')
        result[identifier] = row
    return result


def validate(reference, actual, key, label, expected_count):
    ref_cols, ref_rows = reference
    sql_cols, sql_rows = actual
    if len(set(ref_cols)) != len(ref_cols) or len(set(sql_cols)) != len(sql_cols):
        raise ValueError(f'{label}: duplicate column names')
    if set(ref_cols) != set(sql_cols):
        raise ValueError(f'{label}: column mismatch: reference={ref_cols}, SQL={sql_cols}')
    if len(ref_rows) != expected_count or len(sql_rows) != expected_count:
        raise ValueError(f'{label}: expected {expected_count} rows; CSV={len(ref_rows)}, SQL={len(sql_rows)}')
    ref_index = index_rows(ref_rows, key, label + ' CSV')
    sql_index = index_rows(sql_rows, key, label + ' SQL')
    if ref_index.keys() != sql_index.keys():
        raise ValueError(f'{label}: missing or unexpected identifiers')
    differences = []
    for identifier, ref_row in ref_index.items():
        for column in ref_cols:
            expected = normalize(column, ref_row[column])
            observed = normalize(column, sql_index[identifier][column])
            if expected != observed:
                differences.append((identifier, column, expected, observed))
    if differences:
        for identifier, column, expected, observed in differences[:10]:
            print(f'  {key}={identifier}, {column}: expected {expected!r}, got {observed!r}')
        raise ValueError(f'{label}: {len(differences)} field mismatches')
    cells = len(ref_rows) * len(ref_cols)
    print(f'PASS | {label}: {len(ref_rows):,} rows, {cells:,} fields, 0 mismatches')
    return cells


def export_csv(filename, dataset):
    columns, rows = dataset
    path = OUTPUTS / filename
    with path.open('w', encoding='utf-8-sig', newline='') as file:
        writer = csv.DictWriter(file, fieldnames=columns)
        writer.writeheader()
        writer.writerows(rows)
    print(f'Exported: {path.name}')


def main():
    print('Wolf Analytics | SQL extraction and data validation')
    print('Reporting snapshot: 2026-11-22 (fixed in SQL scorecard)')
    with closing(pyodbc.connect(CONNECTION_STRING, timeout=10)) as connection:
        print('SQL Server connection successful.')
        vendors = read_query(connection, 'SELECT vendor_id, vendor_name, category, on_time_target FROM dbo.vendors ORDER BY vendor_id;')
        orders = read_query(connection, 'SELECT order_id, vendor_id, order_date, promised_date, delivered_date, units_ordered, units_received, unit_cost_cents, status, issue_reason FROM dbo.purchase_orders ORDER BY order_id;')
        scorecard = read_query(connection, 'SELECT * FROM dbo.vw_vendor_scorecard ORDER BY vendor_id;')

    total_fields = 0
    total_fields += validate(read_reference('vendors.csv'), vendors, 'vendor_id', 'Vendor master', 8)
    total_fields += validate(read_reference('purchase_orders.csv'), orders, 'order_id', 'Purchase orders', 1200)
    total_fields += validate(read_reference('vendor_scorecard.csv'), scorecard, 'vendor_id', 'Vendor scorecard', 8)
    print(f'ALL VALIDATION CHECKS PASSED | {total_fields:,} fields compared.')

    # Export only after all comparisons have passed. Original source files are untouched.
    OUTPUTS.mkdir(exist_ok=True)
    export_csv('vendors_sql.csv', vendors)
    export_csv('purchase_orders_sql.csv', orders)
    export_csv('vendor_scorecard_sql.csv', scorecard)
    print('SUCCESS | Tableau-ready SQL extracts saved in the outputs folder.')


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, KeyError, TypeError, ArithmeticError, pyodbc.Error) as exc:
        print(f'FAILED | {exc}', file=sys.stderr)
        print('Do not use existing output files as evidence of a successful current run.', file=sys.stderr)
        sys.exit(1)
