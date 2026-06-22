---
name: data-cleaning
description: "Use when data quality issues are found during exploration, or the user explicitly requests cleaning. Must follow data-exploration — never clean data blind."
---

# Data Cleaning（数据清洗）

> ⚠️ **REQUIRED SUB-SKILL:** `data-exploration` MUST complete first. Cleaning without exploration is guesswork.

<HARD-GATE>
**NEVER MODIFY THE ORIGINAL DATA.**

All cleaning operations MUST follow the data protection rules:

1. **Read from**: `data/` directory — original raw data (read-only through Python code)
2. **Write intermediates to**: `temp/` directory — staged cleaning results (through Python code)
3. **Write final to**: `output/` directory — cleaned final dataset (through Python code)
4. **All data operations** MUST go through Python scripts (`pd.read_csv()`, `df.to_csv()`) — never through direct Write/Edit tools

Original data in `data/` is READ-ONLY. This is non-negotiable.

Before applying any transformation:
1. Present the cleaning plan to the user
2. Get explicit approval
3. Execute with full logging (Python scripts only)
4. Verify results before proceeding
</HARD-GATE>

## Trigger Conditions

- `data-exploration` found quality issues — missing values, outliers, duplicates, type inconsistencies
- `data-profiling` flagged quality risks in the quick scan
- User says "clean this data", "fix the data quality", "handle nulls", "remove duplicates"
- Data needs format standardization before analysis (dates, strings, categories)
- Data needs transformation (reshaping, merging, aggregation) for analysis

## Anti-Patterns

- ❌ **Modifying original files** — Never write to `data/`. Read via Python, write to `temp/` or `output/`.
- ❌ **Direct tool writes** — Never use `Write`/`Edit` tools on data files. Always use Python (`df.to_csv()`).
- ❌ **Silent transformations** — Every change must be logged: what, why, how many rows affected.
- ❌ **Dropping data without review** — Before dropping rows, show the user what will be dropped and why.
- ❌ **Applying the same strategy everywhere** — Don't use `fillna(0)` on every column. Each column's missing strategy depends on its business meaning.
- ❌ **Cleaning without business context** — A negative value in "refund_amount" is valid. A negative value in "age" is not. Know the domain before cleaning.
- ❌ **No validation after cleaning** — Cleaning a column and not checking that the result makes sense is not cleaning — it's data vandalism.

## Execution Steps (Ordered — Do Not Skip)

### Step 1: Diagnose from Exploration Report

Read the exploration report from `.data-analysis/exploration/data-exploration-report.md`.

Categorize each issue:

| Issue Type | Examples | Cleaning Required? |
|-----------|----------|-------------------|
| Structural | wrong types, mixed types, parse errors | ✅ Always |
| Missing data | nulls in critical vs non-critical fields | ⚠️ Depends on % and business criticality |
| Outliers | extreme values, impossible values | ⚠️ Depends on domain knowledge |
| Duplicates | exact duplicate rows, near-duplicates | ✅ Usually |
| Format | date formats, string casing, whitespace | ✅ Always |

### Step 2: Present Cleaning Plan to User

> "Based on the exploration, I recommend these cleaning steps for {dataset}:
> 1. {action}: {reason} (affects ~{N} rows)
> 2. {action}: {reason} (affects ~{N} rows)
> 3. ...
> 
> Do you approve this plan?"

**This is a hard gate — do not proceed without approval.**

### Step 3: Execute Cleaning (With Logging)

For each operation, log:
- **Operation**: what was done (e.g., "fillna with median")
- **Column**: which column
- **Before**: stats before (e.g., 500 nulls)
- **After**: stats after (e.g., 0 nulls)
- **Rows affected**: count

Use a consistent logging pattern:

```python
def clean_column(df: pd.DataFrame, col: str, strategy: str) -> pd.DataFrame:
    """Apply cleaning strategy to column and log impact."""
    before = df[col].isna().sum()
    df[col] = df[col].fillna(df[col].median())
    after = df[col].isna().sum()
    logger.info(f"{col}: {strategy} — nulls {before}→{after}, rows affected: {before - after}")
    return df
```

### Step 4: Validate Results

- **Before vs after comparison table** (use the same quality metrics from exploration)
- **Record count preserved** (or documented reduction if rows were dropped)
- **Edge case review**: check boundary values, extreme values, new nulls introduced

### Step 5: Write Cleaning Report

Write to `.data-analysis/cleaning/data-cleaning-report.md`

### Step 6: User Review Gate

> "Cleaning complete. Report at `.data-analysis/cleaning/data-cleaning-report.md`.
> Before: {X}% complete → After: {Y}% complete.
> Ready to start analysis."

## Subagent Dispatching

For large datasets with many issues, parallelize by domain:

```
SUBAGENT 1: Handle missing values across all tables
SUBAGENT 2: Handle outlier detection and treatment
SUBAGENT 3: Handle format standardization and type conversion
```

Each subagent works on independent cleaning tasks. Results merge in Step 4 validation.

```dot
digraph subagent_cleaning {
    "Cleaning Plan" -> SUBAGENT1 [label="missing values"]
    "Cleaning Plan" -> SUBAGENT2 [label="outliers"]
    "Cleaning Plan" -> SUBAGENT3 [label="format/std"]
    SUBAGENT1 -> "Merge & Validate"
    SUBAGENT2 -> "Merge & Validate"
    SUBAGENT3 -> "Merge & Validate"
}
```

## Workflow

```dot
digraph data_cleaning {
    node [shape=box, style=rounded]

    start [shape=ellipse, label="Cleaning triggered\n(quality issues from exploration)"]
    diagnose [label="Step 1: Diagnose issues\nfrom exploration report"]
    plan [label="Step 2: Present cleaning plan\nper-column strategy"]
    approve [shape=diamond, label="User approves plan?"]
    revise_plan [label="Revise plan"]
    execute [label="Step 3: Execute with logging\n(output/cleaned_*.csv)"]
    validate [label="Step 4: Validate results\nbefore/after comparison"]
    write [label="Step 5: Write cleaning report"]
    review [shape=diamond, label="User reviews results?"]
    fix [label="Fix issues"]
    gate [shape=box, style=filled, fillcolor=lightyellow, label="HARD GATE\nProceed to analysis?"]
    next [shape=ellipse, label="→ data-analysis"]

    start -> diagnose
    diagnose -> plan
    plan -> approve
    approve -> revise_plan [label="no"]
    revise_plan -> plan
    approve -> execute [label="yes"]
    execute -> validate
    validate -> write
    write -> review
    review -> fix [label="issues"]
    fix -> execute
    review -> gate [label="OK"]
    gate -> next
}
```

## Output Specification

Deliverable: `.data-analysis/cleaning/data-cleaning-report.md`

```markdown
# Data Cleaning Report

## 1. Cleaning Plan
| Operation | Column | Strategy | Rationale | Est. Impact |
|-----------|--------|----------|-----------|-------------|
| {op} | {col} | {method} | {why} | {N} rows |

## 2. Execution Log
| # | Operation | Column | Before | After | Δ |
|---|-----------|--------|--------|-------|---|
| 1 | fillna(median) | {col} | 500 nulls | 0 nulls | -500 |

## 3. Quality Comparison
| Metric | Before | After | Change |
|--------|--------|-------|--------|
| Completeness | {X}% | {Y}% | +{Z}% |
| Duplicate rate | {X}% | {Y}% | -{Z}% |
| Type consistency | {X}% | {Y}% | +{Z}% |

## 4. Cleaned Data
- **Path**: `output/{project}_cleaned_{date}.csv`
- **Rows**: {N} (from {M})
- **Columns**: {K}

## 5. Remaining Issues
- {issue_1}: {why it was not cleaned}
- {issue_2}: {why it was not cleaned}

---
**Output**: `.data-analysis/cleaning/data-cleaning-report.md`
**Cleaned data**: `output/{project}_cleaned_{date}.csv`
**Status**: Draft / Approved
```

## Deliverables & Gates

| Deliverable | Path | Gate |
|-------------|------|------|
| Cleaning Plan | (inline, presented to user) | **HARD GATE**: User must approve before execution |
| Cleaned Dataset | `output/{project}_cleaned_{date}.csv` | System output |
| Cleaning Report | `.data-analysis/cleaning/data-cleaning-report.md` | **HARD GATE**: User confirms quality is acceptable |

---

**Dependencies**: pandas, numpy, scipy (optional)
