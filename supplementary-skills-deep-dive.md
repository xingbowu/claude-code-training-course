# 补充章节：Skills 技能系统实战全集

> 本文档是培训课程的补充章节（建议安排在 Day 3 命令章节之后）
> 包含：Skills 与 Commands/Subagents 的区别、SKILL.md 完整语法、
>       8 个实战技能模板、技能 + Hook + CLAUDE.md 联动、课堂练习

---

## 目录

1. [核心心智模型：Skills 是什么](#1-核心心智模型)
2. [Skills vs Commands vs Subagents](#2-三者对比)
3. [目录结构与 SKILL.md 完整语法](#3-目录结构与语法)
4. [八个实战技能模板](#4-八个实战技能)
5. [技能权限与安全控制](#5-权限与安全)
6. [Skills + Hooks + CLAUDE.md 联动](#6-生态联动)
7. [技能市场与社区资源](#7-市场与社区)
8. [课堂练习](#8-课堂练习)

---

## 1. 核心心智模型

### Skills = 可复用、可分享的 AI 工作手册

```
想象你是一家餐厅的主厨（Claude Code）：
- CLAUDE.md     = 厨房规章制度（"我们只用橄榄油"）
- Commands      = 快捷菜单（"来一份招牌菜" → 固定的提示模板）
- Skills        = 专业技能手册（"寿司制作完整指南"）
- Hooks         = 自动化设备（"每次出菜前自动摆盘"）
- Subagents     = 帮厨（"你去炒菜，我来切菜"）

Skills 的独特之处：
├── 它不只是一段提示 → 它是完整的工作流程 + 工具权限 + 参考资料
├── 它可以跨项目复用 → 同一个 Skill 在任何项目中都能用
├── 它可以社区共享 → 发布到 GitHub / MCPmarket 供他人安装
└── 它可以被 Claude 自动触发 → 根据 description 判断何时使用
```

### 一句话理解

> **Command = "做什么"的模板**
> **Skill = "怎么做"的完整指南 + 工具权限 + 参考资料**

---

## 2. 三者对比

### Skills vs Commands vs Subagents

```
┌──────────────┬──────────────────┬──────────────────┬──────────────────┐
│    维度       │     Commands     │     Skills       │    Subagents     │
├──────────────┼──────────────────┼──────────────────┼──────────────────┤
│ 存放位置      │ .claude/commands/ │ .claude/skills/  │ .claude/agents/  │
│ 文件格式      │ 单个 .md 文件     │ SKILL.md + 目录  │ 单个 .md 文件    │
│ 触发方式      │ /project:名称     │ /名称 或自动触发  │ Claude 自动调度   │
│ 工具权限      │ 继承主会话权限    │ 可独立限制       │ 可独立限制        │
│ 上下文隔离    │ 无（共享主会话）   │ 可选 fork       │ 自动隔离          │
│ 参数支持      │ $ARGUMENTS       │ ✅               │ 通过 prompt      │
│ 附属文件      │ 无               │ 脚本/参考/模板   │ 无                │
│ 可分享性      │ Git 提交即可      │ 社区市场发布     │ Git 提交即可      │
│ 自动触发      │ ❌               │ ✅ 基于描述      │ ✅ Claude 判断    │
│ 最佳用途      │ 快捷操作         │ 专业工作流       │ 并行任务          │
└──────────────┴──────────────────┴──────────────────┴──────────────────┘
```

### 什么时候用什么

```
"我想快速跑一个固定的提示"          → Command
"我想创建一个完整的代码审查流程"     → Skill
"我想让 Claude 并行搜索和分析代码"   → Subagent
"我想把工具分享给社区"              → Skill（可打包发布）
"我想限制某个流程只能读不能写"       → Skill（allowed-tools 限制）
```

---

## 3. 目录结构与 SKILL.md 完整语法

### 3.1 目录结构

```
.claude/
├── skills/                           ← 项目级技能（提交 Git）
│   ├── code-review/
│   │   ├── SKILL.md                  ← 主文件（必须）
│   │   ├── REFERENCE.md              ← 参考资料（按需加载）
│   │   └── templates/
│   │       └── review-checklist.md
│   ├── security-scan/
│   │   ├── SKILL.md
│   │   └── scripts/
│   │       └── check_deps.py         ← 辅助脚本
│   └── generate-api-docs/
│       └── SKILL.md

~/.claude/
├── skills/                           ← 全局技能（个人所有项目可用）
│   ├── commit-helper/
│   │   └── SKILL.md
│   └── daily-standup/
│       └── SKILL.md
```

### 3.2 SKILL.md 完整 Frontmatter 参考

```yaml
---
# ===== 基础信息（必填）=====
name: my-skill-name                    # 技能标识符（kebab-case）
description: |                         # Claude 根据此描述决定是否自动触发
  清晰描述技能做什么、何时使用。
  这段文字极其重要——它是 Claude 的触发条件。

# ===== 调用控制 =====
disable-model-invocation: false        # true = 只能手动 /skill-name 调用
                                       # 默认 false = Claude 可自动触发
user-invocable: true                   # false = 隐藏菜单，仅内部调用

# ===== 工具权限 =====
allowed-tools:                         # 白名单：只允许这些工具
  - Read
  - Grep
  - Glob
  - Bash(git *)                        # 通配符匹配
  - Bash(npm run *)
  - mcp__github__search_code           # MCP 工具

disallowed-tools:                      # 黑名单：禁止这些工具
  - Bash(rm *)
  - Bash(curl * | bash)

# ===== 模型与推理 =====
model: opus[1m]                        # 覆盖默认模型
effort: max                            # 推理深度：medium / high / max
maxTurns: 15                           # 最大迭代次数（防止死循环）
context: fork                          # fork = 隔离上下文，不污染主会话

# ===== MCP 集成 =====
mcpServers:
  - name: github
  - name: postgres
---
```

### 3.3 关键字段详解

**`description`（最重要的字段）**

```yaml
# ❌ 差：太模糊，Claude 不知道什么时候用
description: "帮助处理代码"

# ❌ 差：太宽泛，几乎什么都匹配
description: "处理所有编程任务"

# ✅ 好：明确场景和触发条件
description: |
  对 Git 暂存区的代码改动进行安全审查，检查 SQL 注入、
  XSS、敏感信息泄露等漏洞。当用户准备提交代码或明确要求
  安全审查时自动触发。
```

**`disable-model-invocation`（安全关键）**

```yaml
# 有副作用的操作 → 必须手动触发
disable-model-invocation: true
# 例子：部署、数据库迁移、删除资源、发送通知

# 无副作用的分析 → 允许自动触发
disable-model-invocation: false     # 默认值
# 例子：代码审查、格式检查、文档生成
```

**`context: fork`（上下文隔离）**

```yaml
# 不 fork：技能和主会话共享上下文
# 优点：技能能看到当前对话历史
# 缺点：技能可能污染主会话上下文

# fork：技能在独立的子 Agent 中运行
context: fork
# 优点：不污染主会话，执行完后上下文被丢弃
# 缺点：无法看到当前对话历史
# 适合：重度分析、长时间运行的技能
```

**`${CLAUDE_SKILL_DIR}`（技能目录变量）**

```markdown
# 在 SKILL.md 中引用附属文件：
运行辅助脚本进行检查：
`python3 ${CLAUDE_SKILL_DIR}/scripts/validate.py`

参考模板：
`cat ${CLAUDE_SKILL_DIR}/templates/review-checklist.md`
```

该变量自动解析为技能所在目录的绝对路径，确保技能在任何安装位置都能正确引用附属文件。

---

## 4. 八个实战技能模板

### 技能 1：代码审查（团队必备）

```
.claude/skills/code-review/
├── SKILL.md
└── REFERENCE.md
```

**SKILL.md：**
```markdown
---
name: code-review
description: |
  对当前 Git 改动进行全面代码审查。检查 Bug 风险、安全漏洞、
  性能问题、代码规范。当用户说"审查代码"、"review"、
  或准备提交 PR 时触发。
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(git diff *)
  - Bash(git log *)
  - Bash(git status)
---

# 代码审查技能

## 流程

### 第一步：收集改动
1. 运行 `git diff --staged` 查看暂存改动
2. 如果暂存区为空，运行 `git diff` 查看未暂存改动
3. 运行 `git status` 了解改动范围

### 第二步：逐文件审查
对每个改动的文件，检查：

**Bug 风险**
- 空指针/undefined 访问
- 边界条件遗漏
- 异步操作未 await
- 错误处理遗漏

**安全漏洞**
- SQL/NoSQL 注入
- XSS（未转义的用户输入）
- 硬编码密钥/凭证
- 不安全的依赖

**性能问题**
- N+1 查询
- 不必要的循环或重复计算
- 内存泄漏风险
- 大 O 复杂度问题

**代码规范**
- 参考 CLAUDE.md 中的 Conventions 段
- 命名一致性
- 函数是否过长（> 50 行建议拆分）

### 第三步：输出报告
格式：
```
## 代码审查报告

### 🔴 必须修复（阻塞合并）
- [文件:行号] 问题描述 — 建议修复方式

### 🟡 建议修复（提升质量）
- [文件:行号] 问题描述 — 建议修复方式

### 🟢 可选优化
- [文件:行号] 优化建议

### ✅ 亮点
- 做得好的地方（正面反馈）

### 📊 统计
- 审查文件数：X
- 发现问题数：X（🔴X / 🟡X / 🟢X）
```
```

---

### 技能 2：系统性调试

```markdown
---
name: systematic-debug
description: |
  使用系统性方法调试 Bug：映射错误路径→形成假设→写失败测试→最小修复→全局排查。
  当用户报告 Bug、粘贴错误堆栈、或说"帮我调试"时触发。
model: opus[1m]
effort: max
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(npm test *)
  - Bash(pytest *)
  - Bash(git diff *)
---

# 系统性调试技能

## 铁律
- **永远不要在没有理解根因的情况下修复**
- **永远不要相信自己的第一个修复就是对的 — 用测试验证**

## 流程

### 1. 映射错误路径（不改代码）
- 读取 Stack Trace 中涉及的所有文件
- 画出从触发点到错误点的完整调用链
- 标注哪一层出了问题

### 2. 形成假设
列出所有可能的原因，按概率排序：
```
[高/中/低] 原因描述 — 支撑证据
```

### 3. 写失败测试
- 为最可能的假设编写一个测试
- 这个测试现在应该失败（红色）
- 如果测试通过了，说明假设有误，回到第 2 步

### 4. 最小修复
- 只修复根因，不做任何额外改动
- 运行失败测试，确认变绿
- 运行完整测试套件，确认无副作用

### 5. 全局排查
- 搜索代码库中是否有同样的模式
- 如果有，考虑统一修复
- 更新 CLAUDE.md 的 Critical 段（如果适用）
```

---

### 技能 3：安全扫描（只读，可自动触发）

```markdown
---
name: security-scan
description: |
  扫描代码改动中的安全漏洞：注入、XSS、硬编码密钥、不安全依赖。
  当用户准备提交代码、创建 PR、或明确要求安全检查时触发。
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(npm audit *)
  - Bash(git diff *)
---

# 安全扫描技能

## 检查清单

### 1. 注入漏洞
搜索模式：
- SQL: 字符串拼接 + query/execute
- NoSQL: 动态构建查询对象
- Command: 用户输入进入 exec/spawn
- Template: 未转义的模板插值

### 2. 硬编码密钥
搜索模式：
- `password`, `secret`, `api_key`, `token` 后跟 `=` 和字符串
- Base64 编码的长字符串
- 以 `sk-`, `ghp_`, `xoxb-` 开头的字符串

### 3. 敏感数据暴露
- 日志中是否打印了密码/token
- 错误响应中是否暴露了内部信息
- API 响应中是否包含不应暴露的字段

### 4. 依赖安全
- 运行 `npm audit`（Node.js）或��应工具
- 检查是否有已知漏洞的依赖版本

## 输出格式
```
## 安全扫描报告

### 🚨 严重（立即修复）
### ⚠️ 高危（尽快修复）
### 📋 中危（计划修复）
### 💡 建议（防御性加固）
```
```

---

### 技能 4：测试生成器

```markdown
---
name: test-generator
description: |
  为指定文件或模块生成全面的测试用例。覆盖正常路径、边界条件、错误处理。
  当用户说"写测试"、"生成测试"、"test this"时触发。
allowed-tools:
  - Read
  - Grep
  - Glob
  - Write
  - Bash(npm test *)
  - Bash(pytest *)
---

# 测试生成技能

## 流程

### 1. 分析目标
- 读取目标文件，理解所有公开函数/方法
- 读取现有测试文件（如果有），理解测试风格
- 确定测试框架（参考 CLAUDE.md 或 package.json）

### 2. 设计测试用例
对每个公开函数，设计三类测试：

**正常路径（Happy Path）**
- 标准输入 → 期望输出

**边界条件（Edge Cases）**
- 空值、null、undefined
- 极大/极小值
- 空数组、空字符串
- 并发场景

**错误处理（Error Cases）**
- 无效输入
- 依赖异常（网络错误、数据库超时）
- 权限不足

### 3. 编写测试
- 遵循现有测试的风格和模式
- 使用 describe/it 或等效分组
- 每个测试用例名称清晰描述意图
- Mock 只 mock 外部依赖，不 mock 内部模块

### 4. 验证
- 运行测试确保全部通过
- 如果有失败，分析并修复（测试或被测代码）
```

---

### 技能 5：API 文档生成

```markdown
---
name: generate-api-docs
description: |
  扫描 API 路由文件，自动生成 API 参考文档（Markdown 格式）。
  当用户说"生成 API 文档"、"更新文档"时触发。
allowed-tools:
  - Read
  - Grep
  - Glob
  - Write
---

# API 文档生成技能

## 流程

### 1. 扫描路由
- 读取所有路由文件（参考 CLAUDE.md 中的项目结构）
- 提取：HTTP 方法、路径、中间件、处理函数

### 2. 分析每个端点
- 请求参数（path params、query params、body）
- 请求校验规则（Zod/Joi schema）
- 响应格式和状态码
- 认证要求

### 3. 生成文档
格式：

```markdown
## POST /api/users

创建新用户。

**认证：** 需要 Bearer Token

**请求体：**
| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| name | string | 是 | 用户名 |
| email | string | 是 | 邮箱 |

**响应 200：**
```json
{ "code": 0, "data": { "id": "...", "name": "..." } }
```

**响应 400：**
```json
{ "code": 400, "error": "Email already exists" }
```
```

### 4. 写入文件
- 输出到 docs/api-reference.md
- 如果文件已存在，更新内容而非追加
```

---

### 技能 6：提交助手（手动触发）

```markdown
---
name: smart-commit
description: |
  分析 Git 改动，生成规范的 Conventional Commit 信息并提交。
disable-model-invocation: true
allowed-tools:
  - Read
  - Bash(git *)
---

# 智能提交技能

## 流程

### 1. 分析改动
- `git status` 查看改动范围
- `git diff --staged` 查看���存内容
- 如果暂存区为空，提示用户先 `git add`

### 2. 生成 Commit Message
格式：Conventional Commits
```
<type>(<scope>): <subject>

<body>

<footer>
```

类型判断规则：
- 新文件 + 新功能 → `feat`
- 修改已有文件 + 修复问题 → `fix`
- 重命名/移动/拆分 → `refactor`
- 只改测试 → `test`
- 只改文档 → `docs`
- 依赖/配置 → `chore`

### 3. 确认并提交
- 展示生成的 commit message
- 等待用户确认
- 执行 `git commit`

### 4. 检查
- 如果 pre-commit hook 失败，分析错误并建议修复
- 不要用 `--no-verify` 跳过 hook
```

---

### 技能 7：新人引导（管理向）

```markdown
---
name: onboard-guide
description: |
  引导新加入的工程师熟悉项目。扫描项目结构，解释架构，
  运行环境验证，推荐第一个任务。
  当用户说"帮我熟悉项目"、"get started"时触发。
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(npm *)
  - Bash(pnpm *)
  - Bash(git log *)
---

# 新人引导技能

## 流程

### 1. 项目概览（2min）
- 读取 CLAUDE.md 和 README.md
- 总结：项目做什么、用什么技术栈
- 画 ASCII 架构图

### 2. 环境验证（3min）
- 运行依赖安装命令
- 运行开发服务器（验证能启动）
- 运行测试套件（验证能通过）
- 如果出错，诊断并给出修复建议

### 3. 代码地图（5min）
- 列出 5 个最重要的文件及作用
- 画一个请求的完整数据流路径
- 解释核心业务概念

### 4. 推荐第一个任务
- 搜索标记为 "good first issue" 的 Issue
- 或推荐一个小范围的改进任务
- 给出完成任务的步骤建议（不直接实现）
```

---

### 技能 8：性能分析

```markdown
---
name: perf-analyzer
description: |
  对指定模块进行性能分析：识别 N+1 查询、不必要的循环、
  内存泄漏风险、大 O 复杂度问题。
  当用户说"性能分析"、"这段代码慢"时触发。
model: opus[1m]
effort: max
context: fork
allowed-tools:
  - Read
  - Grep
  - Glob
---

# 性能分析技能

## 检查维度

### 1. 数据库查询
- N+1 查询（循环中调用数据库）
- 缺少索引的查询
- 未使用分页的大结果集
- 不必要的 SELECT *

### 2. 算法复杂度
- O(n²) 或更高的嵌套循环
- 可用 Map/Set 优化的数组查找
- 未缓存的重复计算

### 3. 内存使用
- 大数组/对象未及时释放
- 闭包持有不必要的引用
- Stream 场景未使用流式处理

### 4. 异步效率
- 可并行的操作串行执行
- 未使用 Promise.all 批量请求
- 不必要的 await（无需等待结果时）

## 输出格式
```
## 性能分析报告

### 🔴 严重性能问题
- [文件:行号] 问题 — 预估影响 — 优化建议

### 🟡 可优化项
- [文件:行号] 问题 — 优化建议

### 📊 复杂度摘要
| 函数 | 当前复杂度 | 建议复杂度 |
```
```

---

## 5. 权限与安全

### 5.1 权限控制层次

```
┌──────────────────────────────────────────────────────┐
│  Layer 1: settings.json（全局权限基线）                │
│  { "permissions": { "allow": [...], "deny": [...] } } │
├──────────────────────────────────────────────────────┤
│  Layer 2: SKILL.md frontmatter（技能级限制）           │
│  allowed-tools: [Read, Grep]  ← 在基线之上进一步收窄  │
├──────────────────────────────────────────────────────┤
│  Layer 3: context: fork（上下文隔离）                  │
│  技能运行在隔离环境中，完成后上下文丢弃                 │
└──────────────────────────────────────────────────────┘
```

### 5.2 权限模式决策树

```
这个技能会修改文件吗？
├── 否 → allowed-tools: [Read, Grep, Glob]
│        只读技能，安全性最高
│
└── 是 → 会执行危险命令吗？
    ├── 否 → allowed-tools: [Read, Write, Edit, Bash(npm *)]
    │        常规开发技能
    │
    └── 是 → disable-model-invocation: true
             + allowed-tools 精确限制
             + 手动触发，防止误操作
```

### 5.3 常见权限配置示例

```yaml
# 只读分析技能
allowed-tools:
  - Read
  - Grep
  - Glob

# 代码编辑技能（无 Shell 访问）
allowed-tools:
  - Read
  - Write
  - Edit
  - Grep
  - Glob

# 测试运行技能
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(npm test *)
  - Bash(pytest *)

# Git 操作技能
allowed-tools:
  - Read
  - Bash(git *)

# MCP 集成技能
allowed-tools:
  - Read
  - Grep
  - mcp__github__search_code
  - mcp__github__get_file_contents
  - mcp__github__create_pull_request
```

---

## 6. Skills + Hooks + CLAUDE.md 联动

### 全景架构

```
┌─────────────────────────────────────────────────────────┐
│                    用户操作                               │
│                      │                                   │
│                      ▼                                   │
│  ┌──────────────────────────────────────┐                │
│  │            CLAUDE.md                  │                │
│  │  (项目约定、编码规范、技术栈)          │                │
│  │  ← 所有技能和 Claude 都会参考          │                │
│  └──────────────────────────────────────┘                │
│                      │                                   │
│         ┌────────────┼────────────┐                      │
│         ▼            ▼            ▼                      │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐                 │
│  │  Skills   │ │  Hooks   │ │ Commands │                 │
│  │ 工作流程  │ │ 自动触发  │ │ 快捷操作  │                 │
│  └────┬─────┘ └────┬─────┘ └──────────┘                 │
│       │            │                                     │
│       │     Hooks 可触发 Skills                           │
│       │     Skills 可被 Hooks 调用                        │
│       │            │                                     │
│       ▼            ▼                                     │
│  ┌──────────────────────────────────────┐                │
│  │           MCP Servers                 │                │
│  │  (GitHub、数据库、Slack、自建服务)     │                │
│  └──────────────────────────────────────┘                │
└─────────────────────────────────────────────────────────┘
```

### 实战联动案例：代码提交全流程

**CLAUDE.md（项目约定）：**
```markdown
## Conventions
- 提交信息用 Conventional Commits 格式
- 提交前必须通过测试和 Lint
- 安全敏感代码需要额外审查
```

**Hooks（自动触发）：**
```jsonc
// .claude/settings.json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/auto-format.sh"
          }
        ]
      }
    ]
  }
}
```

**Skills（专业流程）：**
```
/code-review      → 提交前审查（手动触发）
/security-scan    → 安全扫描（自动触发或手动）
/smart-commit     → 生成 commit message（手动触发）
```

**完整工作流：**
```
1. 用户编辑代码
2. [Hook] 自动格式化 ← PostToolUse 触发
3. 用户说 "审查并提交"
4. [Skill] /code-review 自动触发 ← Claude 识别意图
5. [Skill] /security-scan 自动触发 ← 描述匹配
6. 用户确认审查结果
7. 用户说 "/smart-commit"
8. [Skill] 分析改动，生成 commit message ← 手动触发
9. [Hook] Pre-commit 门禁 ← 测试通过才允许提交
10. 提交完成
```

### 联动配置完整模板

```
项目/
├── CLAUDE.md                          ← 项目约定（所有技能参考）
├── .claude/
│   ├── settings.json                  ← Hook 注册 + 权限
│   ├── skills/
│   │   ├── code-review/SKILL.md       ← 代码审查技能
│   │   ├── security-scan/SKILL.md     ← 安全扫描技能
│   │   ├── test-generator/SKILL.md    ← 测试生成技能
│   │   ├── generate-api-docs/SKILL.md ← 文档生成技能
│   │   └── smart-commit/SKILL.md      ← 提交助手技能
│   ├── hooks/
│   │   ├── auto-format.sh             ← 自动格式化
│   │   ├── block-dangerous.sh         ← 危险命令拦截
│   │   └── protect-files.sh           ← 敏感文件保护
│   └── commands/
│       └── deploy.md                  ← 部署命令（简单操作用 command）
```

---

## 7. 市场与社区

### 官方资源

| 资源 | 说明 | 链接 |
|------|------|------|
| Anthropic 官方技能库 | 官方维护的高质量技能（99k+ ★） | [github.com/anthropics/skills](https://github.com/anthropics/skills) |
| MCPmarket | 2300+ 技能市场 | [mcpmarket.com](https://mcpmarket.com) |
| 技能官方文档 | 创建和配置技能 | [code.claude.com/docs/en/skills](https://code.claude.com/docs/en/skills) |

### 社区集合

| 资源 | 说明 | 链接 |
|------|------|------|
| Awesome Claude Skills | 社区精选集合 | [ComposioHQ/awesome-claude-skills](https://github.com/ComposioHQ/awesome-claude-skills) |
| Claude Code Skill Factory | 生产级技能工厂 | [alirezarezvani/claude-code-skill-factory](https://github.com/alirezarezvani/claude-code-skill-factory) |
| Claude Showcase Skills | 实战技能展示 | [ChrisWiles/claude-code-showcase](https://github.com/ChrisWiles/claude-code-showcase) |

### 安装社区技能

```bash
# 方式 1：手动克隆
git clone https://github.com/user/skill-repo.git
cp -r skill-repo/skills/my-skill ~/.claude/skills/

# 方式 2：直接下载 SKILL.md
mkdir -p ~/.claude/skills/my-skill
curl -o ~/.claude/skills/my-skill/SKILL.md \
  https://raw.githubusercontent.com/user/repo/main/skills/my-skill/SKILL.md

# 方式 3：项目级安装（提交到 Git 共享）
mkdir -p .claude/skills/my-skill
# 复制 SKILL.md 到此目录
```

### 发布你的技能

```
发布到 GitHub：
1. 创建仓库，结构按 .claude/skills/my-skill/ 组织
2. 包含 README.md 说明安装方式和使用场景
3. 添加 LICENSE（推荐 MIT）
4. 打 tag 发布版本

提交到 MCPmarket：
1. 在 mcpmarket.com 注册
2. 提交你的 GitHub 仓库链接
3. 等待审核通过
```

---

## 8. 课堂练习

### 练习 S.1：创建只读分析技能（15min，入门）

```
任务：创建一个"依赖分析"技能

要求：
1. 创建 .claude/skills/dep-analyzer/SKILL.md
2. 功能：扫描 package.json / requirements.txt，分析依赖
   - 列出所有直接依赖和��本
   - 标记过时的包
   - 检查是否有安全漏洞
3. 只读权限：allowed-tools 仅包含 Read、Grep、Glob、Bash(npm audit)
4. 可自动触发：当用户问"依赖有什么问题"时

验证：
- 运行 /dep-analyzer
- 确认只使用了读取类操作
- 确认输出了有用的分析报告
```

### 练习 S.2：创建手动触发技能（15min，入门）

```
任务：创建一个"数据库迁移"技能

要求：
1. 创建 .claude/skills/db-migrate/SKILL.md
2. 功能：
   - 分析当前数据模型变更
   - 生成迁移脚本
   - 执行迁移
   - 验证迁移结果
3. 必须手动触发：disable-model-invocation: true
4. 限制工具：只允许必要的数据库命令

验证：
- 确认 Claude 不会自动触发此技能
- 只有 /db-migrate 手动调用才会执行
```

### 练习 S.3：创建带辅助文件的技能（20min，进阶）

```
任务：创建一个"API 端点脚手架"技能

要求：
1. 目录结构：
   .claude/skills/scaffold-api/
   ├── SKILL.md
   ├── templates/
   │   ├── route.ts.template
   │   ├── service.ts.template
   │   └── test.ts.template
   └── REFERENCE.md

2. 功能：根据用户提供的资源名，一键生成：
   - 路由文件
   - Service 文件
   - 测试文件
   全部遵循项目约定（参考 CLAUDE.md）

3. 在 SKILL.md 中使用 ${CLAUDE_SKILL_DIR} 引用模板

验证：
- 运行 /scaffold-api user-profile
- 确认生成了 3 个文件
- 确认文件风格与项目一致
```

### 练习 S.4：技能生态联动（25min，综合）

```
任务：搭建完整的技能 + Hook + CLAUDE.md 联动

要求：
1. CLAUDE.md 中定义项目约定
2. 创建 3 个技能：
   - /code-review（代码审查）
   - /test-generator（测试生成）
   - /smart-commit（智能提交）
3. 配置 Hook：
   - PostToolUse: 编辑后自动格式化
4. 验证完整工作流：
   编辑代码 → 自动格式化（Hook）
   → /code-review → /test-generator
   → /smart-commit

验收标准：
- CLAUDE.md 的约定被技能正确引用
- Hook 在每次编辑后自动触发
- 三个技能可以独立使用，也可以串联
```

---

## 附录：Skills 速查卡

```
┌──────────────────────────────────────────────────────┐
│              Skills 速查卡                             │
├──────────────────────────────────────────────────────┤
│                                                       │
│  ─── 存放位置 ───                                     │
│  项目级  .claude/skills/name/SKILL.md                 │
│  全局    ~/.claude/skills/name/SKILL.md               │
│                                                       │
│  ─── 调用方式 ───                                     │
│  手动     /skill-name                                 │
│  自动     Claude 根据 description 判断                │
│                                                       │
│  ─── 核心 Frontmatter ───                             │
│  name:        技能名（kebab-case）                    │
│  description: 触发条件描述（最重要）                   │
│  allowed-tools:  工具白名单                           │
│  disable-model-invocation: true  只手动触发            │
│  context: fork   上下文隔离                           │
│  model: opus[1m] 模型覆盖                             │
│  maxTurns: 15    防死循环                             │
│                                                       │
│  ─── 辅助文件引用 ───                                 │
│  ${CLAUDE_SKILL_DIR}/scripts/x.py                    │
│  ${CLAUDE_SKILL_DIR}/templates/x.md                  │
│                                                       │
│  ─── 设计原则 ───                                     │
│  无副作用 → 允许自动触发                               │
│  有副作用 → disable-model-invocation: true            │
│  需要深度分析 → context: fork + model: opus           │
│  团队共享 → 提交 .claude/skills/ 到 Git               │
│                                                       │
│  ─── 决策矩阵 ───                                    │
│  快捷操作        → Command                            │
│  完整工作流      → Skill                              │
│  并行执行        → Subagent                           │
│  社区分享        → Skill（可打包发布）                  │
│                                                       │
└──────────────────────────────────────────────────────┘
```
