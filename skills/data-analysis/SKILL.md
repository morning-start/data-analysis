---
name: data-analysis
description: "Use when data is clean, business questions are defined, and it's time to compute metrics, run statistics, test hypotheses, or build simple models. Must follow data-cleaning — analysis on dirty data is worthless."
---

# Data Analysis（数据分析）

> ⚠️ **REQUIRED SUB-SKILLS:** `business-analysis` (metric definitions), `data-exploration` (data understanding), `data-cleaning` (clean data).

<HARD-GATE>
**Before computing ANY metric, confirm its formula with the user.**

"Calculate average order value" can mean:
- Total revenue ÷ total orders
- Sum of (revenue per order) ÷ count of orders
- Median of order values
- Revenue ÷ number of customers (i.e., revenue per customer)

These produce different numbers. Get explicit approval on every formula before running the calculation.

If a metric's definition from `business-analysis` is ambiguous, STOP and clarify.
</HARD-GATE>

## Trigger Conditions

- `data-cleaning` completed (or data is confirmed clean from exploration)
- User asks: "analyze {topic}", "find trends", "compare {A} vs {B}", "run statistics"
- User asks: "calculate these metrics", "test if {A} differs from {B}"
- Business analysis document defines metrics that need computation

## Anti-Patterns

- ❌ **Analysis on dirty data** — If you didn't run exploration and cleaning first, stop and run them. The results cannot be trusted otherwise.
- ❌ **Ambiguous metrics** — "Revenue" is not a metric definition. "Gross revenue excluding tax, recognized at order date" is.
- ❌ **p-value fishing** — Running 20 tests and reporting only the 2 significant ones without correction.
- ❌ **No effect size** — "p < 0.05, therefore significant" is incomplete. Report effect size and confidence intervals.
- ❌ **Confusing correlation with causation** — Explicitly note when relationships could have alternative explanations.
- ❌ **Ignoring assumptions** — t-test assumes normality. ANOVA assumes homoscedasticity. Check and state the assumptions.
- ❌ **Silent failures** — If a statistical method fails (singular matrix, convergence error), report it. Do not silently fall back to a different method.

## Execution Steps (Ordered — Do Not Skip)

### Step 0: Confirm Metrics with User

Before running any code, extract the metrics list from the business analysis document and confirm each one:

| Metric | Formula from BA Document | Confirmed? |
|--------|-------------------------|------------|
| {metric} | {formula} | ✅ / ❌ |
| {metric} | {formula} | ✅ / ❌ |

**This is a hard gate. If any metric is ambiguous, ask the user for clarification.**

### Step 1: Load Clean Data

```python
df = pd.read_csv("output/{project}_cleaned_{date}.csv")
```

Verify row count, column count, and quality against the cleaning report.

### Step 2: Descriptive Statistics

- For each metric KPI: central tendency, dispersion, distribution shape
- Group by relevant dimensions (from business analysis)
- Segment comparisons where applicable

### Step 3: Hypothesis Testing (If Applicable)

- Define null and alternative hypotheses in plain language
- Check assumptions (normality, equal variance)
- Select appropriate test
- Report: test statistic, p-value, effect size, confidence interval, practical significance

### Step 4: Trend Analysis & Relationships

- Time-based trends (if temporal data exists)
- Correlation analysis
- Simple regression if predictive insight is needed
- **Do NOT** build production models. This is exploratory analysis.

### Step 5: Write Analysis Report

Write to `.data-analysis/analysis/data-analysis-report.md`

### Step 6: User Review Gate

> "Analysis complete. Report at `.data-analysis/analysis/data-analysis-report.md`.
> Key findings:
> 1. {finding} — {implication}
> 2. {finding} — {implication}
> 
> Shall I proceed to visualization?"

## Subagent Dispatching

For independent analysis directions, parallelize:

```
SUBAGENT 1: Descriptive statistics and KPI computation
SUBAGENT 2: Hypothesis testing (comparisons, A/B tests)
SUBAGENT 3: Trend and time-series analysis
```

Each subagent works from the same clean dataset and writes its own section.

## Workflow

```dot
digraph data_analysis {
    node [shape=box, style=rounded]

    start [shape=ellipse, label="Analysis triggered"]
    confirm [label="Step 0: Confirm metric formulas\nwith user" fillcolor=lightyellow style=filled]
    ambiguous [shape=diamond, label="All metrics clear?"]
    clarify [label="Ask user for clarification"]
    load [label="Step 1: Load cleaned data"]
    desc [label="Step 2: Descriptive statistics\nKPI computation"]
    hypo [label="Step 3: Hypothesis testing\n(if applicable)"]
    trend [label="Step 4: Trends & correlations"]
    write [label="Step 5: Write analysis report"]
    review [shape=diamond, label="User reviews?"]
    revise [label="Revise analysis"]
    gate [shape=box, style=filled, fillcolor=lightyellow, label="HARD GATE\nProceed to visualization?"]
    next [shape=ellipse, label="→ data-visualization"]

    start -> confirm
    confirm -> ambiguous
    ambiguous -> clarify [label="no"]
    clarify -> confirm
    ambiguous -> load [label="yes"]
    load -> desc
    desc -> hypo
    hypo -> trend
    trend -> write
    write -> review
    review -> revise [label="fixes"]
    revise -> write
    review -> gate [label="approved"]
    gate -> next
}
```

## Output Specification

Deliverable: `.data-analysis/analysis/data-analysis-report.md`

```markdown
# Data Analysis Report

## 0. Metrics Confirmed
| Metric | Definition | Source | Value | Group |
|--------|-----------|--------|-------|-------|
| {metric} | {formula} | {table.field} | {value} | {segment} |

## 1. Descriptive Summary
| Metric | Mean | Median | Std | Min | Max | N |
|--------|------|--------|-----|-----|-----|---|
| {var} | {val} | {val} | {val} | {val} | {val} | {n} |

## 2. Segmentation
| Dimension | Segment | Metric Value | vs Baseline | Notes |
|-----------|---------|-------------|-------------|-------|
| {dim} | {seg} | {val} | {Δ} | {notes} |

## 3. Hypothesis Tests
| Test | H₀ | H₁ | Statistic | p-value | Effect Size | 95% CI | Conclusion |
|------|----|----|-----------|---------|-------------|--------|-----------|
| {test} | {h0} | {h1} | {stat} | {p} | {es} | {ci} | {result} |

## 4. Trends
| Time Period | Metric | Trend Direction | Δ % | Notes |
|-------------|--------|----------------|-----|-------|
| {period} | {metric} | ↑/↓/→ | {pct} | {notes} |

## 5. Limitations
- {limitation_1}
- {limitation_2}

---
**Output**: `.data-analysis/analysis/data-analysis-report.md`
**Status**: Draft / Approved
```

## Deliverables & Gates

| Deliverable | Path | Gate |
|-------------|------|------|
| Confirmed Metric List | (inline, Step 0) | **HARD GATE**: User must confirm formulas before code runs |
| Analysis Report | `.data-analysis/analysis/data-analysis-report.md` | **GATE**: User decides to visualize |

---

**Dependencies**: pandas, numpy, scipy, statsmodels (optional), scikit-learn (optional)
