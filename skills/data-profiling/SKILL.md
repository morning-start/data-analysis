---
name: data-profiling
description: "Use when data sources become available, before any exploration or cleaning. Documents table schemas, field meanings, relationships, and data accessibility. This is the second step after business-analysis."
---

# Data Profiling（数据画像）

> ⚠️ **REQUIRED SUB-SKILL:** `business-analysis` MUST be completed (or explicitly waived by the user) before this skill runs.

<HARD-GATE>
**IF DATA IS INACCESSIBLE, STOP.**

Before documenting any field or table:
1. Confirm the data source exists and is reachable
2. Confirm you have the necessary permissions
3. If any data source is unavailable: document the gap, inform the user, and DO NOT fabricate field documentation

If the user only asked "show me the table structure" (skipping business analysis), this gate is reduced to: confirm data accessibility only.
</HARD-GATE>

## Trigger Conditions

- `business-analysis` has completed and data sources are identified
- User asks "what tables do we have?", "show me the schema", "describe the data structure"
- User provides a new database connection, CSV files, or API access
- Before `data-exploration` or `data-cleaning` can begin
- Onboarding to an existing project — need to understand the data landscape

## Anti-Patterns

- ❌ **Guessing field meanings** — Never write "probably means X". If the business meaning is unclear, mark it `[NEEDS CONFIRMATION]` and ask the user.
- ❌ **Ignoring table relationships** — A data dictionary without join keys is incomplete. Document every FK relationship you can find.
- ❌ **Skipping data sources** — If the business analysis requires 3 tables but only 2 are available, document the gap. Do not silently proceed with partial data.
- ❌ **Documenting PII without warning** — Flag personally identifiable information fields explicitly. Do not output raw sample data containing PII.
- ❌ **Overlooking granularity** — Every table must document "one row = one what?" If you can't determine granularity, note it.

## Execution Steps (Ordered — Do Not Skip)

### Step 0: Data Reachability Check ⚠️

For each data source identified in the business analysis:

| Check | Action |
|-------|--------|
| Exists | Can you connect/access the file or database? |
| Permission | Do you have read access? If denied, who to contact? |
| Freshness | Is the data current? When was it last updated? |
| Coverage | Does it cover the time period and scope needed? |

**Outcome**: Document reachability table. If critical sources are missing, STOP and alert the user.

### Step 1: Table Structure & Granularity

For each table:
- **Name**: physical table name or file name
- **Description**: what business entity/event does this capture?
- **Granularity**: one row = one what? (e.g., one row = one customer, one row = one order line item)
- **Volume**: approximate row count, number of columns
- **Source**: where does this data originate? (production DB, vendor API, manual upload, etc.)
- **Update cadence**: real-time, hourly, daily, batch, static snapshot

### Step 2: Field-Level Documentation

For every field, document:

```markdown
| Field | Type | Nullable | Default | Business Meaning | Enums / Range | PII? |
|-------|------|----------|---------|-----------------|---------------|------|
| {col} | {type} | Y/N | {val} | {business meaning} | {valid values} | ⚠️ |
```

- **Business Meaning**: What does this field represent in business terms? Not the technical name — the real-world meaning.
- **Enums**: If categorical, list all valid values. If numeric, note the expected range.
- **PII Flag**: Mark with ⚠️ if this field contains PII (name, email, phone, ID number, address, etc.)

### Step 3: Table Relationship Map

```dot
digraph table_relations {
    node [shape=box, style=rounded]
    edge [label="join key"]

    "table_a" -> "table_b" [label="customer_id"]
    "table_b" -> "table_c" [label="order_id"]
    "table_c" -> "table_d" [label="product_id"]

    subgraph legend {
        label = "Legend"
        "1" [label="1:1" shape=plain]
        "N" [label="1:N" shape=plain]
    }
}
```

For each relationship document:
- Source table & field → Target table & field
- Relationship type: (1:1, 1:N, M:N)
- Cardinality notes (e.g., "an order always has exactly one customer")
- Data integrity notes (e.g., "some orders reference deleted products")

### Step 4: Data Quality Pre-Assessment (Light)

Run quick checks on each table:
- **Completeness**: Which fields have high null rates? (>50% = red flag)
- **Uniqueness**: Primary key — is it unique? If not, what's the duplicate rate?
- **Freshness**: Does the latest record match the expected update cadence?
- **Consistency**: Do values pass basic sanity checks? (negative prices, future dates, etc.)

**Do NOT** deep-dive into cleaning here. That's `data-exploration`'s job. This is a quick scan for obvious red flags.

### Step 5: Write Data Dictionary

Write to `.data-analysis/data-profiling/data-dictionary.md`.

### Step 6: User Review Gate

> "Data profiling is complete. The data dictionary is at `.data-analysis/data-profiling/data-dictionary.md`. Notable findings: {key findings}. Shall I proceed to data exploration?"

## Subagent Dispatching

For projects with multiple independent data sources, dispatch parallel subagents:

```
SUBAGENT 1: Profile "sales" data source
SUBAGENT 2: Profile "marketing" data source
SUBAGENT 3: Profile "operations" data source
```

Each subagent independently produces its section of the data dictionary. Merge results in Step 5.

If a single data source has many tables (>5), further decompose:

```
SUBAGENT 1: Profile "orders" and "customers" tables
SUBAGENT 2: Profile "products" and "inventory" tables
SUBAGENT 3: Profile "payments" and "refunds" tables
```

## Workflow

```dot
digraph data_profiling {
    node [shape=box, style=rounded]

    start [label="Data profiling triggered" shape=ellipse]
    reachability [label="Step 0: Data reachability check" fillcolor=lightyellow style=filled]
    inaccessible [label="Report gaps to user\nSTOP if critical" shape=diamond]
    structure [label="Step 1: Table structure\n& granularity"]
    fields [label="Step 2: Field-level documentation"]
    relations [label="Step 3: Table relationship map"]
    quality [label="Step 4: Quick quality pre-assessment"]
    write [label="Step 5: Write data dictionary"]
    review [label="Step 6: User review" shape=diamond]
    revise [label="Revise"]
    gate [label="HARD GATE\nApproved to explore?" shape=box style=filled fillcolor=lightyellow]
    next [label="Proceed to data-exploration" shape=ellipse]

    start -> reachability
    reachability -> inaccessible [label="issues found"]
    inaccessible -> reachability [label="resolve"]
    reachability -> structure [label="all sources OK"]
    structure -> fields
    fields -> relations
    relations -> quality
    quality -> write
    write -> review
    review -> revise [label="fixes needed"]
    revise -> write
    review -> gate [label="approved"]
    gate -> next
}
```

## Output Specification

Deliverable: `.data-analysis/data-profiling/data-dictionary.md`

```markdown
# Data Dictionary

## 0. Data Accessibility Report
| Source | Status | Permission | Last Updated | Notes |
|--------|--------|-----------|-------------|-------|
| {name} | ✅/❌ | ✅/❌ | {date} | {notes} |

## 1. Table: {table_name}

**Description**: {what this table represents}
**Granularity**: one row = one {entity}
**Volume**: ~{N} rows × {M} columns
**Primary Key**: {pk_field(s)}
**Update Cadence**: {frequency}

### Fields
| Field | Type | Nullable | Default | Business Meaning | Enums / Range | PII |
|-------|------|----------|---------|-----------------|---------------|-----|
| {col} | {type} | Y/N | {val} | {meaning} | {values} | ⚠️ |

### Related Tables
| Target Table | Join Key | Relationship | Notes |
|-------------|----------|-------------|-------|
| {table} | {field} | 1:N | {notes} |

## 2. ER Diagram

```mermaid
erDiagram
    TABLE_A ||--o{ TABLE_B : "has"
    TABLE_B ||--|{ TABLE_C : "contains"
```

## 3. Quality Quick Scan
| Check | Table.Field | Status | Notes |
|-------|------------|--------|-------|
| Completeness | {t.f} | ✅/⚠️/❌ | {notes} |
| Uniqueness | {t.f} | ✅/⚠️/❌ | {notes} |
| Freshness | {t} | ✅/⚠️/❌ | {notes} |
| Consistency | {t.f} | ✅/⚠️/❌ | {notes} |

---
**Output**: `.data-analysis/data-profiling/data-dictionary.md`
**Status**: Draft / Approved
```

## Deliverables & Gates

| Deliverable | Path | Gate |
|-------------|------|------|
| Data Dictionary | `.data-analysis/data-profiling/data-dictionary.md` | **HARD GATE**: User must approve before exploration |
| ER Diagram | `.data-analysis/data-profiling/er-diagram.md` | Informational |

---

**Dependencies**: Python 3.9+, pandas (optional, for automated inference)
