"""Build ShipSense 360 Shape Map from Natural Earth 5.1.1 map units.
Run from repository root with an isolated Python environment containing
pyshp and shapely. No database access or transaction data is required.
Usage: python powerbi/assets/build_natural_earth_map.py PATH_TO_SOURCE_ZIP
"""
import csv
import hashlib
import io
import json
import sys
import zipfile
from collections import defaultdict
from pathlib import Path

import shapefile
from shapely.geometry import shape, Polygon, MultiPolygon
from shapely.geometry.polygon import orient
from shapely.ops import unary_union

BASE = 'ne_50m_admin_0_map_units'
ROOT = Path(__file__).resolve().parents[1]
# Explicit subunit decisions: leave separately coded territories separate.
GROUPS = {
    'BEL': ('BFR', 'BWR', 'BCR'),
    'BIH': ('BIS', 'BHF'),
    'GEO': ('GEG',),
    'NOR': ('NOR', 'NJM'),
    'PNG': ('PNX', 'PNB'),
    'PRT': ('PMD', 'PRX', 'PAZ'),
    'GBR': ('WLS', 'SCT', 'NIR', 'ENG'),
    'SRB': ('SRS', 'SRV'),
}
OVERRIDES = {unit: key for key, units in GROUPS.items() for unit in units}


def main(source):
    mapping_path = ROOT / 'mappings/P712_country_mapping.csv'
    with mapping_path.open(encoding='utf-8-sig', newline='') as f:
        mapping = list(csv.DictReader(f))
    assert len(mapping) == len({r['source_country'] for r in mapping}) == len({r['iso_alpha3'] for r in mapping}) == 164
    with zipfile.ZipFile(source) as z:
        assert z.read(BASE + '.VERSION.txt').decode().strip() == '5.1.1'
        reader = shapefile.Reader(shp=io.BytesIO(z.read(BASE+'.shp')), shx=io.BytesIO(z.read(BASE+'.shx')), dbf=io.BytesIO(z.read(BASE+'.dbf')), encoding='utf-8')
        groups = defaultdict(list)
        names = defaultdict(set)
        used_units = set()
        count = len(reader)
        for rec in reader.iterShapeRecords():
            r = rec.record.as_dict()
            iso, unit = r['ISO_A3'], r['GU_A3']
            if iso == 'ATA':
                continue
            key = OVERRIDES.get(unit, iso if iso != '-99' else 'NE_'+unit)
            geom = shape(rec.shape.__geo_interface__)
            assert geom.is_valid and not geom.is_empty, unit
            groups[key].append(geom)
            names[key].add(r['ADMIN'] if key in GROUPS else r['GEOUNIT'])
            used_units.add(unit)
    assert set(OVERRIDES) <= used_units
    assert {r['iso_alpha3'] for r in mapping} <= groups.keys()
    arcs, geometries = [], []
    # Unquantized absolute coordinates: one closed arc per ring. No simplification.
    def ring_arc(ring):
        points = [[float(x), float(y)] for x, y in ring.coords]
        assert len(points) >= 4 and points[0] == points[-1]
        assert all(-180.000001 <= x <= 180.000001 and -90 <= y <= 90 for x,y in points)
        arcs.append(points)
        return [len(arcs)-1]
    def polygon_arcs(poly):
        poly = orient(poly, sign=-1.0)  # Clockwise exterior for spherical map rendering.
        return [ring_arc(poly.exterior)] + [ring_arc(hole) for hole in poly.interiors]
    for key in sorted(groups):
        g = unary_union(groups[key])
        assert g.is_valid and not g.is_empty and g.geom_type in ('Polygon','MultiPolygon'), key
        display = ' / '.join(sorted(names[key]))
        geometries.append({'type':g.geom_type, 'id':key, 'properties':{'name':key, 'boundary_name':display}, 'arcs':polygon_arcs(g) if g.geom_type=='Polygon' else [polygon_arcs(p) for p in g.geoms]})
    topology = {'type':'Topology','objects':{'countries':{'type':'GeometryCollection','geometries':geometries}},'arcs':arcs}
    out = ROOT/'assets/world_countries_natural_earth_50m.json'
    out.write_text(json.dumps(topology,ensure_ascii=False,separators=(',',':'),allow_nan=False),encoding='utf-8')
    # Independently reconstruct all output polygons and check validity and key uniqueness.
    parsed=json.loads(out.read_text(encoding='utf-8'))
    keys=set()
    for g in parsed['objects']['countries']['geometries']:
        assert g['id'] not in keys and g['properties']['name']==g['id']
        keys.add(g['id'])
        def reconstruct(refs):
            rings=[parsed['arcs'][r[0]] for r in refs]
            return Polygon(rings[0],rings[1:])
        restored=reconstruct(g['arcs']) if g['type']=='Polygon' else MultiPolygon([reconstruct(p) for p in g['arcs']])
        assert restored.is_valid and not restored.is_empty and restored.equals(unary_union(groups[g['id']])), g['id']
    for row in mapping:
        k=row['iso_alpha3']; row.update(map_country_key=k,boundary_name=' / '.join(sorted(names[k])),mapping_status='matched')
    with mapping_path.open('w',encoding='utf-8-sig',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=list(mapping[0])); writer.writeheader(); writer.writerows(mapping)
    lines=['Map Country Key =','SWITCH (','    DimDestination[order_country],']
    for row in mapping:
        lines.append('    "'+row['source_country'].replace('"','""')+'", "'+row['map_country_key']+'",')
    lines.extend(['    BLANK ()',')'])
    (ROOT/'dax/P712_Map_Country_Key.dax').write_text('\n'.join(lines)+'\n',encoding='utf-8')
    print('Source features:',count,'| Output unique areas:',len(keys),'| Arc count:',len(arcs))
    print('Matched mapping entries:',sum(r['map_country_key'] in keys for r in mapping),'/',len(mapping))
    print('Source ZIP SHA256:',hashlib.sha256(source.read_bytes()).hexdigest())
    print('TopoJSON SHA256:',hashlib.sha256(out.read_bytes()).hexdigest())
    print('Output bytes:',out.stat().st_size)

if __name__ == '__main__':
    main(Path(sys.argv[1]))
