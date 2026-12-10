**🇬🇧 English | 🇮🇷 [فارسی](README.fa.md)**

# Solar Panel Management System - Database Project

**Team:** E. Nima, P. Ali, S. Amir

## Project Phases
- [x] Phase 1 — Requirements
- [x] Phase 2 — ER Model
- [x] Phase 3 — Relational Schema
- [x] Phase 4 — SQL Implementation (MySQL)

## Phase Documents

### Phase 1 — Requirements

| Format | 🇬🇧 English | 🇮🇷 Persian |
|:--|:--|:--|
| 📝 Markdown | [`01-requirements.md`](docs/01-requirements.md) | [`01-requirements.fa.md`](docs/01-requirements.fa.md) |
| 📄 PDF | [`Helios-db-RC.pdf`](docs/source/Helios-db-RC.pdf) | [`Helios-db-RC-fa.pdf`](docs/source/Helios-db-RC-fa.pdf) |
| 📦 Source (`.docx`) | [`Helios-db-RC.docx`](docs/source/Helios-db-RC.docx) | [`Helios-db-RC-fa.docx`](docs/source/Helios-db-RC-fa.docx) |

### Phase 2 — ER Model

| Format | 🇬🇧 English | 🇮🇷 Persian |
|:--|:--|:--|
| 📝 Markdown | [`02-er-diagram.md`](docs/02-er-diagram.md) | [`02-er-diagram.fa.md`](docs/02-er-diagram.fa.md) |
| 🎨 Diagram source (`.drawio`) | [`Helios-db-ER.drawio`](diagrams/Helios-db-ER.drawio) | [`Helios-db-ER-fa.drawio`](diagrams/Helios-db-ER-fa.drawio) |
| 🖼️ Diagram (SVG) | [`Helios-db-ER.drawio.svg`](diagrams/Helios-db-ER.drawio.svg) | [`Helios-db-ER.fa.drawio.svg`](diagrams/Helios-db-ER-fa.drawio.svg) |

### Phase 3 — Relational Schema (ER → Tables)

| Format | 🇬🇧 English |
|:--|:--|
| 📝 Markdown | [`03-relational-schema.md`](docs/03-relational-schema.md) |
| 🎨 Diagram source (`.drawio`) | [`relational-schema.drawio`](diagrams/relational-schema.drawio) |
| 🖼️ Diagram (SVG) | [`relational-schema.drawio.svg`](diagrams/relational-schema.drawio.svg) |

### Phase 4 — SQL Implementation (MySQL)

| Format | 🇬🇧 English |
|:--|:--|
| 📝 Markdown | [`04-sql-implementation.md`](docs/04-sql-implementation.md) |
| 🗄️ DDL | [`schema.sql`](sql/schema.sql) |
| 🖼️ Diagram (SVG) | [`schema.svg`](diagrams/schema.svg) |

## Repository Structure

```
Helios-DB/
├── README.md
├── README.fa.md
├── .gitignore
├── .gitattributes
├── docs/
│   ├── requirements.md
│   ├── requirements.fa.md
│   ├── 02-er-diagram.md
│   ├── 02-er-diagram.fa.md
│   ├── 03-relational-schema.md
│   ├── 04-sql-implementation.md
│   └── source/
│       ├── Helios-db-RC.docx
│       ├── Helios-db-RC.pdf
│       ├── Helios-db-RC-fa.docx
│       └── Helios-db-RC-fa.pdf
├── diagrams/
│   ├── Helios-db-ER.drawio
│   ├── Helios-db-ER.drawio.svg
│   ├── Helios-db-ER-fa.drawio
│   ├── Helios-db-ER-fa.drawio.svg
│   ├── relational-schema.drawio
│   ├── relational-schema.drawio.svg
│   └── schema.svg
├── sql/
│   ├── schema.sql
│   └── queries/
```

## How to Run the SQL
_TBD_


## Notes
- PDFs in `docs/source/` are generated from the `.docx` files. Regenerate if the `.docx` changes.
- If the inline PDF viewer fails on GitHub, use the **Download** button, or append `?raw=true` to the PDF URL to open it in the browser's native viewer.
- **Errata:** the requirements PDFs in `docs/source/` were corrected in `3158c5cdfdc9ae56bcd86521c268131793e77a83`. The `v0.1-requirements` tag retains the pre-correction version.
---

> This README is also available in [Persian](README.fa.md). Any change to project status, structure, or phase list will be applied to **both** files.

---

## Tags

Annotated tags mark each completed phase. Use them to jump back to a finished phase or to diff two phases.

| Tag | Phase |
|---|---|
| `v0.1-requirements` | Phase 1 — Requirements |
| `v0.2-er-model` | Phase 2 — ER Model |
| `v0.3-relational-schema` | Phase 3 — Relational Schema |
| `v0.4-sql` | Phase 4 — SQL Implementation (MySQL) |
