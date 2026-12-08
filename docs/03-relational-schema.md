# Phase 3 — ER → Tables (Relational Schema)

Input: [`02-er-diagram.md`](02-er-diagram.md)
Diagram: [`../diagrams/relational-schema.drawio.svg`](../diagrams/relational-schema.drawio.svg) · source [`../diagrams/relational-schema.drawio`](../diagrams/relational-schema.drawio)

_Note: from Phase 3 onward, phase documents are English-only. The Persian README still tracks overall project state — see [`../README.fa.md`](../README.fa.md)._

## 1. Translation rules applied

| ER construct (from Phase 2) | Rule | Applied to |
|---|---|---|
| Strong entity | One table; candidate key → PK | |
| 1:N relationship | FK on the N side referencing the 1 side | |
| M:N relationship | Bridge table with composite PK of both FKs | |
| 1:1 relationship | FK on one side + UNIQUE | |
| Weak entity | Own table, PK = owner PK + partial key | |
| Multi-valued attribute | Own table, PK = owner PK + value | |

## 2. Tables

Notation: `<table>(<pk> PK, … , <fk> FK → <parent>.<pk>)`

### 2.1 `<table_name>`
**PK:** `<column>`
**FK:** `<column>` → `<parent>.<pk>`

| Column | Type | Null? | Notes |
|---|---|---|---|
| | | | |

### 2.2 …

## 3. Bridge tables (M:N from Phase 2 §2)

| M:N | Bridge table | Composite PK | Extra columns |
|---|---|---|---|
| | | | |

## 4. 1:1 and weak entities

**1:1:** `<none | one line per case: FK side + UNIQUE>`

**Weak entities:** `<none | per case: table, composite PK>`

## 5. Constraints

**NOT NULL:** `<per column, or "see §2 Null? column">`

**UNIQUE:**

| Table | Column(s) | Reason |
|---|---|---|
| | | |

**CHECK:**

| Table | Constraint | Reason |
|---|---|---|
| | | |

_Referential actions (ON DELETE / ON UPDATE) are decided in Phase 5 with the SQL._

## 6. Traceability

| Phase 2 item | Phase 3 table | How |
|---|---|---|
| Entity `<X>` | `<table>` | direct |
| Relationship `<R>` (1:N) | `<table>.<fk>` | FK on N side |
| Relationship `<R>` (M:N) | `<bridge>` | two FKs, composite PK |

## 7. Diagram

![Relational schema (tables)](../diagrams/relational-schema.drawio.svg)
