# Natural Earth map provenance

- Source: Natural Earth, Admin 0 – Map Units, 1:50m, version 5.1.1.
- Source archive: `ne_50m_admin_0_map_units.zip`.
- Download: https://www.naturalearthdata.com/downloads/50m-cultural-vectors/
- Terms: https://www.naturalearthdata.com/about/terms-of-use/ (public domain vector data).
- Attribution: Made with Natural Earth.
- Source SHA-256: `f449ec126985e5aab30aea4b439c2d9eb0c5d40bd722fc1036ad3b6477e25cdd`.
- Derived TopoJSON SHA-256: `3a747cbeb2c23ce4f8f49663dee8ce29addfaa8a935b4b4be13e11f34fa8a414`.

## Conversion and validation

The source contains 265 features. Antarctica is excluded for dashboard readability. Explicit subunit groupings use Belgium, Bosnia and Herzegovina, Georgia, Norway (including Jan Mayen; Svalbard remains separate), Papua New Guinea, Portugal, United Kingdom and Serbia keys. Separately coded territories remain separate. The output uses 253 unique geometry IDs, each with a matching `name` property, and 1,524 closed ring arcs. No simplification or quantization is applied; arcs are absolute coordinate rings, without shared-edge compression. All output geometries were reconstructed, checked for validity and compared to the grouped input geometries. Boundaries follow Natural Earth's representation, not an independent statement of sovereignty or historical 2015–2018 boundaries.

The 164 source destination labels have 164 unique mapped keys, including the six previously unmatched labels. Based on the existing validated country order totals, expected coverage is 65,752 of 65,752 orders (100%). Power BI model and rendering tests remain pending. No transaction data is stored in these assets. Small islands can be hard to see at world scale.

## Reproduction

The supplied `build_natural_earth_map.py` uses the source ZIP and `powerbi/mappings/P712_country_mapping.csv`. Run in a separate map-build Python environment with pyshp 2.3.1 and Shapely 2.1.2; do not modify the project's main environment merely to rebuild a static map. From the repository root, run `python powerbi/assets/build_natural_earth_map.py PATH_TO_SOURCE_ZIP`. The script writes the boundary asset, mapping CSV and calculated-column DAX. Review the files and rerun the coverage query after changing the source.

The old uncertain-license map and any embedded copies must be removed from the final report and excluded from Git. Do not delete a resource still referenced by report definitions.
