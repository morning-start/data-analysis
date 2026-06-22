# Hooks 架构说明（Claude Code + Codex 双平台）

## 概述

本技能库使用 AI 编码助手的 **SessionStart 钩子** 实现业务上下文的持久化注入。这是参考 [Superpowers](https://github.com/obra/superpowers) 的钩子系统设计的，同时支持 **Claude Code** 和 **Codex** 两个平台。

核心思想：**在业务分析完成之前不注入上下文，一旦分析完成，Agent 在后续所有会话中自动获得业务理解。**

## 钩子生命周期

```
会话启动 (startup)
   │
   ├── 读取 .data-analysis/ 下已有文档
   │
   ├── 有业务分析文档？ ──→ 注入 <business-context>
   ├── 有数据字典？     ──→ 注入 <data-dictionary>
   ├── 有分析进度？     ──→ 注入 <analysis-progress>
   │
   └── 没有文档？ ──→ 静默退出，不注入任何内容
```

## 文件结构

```
hooks/
├── hooks.json             ← 钩子注册配置（Claude Code 自动发现）
├── hooks-codex.json       ← 钩子注册配置（Codex 自动发现）
├── run-hook.cmd           ← 跨平台启动器（Windows/Unix polyglot）
├── session-start          ← 核心脚本：Claude Code 版本
└── session-start-codex    ← 核心脚本：Codex 版本
```

## 双平台支持

| 平台 | 配置文件 | 脚本文件 | 注册方式 |
|------|---------|---------|---------|
| **Claude Code** | `hooks.json` | `session-start` | 插件自动注册，或 `.claude/settings.json` 手动注册 |
| **Codex** | `hooks-codex.json` | `session-start-codex` | 项目级钩子自动发现，或 `.codex/hooks.json` |

两个脚本的**核心逻辑完全一致**，唯一区别是输出的 JSON 格式：

- **Claude Code** 识别 `hookSpecificOutput.additionalContext`
- **Codex** 也识别 `hookSpecificOutput.additionalContext`（格式兼容）

两个脚本使用同一个 `run-hook.cmd` 作为 Windows 启动器。

---

## Claude Code 配置

### hooks.json

注册 `SessionStart` 事件，匹配 `startup|clear|compact`：

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup|clear|compact",
        "hooks": [
          {
            "type": "command",
            "command": "\"${CLAUDE_PLUGIN_ROOT}/hooks/run-hook.cmd\" session-start",
            "async": false
          }
        ]
      }
    ]
  }
}
```

- **matcher**: `startup|clear|compact` — 每次新会话、清除上下文或压缩时触发
- **type**: `command` — 执行外部命令
- **async**: `false` — 同步执行，完成后再继续加载会话

### 手动配置（非插件模式）

如果未安装为插件，可在 `.claude/settings.json` 中添加：

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup|clear|compact",
        "hooks": [
          {
            "type": "command",
            "command": "bash \"${workspaceRoot}/hooks/session-start\"",
            "async": false
          }
        ]
      }
    ]
  }
}
```

---

## Codex 配置

### hooks-codex.json

Codex 自动发现项目根目录下的 `hooks-codex.json`（也支持 `hooks.json`）：

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup",
        "hooks": [
          {
            "type": "command",
            "command": "\"${CLAUDE_PLUGIN_ROOT}/hooks/run-hook.cmd\" session-start-codex",
            "async": false
          }
        ]
      }
    ]
  }
}
```

### 手动配置（非插件模式）

在项目 `.codex/hooks.json` 中注册：

```json
{
  "session-start": {
    "command": "bash \"${workspaceRoot}/hooks/session-start-codex\"",
    "async": false
  }
}
```

---

## run-hook.cmd — 跨平台启动器

**Polyglot 脚本** — 同时是合法的 Windows batch 文件和 Unix shell 脚本：

- **Windows**: 找到 Git Bash 的 bash.exe 并委托执行
- **Unix**: `:` 是空操作，直接执行 Unix 部分
- **找不到 bash**: 静默退出，不阻塞会话加载

## session-start — 核心脚本

两个版本的脚本执行相同的三个检查：

### 1. 业务分析报告检查 (`.data-analysis/business-analysis/business-analysis-report.md`)

```xml
<business-context>
以下是本项目已完成业务分析后的业务上下文：
（完整的业务分析报告内容）
</business-context>
```

包含：业务背景、核心业务问题、KPI 定义（含公式）、利益相关者、数据需求清单

### 2. 数据字典检查 (`.data-analysis/data-profiling/data-dictionary.md`)

```xml
<data-dictionary>
以下是项目的数据字典和表结构信息：
（完整的数据字典内容）
</data-dictionary>
```

包含：表结构、字段含义、ER 关系、质量预评估

### 3. 分析进度检查

```xml
<analysis-progress>
当前分析进度：已完成 1-业务分析, 2-数据画像, 3-数据探索。
</analysis-progress>
```

通过检查 `.data-analysis/` 下各步骤的输出文档是否存在来判断进度。

---

## 工作流程示例

### 新项目（首次会话）

```
Agent 启动 → SessionStart 钩子触发
           → 检查 .data-analysis/ ... 没有任何文档
           → 静默退出，干净启动
           → 用户开始业务分析 → 文档写入 .data-analysis/business-analysis/
```

### 第二次会话（业务分析已完成）

```
Agent 启动 → SessionStart 钩子触发
           → 找到 business-analysis-report.md
           → 注入 <business-context>
           → Agent 自动知道：项目背景、KPI 定义、分析目标
```

### 第 N 次会话（多步分析已完成）

```
Agent 启动 → SessionStart 钩子触发
           → 找到业务分析 + 数据字典 + 探索报告 ...
           → 注入全部上下文 + 分析进度
           → Agent 自动知道：整体业务背景 + 已完成的步骤
           → 可以无缝继续下一步
```

---

## 条件注入逻辑

钩子的关键设计：**空则跳过，有则注入。**

| 项目状态 | 注入内容 | 效果 |
|---------|---------|------|
| 还没开始 | 无 | 干净启动，Agent 不受干扰 |
| 刚完成业务分析 | `<business-context>` | Agent 理解业务目标和指标定义 |
| 已完成数据画像 | `<business-context>` + `<data-dictionary>` | Agent 理解业务 + 数据结构 |
| 分析进行中 | 全部 + `<analysis-progress>` | Agent 知道做到哪了，继续下一步 |

---

## 调试

查看钩子是否正常执行：

```
钩子正常运行时：
  → 有文档时：会话加载后会看到业务上下文信息
  → 无文档时：静默退出，无任何输出

Claude Code 中检查钩子：
  /clear    → 触发 SessionStart 钩子
  /compact  → 再次触发
```

如果钩子不起作用：

1. 确认 `run-hook.cmd` 能找到 bash（Windows 用户）
2. 确认 `hooks/hooks.json` 或 `hooks-codex.json` 路径正确
3. 确认 `CLAUDE_PLUGIN_ROOT` 环境变量已设置（插件模式下自动设置）
4. 检查语法：`bash -n hooks/session-start` 或 `bash -n hooks/session-start-codex`

---

**参见**: [Superpowers Hooks](https://github.com/obra/superpowers/tree/main/hooks)
