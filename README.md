# AgroMarket – Agriculture Marketplace System

A Python 3.13 / MySQL 8 console application case study for Greenfield Farmers Alliance (Hexavarsity).

## Sprint 1: Database

- Shared produce inventory
- Near-expiry stock queries
- Farm-to-buyer delivery route records
- Crop and farm revenue reporting

[ER diagram](docs/ER_Diagram.md) | [Sprint task board](docs/Sprint_1.md)

## Setup in MySQL Workbench

1. Install MySQL 8.0.16 or later (CHECK constraints must be enforced), MySQL Workbench, Git, VS Code and Python 3.13.
2. Connect to MySQL using your own credentials. Never commit passwords.
3. Open and run `database/01_schema.sql` on a new database.
4. Run `database/02_sample_data.sql` once, on empty tables.
5. Run `database/03_verify_schema.sql` and compare the results below.
6. Run the valid transaction in `database/04_constraint_tests.sql` as a block, then run each intentionally invalid statement individually. Record the expected error codes and confirm original row counts remain unchanged.
7. Capture your own screenshots of the schema, row counts, default status and constraint errors for your review.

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

## Repository structure

- `entity/`, `dao/`, `exception/`, `util/`, `main/`, `tests/`: Python package placeholders for later sprints.
- `database/`: schema, sample data, verification queries and constraints.
- `docs/`: ER diagram and task board.

## Design decisions and limitations

The exact prescribed six tables are preserved. DATE is used for dates per the column definitions. Nonnegative price and valid date order checks supplement the stated quantity checks. InnoDB supports transactions and foreign keys. There are no cost or historic sale-price fields, so the revenue query is a proxy rather than true profit. The schema has no explicit perishability discriminator; the Sprint 1 expiry query is a date-based listing report.

## Review and Git tag

After local MySQL verification and screenshots, commit any remaining changes and tag:

```bash
git add .
git commit -m "Complete Sprint 1 database verification"
git tag sprint-1
git push origin main
git push origin sprint-1
```

If there are no additional changes, skip the commit step. Do not tag until verification is complete.

## Status

Sprint 1 SQL and documentation are prepared. MySQL runtime execution and screenshots are pending. Python entity classes, services, unit tests and console menu are intentionally deferred to Sprints 2–4.
