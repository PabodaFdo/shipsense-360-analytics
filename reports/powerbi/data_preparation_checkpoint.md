
# ShipSense 360
## Phase 7.3 - Power Query Data Preparation

- **Project Version:** V3.0
- **Checkpoint Date:** 2026-12-05
- **Status:** Import reconciliation passed
- **Storage Mode:** Import
- **Project Format:** PBIP
- **Database:** PostgreSQL 18.4

## 1. Objective

Import and prepare the validated analytical sources for
the ShipSense 360 Power BI semantic model while preserving
source grain, business definitions and financial precision.

## 2. Connection Configuration

- Server: localhost:5432
- Database: shipsense360
- Reporting role: shipsense_bi
- Native SQL: Value.NativeQuery
- Approved source objects: 9
- Authorized source columns: 56
- Model culture: en-GB

No credentials are embedded in the Power Query scripts.

## 3. Semantic Model Inventory

| Table | Validated Rows | Planned Columns |
|---|---:|---:|
| FactLogistics | 65752 | 20 |
| FactCommercial | 180519 | 16 |
| DimShippingMode | 5 | 2 |
| DimCustomerSegment | 4 | 2 |
| DimFulfillmentOutcome | 5 | 2 |
| DimOrderStatus | 10 | 2 |
| DimDestination | 3773 | 4 |
| DimProduct | 119 | 8 |
| DimDate | 1461 | 9 |
| Total | 251648 | 65 |

## 4. Data Preparation Rules

- Explicit native SQL column projections.
- Whole Number types for identifiers, keys and counts.
- Date types for order and shipping dates.
- Decimal Number types for financial values.
- Preserve original fact table grain.
- Preserve intentional null values.
- Preserve cancelled orders and negative financial values.
- Preserve unknown dimension members except the unknown date.
- No unnecessary deduplication or transaction filtering.
- No currency assumptions or financial adjustments.

## 5. Calendar Preparation

The source calendar contains 1133 valid dates from
2015-01-01 to 2018-02-06.

The Power Query calendar was extended by 328 dates to
cover complete calendar years.

Final calendar:

- Start: 2015-01-01
- End: 2018-12-31
- Rows: 1461
- Unique nonblank dates: 1461

Generated calendar attributes:

- Year
- Quarter
- Month Number
- Month Name
- Month Start
- Year Month
- Year Month Sort
- Day

Additional calendar dates do not represent generated
business transactions.

## 6. Product Category Preparation

A category_label column was introduced to distinguish
two categories sharing the Electronics name.

| Category ID | Display Label |
|---:|---|
| 13 | Electronics (13) |
| 37 | Electronics (37) |

Both expected labels were found during validation.
Original category identifiers and names were preserved.

## 7. Validation Results

| Validation Group | Passed | Failed |
|---|---:|---:|
| FactLogistics | 20 | 0 |
| FactCommercial | 12 | 0 |
| Combined dimension and model validation | 20 | 0 |
| Total | 52 | 0 |

All tested row counts and dimension key counts matched
the expected reference values.

### Logistics Reconciliation

- Orders: 65752
- Eligible orders: 62897
- Late orders: 36048
- Cancelled orders: 2855
- On-schedule orders: 11722
- Early orders: 15127
- Maximum numerical difference: 0

### Commercial Reconciliation

- Order items: 180519
- Distinct parent orders: 65752
- Quantity: 384079
- Absolute financial tolerance: 0.0001
- Maximum observed absolute difference: 0.00002361088991165161

All commercial reconciliation checks passed.
Financial values were not artificially rounded or adjusted.

## 8. Resource Configuration

- Installed RAM: 8 GB
- Auto date/time: Disabled
- Automatic relationship detection: Disabled
- Background data previews: Disabled
- Parallel table loading: One

Before FactLogistics import:

- Memory utilization: 74%
- Available memory: 2.0 GB

After FactLogistics import:

- Memory utilization: 79%
- Available memory: 1.6 GB

These observations represent system-wide memory usage,
not isolated semantic model memory consumption.

## 9. Version Control

The Power BI project uses PBIP, PBIR and TMDL definitions.

Project entry point:

    powerbi/ShipSense360.pbip

Local cache and user-specific settings are excluded
through existing Git ignore rules.

## 10. Limitations

- Aggregate reconciliation is not exhaustive row-level testing.
- Final model column metadata requires verification.
- Referential integrity and relationship behavior remain pending.
- Full-model refresh and peak memory usage remain untested.
- Actual transformation query folding remains unverified.
- Local-development TLS exception remains applicable.
- Historical Git privacy restrictions remain outstanding.
