# NHS Prescriptions SQL Analysis

SQL analysis of an NHS prescriptions dataset using T-SQL (SQL Server), as part of an Advanced Databases coursework module.

**MSc Data Science — University of Salford, Manchester**

---

## Overview

This project involves querying a prescriptions database (`PrescriptionsDB`) to answer analytical questions about drug prescribing patterns, costs, and practice behaviour across GP practices.

---

## Database Structure

| Table | Description |
|-------|-------------|
| `Drugs` | Drug catalogue with BNF codes and descriptions |
| `Prescriptions` | Individual prescriptions linked to practices and drugs |
| `Prescriptions Summary` | Monthly aggregated prescription data per practice |
| `Medical_Practice` | GP practice information |

A surrogate primary key was added to `Prescriptions Summary` and foreign keys were established to link all tables correctly before analysis began.

---

## Queries

| Task | Description |
|------|-------------|
| **Task 2** | All drugs in tablet or capsule form |
| **Task 3** | Total quantity per prescription (`QUANTITY * ITEMS`) |
| **Task 4** | Most prescribed chemical substance per month |
| **Task 5** | Prescriptions per BNF chapter — count, average, min and max cost |
| **Task 6** | Most expensive prescription per practice (over £4,000) |
| **Task 7a** | Each practice's most prescribed drug category |
| **Task 7b** | Most prescribed drugs by volume to support bulk purchasing decisions |
| **Task 7c** | Anomaly detection — prescriptions with unusually high quantity (mean + 2 standard deviations) |
| **Task 7d** | Monthly cost comparison — total, average, min and max costs ordered chronologically |

---

## Notable Techniques

- Correlated subqueries to find per-group maximums (Tasks 4, 7a)
- `STDEV()` for statistical anomaly detection (Task 7c)
- `CASE` expression for chronological month ordering (Task 7d)
- `JOIN` across multiple tables for aggregation and ranking
- Database backup with compression

---

## Files

```
nhs-prescriptions-analysis/
│
├── README.md
└── task2.sql      # All analysis queries (T-SQL)
```

## How to Run

1. Open **SQL Server Management Studio (SSMS)**
2. Restore or attach the `PrescriptionsDB` database
3. Run `task2.sql` — queries are clearly commented by task number

## Tech Stack

- **Database:** Microsoft SQL Server
- **Language:** T-SQL
- **Tool:** SQL Server Management Studio (SSMS)
