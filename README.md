# Data Analysis Skills

> **作者**: [morning-start](https://github.com/morning-start) | **邮箱**: morning-start@foxmail.com

一套完整的 AI 数据分析技能库，灵感来自 [superpowers](https://github.com/obra/superpowers) 的设计模式。

## 快速开始

### Claude Code 安装

```bash
# 从本地安装
/plugin install ./data-analysis

# 或从 GitHub 安装
/plugin install morning-start/data-analysis@claude-plugins-official
```

## 核心架构

### Skills 体系

| Skill | 触发时机 | 功能描述 |
|-------|----------|----------|
| `business-analysis` | 新项目启动时 | 业务背景理解、指标定义、利益相关者分析 |
| `data-profiling` | 数据可用后 | 数据字典、表结构、字段文档、ER 关系 |
| `data-exploration` | 接收到数据文件时 | 数据概览、类型识别、质量评估 |
| `data-cleaning` | 发现数据问题时 | 缺失值处理、异常值检测、格式标准化 |
| `data-analysis` | 用户提出分析需求 | 统计分析、相关性、趋势预测 |
| `data-visualization` | 需要图表展示 | 图表选择、交互式可视化 |
| `report-generation` | 分析完成后 | 结构化报告输出 |

### 工作流程

```
业务分析 → 数据输入 → [画像] → [探索] → [清洗] → [分析] → [可视化] → [报告]
```

## 目录结构

```
data-analysis/
├── .claude-plugin/           # Claude 插件配置
│   ├── plugin.json
│   └── marketplace.json
├── skills/                   # 核心技能目录
│   ├── business-analysis/
│   ├── data-profiling/
│   ├── data-exploration/
│   ├── data-cleaning/
│   ├── data-analysis/
│   ├── data-visualization/
│   └── report-generation/
├── hooks/                    # Hooks (自动化工作流 + 会话上下文注入)
│   ├── hooks.json            # Claude Code 钩子注册配置
│   ├── hooks-codex.json      # Codex 钩子注册配置
│   ├── run-hook.cmd          # 跨平台启动器（Windows/Unix）
│   ├── session-start         # SessionStart 脚本 — Claude Code
│   ├── session-start-codex   # SessionStart 脚本 — Codex
│   ├── pre-analysis.sh       # 分析前检查
│   ├── post-analysis.sh      # 分析后处理
│   └── quality-check.sh      # 质量检查
├── templates/                # 报告模板
├── references/               # 参考资料
│   ├── best-practices.md     # 最佳实践
│   ├── python-ecosystem.md   # Python 生态
│   └── visualization-guide.md # 可视化指南
├── scripts/                  # 工具脚本
│   ├── setup-env.sh          # 环境初始化
│   └── validate-data.py      # 数据验证
├── tests/                    # 测试用例
└── CLAUDE.md                 # Claude 指令文件
```

## Hooks 机制

### 自动钩子（SessionStart）

| 平台 | 配置文件 | 效果 |
|------|---------|------|
| **Claude Code** | `hooks.json` | 每次会话启动时自动注入业务上下文 |
| **Codex** | `hooks-codex.json` | |

仅在 `.data-analysis/` 下已有业务分析文档时才会注入。首次安装后自动生效（插件模式）。

### 手动脚本

- **pre-analysis**: 分析前环境检查和依赖验证
- **post-analysis**: 分析后结果清理和归档
- **quality-check**: 代码和质量标准检查

详细说明参见 [`references/hooks-architecture.md`](references/hooks-architecture.md)。

## 技术栈

- **语言**: Python 3.9+
- **核心库**: pandas, numpy, scipy, matplotlib, seaborn
- **可选**: plotly (交互式), scikit-learn (ML)

## 设计原则

1. **渐进式工作流** - 从业务分析到报告的清晰路径
2. **自动化优先** - Hooks 驱动的质量保障
3. **可组合性** - 每个 skill 可独立使用也可串联
4. **证据导向** - 每步都有可验证的输出
5. **数据保护** - `data/` 只读，`temp/` 脚本写入，所有操作通过代码执行

## 许可证

MIT License
