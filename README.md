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
6. Open `database/04_constraint_tests.sql` in a fresh query window. Execute the initial USE and SET commands, then the valid block, followed by each of the 18 numbered invalid blocks separately (including the rollback). The valid inserts should succeed, the default status should be Placed, and each invalid insert should return its documented SQL Server error. Confirm the original row counts remain unchanged.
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

The 200 order items and 100 routes are explicitly inserted using multi-row INSERT statements. The order totals are calculated from the listed item quantities and prices in the sample data. All sample data is fictional and route distances are illustrative. Orders are Placed, not confirmed; stock is not reserved yet. Relative expiry dates are based on the seed execution date.

In SSMS, use File → Open → File (Ctrl+O). Execute scripts 01–03 in order on a fresh database; for script 04 follow the block-by-block instructions above. If your database and sample data already exist, do not rerun scripts 01 or 02. The revised files do not change your existing local data. Optional indexes created by an earlier version may still exist in your local database. The Python database driver in Sprint 4 will be pyodbc; no Python package installation is required for Sprint 1.

## Repository structure

- `entity/`, `dao/`, `exception/`, `util/`, `main/`, `tests/`: Python package placeholders for later sprints.
- `database/`: schema, sample data, verification queries and constraints.
- `docs/`: ER diagram and task board.

## Design decisions and limitations

The exact prescribed six tables are preserved. SQL Server uses INT IDENTITY(1,1), NVARCHAR, DECIMAL, DATE, dbo schema and [Order] escaping. DATE is used for dates per the column definitions. Nonnegative price and valid date order checks supplement the stated quantity checks. SQL Server transactions support atomic operations and foreign keys. The introductory scripts use CREATE TABLE, INSERT, SELECT, basic joins and aggregate functions. Constraint tests use BEGIN TRANSACTION and ROLLBACK so test rows are not retained; IDENTITY_INSERT is used for fixed seed IDs and duplicate-key testing. Optional indexes, catalog-view queries, dynamic SQL, and automated test harnesses are intentionally omitted from the simplified Sprint 1 scripts. Advanced reporting is intentionally deferred to Sprint 3. There are no cost or historic sale-price fields, so the revenue query is a proxy rather than true profit. The schema has no explicit perishability discriminator; the Sprint 1 expiry query is a date-based listing report.

## Sprint 1 SQL concepts for review

- PRIMARY KEY and IDENTITY: uniquely identify records and generate integer IDs.
- FOREIGN KEY: prevents child rows from referring to missing parent records.
- CHECK: limits quantities, prices and the order of dates.
- DEFAULT: sets order status to Placed when the column is omitted.
- IDENTITY_INSERT: temporarily allows explicit IDs for the sample data and duplicate primary-key tests.
- SELECT, WHERE, INNER JOIN, COUNT, SUM and GROUP BY: view and verify data.
- GETDATE and DATEADD: create relative sample dates and near-expiry date filters.
- BEGIN TRANSACTION and ROLLBACK: keep test inserts from changing the sample database.

For invalid test blocks, a constraint error is the expected outcome: 2627 (duplicate primary key), 547 (foreign key or CHECK violation), or 515 (NULL in a NOT NULL column). The tests are manual, not the 20 Python unit tests required in Sprint 4.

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

Sprint 1 SQL and documentation are prepared. The original schema and 350 sample rows were verified by the student. The revised scripts have not yet been executed against SQL Server; manual constraint verification is pending. Python entity classes, services, unit tests and console menu are intentionally deferred to Sprints 2–4.
