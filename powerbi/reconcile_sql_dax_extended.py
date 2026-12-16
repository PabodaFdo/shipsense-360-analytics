"""ShipSense 360 V3.0 | Phase 7.7C extended reconciliation.
Run beside reconcile_sql_dax.py; no additional dependencies.
"""
from __future__ import annotations
import csv
import tempfile
from decimal import Decimal
from pathlib import Path
from reconcile_sql_dax import (
    METADATA_FIELDS, SQL_FIELDS, DAX_FIELDS, read_records, require, scalar,
)

SCENARIOS = [('S18',
  'Europe Standard Class Consumer',
  'ORDER',
  None,
  None,
  'Standard Class',
  'Europe',
  None,
  'Consumer',
  None,
  None,
  None),
 ('S19',
  'Europe Consumer Electronics categories',
  'ORDER',
  None,
  None,
  None,
  'Europe',
  None,
  'Consumer',
  None,
  '13,37',
  None),
 ('S20', 'January 2018', 'ORDER', '2018-01-01', '2018-02-01', None, None, None, None, None, None, None),
 ('S21', 'October 2017', 'ORDER', '2017-10-01', '2017-11-01', None, None, None, None, None, None, None),
 ('S22',
  'First observed month',
  'ORDER',
  '2015-01-01',
  '2015-02-01',
  None,
  None,
  None,
  None,
  None,
  None,
  None),
 ('S23',
  'Empty February order month',
  'ORDER',
  '2018-02-01',
  '2018-03-01',
  None,
  None,
  None,
  None,
  None,
  None,
  None),
 ('S24',
  'Partial January month',
  'ORDER',
  '2018-01-01',
  '2018-01-16',
  None,
  None,
  None,
  None,
  None,
  None,
  None),
 ('S25',
  'December and January',
  'ORDER',
  '2017-12-01',
  '2018-02-01',
  None,
  None,
  None,
  None,
  None,
  None,
  None),
 ('S26', 'Unknown product', 'ORDER', None, None, None, None, None, None, 0, None, None),
 ('S27',
  'January Consumer',
  'ORDER',
  '2018-01-01',
  '2018-02-01',
  None,
  None,
  None,
  'Consumer',
  None,
  None,
  None),
 ('S28', 'Unfiltered', 'ORDER', None, None, None, None, None, None, None, None, None)]
METRICS = [('EXT-01', 'Order Share of All Geographies', '0.000000001'),
 ('EXT-02', 'Late Order Share of All Geographies', '0.000000001'),
 ('EXT-03', 'Recorded Sales Share of All Products', '0.000000001'),
 ('EXT-04', 'Recorded Sales Share of All Geographies', '0.000000001'),
 ('EXT-05', 'Previous Month Orders', '0'),
 ('EXT-06', 'Orders MoM Change', '0.000000001'),
 ('EXT-07', 'Previous Month Recorded Sales', '0.0001'),
 ('EXT-08', 'Recorded Sales MoM Change', '0.000000001')]
COMBINED_METRICS = [('LOG-01', 'Total Orders', '0'),
 ('LOG-02', 'Eligible Orders', '0'),
 ('LOG-03', 'Late Orders', '0'),
 ('COM-03', 'Recorded Line Sales', '0.0001')]


def reconcile(sql_rows, dax_rows):
    contract = {(s[0], mid): (s, name, Decimal(tol))
                for s in SCENARIOS
                for mid, name, tol in METRICS + (COMBINED_METRICS if s[0] == 'S18' else [])}
    require(len(contract) == 92, 'Internal contract error')
    for label, data in [('SQL', sql_rows), ('DAX', dax_rows)]:
        require(data.keys() == contract.keys(),
                f'{label} key mismatch: missing={sorted(contract.keys()-data.keys())}, unexpected={sorted(data.keys()-contract.keys())}')
    results = []
    for key, (scenario, name, tol) in sorted(contract.items()):
        s, d = sql_rows[key], dax_rows[key]
        for field, value in zip(METADATA_FIELDS, scenario):
            expected = 'NULL' if value is None else str(value)
            require(s[field] == d[field] == expected, f'Filter mismatch: {key} {field}')
        require(s['measure_name'] == d['measure_name'] == name, f'Measure name mismatch: {key}')
        require(scalar(s['abs_tolerance'], key) == tol, f'Tolerance mismatch: {key}')
        a, b = scalar(s['sql_value'], key), scalar(d['dax_value'], key)
        diff = None if a is None or b is None else b - a
        passed = (a is None and b is None) if diff is None else abs(diff) <= tol
        results.append({**s, 'dax_value': d['dax_value'],
                        'difference': 'NULL' if diff is None else str(diff),
                        'comparison_type': 'NULL_PARITY' if diff is None else 'NUMERIC',
                        'status': 'PASS' if passed else 'FAIL'})
    # Unlike earlier combined scenario S13, require actual matching orders here.
    for label, records, field in [('SQL',sql_rows,'sql_value'), ('DAX',dax_rows,'dax_value')]:
        count = scalar(records['S18','LOG-01'][field], 'S18 orders')
        require(count is not None and count > 0, f'{label} combined scenario must be non-empty')
    return results


def main():
    temp = Path(tempfile.gettempdir())
    try:
        s = read_records(temp/'shipsense360_p77_extended_sql.csv', ',', SQL_FIELDS)
        d = read_records(temp/'shipsense360_p77_extended_dax.tsv', '\t', DAX_FIELDS)
        rows = reconcile(s,d)
        out = temp/'shipsense360_p77_extended_reconciliation.csv'
        with out.open('w', encoding='utf-8', newline='') as f:
            w=csv.DictWriter(f,fieldnames=SQL_FIELDS+['dax_value','difference','comparison_type','status'])
            w.writeheader(); w.writerows(rows)
        failed = [r for r in rows if r['status'] != 'PASS']
        print('Extended comparison keys:', len(rows))
        print('Scenario / filter / measure / tolerance contract: PASS')
        print('Non-empty combined scenario orders:', s['S18','LOG-01']['sql_value'])
        print('SQL NULL values:', sum(r['sql_value']=='NULL' for r in rows))
        print('DAX BLANK values:', sum(r['dax_value']=='NULL' for r in rows))
        for kind in ['NUMERIC','NULL_PARITY']:
            group=[r for r in rows if r['comparison_type']==kind]
            print(f"{kind}: {sum(r['status']=='PASS' for r in group)}/{len(group)} PASS")
        print('Maximum absolute financial difference:', max((abs(Decimal(r['difference'])) for r in rows if r['metric_id'] in ('EXT-07','COM-03') and r['difference']!='NULL'), default=Decimal(0)))
        for sid in sorted({r['scenario_id'] for r in rows}):
            g=[r for r in rows if r['scenario_id']==sid]
            print(f"{sid}: {sum(r['status']=='PASS' for r in g)}/{len(g)} PASS")
        for r in failed[:20]:
            print('FAIL:',r['scenario_id'],r['measure_name'],r['sql_value'],r['dax_value'])
        print('Passed:',len(rows)-len(failed),'| Failed:',len(failed))
        print('Evidence CSV:',out)
        print('Extended reconciliation:', 'FAIL' if failed else 'PASS')
        return 1 if failed else 0
    except (OSError, ValueError, csv.Error) as exc:
        print('VALIDATION ERROR:',exc)
        print('No successful extended reconciliation established; do not use older evidence.')
        return 2


if __name__=='__main__':
    raise SystemExit(main())
