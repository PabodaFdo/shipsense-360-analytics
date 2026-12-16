"""ShipSense 360 V3.0 | Phase 7.7C.
Compare aggregate SQL CSV and DAX grid TSV using exact keys and absolute tolerances.
Run from Windows CMD: .venv/Scripts/python.exe powerbi/reconcile_sql_dax.py
No dependencies beyond the Python standard library. No database or model changes.
"""
from __future__ import annotations

import argparse
import csv
import os
import tempfile
from collections import Counter
from decimal import Decimal, InvalidOperation
from pathlib import Path

METADATA_FIELDS = ['scenario_id', 'scenario_name', 'date_role', 'date_from', 'date_to_exclusive', 'shipping_mode', 'market', 'order_region', 'customer_segment', 'product_key', 'category_ids', 'fulfillment_outcome']

METRICS = [('LOG-01', 'LOG_CORE', 'Total Orders'),
 ('LOG-02', 'LOG_CORE', 'Eligible Orders'),
 ('LOG-03', 'LOG_CORE', 'Late Orders'),
 ('LOG-04', 'LOG_CORE', 'Late Fulfillment Rate'),
 ('LOG-05', 'LOG_CORE', 'Cancelled Orders'),
 ('LOG-06', 'LOG_CORE', 'Cancellation Rate'),
 ('LOG-07', 'LOG_CORE', 'Average Actual Shipping Days'),
 ('LOG-08', 'LOG_CORE', 'Average Scheduled Shipping Days'),
 ('LOG-09', 'LOG_CORE', 'Average Shipping Days Difference'),
 ('LOG-10', 'LOG_CORE', 'On-Schedule Rate'),
 ('LOG-11', 'LOG_CORE', 'Early Fulfillment Rate'),
 ('COM-01', 'COM_CORE', 'Total Order Items'),
 ('COM-02', 'COM_CORE', 'Total Quantity'),
 ('COM-03', 'COM_CORE', 'Recorded Line Sales'),
 ('COM-04', 'COM_CORE', 'Recorded Discount Amount'),
 ('COM-05', 'COM_CORE', 'Recorded Net Amount'),
 ('COM-06', 'COM_CORE', 'Recorded Item Profit'),
 ('LOG-A01', 'LOG_ADV', 'On-Schedule Orders'),
 ('LOG-A02', 'LOG_ADV', 'Early Orders'),
 ('LOG-A03', 'LOG_ADV', 'Consistent Cancelled Orders'),
 ('LOG-A04', 'LOG_ADV', 'Unknown Outcome Orders'),
 ('LOG-A05', 'LOG_ADV', 'Conflicting Outcome Orders'),
 ('LOG-A06', 'LOG_ADV', 'Total Actual Shipping Days'),
 ('LOG-A07', 'LOG_ADV', 'Total Scheduled Shipping Days'),
 ('LOG-A08', 'LOG_ADV', 'Total Shipping Days Difference'),
 ('LOG-A09', 'LOG_ADV', 'Severe Late Orders'),
 ('LOG-A10', 'LOG_ADV', 'Positive Delay Days'),
 ('LOG-A11', 'LOG_ADV', 'Severe Late Share'),
 ('COM-A01', 'COM_ADV', 'Distinct Commercial Orders'),
 ('COM-A02', 'COM_ADV', 'Recorded Discount-to-Sales Ratio'),
 ('COM-A03', 'COM_ADV', 'Recorded Profit-to-Net Ratio'),
 ('COM-A04', 'COM_ADV', 'Average Recorded Sales per Order'),
 ('COM-A05', 'COM_ADV', 'Average Recorded Profit per Order'),
 ('COM-A06', 'COM_ADV', 'Negative-Profit Items'),
 ('COM-A07', 'COM_ADV', 'Negative-Profit Item Rate'),
 ('COM-A08', 'COM_ADV', 'Positive Recorded Profit'),
 ('COM-A09', 'COM_ADV', 'Absolute Negative Profit'),
 ('COM-A10', 'COM_ADV', 'Positive Profit Offset Ratio'),
 ('COM-C01', 'COM_ADV', 'Items per Commercial Order'),
 ('COM-C02', 'COM_ADV', 'Units per Commercial Order'),
 ('COM-C03', 'COM_ADV', 'Units per Item'),
 ('COM-C04', 'COM_ADV', 'Recorded Sales per Unit')]

SCENARIOS = [('S01', 'Unfiltered baseline', 'ORDER', None, None, None, None, None, None, None, None, None),
 ('S02', 'Second Class', 'ORDER', None, None, 'Second Class', None, None, None, None, None, None),
 ('S03', 'Europe', 'ORDER', None, None, None, 'Europe', None, None, None, None, None),
 ('S04', 'Western Europe', 'ORDER', None, None, None, None, 'Western Europe', None, None, None, None),
 ('S05', 'Consumer', 'ORDER', None, None, None, None, None, 'Consumer', None, None, None),
 ('S06', 'Representative product', 'ORDER', None, None, None, None, None, None, 'SampleProductKey', None, None),
 ('S07', 'Electronics 13', 'ORDER', None, None, None, None, None, None, None, '13', None),
 ('S08', 'Electronics 37', 'ORDER', None, None, None, None, None, None, None, '37', None),
 ('S09', 'Both Electronics categories', 'ORDER', None, None, None, None, None, None, None, '13,37', None),
 ('S10', 'January 2018 order date', 'ORDER', '2018-01-01', '2018-02-01', None, None, None, None, None, None, None),
 ('S11',
  'February 2018 shipping date',
  'SHIPPING',
  '2018-02-01',
  '2018-03-01',
  None,
  None,
  None,
  None,
  None,
  None,
  None),
 ('S12', 'February 2018 order date', 'ORDER', '2018-02-01', '2018-03-01', None, None, None, None, None, None, None),
 ('S13',
  'January Europe Standard Class Consumer',
  'ORDER',
  '2018-01-01',
  '2018-02-01',
  'Standard Class',
  'Europe',
  None,
  'Consumer',
  None,
  None,
  None),
 ('S14', 'Unknown product key', 'ORDER', None, None, None, None, None, None, 0, None, None),
 ('S15', 'Shipping canceled outcome', 'ORDER', None, None, None, None, None, None, None, None, 'Shipping canceled'),
 ('S16',
  'February shipping and product',
  'SHIPPING',
  '2018-02-01',
  '2018-03-01',
  None,
  None,
  None,
  None,
  'FebruaryProductKey',
  None,
  None),
 ('S17',
  'January 2018 shipping date',
  'SHIPPING',
  '2018-01-01',
  '2018-02-01',
  None,
  None,
  None,
  None,
  None,
  None,
  None)]

SQL_FIELDS = METADATA_FIELDS + ['metric_id', 'measure_name', 'sql_value', 'abs_tolerance']
DAX_FIELDS = METADATA_FIELDS + ['metric_id', 'measure_name', 'dax_value']
EXACT_IDS = {
    'LOG-01', 'LOG-02', 'LOG-03', 'LOG-05', 'COM-01', 'COM-02',
    'LOG-A01', 'LOG-A02', 'LOG-A03', 'LOG-A04', 'LOG-A05', 'LOG-A06',
    'LOG-A07', 'LOG-A08', 'LOG-A09', 'LOG-A10', 'COM-A01', 'COM-A06',
}
FINANCIAL_IDS = {'COM-03', 'COM-04', 'COM-05', 'COM-06', 'COM-A04',
                 'COM-A05', 'COM-A08', 'COM-A09', 'COM-C04'}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def tolerance(metric_id):
    if metric_id in EXACT_IDS:
        return Decimal('0')
    if metric_id in FINANCIAL_IDS:
        return Decimal('0.0001')
    return Decimal('0.000000001')


def read_records(path, delimiter, expected_fields):
    with path.open(encoding='utf-8-sig', newline='') as handle:
        reader = csv.DictReader(handle, delimiter=delimiter)
        require(reader.fieldnames is not None, f'Empty file: {path}')
        reader.fieldnames = [name.strip().removeprefix('[').removesuffix(']')
                             for name in reader.fieldnames]
        require(len(reader.fieldnames) == len(expected_fields)
                and set(reader.fieldnames) == set(expected_fields),
                f'Unexpected columns in {path.name}: {reader.fieldnames}')
        result = {}
        for line, record in enumerate(reader, 2):
            require(None not in record and all(v is not None for v in record.values()),
                    f'Malformed record at {path.name}:{line}')
            row = {name: value.strip() for name, value in record.items()}
            key = (row['scenario_id'], row['metric_id'])
            require(key not in result, f'Duplicate key in {path.name}: {key}')
            result[key] = row
    return result


def scalar(text, label):
    if text == 'NULL':
        return None
    require(text != '', f'Unexpected empty numeric field: {label}; use explicit NULL')
    try:
        value = Decimal(text)
    except InvalidOperation as exc:
        raise ValueError(f'Invalid numeric value for {label}: {text!r}') from exc
    require(value.is_finite(), f'Non-finite value: {label}')
    return value


def expected_contract():
    result = {}
    for scenario in SCENARIOS:
        sid, _, role, _, _, _, _, _, _, product, categories, _ = scenario
        product_filter = product is not None or categories is not None
        for mid, family, base in METRICS:
            if role == 'SHIPPING' and family not in ('LOG_CORE', 'COM_CORE'):
                continue
            if product_filter and family == 'LOG_ADV':
                continue
            prefix = ('Shipping Date - ' if role == 'SHIPPING' else
                      'Product-Aware ' if product_filter and family == 'LOG_CORE' else '')
            result[sid, mid] = (scenario, prefix + base)
    require(len(result) == 584, 'Internal contract count mismatch')
    return result


def reconcile(sql_rows, dax_rows):
    contract = expected_contract()
    for label, records in [('SQL', sql_rows), ('DAX', dax_rows)]:
        missing = sorted(contract.keys() - records.keys())
        unexpected = sorted(records.keys() - contract.keys())
        require(not missing and not unexpected,
                f'{label} inventory mismatch; missing={missing[:10]}, unexpected={unexpected[:10]}')
    result = []
    product_keys = {}
    for key, (scenario, measure_name) in sorted(contract.items()):
        s, d = sql_rows[key], dax_rows[key]
        for field, expected in zip(METADATA_FIELDS, scenario):
            # The two sample keys are independently selected by SQL and DAX.
            if field == 'product_key' and expected in ('SampleProductKey', 'FebruaryProductKey'):
                selected = s[field]
                require(selected.isdecimal() and int(selected) > 0,
                        f'Invalid sample product key at {key}: {selected!r}')
                require(product_keys.setdefault(key[0], selected) == selected,
                        f'Inconsistent SQL sample key within {key[0]}')
            else:
                selected = 'NULL' if expected is None else str(expected)
            require(s[field] == selected and d[field] == selected,
                    f'Filter mismatch {key} {field}: SQL={s[field]!r}, DAX={d[field]!r}, expected={selected!r}')
        require(s['measure_name'] == d['measure_name'] == measure_name,
                f'Measure-name mismatch at {key}')
        tol = tolerance(key[1])
        require(scalar(s['abs_tolerance'], (key, 'tolerance')) == tol,
                f'Tolerance contract mismatch at {key}')
        expected = scalar(s['sql_value'], (key, 'SQL'))
        actual = scalar(d['dax_value'], (key, 'DAX'))
        if expected is None or actual is None:
            difference = None
            passed = expected is None and actual is None
            comparison_type = 'NULL_PARITY'
        else:
            difference = actual - expected
            passed = abs(difference) <= tol
            comparison_type = 'NUMERIC'
        result.append({**s, 'dax_value': d['dax_value'],
                       'difference': 'NULL' if difference is None else str(difference),
                       'comparison_type': comparison_type,
                       'status': 'PASS' if passed else 'FAIL'})
    return result


def main():
    temp = Path(tempfile.gettempdir())
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--sql', type=Path, default=temp / 'shipsense360_p77_sql_reference.csv')
    parser.add_argument('--dax', type=Path, default=temp / 'shipsense360_p77_dax_reference.tsv')
    parser.add_argument('--output', type=Path, default=temp / 'shipsense360_p77_reconciliation.csv')
    args = parser.parse_args()
    try:
        require(args.output.resolve() not in (args.sql.resolve(), args.dax.resolve()),
                'Output must not overwrite an input file')
        sql_rows = read_records(args.sql, ',', SQL_FIELDS)
        dax_rows = read_records(args.dax, '\t', DAX_FIELDS)
        results = reconcile(sql_rows, dax_rows)
        with args.output.open('w', encoding='utf-8', newline='') as handle:
            writer = csv.DictWriter(handle, fieldnames=SQL_FIELDS + ['dax_value', 'difference', 'comparison_type', 'status'])
            writer.writeheader()
            writer.writerows(results)
        failed = [r for r in results if r['status'] == 'FAIL']
        numeric = [r for r in results if r['comparison_type'] == 'NUMERIC']
        nulls = [r for r in results if r['comparison_type'] == 'NULL_PARITY']
        print('SQL reference records:', len(sql_rows))
        print('DAX reference records:', len(dax_rows))
        print('Matched scenario / metric keys:', len(results))
        print('Scenario / filter / measure / tolerance contract: PASS')
        print('SQL NULL values:', sum(r['sql_value'] == 'NULL' for r in results))
        print('DAX BLANK values:', sum(r['dax_value'] == 'NULL' for r in results))
        print('Numeric comparisons:', len(numeric), '| Passed:', sum(r['status'] == 'PASS' for r in numeric))
        print('NULL parity comparisons:', len(nulls), '| Passed:', sum(r['status'] == 'PASS' for r in nulls))
        print('Passed:', len(results) - len(failed), '| Failed:', len(failed))
        financial = [abs(Decimal(r['difference'])) for r in numeric if r['metric_id'] in FINANCIAL_IDS]
        print('Maximum absolute financial difference:', max(financial, default=Decimal(0)))
        print('Results by scenario:')
        for sid in sorted({r['scenario_id'] for r in results}):
            group = [r for r in results if r['scenario_id'] == sid]
            print(f"  {sid}: {sum(r['status'] == 'PASS' for r in group)}/{len(group)} PASS")
        for r in failed[:20]:
            print('FAIL:', r['scenario_id'], r['metric_id'], r['measure_name'],
                  'SQL=', r['sql_value'], 'DAX=', r['dax_value'], 'Difference=', r['difference'])
        print('Evidence CSV:', args.output)
        print('Reconciliation:', 'FAIL' if failed else 'PASS')
        return 1 if failed else 0
    except (OSError, ValueError, csv.Error) as exc:
        print('VALIDATION ERROR:', exc)
        print('No successful reconciliation established; do not use older evidence files.')
        return 2


if __name__ == '__main__':
    raise SystemExit(main())
