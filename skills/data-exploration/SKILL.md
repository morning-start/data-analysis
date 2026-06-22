---
name: data-exploration
description: "Use when a dataset is ready and the data dictionary exists. Explores distributions, quality, correlations, and produces an exploration report. Must follow data-profiling — never explore data without knowing its structure first."
---

# Data Exploration（数据探索）

> ⚠️ **REQUIRED SUB-SKILLS:** `business-analysis` (for metric context) and `data-profiling` (for data dictionary) should be complete. If the user bypassed them, explore anyway but note the gap.

<HARD-GATE>
**Do NOT start analyzing, modeling, or drawing conclusions during exploration.**

This skill is about UNDERSTANDING the data, not answering business questions. If you find yourself computing business metrics or drawing conclusions, STOP — that belongs to `data-analysis`.

Exploration outputs a report. Analysis starts AFTER the report is approved.
</HARD-GATE>

## Trigger Conditions

- `data-profiling` completed and data dictionary exists
- User says "explore this data", "describe the dataset", "what's in this file?", "show me distributions"
- User provides a CSV/Excel/JSON/Parquet file directly
- Before cleaning — always explore first to understand what needs cleaning
- Before analysis — exploration findings inform method selection

## Anti-Patterns

- ❌ **Computing business metrics** — "Calculate average revenue per customer" is analysis, not exploration. Stick to statistical descriptors (mean, median, distribution shape, null rates).
- ❌ **Drawing conclusions** — "Sales peak in December" implies business meaning. State facts: "December has the highest total count in the date field."
- ❌ **Ignoring data dictionary** — If data-profiling already documented a field, don't re-describe it. Reference the dictionary.
- ❌ **Running analysis without cleaning** — If the exploration finds quality issues, flag them — don't proceed to `data-analysis` directly.
- ❌ **Silent assumptions** — Never fill nulls or transform data during exploration. Exploration is read-only.

## Execution Steps (Ordered — Do Not Skip)

### Step 1: Load and Validate
- Load the data file(s) using safe parameters (`encoding=` for CSVs, `dtype=` hints)
- If file > 100MB, warn about memory and use chunked reading
- Validate counts match data dictionary expectations (row count, column count)

### Step 2: Structure Overview
- Shape, column names, dtypes, memory usage
- Compare against data dictionary — flag discrepancies: missing columns, unexpected types

### Step 3: Quality Assessment
- **Missing values**: per-column count and percentage. Identify columns with >50% missing.
- **Duplicates**: count and ratio. If PK is defined in dictionary, verify uniqueness.
- **Outlier candidates**: IQR and Z-score quick scan on numeric columns (flag, don't remove).
- **Type consistency**: Are date fields parsed? Are numeric fields truly numeric? Any mixed-type columns?

### Step 4: Distribution Analysis
- **Numerical**: describe (count, mean, std, min, 25%, 50%, 75%, max) for each numeric column
- **Categorical**: value counts and frequency for each categorical column
- **Temporal**: if date columns exist, plot count-over-time to see gaps and range

### Step 5: Relationship Scan
- Correlation matrix for numeric columns
- Cross-tabulation for categorical pairs (if meaningful)

### Step 6: Write Exploration Report
Write to `.data-analysis/exploration/data-exploration-report.md`

### Step 7: User Review Gate

> "Exploration complete. Report at `.data-analysis/exploration/data-exploration-report.md`. 
> Key findings: {top 3 findings}.
> Recommendation: → `data-cleaning` (quality issues found) / → `data-analysis` (data is clean)."

## Subagent Dispatching

For large datasets (many columns or multiple files), split exploration:

```
SUBAGENT 1: Explore tables A, B — structure, quality, distributions
SUBAGENT 2: Explore tables C, D — structure, quality, distributions
SUBAGENT 3: Cross-table relationship scan (merges, joins, cardinality checks)
```

Each subagent writes its section of the exploration report independently.

## Workflow

```dot
digraph data_exploration {
    node [shape=box, style=rounded]

    start [shape=ellipse, label="Exploration triggered"]
    load [label="Step 1: Load & validate\n(compare vs dictionary)"]
    overview [label="Step 2: Structure overview\n(shape, types, memory)"]
    quality [label="Step 3: Quality assessment\n(missing, duplicates, outliers)"]
    dist [label="Step 4: Distribution analysis\n(numerical + categorical)"]
    rel [label="Step 5: Relationship scan\n(correlations, cross-tabs)"]
    write [label="Step 6: Write report"]
    review [shape=diamond, label="User reviews?"]
    revise [label="Revise"]
    gate [shape=box, style=filled, fillcolor=lightyellow, label="HARD GATE\nDecision: clean or analyze?"]
    clean [label="→ data-cleaning" shape=ellipse]
    analyze [label="→ data-analysis" shape=ellipse]

    start -> load
    load -> overview
    overview -> quality
    quality -> dist
    dist -> rel
    rel -> write
    write -> review
    review -> revise [label="fixes"]
    revise -> write
    review -> gate [label="approved"]
    gate -> clean [label="quality issues found"]
    gate -> analyze [label="data is clean"]
}
```

## Output Specification

Deliverable: `.data-analysis/exploration/data-exploration-report.md`

```markdown
# Data Exploration Report

## 1. Data Overview
- **Source**: {file(s)/tables}
- **Shape**: {rows} × {columns}
- **Memory**: {size}
- **Dictionary Alignment**: ✅ matches / ⚠️ discrepancies

## 2. Column Profile
| Column | Type | Non-null | Null % | Unique | Mean | Std | Min | Max | Notes |
|--------|------|----------|--------|--------|------|-----|-----|-----|-------|
| {col} | {type} | {n} | {pct} | {n} | {val} | {val} | {val} | {val} | {notes} |

## 3. Quality Summary
| Issue | Severity | Affected Columns | Details |
|-------|----------|-----------------|---------|
| Missing | H/M/L | {cols} | {details} |
| Duplicates | H/M/L | {cols} | {details} |
| Outliers | H/M/L | {cols} | {details} |
| Type issues | H/M/L | {cols} | {details} |

## 4. Key Distributions
- {column}: {distribution shape}, {range}, {notable patterns}
- {column}: {distribution shape}, {range}, {notable patterns}

## 5. Correlation Highlights
- {col_A} vs {col_B}: {correlation coefficient} ({strength} correlation)
- {col_C} vs {col_D}: {correlation coefficient} ({strength} correlation)

## 6. Recommendation
- → `data-cleaning`: {issues requiring cleaning}
- → `data-analysis`: {data is ready for analysis}

---
**Output**: `.data-analysis/exploration/data-exploration-report.md`
**Status**: Draft / Approved
```

## Deliverables & Gates

| Deliverable | Path | Gate |
|-------------|------|------|
| Exploration Report | `.data-analysis/exploration/data-exploration-report.md` | **HARD GATE**: User decides: clean or analyze |

---

**Dependencies**: Python 3.9+, pandas, numpy, jupyter (optional)
