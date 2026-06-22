---
name: business-analysis
description: "Use when starting a new data analysis project, needing to understand business context, define KPIs, or identify stakeholder needs. This is the mandatory first step - never touch data before business context is clear."
---

# Business Analysis（业务分析）

> ⚠️ **REQUIRED SUB-SKILL:** This skill MUST be invoked before any data-processing skill (data-profiling, data-exploration, etc.).

<HARD-GATE>
**YOU ARE NOT ALLOWED TO TOUCH ANY DATA UNTIL THIS SKILL COMPLETES.**

Before proceeding to `data-profiling`:
1. The business analysis document MUST be written to `.data-analysis/business-analysis/business-analysis-report.md`
2. The user MUST explicitly approve the business context, core questions, and KPI definitions
3. If data requirements list items that don't exist, those gaps MUST be documented before proceeding

This is a hard gate. Do not proceed without approval.
</HARD-GATE>

## Trigger Conditions

- User says "start a new project", "analyze", "look into data", or any analysis request
- User provides a new dataset without business context
- User asks to define metrics or KPIs
- A previously written business analysis document is outdated or missing
- **Any project involving data — regardless of perceived simplicity**

## Anti-Patterns

- ❌ **"It's just a quick look"** — Even a quick exploration needs business context. A "simple" question wastes the most time when assumptions are wrong.
- ❌ **Starting with code** — Do not open pandas, read CSVs, or inspect data before this skill completes.
- ❌ **Assuming you know the business** — Never guess what a metric means. Always confirm with the user.
- ❌ **Skipping stakeholder identification** — "Who will use this?" is not optional. Different audiences need different outputs.
- ❌ **Vague metric definitions** — "Calculate revenue" is insufficient. Revenue = gross? net? by recognition date? by invoice date? Get explicit.

## Execution Steps (Ordered — Do Not Skip)

### Step 1: Explore Project Context
- Check CLAUDE.md, existing `.data-analysis/` files, any prior reports
- Look for an existing `business-analysis-report.md` — if it exists and is current, skip to Step 6 (review)
- If the project has multiple independent analysis goals, decompose them now — each gets its own analysis cycle

### Step 2: Ask Clarifying Questions (One at a Time)

Ask these in order, one question per turn. Prefer multiple-choice over open-ended.

1. **Business domain**: What business area does this serve? (e.g., sales, marketing, operations, finance)
2. **Core problem**: What specific question or decision does this analysis support?
3. **Success criteria**: What would make this analysis "done" and useful?
4. **Audience**: Who will read the results? (executives need summaries, analysts need details)
5. **Timeline**: When is this needed? Is this a one-time analysis or ongoing monitoring?

### Step 3: Define Business Metrics

| Aspect | Must Confirm |
|--------|-------------|
| Metric name | What is it called in the business? |
| Formula | Exact calculation: numerator/denominator, inclusion/exclusion rules |
| Source | Which system/table provides the data? |
| Frequency | Real-time? Daily? Monthly? One-time? |
| Priority | Must-have vs nice-to-have |

### Step 4: Map Stakeholders & Decisions

```dot
digraph stakeholder_map {
    "Business Question" -> "Who needs the answer?"
    "Who needs the answer?" -> "What decision will they make?"
    "What decision will they make?" -> "What format/output do they need?"
    "What format/output do they need?" -> "Timeline / urgency"
}
```

### Step 5: Write Business Analysis Document

Write to `.data-analysis/business-analysis/business-analysis-report.md`.

See the [Output Specification](#output-specification) section below for the exact template.

### Step 6: User Review Gate

Present the document to the user:
> "I've completed the business analysis. The document is at `.data-analysis/business-analysis/business-analysis-report.md`. Can you review and approve the definitions before I proceed to data profiling?"

- If changes requested: revise and re-present
- If approved: proceed to Step 7

### Step 7: Transition to Next Skill

- → `data-profiling` if data is available (most common)
- → `data-exploration` if data is already well-documented

> **💡 业务上下文持久化**：业务分析文档写入 `.data-analysis/business-analysis/business-analysis-report.md` 后，SessionStart 钩子将会在后续所有会话中自动注入此上下文。
> 这意味着：**当前会话 clear 或下次启动时，Agent 会自动理解业务背景和指标定义，无需重复描述**。

<HARD-GATE>
**Do not proceed until user explicitly approves the business analysis document.**
</HARD-GATE>

## Subagent Dispatching

When multiple business areas or independent metric systems exist, dispatch parallel subagents:

```
SUBAGENT 1: Analyze sales domain metrics (revenue, volume, conversion)
SUBAGENT 2: Analyze marketing domain metrics (traffic, CAC, ROI)
SUBAGENT 3: Analyze operational domain metrics (fulfillment, inventory)
```

Each subagent independently writes its section of the business analysis document. The results are merged in Step 5.

## Workflow

```dot
digraph business_analysis {
    node [shape=box, style=rounded]

    start [label="New data analysis request" shape=ellipse]
    context [label="Explore project context\n(check existing docs)"]
    questions [label="Ask clarifying questions\n(one at a time)"]
    metrics [label="Define business metrics\n(get explicit formulas)"]
    stakeholders [label="Map stakeholders\n& decision scenarios"]
    write [label="Write business analysis document"]
    review [label="User reviews document" shape=diamond]
    revise [label="Revise based on feedback"]
    gate [label="HARD GATE\nUser approval required" shape=box style=filled fillcolor=lightyellow]
    transition [label="Proceed to data-profiling\nor data-exploration" shape=ellipse]

    start -> context
    context -> questions
    questions -> metrics
    metrics -> stakeholders
    stakeholders -> write
    write -> review
    review -> revise [label="changes requested"]
    revise -> review
    review -> gate [label="approved"]
    gate -> transition
}
```

## Output Specification

Deliverable: `.data-analysis/business-analysis/business-analysis-report.md`

```markdown
# Business Analysis Report

## 1. Business Context
- **Project**: {project name}
- **Domain**: {business domain}
- **Goal**: {clear statement of what this analysis aims to achieve}

## 2. Core Business Questions
| # | Question | Priority | Decision It Supports | Success Criteria |
|---|----------|----------|---------------------|------------------|
| Q1 | {question} | H/M/L | {decision} | {criteria} |

## 3. KPI Definitions
| Metric | Formula / Logic | Data Source | Granularity | Priority |
|--------|----------------|-------------|-------------|----------|
| {name} | {exact formula} | {table.field} | daily/weekly/... | H/M/L |

## 4. Stakeholder Map
| Role | Information Need | Output Preference | Decision Authority |
|------|-----------------|-------------------|-------------------|
| {title} | {what they need to know} | dashboard/report/raw data | approve/input/inform |

## 5. Data Requirements
| Required Data | Available? | Source System | Notes |
|--------------|-----------|---------------|-------|
| {data item} | ✅ / ❌ | {system} | {access notes} |

## 6. Analysis Roadmap
1. Data profiling — verify available fields match requirements
2. Data exploration — understand distribution and quality
3. {next step} — {description}
4. {next step} — {description}

---
**Output**: `.data-analysis/business-analysis/business-analysis-report.md`
**Version**: 0.1
**Status**: Draft / Approved / Superseded
```

## Deliverables & Gates

| Deliverable | Path | Gate |
|-------------|------|------|
| Business Analysis Document | `.data-analysis/business-analysis/business-analysis-report.md` | **HARD GATE**: User must approve before any data work |
| Data Requirements Gap List | (inline in report) | Inform next step — data profiling handles reachability |

---

**Dependencies**: None (pure analysis, no Python required)
