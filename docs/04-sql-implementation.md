# Phase 4 - SQL Implementation (MySQL)

DDL: [../sql/schema.sql](../sql/schema.sql)
Diagram: [../diagrams/schema.svg](../diagrams/schema.svg)

_Since Phase 3, phase documents are English-only. The Persian README still tracks overall project state — see [../README.fa.md](../README.fa.md)._

## 1. DBMS

- Engine: MySQL 8.0+ (Storage Engine: `InnoDB`)
- Character set / collation: `utf8mb4` / `utf8mb4_unicode_ci` (configured explicitly in `sql/schema.sql` to ensure full Unicode and Persian text support)

## 2. Tables

12 tables (plus 1 view `v_Power_Plant_Capacity` for the derived capacity attribute). See [03-relational-schema.md](03-relational-schema.md) §2 for the full column list; the diagram below shows structure and relationships.

| Table | Purpose |
|---|---|
| `Users` | Superclass storing core identity and login credentials for all system users |
| `User_Phones` | Multi-valued phone numbers associated with each user |
| `Admins` | Disjoint subtype of `Users` storing administrator seniority level |
| `Experts` | Disjoint subtype of `Users` storing technical expert specialization |
| `Operators` | Disjoint subtype of `Users` storing operator shift schedule |
| `Power_Plants` | Core solar power plant metadata, owner info, and flattened location fields |
| `User_Plant_Assignments` | Bridge table resolving the M:N monitoring assignment between users and power plants with access levels |
| `Register_Maps` | Communication protocol and version definitions shared across inverter models |
| `Register_Map_Parameters` | Multi-valued communication parameters belonging to each register map |
| `Inverters` | Inverter hardware inventory deployed in power plants and linked to a register map |
| `Panel_Strings` | Solar panel strings connected to specific inverter DC input ports with wiring topology |
| `Performance_Data` | Weak-entity time-series telemetry logs (voltage, power, energy, frequency, temperature, status) per inverter |

### Referential Actions (`ON DELETE` / `ON UPDATE`)

All foreign keys use `ON UPDATE CASCADE`. Deletion policies are chosen based on existence dependency and operational safety:

- **`ON DELETE CASCADE`**: Applied to strictly dependent tables (`User_Phones`, `Admins`, `Experts`, `Operators`, `User_Plant_Assignments`, `Register_Map_Parameters`, and the weak entity `Performance_Data`).
- **`ON DELETE RESTRICT`**: Applied to physical infrastructure links (`Inverters.Plant_ID`, `Inverters.Map_Code`, and `Panel_Strings.Inverter_Serial_Number`) to prevent accidental deletion of a power plant, register map, or inverter while active hardware is still attached.

## 3. How to run

**Option A — MySQL CLI:**

```bash
mysql -u root -p < sql/schema.sql
```

**Option B — MySQL Workbench:**

1. Connect to the local MySQL 8.0+ server instance.
2. Open `sql/schema.sql` via **File → Open SQL Script...**.
3. Execute the entire script (**Query → Execute (All or Selection)** or `Ctrl + Shift + Enter`).
4. Refresh the **Schemas** navigator to verify `solar_plant_db` contains all 12 tables and 1 view (`v_Power_Plant_Capacity`).

## 4. Deviations from Phase 3

No structural deviations from the tables, columns, keys, or constraints defined in Phase 3 (`03-relational-schema.md`). The following physical SQL-level decisions and additions were introduced during implementation:

- **Referential actions**: Explicitly defined `ON DELETE` and `ON UPDATE` policies for all 11 foreign keys (deferred from Phase 3).
- **Derived attribute view**: Added `v_Power_Plant_Capacity` (`CREATE OR REPLACE VIEW`) to dynamically compute `Power_Plant.Total_Installed_Capacity` via `COALESCE(SUM(Inverters.Rated_Capacity), 0.00)`.
- **Time-series secondary index**: Added `idx_performance_timestamp` on `Performance_Data(Timestamp)` to optimize analytical time-range queries across all inverters.
- **Identifier quoting**: Wrapped the column `` `Timestamp` `` in backticks inside `Performance_Data` to avoid keyword ambiguity in MySQL.

## 5. Diagram

![Database schema diagram](../diagrams/schema.svg)
