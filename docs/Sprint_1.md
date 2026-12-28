# Sprint 1 task board

Sprint goal: create and verify the AgroMarketDB relational database.

| Task | Hours | State |
|---|---:|---|
| S1-T1 Repository and project structure | 2 | Done: GitHub repository and packages published |
| S1-T2 ER diagram | 3 | Done |
| S1-T3 DDL scripts | 4 | Original run verified; simplified scripts prepared |
| S1-T4 Sample data | 2 | Original run verified; simplified scripts prepared |
| S1-T5 Verify constraints | 3 | Done: 18/18 negative tests, default status and final counts verified |
| S1-T6 Review, demo and sprint-1 tag | 1 | Pending final review and tag |

## Ceremonies
- Day 1 stand-up: review setup and ER relationships; next, create tables; identify installation blockers.
- Day 2 stand-up: review schema; next, run seed and constraint tests; record failures.
- Review: demonstrate six tables, six foreign keys, 350 records, default status and CHECK/FK/PK rejections.
- Retrospective: record one thing that worked and one improvement after the demo.

## Verification evidence
Student-reported local SSMS results, 28 December 2026.

| Table | Expected | Observed |
|---|---:|---:|
| Farm | 10 | 10 |
| Buyer | 10 | 10 |
| Produce | 20 | 20 |
| Order | 10 | 10 |
| OrderItem | 200 | 200 |
| DeliveryRoute | 100 | 100 |
| **Total** | **350** | **350** |

| Test group | Expected | Observed | Result |
|---|---|---|---|
| Tests 1–6, duplicate key in temporary test tables | 2627 | 2627 (six times) | Pass |
| Tests 7–11, CHECK constraints | 547 | 547 (five times) | Pass |
| Tests 12–17, six foreign keys | 547 | 547 (six times) | Pass |
| Test 18, NULL Status | 515 | 515 | Pass |
| Valid default-status insert | Placed | OrderID 24, Placed | Pass |
| Counts after rollback | 350 | 350 | Pass |

The user also provided the SSMS diagram showing six tables and six relationships. Duplicate-key rejection was demonstrated on temporary tables using actual IDs; it was not an attempted duplicate insert into the six production identity columns. The revised schema and seed scripts have not been rerun on a fresh database. Attach actual SSMS screenshots for the trainer if requested. Final review and Git tag are pending.
