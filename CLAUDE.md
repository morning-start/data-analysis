# Data Analysis Skills — Claude Instructions

## 概述（Architecture Overview）

本技能库遵循 **Superpowers 编排架构**，通过三个维度紧密配合来驱动数据分析工作流：

```
┌─────────────────────────────────────────────────────┐
│  技能层（Skills）   预定义的操作手册                     │
│  ───────────────                                      │
│  每个技能 = 一个 SKILL.md 文件，不是代码，而是强约束指令  │
│  含：触发条件 / 执行步骤 / 反模式 / HARD-GATE / 产出物    │
├─────────────────────────────────────────────────────┤
│  流程层（Process）  门禁（Hard Gates）驱动的管线          │
│  ───────────────                                      │
│  分析前 → 业务分析 → 数据画像 → 探索 → 清洗 →           │
│  分析 → 可视化 → 报告生成                               │
│  每一步都有 HARD-GATE，不可跳过                          │
├─────────────────────────────────────────────────────┤
│  执行层（Execution）  子代理（Subagents）并行执行          │
│  ───────────────                                      │
│  大任务分解 → 2-5分钟独立子任务 → 并行子代理 → 合并结果   │
└─────────────────────────────────────────────────────┘
```

## 核心原则

### 1. 三阶强制顺序

```
先设计（业务分析） → 再摸底（数据画像） → 再探索 → 再清洗 → 再分析 → 再可视化 → 最后报告
```

**每一步的输出都是下一步的输入。不要跳过步骤。**

### 2. HARD-GATE（硬门禁）机制

每个技能都包含一个或多个 HARD-GATE，在以下情况下强制暂停：

| HARD-GATE | 位置 | 要求 |
|-----------|------|------|
| **业务分析批准** | `business-analysis` → `data-profiling` | 用户必须批准业务目标和指标定义 |
| **数据可达性** | `data-profiling` Step 0 | 数据不可用时停止，报告缺口 |
| **原始数据保护** | 所有数据操作 | `data/` 目录只读，Agent 不得直接用工具修改 |
| **清洗计划批准** | `data-cleaning` Step 2 | 用户必须批准清洗策略 |
| **指标公式确认** | `data-analysis` Step 0 | 每个指标公式须经确认 |
| **图表质量门禁** | `data-visualization` | 每张图表必须有标题/标签/来源 |
| **交付验证门禁** | `report-generation` Step 6 | 所有结论必须有数据支撑 |

门禁 = 等待用户确认。不得替用户做决定。

### 3. 数据目录保护（Data Directory Protection）

```
项目根目录/
├── data/        ← 🔒 只读。原始数据存放位置。Agent 不得直接用工具修改。
├── temp/        ← ⚠️ 脚本写入。中间过程数据，只能通过 Python 代码操作。
├── output/      ← ✅ 最终输出。清洗后的最终数据。
├── figures/     ← ✅ 图表输出。
├── reports/     ← ✅ 报告输出。
├── .data-analysis/ ← 📋 分析过程文档（业务分析、数据字典等）。
```

#### `data/` 目录 — 只读保护区

- **存放原始数据**：用户提供的 CSV/Excel/JSON/数据库导出等
- **操作规则**：Agent 只能通过 Python 代码（`pd.read_csv()` 等）读取数据
- **禁止操作**：
  - ❌ 不得使用 `Read` 工具直接读取 `data/` 下的数据文件（除非确认是小型文本配置文件）
  - ❌ 不得使用 `Write` 或 `Edit` 工具修改 `data/` 下的任何文件
  - ❌ 不得使用 `Bash` 的 `mv`/`cp`/`rm`/`sed` 等命令操作 `data/` 下的文件
- **例外**：`data/` 目录本身的创建和子目录结构可以由 Agent 用 Bash 创建

#### `temp/` 目录 — 中间数据工作区

- **存放中间数据**：清洗中间态、合并临时表、特征工程中间产物等
- **操作规则**：只能通过 Python 代码（`df.to_csv()` 等）写入
- **禁止操作**：
  - ❌ 不得使用 `Write` 工具直接创建/覆写 `temp/` 下的数据文件
  - ❌ 不得使用 `Edit` 工具修改 `temp/` 下的数据内容
  - ❌ 不得使用 `Bash` 命令拼接/修改 `temp/` 下的数据
- **允许**：通过 Python 脚本 `df.to_csv('temp/...')` 写入
- **清理**：分析完成后，`temp/` 下的内容可以被清理（用户确认后）

<HARD-GATE>
**禁止直接用工具操作数据目录。**

在任何步骤中：
- 如果需要在 `data/` 读数据 → 必须通过 Python 脚本（`pd.read_csv()`）
- 如果需要在 `temp/` 写数据 → 必须通过 Python 脚本（`df.to_csv()`）
- 如果需要在 `output/` 写数据 → 必须通过 Python 脚本

违反此规则的分析结果视为无效。
</HARD-GATE>

### 4. 反模式（Anti-Patterns）

每个技能都定义了明确的反模式。核心反模式：

- ❌ 在业务分析之前触碰数据
- ❌ 使用模棱两可的指标定义
- ❌ 没有解释的统计测试（p值≠洞察）
- ❌ 图表没有标题/标签
- ❌ 报告隐藏局限性
- ❌ 直接用工具读写数据文件（必须通过代码）

### 5. 子代理（Subagent）并行执行

对于可分解的独立任务，拆分为 2-5 分钟的子任务并并行执行：

```
分析阶段 → 识别独立子任务 → 并行分派子代理 → 合并结果 → 用户审查
```

适用场景：
- 多源数据画像（每个数据源一个子代理）
- 多维度分析（描述性统计 / 假设检验 / 趋势独立进行）
- 多图表生成（每张图独立绘制）
- 报告分节编写

### 6. 代码质量标准

```python
def load_data(filepath: str, encoding: str = 'utf-8') -> pd.DataFrame:
    """加载并验证数据文件，记录操作日志。
    
    Args:
        filepath: 数据文件路径
        encoding: 文件编码，默认 utf-8
        
    Returns:
        加载的 DataFrame
    """
    # 具体异常处理，不捕食
```

**必须遵守**:
- 所有函数有文档字符串和类型注解
- 具体异常处理（不写 `except:`）
- 不硬编码路径
- 每个操作输出进度信息

### 7. 数据安全

- **永远不修改原始数据**：`data/` 目录下的原始数据不可变
- **代码驱动**：所有数据操作通过 Python 脚本执行
- **PII 检测**：标记个人身份信息字段
- **大文件警告**：>100MB 时提示
- **操作日志**：所有步骤记录归档

### 8. 业务上下文持久化（SessionStart Hook）

本技能库通过 Claude Code 的 **SessionStart 钩子** 实现业务上下文的跨会话自动注入。

```
会话启动 → 检查 .data-analysis/ 目录
         → 已有业务分析文档？ → 注入 <business-context>
         → 已有数据字典？     → 注入 <data-dictionary>
         → 已有分析进度？     → 注入 <analysis-progress>
         → 没有任何文档？     → 静默退出，干净启动
```

**关键行为**：
- **条件注入**：`hooks/session-start` 脚本仅在 `.data-analysis/` 下有文档时才注入上下文
- **渐进积累**：业务分析完成后，后续会话自动获得业务背景；数据画像完成后，数据字典也自动可用
- **状态感知**：注入 `<analysis-progress>` 标记已完成的步骤，Agent 知道从哪继续
- **跨平台**：通过 `run-hook.cmd` polyglot 脚本支持 Windows 和 Unix

详细架构说明见 `references/hooks-architecture.md`。

## 技能体系（Skills Layer）

### 技能引用方式

在对话中按以下方式引用技能：

> "我将使用 **business-analysis** 技能来理解业务背景..."

完成一个技能后，明确指出下一步并等待 HARD-GATE 确认：

> "业务分析文档已完成。请确认指标定义，然后我将进入 **data-profiling**。"

### 技能触发规则

| 用户行为 | 触发的 Skill | 前提 | HARD-GATE |
|----------|-------------|------|-----------|
| 开始新项目 / "分析这个业务" | `business-analysis` | 无 | ✅ 用户批准业务目标 |
| "表结构是什么" / "描述数据" | `data-profiling` | business-analysis | ✅ 数据可达性 |
| "探索数据" / "这个文件有什么" | `data-exploration` | data-profiling | ✅ 原始数据保护 |
| "清洗数据" / "处理缺失值" | `data-cleaning` | data-exploration | ✅ 清洗计划批准 |
| "分析销售趋势" / "跑统计" | `data-analysis` | data-cleaning | ✅ 指标公式确认 |
| "画图" / "可视化" / "图表" | `data-visualization` | data-analysis | ✅ 图表质量门禁 |
| "生成报告" / "总结" | `report-generation` | 所有前置 | ✅ 交付验证门禁 |

### 完整工作流（Process Layer）

```dot
digraph full_pipeline {
    rankdir=LR
    node [shape=box, style=rounded, fontname="Arial"]

    ba [label="1. Business Analysis\n(业务分析)", fillcolor="#E8F5E9"]
    dp [label="2. Data Profiling\n(数据画像)", fillcolor="#FFF3E0"]
    de [label="3. Data Exploration\n(数据探索)", fillcolor="#E3F2FD"]
    dc [label="4. Data Cleaning\n(数据清洗)", fillcolor="#FCE4EC"]
    da [label="5. Data Analysis\n(数据分析)", fillcolor="#F3E5F5"]
    dv [label="6. Data Visualization\n(可视化)", fillcolor="#E0F7FA"]
    rg [label="7. Report Generation\n(报告生成)", fillcolor="#FFFDE7"]

    gate1 [label="🔒 GATE" shape=parallelogram style=filled fillcolor="#FFE082"]
    gate2 [label="🔒 GATE" shape=parallelogram style=filled fillcolor="#FFE082"]
    gate3 [label="🔒 GATE" shape=parallelogram style=filled fillcolor="#FFE082"]
    gate4 [label="🔒 GATE" shape=parallelogram style=filled fillcolor="#FFE082"]
    gate5 [label="🔒 GATE" shape=parallelogram style=filled fillcolor="#FFE082"]

    ba -> gate1 -> dp
    dp -> de
    de -> gate2 -> dc
    dc -> gate3 -> da
    da -> gate4 -> dv
    dv -> rg
    rg -> gate5
}
```

## Hooks 系统（4 个钩子）

本技能库提供 4 个 Claude Code 钩子，覆盖分析前中后全流程：

| 钩子 | 文件 | 触发时机 | 用途 |
|------|------|---------|------|
| **SessionStart** | `hooks/session-start` + `hooks/session-start-codex` | 会话启动 / clear / compact | 注入业务上下文到 Agent 会话 |
| **Pre-Analysis** | `hooks/pre-analysis.sh` | 分析开始前手动执行 | 环境检查、目录准备 |
| **Post-Analysis** | `hooks/post-analysis.sh` | 分析完成后手动执行 | 归档、清理、资源统计 |
| **Quality-Check** | `hooks/quality-check.sh` | 质量门禁处手动执行 | 代码/数据/报告标准验证 |

### SessionStart — 自动业务上下文注入（双平台支持）

| 平台 | 配置文件 | 触发脚本 |
|------|---------|---------|
| **Claude Code** | `hooks/hooks.json` | `hooks/session-start` |
| **Codex** | `hooks/hooks-codex.json` | `hooks/session-start-codex` |

```
安装为插件后，每次会话启动自动触发：
  → 检查 .data-analysis/ 下业务文档是否存在
  → 存在 → 注入 <business-context> + <data-dictionary> + <analysis-progress>
  → 不存在 → 静默退出
```

参考 `references/hooks-architecture.md` 获取完整架构说明。

### Pre-Analysis / Post-Analysis / Quality-Check — 手动执行的生命周期脚本

这三个钩子是手动触发的脚本（非 Claude Code 钩子事件），分别在分析前、分析后和质量检查时执行：

```bash
# 分析前：检查环境、依赖、数据目录
bash hooks/pre-analysis.sh [data_file]

# 质量检查：验证代码和数据标准
bash hooks/quality-check.sh

# 分析后：归档输出、清理临时文件
bash hooks/post-analysis.sh
```

## 输出规范

### 目录结构

```
项目根目录/
│
├── data/                          # 🔒 原始数据（只读，禁止直接操作）
│   ├── raw_sales.csv
│   └── ...
│
├── temp/                          # ⚠️ 中间数据（只能通过代码写入）
│
├── output/                        # 最终输出的数据文件
│
├── figures/                       # 图表文件
│
├── reports/                       # 最终报告
│
├── logs/                          # 日志文件
│
├── archives/                      # 归档（post-analysis hook）
│
└── .data-analysis/                # 分析过程文档（运行时创建）
    ├── business-analysis/
    │   └── business-analysis-report.md
    ├── data-profiling/
    │   ├── data-dictionary.md
    │   └── er-diagram.md
    ├── exploration/
    │   └── data-exploration-report.md
    ├── cleaning/
    │   └── data-cleaning-report.md
    ├── analysis/
    │   └── data-analysis-report.md
    └── visualization/
        └── chart-inventory.md
```

### 数据流路径

```
原始数据 → 代码读取 → 代码处理 → 代码写入
   ↓            ↓           ↓           ↓
 data/      Python     Python      temp/ → output/
 (只读)    pd.read()  处理逻辑    df.to_csv()
```

### 文件命名约定

```
{project}_{content_description}_{YYYYMMDD}.{ext}
```

示例:
```
sales_cleaned_20260621.csv
sales_revenue_trend_20260621.png
sales_analysis_report_20260621.md
```

## 常见场景

### 场景 1: 完整分析流程（含门禁）

```
用户: "分析上季度的销售数据，找出趋势和异常"
→ [HARD-GATE: 业务目标确认]
→ business-analysis (理解业务背景和指标定义)
→ data-profiling (梳理数据字典和表关系)
→ [HARD-GATE: 原始数据保护 — 通过代码只读访问 data/]
→ data-exploration (通过 Python 读取 data/，了解分布和质量)
→ [HARD-GATE: 清洗计划批准]
→ data-cleaning (通过 Python 处理，中间态写入 temp/，最终写入 output/)
→ [HARD-GATE: 指标公式确认]
→ data-analysis (从 output/ 读取清洗后数据)
→ [HARD-GATE: 图表质量]
→ data-visualization (趋势图 + 异常标注)
→ report-generation (完整报告)
→ [HARD-GATE: 交付验证]
```

### 场景 2: 快速查看文件

```
用户: "帮我看看这个 sales.csv"
→ data-profiling (跳过业务分析 — 用户直接要求看数据)
→ data-exploration (通过 Python 读取 data/sales.csv)
→ 返回数据概览
```

### 场景 3: 仅可视化

```
用户: "把这份数据画成图表"
→ [HARD-GATE: 图表必须回答问题]
→ data-visualization (创建图表)
→ 输出图表文件到 figures/
```

## 扩展指南

### 添加新 Skill

1. 在 `skills/` 下创建新目录
2. 创建 `SKILL.md` — 必须包含:
   - YAML frontmatter (name, description)
   - HARD-GATE sections（适当时）
   - Anti-patterns
   - Workflow diagram（DOT 或 ASCII）
   - Subagent dispatching pattern（适用时）
   - Output specification
3. 更新本文档的触发规则表
4. 在 hooks 中添加对应检查

---

**版本**: 0.4.0
**最后更新**: 2026-06-21
**作者**: [morning-start](https://github.com/morning-start)
**架构**: Superpowers 编排模式（Skills + Process + Execution）
