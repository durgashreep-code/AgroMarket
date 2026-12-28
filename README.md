# AgroMarket – Agriculture Marketplace System

A Python 3.13 / Microsoft SQL Server console application case study for Greenfield Farmers Alliance (Hexavarsity).

## Sprint 1: Database

- Shared produce inventory
- Near-expiry stock queries
- Farm-to-buyer delivery route records
- Crop and farm revenue reporting

[ER diagram](docs/ER_Diagram.md) | [Sprint task board](docs/Sprint_1.md)

## Setup in SQL Server Management Studio (SSMS)

1. Install Microsoft SQL Server (Developer or Express), SQL Server Management Studio (SSMS), Git, VS Code and Python 3.13. SSMS alone is not the database engine.
2. Connect to your SQL Server Database Engine instance in SSMS using Windows Authentication or your configured credentials. Never commit passwords.
3. Open and run `database/01_schema.sql` on a new database.
4. Run `database/02_sample_data.sql` once, on empty tables.
5. Run `database/03_verify_schema.sql` and compare the results below.
6. Run the entire `database/04_constraint_tests.sql` in a fresh query window. It reports 20 database constraint checks (expected: 20 PASS, 0 FAIL). Confirm the original row counts remain unchanged.
7. Refresh Databases in Object Explorer and capture your own screenshots of the schema, row counts, default status and constraint errors for your review.

| Table | Expected records |
|---|---:|
| Farm | 10 |
| Buyer | 10 |
| Produce | 20 |
| Order | 10 |
| OrderItem | 200 |
| DeliveryRoute | 100 |
| Total | 350 |

The 200 order items and 100 routes are generated with CROSS JOINs. All sample data is fictional and route distances are illustrative. Orders are Placed, not confirmed; stock is not reserved yet. Relative expiry dates are based on the seed execution date.

In SSMS, use File → Open → File (Ctrl+O), select each .sql file in order, then press F5 (Execute). Do not run the seed script twice. The Python database driver in Sprint 4 will be pyodbc; no Python package installation is required for Sprint 1.

## Repository structure

- `entity/`, `dao/`, `exception/`, `util/`, `main/`, `tests/`: Python package placeholders for later sprints.
- `database/`: schema, sample data, verification queries and constraints.
- `docs/`: ER diagram and task board.

## Design decisions and limitations

The exact prescribed six tables are preserved. SQL Server uses INT IDENTITY(1,1), NVARCHAR, DECIMAL, DATE, dbo schema and [Order] escaping. DATE is used for dates per the column definitions. Nonnegative price and valid date order checks supplement the stated quantity checks. SQL Server transactions support atomic operations and foreign keys. There are no cost or historic sale-price fields, so the revenue query is a proxy rather than true profit. The schema has no explicit perishability discriminator; the Sprint 1 expiry query is a date-based listing report.

## Review and Git tag

After local SQL Server verification and screenshots, commit any remaining changes and tag:

```bash
git add .
git commit -m "Complete Sprint 1 database verification"
git tag sprint-1
git push origin main
git push origin sprint-1
```

If there are no additional changes, skip the commit step. Do not tag until verification is complete.

## Status

Sprint 1 SQL and documentation are prepared. SQL Server runtime execution and screenshots are pending. Python entity classes, services, unit tests and console menu are intentionally deferred to Sprints 2–4.
