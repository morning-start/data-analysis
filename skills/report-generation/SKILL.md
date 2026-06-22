---
name: report-generation
description: "Use when all analysis is complete, charts are ready, and the project needs a final structured report. This is the terminal skill — after this, the analysis cycle ends."
---

# Report Generation（报告生成）

> ⚠️ **REQUIRED SUB-SKILLS:** All prior skills should be complete. This skill synthesizes their outputs into a final deliverable.

<HARD-GATE>
**NO REPORT WITHOUT VERIFICATION.**

Before delivering the final report:
1. Every finding MUST reference a specific data point from the analysis report
2. Every chart referenced MUST exist in the chart inventory
3. Every conclusion MUST have a supporting finding (not just intuition)
4. The report MUST include a limitations section

If any of these checks fail, the report is not ready for delivery. Fix the gaps first.
</HARD-GATE>

## Trigger Conditions

- All prior analysis steps complete (data → exploration → cleaning → analysis → visualization)
- User says "generate report", "summarize findings", "write it up"
- Final deliverable is needed for stakeholders

## Anti-Patterns

- ❌ **Making up data points** — Never write "sales increased 15%" without verifying the exact number in the analysis report.
- ❌ **Ignoring business analysis** — The report's structure and emphasis should mirror the business analysis document. If the BA document says "priority question is Q1", Q1 should be the focus.
- ❌ **Hiding limitations** — Every analysis has limitations. Not documenting them is dishonest, not professional.
- ❌ **Charts without context** — Embedding a chart without explaining what it shows and why it matters.
- ❌ **Unsubstantiated recommendations** — Every recommendation must trace back to a specific finding. "We recommend X because the data shows Y."
- ❌ **Overly technical language** — If the audience is executives, skip "heteroscedasticity" and say "the relationship is inconsistent."

## Execution Steps (Ordered — Do Not Skip)

### Step 0: Synthesize Insights

Before writing the report, extract key insights from all prior deliverables:

```dot
digraph synthesize {
    node [shape=box, style=rounded]

    ba [label="Business Analysis\n(priorities, questions)"]
    dict [label="Data Dictionary\n(field meanings, limitations)"]
    explore [label="Exploration Report\n(quality, distributions)"]
    clean [label="Cleaning Report\n(transformations applied)"]
    analysis [label="Analysis Report\n(metrics, findings)"]
    charts [label="Chart Inventory\n(visuals)"]
    synth [label="SYNTHESIS\nCore narrative" fillcolor=lightyellow style=filled]

    ba -> synth
    dict -> synth
    explore -> synth
    clean -> synth
    analysis -> synth
    charts -> synth
}
```

For each business question from Phase 1, assemble:
- **Question**: from business analysis
- **Data**: from data dictionary (which tables/fields)
- **Finding**: from analysis report (the numbers)
- **Chart**: from chart inventory (the visual)
- **Insight**: business interpretation of the finding
- **Recommendation**: what to do about it

### Step 1: Select Report Format

| Audience | Format | When |
|----------|--------|------|
| Executives | Markdown (concise, scannable) | Default |
| Technical stakeholders | Markdown (detailed, with code) | Analyst audience |
| Formal presentation | HTML | Interactive needs |
| Printable document | PDF | Formal delivery |

### Step 2: Generate Report from Template

Use the report template in [Output Specification](#output-specification).

Route each section to the correct prior source:
- **Background** → Business Analysis document
- **Data & Methods** → Data Dictionary + Cleaning Report
- **Findings** → Analysis Report
- **Visuals** → Chart Inventory
- **Conclusions** → Synthesized Insights

### Step 3: Insight Validation — The "So What?" Test

For every finding, ask and answer:

| Finding | So What? (Business Meaning) | What Now? (Action) |
|---------|---------------------------|-------------------|
| Sales ↑ 12% QoQ | Sales team's promotion strategy is working | Invest more in similar campaigns |
| Churn rate ↑ 3% | Customer retention is weakening | Launch retention program |

If you cannot answer "So What?" for a finding, it does not belong in the report.

### Step 4: Quality Check

- **Completeness**: Does the report cover all business questions from Phase 1?
- **Accuracy**: Do numbers match the analysis report exactly?
- **Traceability**: Can every conclusion be traced to a data point?
- **Consistency**: Terms used the same way throughout?
- **Audience-appropriateness**: Language, depth, length match the audience?

### Step 5: Write Final Report

Write to `reports/{project}_report_{date}.md`

### Step 6: Delivery & Archive Gate

> "Report complete at `reports/{project}_report_{date}.md`.
> Covers {N} of {M} business questions from the initial analysis.
> 
> **Key recommendation**: {top recommendation}
> 
> The `.data-analysis/` archive and analysis outputs have been archived to `archives/analysis_{timestamp}/`.
> 
> Do you need any revisions, or is this complete?"

## Subagent Dispatching

Report generation can be parallelized by section:

```
SUBAGENT 1: Write Background + Data & Methods sections
SUBAGENT 2: Write Findings section (core content)
SUBAGENT 3: Write Conclusions, Recommendations, Limitations
SUBAGENT 4: Compile charts and create visual appendix
```

After all subagents complete, run the quality check and merge.

## Workflow

```dot
digraph report_generation {
    node [shape=box, style=rounded]

    start [shape=ellipse, label="Report triggered"]
    synth [label="Step 0: Synthesize insights\nacross all prior deliverables"]
    format [label="Step 1: Select format\n(markdown / HTML / PDF)"]
    gen [label="Step 2: Generate report\nfrom template"]
    so_what [label="Step 3: 'So What?' test\n(business meaning check)"]
    reword [label="Reword insights"]
    qc [label="Step 4: Quality check\n(completeness, accuracy)"]
    write [label="Step 5: Write final report"]
    verify [shape=diamond, label="Step 6: Verification gate\nAll findings traceable?"]
    fix [label="Fix gaps"]
    gate [shape=box, style=filled, fillcolor=lightyellow, label="HARD GATE\nAll checks pass?"]
    archive [label="Archive: post-analysis hook" shape=ellipse]
    done [shape=ellipse, label="Analysis cycle complete"]

    start -> synth
    synth -> format
    format -> gen
    gen -> so_what
    so_what -> reword [label="lacks meaning"]
    reword -> so_what
    so_what -> qc [label="all pass"]
    qc -> write
    write -> verify
    verify -> fix [label="missing traceability"]
    fix -> write
    verify -> gate [label="verified"]
    gate -> archive [label="pass"]
    gate -> write [label="fail"]
    archive -> done
}
```

## Output Specification

Deliverable: `reports/{project}_report_{date}.md`

```markdown
# {Project Name} — Analysis Report

**Date**: {date} | **Status**: Final | **Audience**: {audience}

---

## 1. Executive Summary

> {3-5 sentence summary of: what was analyzed, what was found, what to do about it}

**Key Metrics**:
| Metric | Value | vs Target | Trend |
|--------|-------|-----------|-------|
| {KPI} | {val} | {±Δ} | ↑/↓/→ |

---

## 2. Business Context

{from Business Analysis — 2-3 paragraphs}

### Business Questions Addressed
1. {Q1} → {answered?}
2. {Q2} → {answered?}

---

## 3. Data & Methodology

### Data Sources
{from Data Dictionary — tables used, time period, scope}

### Processing
{from Cleaning Report — transformations applied}

### Methods
{from Analysis Report — statistical methods used}

---

## 4. Findings

### 4.1 {Finding Category 1}

**Finding**: {what the data shows}
**Evidence**: {specific numbers from analysis}
![Chart](figures/{chart_file}.png)
**Interpretation**: {what this means for the business}

### 4.2 {Finding Category 2}
...

---

## 5. Insights

| Finding | Business Meaning | Action |
|---------|-----------------|--------|
| {finding} | {so what?} | {recommendation} |

---

## 6. Conclusions

1. {conclusion based on data}
2. {conclusion based on data}

### Recommendations
| Priority | Action | Expected Impact | Effort |
|----------|--------|----------------|--------|
| High | {action} | {impact} | {effort} |

---

## 7. Limitations

- {limitation — what the data couldn't tell us}
- {limitation — methodological constraints}
- {limitation — scope boundaries}

---

## Appendices

- A. Full Data Dictionary: `.data-analysis/data-profiling/data-dictionary.md`
- B. Analysis Details: `.data-analysis/analysis/data-analysis-report.md`
- C. Chart Inventory: `.data-analysis/visualization/chart-inventory.md`

---

**Output Path**: `reports/{project}_report_{date}.md`
**Archive**: `archives/analysis_{timestamp}/`
```

## Verification Checklist (Required Before Delivery)

- [ ] Every finding references an analysis report data point
- [ ] Every embedded chart exists in the chart inventory
- [ ] Every conclusion has evidence
- [ ] Limitations section is present and honest
- [ ] All business questions from Phase 1 are addressed
- [ ] Recommendations are actionable, not generic
- [ ] Language is appropriate for the audience
- [ ] Numbers are internally consistent
- [ ] Charts have titles and axis labels

## Deliverables & Gates

| Deliverable | Path | Gate |
|-------------|------|------|
| Final Report | `reports/{project}_report_{date}.md` | **HARD GATE**: Verification checklist must pass before delivery |
| Archive | `archives/analysis_{timestamp}/` | Automated by post-analysis hook |

---

**Dependencies**: jinja2 (template engine), markdown (optional), weasyprint (PDF, optional)
