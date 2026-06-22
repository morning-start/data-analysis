---
name: data-visualization
description: "Use when analysis is complete and results need charts, graphs, or interactive dashboards. Creates purpose-driven visuals that answer specific business questions — not just decorative plots."
---

# Data Visualization（数据可视化）

> ⚠️ **REQUIRED SUB-SKILL:** `data-analysis` (or at minimum `data-exploration`) should be complete. A chart without analysis context is decoration, not communication.

<HARD-GATE>
**EVERY CHART MUST ANSWER A QUESTION.**

Before creating any visualization:
1. State the specific question this chart answers
2. Choose the chart type that BEST answers that question
3. Every chart must have: title, axis labels, legend, data source note
4. Save at 300 DPI with a descriptive filename

Charts without these elements will be rejected. Rejected charts must be revised, not discarded silently.
</HARD-GATE>

## Trigger Conditions

- `data-analysis` completed and results need visual communication
- User asks: "chart this", "visualize", "show me a graph", "plot"
- User asks: "make a dashboard", "create a presentation"
- Exploration needs visual inspection (histograms, box plots, scatter matrices)
- Report generation needs embedded figures

## Anti-Patterns

- ❌ **Chart first, question later** — Decide what question the chart answers before picking the chart type. Never "this data looks interesting, let's plot it."
- ❌ **Pie charts for >3 categories** — Human eyes can't compare angles. Use bar charts instead.
- ❌ **3D charts** — They distort perception. Almost never justified.
- ❌ **No axis labels or units** — "Sales" without "$" or "units" is uninterpretable.
- ❌ **Misleading scales** — Y-axis not starting at zero for bar charts. Truncated axes without clear indication.
- ❌ **Color overload** — More than 6 distinct colors in one chart. Use colorblind-safe palettes.
- ❌ **Saving at low resolution** — 72 DPI is for web preview. Reports need 300 DPI minimum.

## Execution Steps (Ordered)

### Step 1: Identify Chart Purpose

From the analysis report, extract each finding that would benefit from visual communication:

| Finding | Best Chart Type | Audience | Purpose |
|---------|----------------|----------|---------|
| {finding} | bar/line/scatter/... | exec/technical | compare/distribute/trend/relation |

Use the decision tree:

```dot
digraph chart_choice {
    node [shape=box, style=rounded]
    
    question [label="What do you want to show?" shape=diamond]
    compare [label="Comparison\n→ Bar chart"]
    trend [label="Trend over time\n→ Line chart"]
    dist [label="Distribution\n→ Histogram / Box plot"]
    relation [label="Relationship\n→ Scatter plot"]
    compo [label="Composition\n→ Stacked bar / Treemap"]
    
    question -> compare [label="compare values"]
    question -> trend [label="change over time"]
    question -> dist [label="how values spread"]
    question -> relation [label="X vs Y"]
    question -> compo [label="part of whole"]
}
```

### Step 2: Create Chart

Follow the output specification below. Every chart must include:

```
- Title: clear, descriptive
- Subtitle (optional): context/date range
- X-axis: label + units
- Y-axis: label + units
- Legend: if multiple series
- Color: colorblind-safe palette
- Annotation: key data points / trends worth noting
- Source note: "Data: {source}, {date range}"
```

### Step 3: Save Chart

```
figures/{project}_{chart_purpose}_{date}.png
```

Settings: `dpi=300, bbox_inches='tight'`

### Step 4: Build Chart Inventory

Write to `.data-analysis/visualization/chart-inventory.md`

### Step 5: User Review Gate

> "Visualization complete. Chart inventory at `.data-analysis/visualization/chart-inventory.md`.
> Created {N} charts. Please review before I proceed to report generation."

## Subagent Dispatching

For multiple independent charts, dispatch in parallel:

```
SUBAGENT 1: Create KPI dashboard charts (bar, trend)
SUBAGENT 2: Create distribution and comparison charts
SUBAGENT 3: Create relationship and correlation charts
```

Each subagent produces independent chart files and adds to the inventory.

## Chart Standards

```python
import matplotlib.pyplot as plt

# Globals
plt.style.use('seaborn-v0_8-whitegrid')
plt.rcParams.update({
    'figure.dpi': 150,
    'savefig.dpi': 300,
    'font.size': 12,
    'axes.titlesize': 14,
    'axes.labelsize': 12,
    'figure.figsize': (10, 6),
})

# Every chart must follow this pattern:
fig, ax = plt.subplots()
# ... plot data ...
ax.set_title("Clear Title That Tells The Story", fontweight='bold')
ax.set_xlabel("X-axis label (units)")
ax.set_ylabel("Y-axis label (units)")
ax.legend(title="Legend")
# Annotate key finding
ax.annotate("Key insight", xy=(x, y), xytext=(x+1, y+1),
            arrowprops=dict(arrowstyle="->"))
plt.tight_layout()
plt.savefig("figures/{filename}.png", dpi=300, bbox_inches='tight')
plt.close()
```

## Output Specification

Each chart file: `figures/{project}_{purpose}_{YYYYMMDD}.png`

Chart inventory: `.data-analysis/visualization/chart-inventory.md`

```markdown
# Chart Inventory

## Chart 1: {Title}
- **Type**: {bar/line/scatter/...}
- **Question**: {what this chart answers}
- **Finding**: {key insight from this chart}
- **File**: `figures/{filename}.png`
- **Used in report section**: {section}

## Chart 2: {Title}
...
```

## Deliverables & Gates

| Deliverable | Path | Gate |
|-------------|------|------|
| Chart files | `figures/{project}_{purpose}_{date}.png` | **HARD GATE**: Every chart must have title/labels/source |
| Chart Inventory | `.data-analysis/visualization/chart-inventory.md` | **GATE**: User reviews before report generation |

---

**Dependencies**: matplotlib, seaborn, plotly (optional)
