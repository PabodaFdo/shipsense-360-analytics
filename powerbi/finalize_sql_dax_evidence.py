"""Phase 7.7D: verify local exports, archive detailed evidence, and save a safe summary.
Run from the ShipSense 360 repository root. No database or Power BI changes.
"""
from __future__ import annotations

import csv
import shutil
import tempfile
from collections import Counter
from pathlib import Path

import reconcile_sql_dax as base
import reconcile_sql_dax_extended as extended

EVIDENCE_FIELDS = base.SQL_FIELDS + ['dax_value', 'difference', 'comparison_type', 'status']
SUMMARY_FIELDS = ['scenario_id', 'scenario_name', 'comparisons', 'numeric_passed',
                  'null_parity_passed', 'passed', 'failed', 'status']
BATCHES = (
    (base, 'shipsense360_p77_sql_reference.csv', 'shipsense360_p77_dax_reference.tsv',
     'shipsense360_p77_reconciliation.csv', 584, 491, 93),
    (extended, 'shipsense360_p77_extended_sql.csv', 'shipsense360_p77_extended_dax.tsv',
     'shipsense360_p77_extended_reconciliation.csv', 92, 52, 40),
)


def verify_batches(source: Path):
    all_rows = []
    archive_inputs = []
    for module, sql_name, dax_name, evidence_name, total, numeric, nulls in BATCHES:
        sql_path, dax_path, evidence_path = (source / n for n in (sql_name, dax_name, evidence_name))
        sql = base.read_records(sql_path, ',', base.SQL_FIELDS)
        dax = base.read_records(dax_path, '\t', base.DAX_FIELDS)
        rows = module.reconcile(sql, dax)
        expected = {(r['scenario_id'], r['metric_id']): r for r in rows}
        previous = base.read_records(evidence_path, ',', EVIDENCE_FIELDS)
        base.require(previous == expected, f'Stale or inconsistent evidence: {evidence_name}')
        base.require(len(rows) == total and all(r['status'] == 'PASS' for r in rows),
                     f'Failed batch: {evidence_name}')
        base.require(Counter(r['comparison_type'] for r in rows) == {'NUMERIC': numeric, 'NULL_PARITY': nulls},
                     f'Unexpected comparison counts: {evidence_name}')
        all_rows.extend(rows)
        archive_inputs.extend((sql_path, dax_path, evidence_path))
    base.require(len(all_rows) == 676, 'Unexpected total')
    base.require(len({(r['scenario_id'], r['metric_id']) for r in all_rows}) == 676, 'Duplicate comparison keys')
    base.require(len({r['measure_name'] for r in all_rows}) == 78, 'Measure coverage mismatch')
    base.require({r['scenario_id'] for r in all_rows} == {f'S{i:02}' for i in range(1, 29)}, 'Scenario coverage mismatch')
    return all_rows, archive_inputs


def summarize(rows):
    summary = []
    for sid in sorted({r['scenario_id'] for r in rows}):
        group = [r for r in rows if r['scenario_id'] == sid]
        names = {r['scenario_name'] for r in group}
        base.require(len(names) == 1, f'Scenario name mismatch: {sid}')
        passed = sum(r['status'] == 'PASS' for r in group)
        summary.append(dict(scenario_id=sid, scenario_name=next(iter(names)), comparisons=len(group),
                            numeric_passed=sum(r['status'] == 'PASS' and r['comparison_type'] == 'NUMERIC' for r in group),
                            null_parity_passed=sum(r['status'] == 'PASS' and r['comparison_type'] == 'NULL_PARITY' for r in group),
                            passed=passed, failed=len(group)-passed, status='PASS' if passed == len(group) else 'FAIL'))
    base.require(sum(r['comparisons'] for r in summary) == 676, 'Summary total mismatch')
    base.require(sum(r['numeric_passed'] for r in summary) == 543, 'Numeric total mismatch')
    base.require(sum(r['null_parity_passed'] for r in summary) == 133, 'NULL total mismatch')
    return summary


def main():
    try:
        root = Path(__file__).resolve().parents[1]
        base.require((root / '.git').exists(), 'Expected repository root')
        rows, inputs = verify_batches(Path(tempfile.gettempdir()))
        summary = summarize(rows)
        # Use a unique external folder. Do not commit small-population financial values.
        private_root = Path.home() / 'ShipSense360-validation' / 'phase7_7'
        base.require(not private_root.resolve().is_relative_to(root), 'Archive must be outside the repository')
        private_root.mkdir(parents=True, exist_ok=True)
        archive = Path(tempfile.mkdtemp(prefix='verified-', dir=private_root))
        for path in inputs:
            target = archive / path.name
            shutil.copy2(path, target)
            base.require(target.read_bytes() == path.read_bytes(), f'Archive verification failed: {path.name}')
        output = root / 'reports' / 'powerbi' / 'sql_dax_reconciliation.csv'
        output.parent.mkdir(parents=True, exist_ok=True)
        with output.open('w', encoding='utf-8', newline='') as handle:
            writer = csv.DictWriter(handle, fieldnames=SUMMARY_FIELDS, lineterminator='\n')
            writer.writeheader()
            writer.writerows(summary)
        print('Verified comparisons: 676/676 PASS')
        print('Distinct measure names: 78')
        print('Scenario summary rows: 28')
        print('Numeric comparisons: 543/543 PASS')
        print('NULL parity: 133/133 PASS')
        print('Detailed private evidence files:', len(inputs))
        print('Private archive:', archive)
        print('Repository summary:', output.relative_to(root))
        print('Evidence finalization: PASS')
        return 0
    except (OSError, ValueError, csv.Error) as exc:
        print('Evidence finalization FAILED:', exc)
        print('Do not commit a stale summary or claim successful finalization.')
        return 1


if __name__ == '__main__':
    raise SystemExit(main())
