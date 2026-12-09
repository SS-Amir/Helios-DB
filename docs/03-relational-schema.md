# Phase 3 — ER → Tables (Relational Schema)

Input: [`02-er-diagram.md`](02-er-diagram.md)
Diagram: [`../diagrams/relational-schema.drawio.svg`](../diagrams/relational-schema.drawio.svg) · source [`../diagrams/relational-schema.drawio`](../diagrams/relational-schema.drawio)

_Note: from Phase 3 onward, phase documents are English-only. The Persian README still tracks overall project state — see [`../README.fa.md`](../README.fa.md)._

## 1. Translation rules applied

| ER construct (from Phase 2) | Rule | Applied to |
|---|---|---|
| Strong entity | One table; candidate key → PK | `Users`, `Power_Plants`, `Inverters`, `Panel_Strings`, `Register_Maps` |
| 1:N relationship | FK on the N side referencing the 1 side (relationship attributes also move to N side) | `are deployed in` (`Inverters.Plant_ID`), `follows` (`Inverters.Map_Code`), `connects to` (`Panel_Strings.Inverter_Serial_Number`, `Wiring_Method`, `Input_Port_Number`) |
| M:N relationship | Bridge table with composite PK of both FKs (+ relationship attributes) | `is assigned to` → `User_Plant_Assignments` |
| 1:1 relationship | FK on one side + UNIQUE (or shared PK = FK for subtypes) | No standalone 1:1 binary relationship; subtype tables (`Admins`, `Experts`, `Operators`) have a 1:1 PK/FK link to `Users` |
| Weak entity | Own table, PK = owner PK + partial key | `Performance_Data` (PK = `Inverter_Serial_Number`, `Timestamp`) |
| Multi-valued attribute | Own table, PK = owner PK + value | `User_Phones`, `Register_Map_Parameters` |
| Composite attribute | Flattened into its simple component columns | `User.Full_Name` → `First_Name`, `Last_Name`; `Power_Plant.Location` → `Province`, `City`, `Exact_Address` |
| Derived attribute | Omitted from physical table (computed via queries/views) | `Power_Plant.Total_Installed_Capacity` (calculated as `SUM(Inverters.Rated_Capacity)`) |
| Disjoint inheritance (Option 8A) | Superclass table + separate table per subclass with shared PK/FK | `Users` (superclass) → `Admins`, `Experts`, `Operators` (subclasses) |

## 2. Tables

Notation: `Table(pk_col PK, ... , fk_col FK → Parent.pk_col)`

### 2.1 Users
`Users(National_ID PK, Username, First_Name, Last_Name)`

PK: `National_ID`
FK: none

| Column | Type | Null? | Notes |
|---|---|---|---|
| `National_ID` | `CHAR(10)` | NO | Unique national identifier (PK) |
| `Username` | `VARCHAR(50)` | NO | Unique login username |
| `First_Name` | `VARCHAR(50)` | NO | Component of composite `Full_Name` |
| `Last_Name` | `VARCHAR(50)` | NO | Component of composite `Full_Name` |

### 2.2 User_Phones
`User_Phones(National_ID PK/FK → Users.National_ID, Phone_Number PK)`

PK: `(National_ID, Phone_Number)`
FK: `National_ID` → `Users.National_ID`

| Column | Type | Null? | Notes |
|---|---|---|---|
| `National_ID` | `CHAR(10)` | NO | Part of composite PK; references `Users` |
| `Phone_Number` | `VARCHAR(20)` | NO | Part of composite PK; from multi-valued `Phone_Numbers` |

### 2.3 Admins
`Admins(National_ID PK/FK → Users.National_ID, Seniority_Level)`

PK: `National_ID`
FK: `National_ID` → `Users.National_ID`

| Column | Type | Null? | Notes |
|---|---|---|---|
| `National_ID` | `CHAR(10)` | NO | Shared PK/FK from superclass `Users` |
| `Seniority_Level` | `VARCHAR(30)` | NO | Subtype-specific attribute (e.g., Senior, Lead) |

### 2.4 Experts
`Experts(National_ID PK/FK → Users.National_ID, Field_of_Expertise)`

PK: `National_ID`
FK: `National_ID` → `Users.National_ID`

| Column | Type | Null? | Notes |
|---|---|---|---|
| `National_ID` | `CHAR(10)` | NO | Shared PK/FK from superclass `Users` |
| `Field_of_Expertise` | `VARCHAR(100)` | NO | Subtype-specific attribute (e.g., Electrical, SCADA) |

### 2.5 Operators
`Operators(National_ID PK/FK → Users.National_ID, Work_Shift)`

PK: `National_ID`
FK: `National_ID` → `Users.National_ID`

| Column | Type | Null? | Notes |
|---|---|---|---|
| `National_ID` | `CHAR(10)` | NO | Shared PK/FK from superclass `Users` |
| `Work_Shift` | `VARCHAR(20)` | NO | Subtype-specific attribute (`Morning`, `Afternoon`, `Night`) |

### 2.6 Power_Plants
`Power_Plants(Plant_ID PK, Plant_Name, Owner_Info, Province, City, Exact_Address, Commissioning_Date)`

PK: `Plant_ID`
FK: none

| Column | Type | Null? | Notes |
|---|---|---|---|
| `Plant_ID` | `VARCHAR(20)` | NO | Unique power plant code (PK) |
| `Plant_Name` | `VARCHAR(100)` | NO | Official name of the solar plant |
| `Owner_Info` | `VARCHAR(150)` | NO | Owner or operator name/organization |
| `Province` | `VARCHAR(50)` | NO | Component of composite `Location` |
| `City` | `VARCHAR(50)` | NO | Component of composite `Location` |
| `Exact_Address` | `VARCHAR(255)` | NO | Component of composite `Location` |
| `Commissioning_Date` | `DATE` | NO | Date the plant started operating |

*(Note: Derived attribute `Total_Installed_Capacity` is intentionally excluded from physical columns and computed dynamically from `Inverters.Rated_Capacity`.)*

### 2.7 User_Plant_Assignments
`User_Plant_Assignments(National_ID PK/FK → Users.National_ID, Plant_ID PK/FK → Power_Plants.Plant_ID, Assignment_Start_Date, Granted_Access_Level)`

PK: `(National_ID, Plant_ID)`
FK: `National_ID` → `Users.National_ID`; `Plant_ID` → `Power_Plants.Plant_ID`

| Column | Type | Null? | Notes |
|---|---|---|---|
| `National_ID` | `CHAR(10)` | NO | Part of composite PK; references `Users` |
| `Plant_ID` | `VARCHAR(20)` | NO | Part of composite PK; references `Power_Plants` |
| `Assignment_Start_Date` | `DATE` | NO | Relationship attribute from `is assigned to` |
| `Granted_Access_Level` | `VARCHAR(20)` | NO | Relationship attribute (`ReadOnly`, `Control`, `FullAdmin`) |

### 2.8 Register_Maps
`Register_Maps(Map_Code PK, Protocol_Name, Version)`

PK: `Map_Code`
FK: none

| Column | Type | Null? | Notes |
|---|---|---|---|
| `Map_Code` | `VARCHAR(30)` | NO | Unique identifier for register map (PK) |
| `Protocol_Name` | `VARCHAR(50)` | NO | Communication protocol (e.g., Modbus TCP, Modbus RTU) |
| `Version` | `VARCHAR(20)` | NO | Protocol/map version (e.g., v1.2) |

### 2.9 Register_Map_Parameters
`Register_Map_Parameters(Map_Code PK/FK → Register_Maps.Map_Code, Parameter_Name PK)`

PK: `(Map_Code, Parameter_Name)`
FK: `Map_Code` → `Register_Maps.Map_Code`

| Column | Type | Null? | Notes |
|---|---|---|---|
| `Map_Code` | `VARCHAR(30)` | NO | Part of composite PK; references `Register_Maps` |
| `Parameter_Name` | `VARCHAR(100)` | NO | Part of composite PK; from multi-valued `Communication_Parameters` |

### 2.10 Inverters
`Inverters(Serial_Number PK, Brand_Name, Model, Rated_Capacity, Connection_Type, Plant_ID FK → Power_Plants.Plant_ID, Map_Code FK → Register_Maps.Map_Code)`

PK: `Serial_Number`
FK: `Plant_ID` → `Power_Plants.Plant_ID`; `Map_Code` → `Register_Maps.Map_Code`

| Column | Type | Null? | Notes |
|---|---|---|---|
| `Serial_Number` | `VARCHAR(50)` | NO | Unique manufacturer serial number (PK) |
| `Brand_Name` | `VARCHAR(50)` | NO | Inverter manufacturer brand |
| `Model` | `VARCHAR(50)` | NO | Inverter model designation |
| `Rated_Capacity` | `DECIMAL(10,2)` | NO | Nominal capacity in kW (`> 0`) |
| `Connection_Type` | `VARCHAR(30)` | NO | Interface type (e.g., RS485, Ethernet, WiFi) |
| `Plant_ID` | `VARCHAR(20)` | NO | Total participation FK from `are deployed in` |
| `Map_Code` | `VARCHAR(30)` | NO | Total participation FK from `follows` |

### 2.11 Panel_Strings
`Panel_Strings(String_ID PK, Panel_Count, Panel_Type, Section_Capacity, Inverter_Serial_Number FK → Inverters.Serial_Number, Wiring_Method, Input_Port_Number)`

PK: `String_ID`
FK: `Inverter_Serial_Number` → `Inverters.Serial_Number`

| Column | Type | Null? | Notes |
|---|---|---|---|
| `String_ID` | `VARCHAR(30)` | NO | Unique string identifier (PK) |
| `Panel_Count` | `INT` | NO | Number of panels in the string (`> 0`) |
| `Panel_Type` | `VARCHAR(50)` | NO | Technology type (e.g., Monocrystalline, Polycrystalline) |
| `Section_Capacity` | `DECIMAL(10,2)` | NO | Total capacity of the string in kW (`> 0`) |
| `Inverter_Serial_Number` | `VARCHAR(50)` | NO | Total participation FK from `connects to` |
| `Wiring_Method` | `VARCHAR(20)` | NO | Relationship attribute (`Series`, `Parallel`) |
| `Input_Port_Number` | `INT` | NO | Relationship attribute; DC input port on inverter (`> 0`) |

### 2.12 Performance_Data
`Performance_Data(Inverter_Serial_Number PK/FK → Inverters.Serial_Number, Timestamp PK, Voltage, Generated_Power, Generated_Energy, Frequency, Temperature, Operating_Status)`

PK: `(Inverter_Serial_Number, Timestamp)`
FK: `Inverter_Serial_Number` → `Inverters.Serial_Number`

| Column | Type | Null? | Notes |
|---|---|---|---|
| `Inverter_Serial_Number` | `VARCHAR(50)` | NO | Owner PK/FK from `Inverters` (part of composite PK) |
| `Timestamp` | `TIMESTAMP` | NO | Partial key identifying time-series log entry |
| `Voltage` | `DECIMAL(8,2)` | NO | Measured voltage in Volts (`>= 0`) |
| `Generated_Power` | `DECIMAL(10,2)` | NO | Instantaneous power output in kW (`>= 0`) |
| `Generated_Energy` | `DECIMAL(12,2)` | NO | Cumulative/interval energy in kWh (`>= 0`) |
| `Frequency` | `DECIMAL(5,2)` | NO | Grid/output frequency in Hz (`> 0`) |
| `Temperature` | `DECIMAL(5,2)` | YES | Internal inverter temperature in °C |
| `Operating_Status` | `VARCHAR(30)` | NO | Status label (e.g., Normal, Fault, Standby) |

## 3. Bridge tables (M:N from Phase 2 §2)

| M:N | Bridge table | Composite PK | Extra columns |
|---|---|---|---|
| `User` — `Power_Plant` (`is assigned to`) | `User_Plant_Assignments` | `(National_ID, Plant_ID)` | `Assignment_Start_Date`, `Granted_Access_Level` |

## 4. 1:1 and weak entities

1:1: No standalone 1:1 relationship exists between independent strong entities. However, the disjoint specialization subtypes (`Admins`, `Experts`, `Operators`) each maintain a 1:1 identifying relationship with `Users`, enforced by making `National_ID` both the Primary Key and Foreign Key in each subtype table.

Weak entities: `Performance_Data` (weak entity owned by `Inverters` via the identifying relationship `is logged by`), mapped to table `Performance_Data` with composite PK `(Inverter_Serial_Number, Timestamp)`.

## 5. Constraints

NOT NULL: See §2 `Null?` column (all primary keys, foreign keys reflecting total participation, and mandatory operational attributes are `NOT NULL`; only `Performance_Data.Temperature` allows `NULL` in case a temperature sensor reading is temporarily unavailable).

UNIQUE:

| Table | Column(s) | Reason |
|---|---|---|
| `Users` | `Username` | Each user must have a distinct login username |
| `Panel_Strings` | `(Inverter_Serial_Number, Input_Port_Number)` | Two panel strings cannot occupy the exact same DC input port on the same inverter |

CHECK:

| Table | Constraint | Reason |
|---|---|---|
| `Operators` | `Work_Shift IN ('Morning', 'Afternoon', 'Night')` | Restricts work shifts to valid operational schedules |
| `User_Plant_Assignments` | `Granted_Access_Level IN ('ReadOnly', 'Control', 'FullAdmin')` | Enforces predefined RBAC access tiers |
| `Inverters` | `Rated_Capacity > 0` | Inverter nominal capacity must be strictly positive |
| `Panel_Strings` | `Panel_Count > 0 AND Section_Capacity > 0 AND Input_Port_Number > 0` | Physical panel counts, capacities, and port numbers must be positive |
| `Panel_Strings` | `Wiring_Method IN ('Series', 'Parallel')` | Only valid electrical string wiring topologies are allowed |
| `Performance_Data` | `Voltage >= 0 AND Generated_Power >= 0 AND Generated_Energy >= 0 AND Frequency > 0` | Prevents physically invalid negative electrical telemetry values |

## 6. Traceability

| Phase 2 item | Phase 3 table | How |
|---|---|---|
| Entity `User` | `Users` | Direct strong entity; `Full_Name` flattened to `First_Name`, `Last_Name` |
| Multi-valued `User.Phone_Numbers` | `User_Phones` | Separate table with composite PK `(National_ID, Phone_Number)` |
| Subtypes `Admin`, `Expert`, `Operator` | `Admins`, `Experts`, `Operators` | Disjoint inheritance (Option 8A); shared PK/FK `National_ID` |
| Entity `Power_Plant` | `Power_Plants` | Direct strong entity; `Location` flattened; derived `Total_Installed_Capacity` omitted |
| Entity `Inverter` | `Inverters` | Direct strong entity |
| Entity `Panel_String` | `Panel_Strings` | Direct strong entity |
| Entity `Register_Map` | `Register_Maps` | Direct strong entity |
| Multi-valued `Register_Map.Communication_Parameters` | `Register_Map_Parameters` | Separate table with composite PK `(Map_Code, Parameter_Name)` |
| Weak entity `Performance_Data` | `Performance_Data` | Own table with composite PK `(Inverter_Serial_Number, Timestamp)` |
| Relationship `is assigned to` (M:N) | `User_Plant_Assignments` | Bridge table with composite PK `(National_ID, Plant_ID)` + `Assignment_Start_Date`, `Granted_Access_Level` |
| Relationship `are deployed in` (1:N) | `Inverters.Plant_ID` | FK on N side referencing `Power_Plants.Plant_ID` |
| Relationship `connects to` (1:N) | `Panel_Strings.Inverter_Serial_Number` | FK on N side referencing `Inverters.Serial_Number` + `Wiring_Method`, `Input_Port_Number` |
| Relationship `follows` (N:1) | `Inverters.Map_Code` | FK on N side referencing `Register_Maps.Map_Code` |
| Identifying relationship `is logged by` (1:N) | `Performance_Data.Inverter_Serial_Number` | FK and part of composite PK on weak entity table |

## 7. Diagram

![Relational schema (tables)](../diagrams/relational-schema.drawio.svg)
