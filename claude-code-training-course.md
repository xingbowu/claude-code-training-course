# Claude Code 团队培训课程

> 讲师定位：资深 Claude Code 产品使用工程师
> 受众：研发团队��体成员（前端、后端、全栈、QA、技术管理者）
> 总课时：6 天（每天 3 小时），共 18 课时
> 形式：理论讲解 30% + 现场演示 30% + 动手实战 40%

---

## 课程总览

```
Day 1  ▸ 认知篇    从零认识 Claude Code，建立正确心智模型
Day 2  ▸ 核心篇    CLAUDE.md + 提示工程，掌握高效沟通
Day 3  ▸ 工程篇    自定义命令 + Skills 技能系统 + Hooks 自动化
Day 4  ▸ 安全篇    权限管理 + 团队配置 + 生态联动
Day 5  ▸ 集成篇    MCP 协议 + 多 Agent + CI/CD 自动化
Day 6  ▸ 实战篇    真实项目演练 + 常见踩坑 + 团队落地方案
```

### 课程知识图谱

```
Day 1 认知               Day 2 核心              Day 3 工程
┌──────────┐       ┌──────────────┐       ┌──────────────┐
│ 安装配置  │       │  CLAUDE.md   │──────▶│  Commands    │
│ 三种模式  │──────▶│  提示工程    │       │  Skills ★    │
│ 第一个任务│       │  上下文管理   │       │  Hooks       │
└──────────┘       └──────────────┘       └──────┬───────┘
                                                  │
Day 6 实战               Day 5 集成              Day 4 安全
┌──────────────┐   ┌──────────────┐       ┌──────┴───────┐
│ 6大真实场景   │◀──│  MCP 协议    │◀──────│  权限管理    │
│ 踩坑全集     │   │  多Agent编排  │       │  团队配置    │
│ 团队落地方案  │   │  CI/CD 集成  │       │  生态联动    │
└──────────────┘   └──────────────┘       └──────────────┘
```

### 配套深度展开材料

| 文件 | 对应章节 |
|------|----------|
| `day2-claude-md-deep-dive.md` | Day 2 CLAUDE.md 实战案例全集 |
| `day3-hooks-deep-dive.md` | Day 3 Hooks 自动化实战全集 |
| `supplementary-skills-deep-dive.md` | Day 3 Skills 技能系统实战全集 |
| `day4-mcp-multiagent-deep-dive.md` | Day 5 MCP + 多 Agent 实战全集 |
| `day5-practical-deep-dive.md` | Day 6 真实场景 + 团队落地全集 |

---

## Day 1：认知篇 — 从零到跑通第一个任务

### 第一节：Claude Code 是什么（45min）

**理论（20min）**
- Claude Code vs GitHub Copilot vs Cursor：三代 AI 编码工具对比

| 维度 | Copilot | Cursor | Claude Code |
|------|---------|--------|-------------|
| 模式 | 行内补全 | 对话式编辑 | 终��� Agent |
| 能力边界 | 单文件补全 | 多文件编辑 | 全项目自主操作 |
| 执行力 | 建议代码 | 编辑代码 | 读写文件 + 执行命令 + Git |
| 上下文 | 当前文件 | 打开的文件 | 整个项目 + 外部工具 |

- 核心理念：**Claude Code 是一个有终端权限的 AI 同事，不是补全工具**
- Agentic Coding 思维转变：���"我写代码 AI 帮忙"到"我描述意图 AI 执行"

**演示（15min）**
- 现场演示：用 Claude Code 从零搭建一个 Express API 项目
- 展示完整工作流：创建项目 → 编写代码 → 写测试 → 跑测试 → 修 bug → Git 提交

**讨论（10min）**
- Q&A：哪些场景适合用？哪些场景不适合？

### 第二节：安装配置与环境搭建（45min）

**理论（10min）**
- 安装方式：`npm install -g @anthropic-ai/claude-code`
- 认证方式：API Key / OAuth / Max 订阅
- 模型选择策略：
  - Opus 4.6 (1M)：复杂架构、大型重构
  - Sonnet 4.6：日常开发、性价比最高
  - Haiku 4.5：快速问答、简单任务

**实战练习（35min）**
```
练习 1.1：安装并完成首次认证
练习 1.2：用 Claude Code 完成以下任务链
         → 创建一个 Node.js 项目
         → 添加一个 "Hello World" HTTP 服务器
         → 编写单元测试
         → 运行测试并确保通过
         → 用 git init 初始化并提交
```

### 第三节：核心交互模式（90min）

**理论（30min）**

三种交互模式的适用场景：

| 模式 | 命令/触发 | 适用场景 | 示例 |
|------|-----------|----------|------|
| 对话模式 | 直接输入 | 探索、问答、小修改 | "这个函数是做什么的？" |
| 规划模式 | `/plan` | 复杂功能、需确认方案 | "给这个 API 加上鉴权" |
| 无头模式 | `claude -p "..."` | CI/CD、脚本集成 | 自动化代码审查 |

核心内置命令速查：
```
/plan          进入规划模式，先思考再行动
/compact       压缩上下文，释放 token 空间
/cost          查看当前会话费用
/clear         清空对话历史
/memory        查看和编辑记忆文件
/help          查看帮助
```

**演示（20min）**
- 演示对话模式：探索一个陌生代码库
- 演示规划模式：规划一个新功能并执行
- 演示无头模式：在脚本中调用 Claude Code

**实战练习（40min）**
```
练习 1.3：Clone 一个开源项目（如 express/fastify），用对话模式探索
         → "这个项目的入口文件在哪？"
         → "路由系统是怎么实现的？"
         → "画一个架构图（ASCII）"

练习 1.4：用规划模式为该项目添加一个健康检查接口 /health
         → 先 /plan 查看方案
         → 确认后让 Claude 执行
         → 验证结果
```

### Day 1 课后作业
```
用 Claude Code 完成一个你熟悉项目中的真实小任务（bug fix 或小功能），
记录：
1. 你给了什么提示
2. Claude 做对了什么、做错了什么
3. 你如何修正的
明天课上分享
```

---

## Day 2：核心篇 — CLAUDE.md 与提示工程

### 第四节：CLAUDE.md 深度解析（90min）

**理论（30min）**

**为什么 CLAUDE.md 是最重要的文件：**
- 它是你和 Claude Code 之间的"团队协作规范"
- 每次会话启动时自动加载，相当于系统提示
- 写好 CLAUDE.md = 一次投入，每次会话受益

**文件层级与加载顺序：**
```
~/.claude/CLAUDE.md          ← 全局（个人习惯）
项目根目录/CLAUDE.md          ← 项目级（团队共享，提交到 Git）
src/CLAUDE.md                ← 模块级（进入子目录时加载）
.claude/settings.json        ← 配置文件（权限、hooks、MCP）
```

**四段式结构（黄金模板）：**

```markdown
# 项目名称

## Commands（必要命令）
- `npm run dev` — 启动开发服务器（端口 3000）
- `npm run test` — 运行 vitest 测试
- `npm run test -- path/to/file` — 运行单个测试文件
- `npm run lint` — ESLint 检查

## Structure（项目结构）
- `src/api/` — Express 路由和控制器
- `src/services/` — 业务逻辑层
- `src/models/` — Prisma 数据模型
- `src/utils/` — 工具函数
- `tests/` — 测试文件，镜像 src 目录结构

## Conventions（编码约定）
- TypeScript strict mode，禁止 any
- 使用 Zod 做运行时校验，不用 class-validator
- API 响应统一用 { data, error, message } 格式
- 组件使用函数式 + hooks，禁止 class component
- 错误处理：service 层抛 AppError，controller 层统一捕获

## References（参考文档）
- @docs/api-design.md — 读取条件：设计新 API 接口时
- @docs/database-schema.md — 读取条件：修改数据模型时
- @docs/testing-guide.md — 读取条件：编写或修改测试时
```

**关键原则（踩坑总结）：**

| 原则 | 正确做法 | 常见错误 |
|------|----------|----------|
| 精简 | 80 行以内 | 写了 500 行，Claude 忽略后半部分 |
| 聚焦差异 | 只写非默认约定 | 写了 "使用 const 声明变量" 等常识 |
| 可操作 | "用 Zod 不用 Joi" | "注意代码质量" |
| 引用而非内联 | `@docs/api.md` | 把整个 API 文档粘贴进来 |
| 面向错误 | 记录 Claude 反复犯的错 | 写了很多 Claude 本来就会做对的事 |

**演示（20min）**
- 现场演示：一个没有 CLAUDE.md 的项目 vs 有 CLAUDE.md 的项目
- 对比同一任务下 Claude 的输出质量差异
- 演示 `@` 引用的渐进式文档加载

**实战练习（40min）**
```
练习 2.1：为你自己的项目编写 CLAUDE.md
         → 按四段式结构填充
         → 控制在 80 行以内
         → 同桌互审：能看懂吗？有冗余吗？

练习 2.2：A/B 测试
         → 在有 CLAUDE.md 的情况下让 Claude 完成一个功能
         → 删掉 CLAUDE.md 再做同样的任务
         → 对比代码风格一致性和正确率
```

### 第五节：提示工程 — 如何跟 Claude Code 高效沟通（90min）

**理论（30min）**

**提示的三层结构：**
```
第一层：意图（WHAT）    — 你要做什么
第二层：约束（HOW）     — 有哪些限制和要求
第三层：验证（CHECK）   — 怎么确认做对了
```

**反面案例 vs 正面案例：**

```
❌ 差："给这个项目加个登录功能"

✅ 好："给这个 Express API 添加 JWT 登录功能：
      1. POST /api/auth/login 接收 email + password
      2. 用 bcrypt 校验密码，用 jsonwebtoken 签发 token
      3. 添加 authMiddleware 中间件保护 /api/users 路由
      4. 写单元测试覆盖：登录成功、密码错误、token 过期
      5. 先 /plan 给我看方案，确认后再实现"
```

**五个高效提示技巧：**

1. **先 Plan 后 Execute** — 复杂任务总是先 `/plan`
   ```
   /plan 我需要把用户模块从 MongoDB 迁移到 PostgreSQL，
   列出所有需要改动的文件和步骤
   ```

2. **用 `@` 指向上下文** — 减少 Claude 搜索时间
   ```
   参考 @src/services/userService.ts 的模式，
   为 @src/models/order.ts 创建对应的 orderService
   ```

3. **分步迭代，不一次全做** — 大象吃一口
   ```
   第一步：先创建数据模型和数据库迁移
   （等完成后）
   第二步：现在写 CRUD 的 service 层
   （等完成后）
   第三步：添加 API 路由和控制器
   ```

4. **让 Claude 先读后写** — 理解上下文
   ```
   先读 @src/api/routes/ 下所有路由文件，理解现有的路由组织方式，
   然后按照同样的模式添加 /api/orders 路由
   ```

5. **明确验证标准** — 写完就能验证
   ```
   实现完成后：
   - 运行 npm run test 确保所有测试通过
   - 运行 npm run lint 确保无 lint 错误
   - 用 curl 测试 API 并展示响应结果
   ```

**上下文管理策略：**
```
当前 token 告急时：
  → /compact 压缩上下文
  → /clear 开启新会话（但别忘了 CLAUDE.md 会自动加载）
  → /cost 查看当前费用

长任务分段策略：
  → 每个子任务一个会话
  → 用 Git commit 作为检查点
  → 下个会话开头说 "继续上次的工作，我已完成了 X，现在做 Y"
```

**演示（20min）**
- 现场演示：同一个任务，用差提示 vs 好提示的效果对比
- 演示 `/plan` 在复杂任务中的价值
- 演示上下文即将耗尽时的处理策略

**实战练习（40min）**
```
练习 2.3：提示改写练习（小组活动）
         → 讲师给出 5 个"差提示"
         → 小组改写为"好提示"
         → 各组用改写后的提示实际运行，对比结果

练习 2.4：完成一个完整功能
         → 用 /plan 规划方案
         → 分步实现
         → 让 Claude 运行测试验证
         → 最终 Git 提交
```

### Day 2 课后作业
```
1. 为你团队的核心项目编写 CLAUDE.md（提交 PR 供团队 Review）
2. 收集 3 个你使用 Claude Code 时"效果不好"的提示，改写后重试
```

---

## Day 3：工程篇 — 命令、Skills 与 Hooks

> 📖 深度展开材料：`supplementary-skills-deep-dive.md` `day3-hooks-deep-dive.md`

### 第六节：自定义 Slash Commands（45min）

**理论（10min）**

**自定义命令 = 可复用的提示模板（最简单的扩展方式）**

```
存放位置：
  .claude/commands/        ← 项目级命令（提交到 Git，团队共享）
  ~/.claude/commands/      ← 个人命令（私有）

调用方式：
  /project:命令名          ← 调用项目命令
  /user:命令名             ← 调用个人命令
```

**实用命令示例：**

`.claude/commands/review.md`
```markdown
请审查我当前的代码改动（git diff），检查以下方面：

1. **Bug 风险**：是否有逻辑错误、边界条件遗漏、空指针风险
2. **安全漏洞**：是否有注入、XSS、敏感信息泄露
3. **性能问题**：是否有 N+1 查询、不必要的循环、内存泄漏风险
4. **代码规范**：是否符合项目 CLAUDE.md 中定义的约定
5. **测试覆盖**：改动是否有对应测试，测试是否充分

输出格式：
- 🔴 必须修复（阻塞合并）
- 🟡 建议修复（提升质量）
- 🟢 可选优化（锦上添花）
```

`.claude/commands/test-this.md`
```markdown
为 $ARGUMENTS 文件编写单元测试：

1. 先阅读目标文件，理解所有公开函数/方法
2. 参考 @tests/ 目录下现有测试的风格和模式
3. 为每个公开函数编写测试，覆盖：正常路径、边界条件、错误处理
4. 运行测试确保全部通过
5. 如有失败，分析原因并修复
```

`.claude/commands/commit.md`
```markdown
请帮我提交当前改动：

1. 运行 git diff --staged 和 git status 查看改动
2. 根据改动内容生成符合 Conventional Commits 规范的提交信息
3. 格式：<type>(<scope>): <description>
4. type: feat|fix|refactor|test|docs|chore
5. 用中文写描述
6. 执行 git commit
```

**演示（15min）**
- 现场创建并运行 `/project:review` 命令
- 演示带参数的命令：`/project:test-this src/services/user.ts`

**实战练习（30min）**
```
练习 3.1：为你的项目创建 3 个自定义命令
         → /project:review — 代码审查
         → /project:test-this — 生成测试
         → /project:explain — 解释指定文件的架构

练习 3.2：创建一个团队共享命令
         → 写一个你团队最常做的重复性任务的命令
         → 提交到 .claude/commands/ 目录
```

### 第七节：Skills 技能系统（75min）

> 📖 深度展开材料：`supplementary-skills-deep-dive.md`（含 8 个完整技能模板）

**理论（25min）**

**Skills = 完整的可复用 AI 工作手册（比 Command 更强大）**

| 维度 | Commands | Skills | Subagents |
|------|----------|--------|-----------|
| 本质 | 提示模板 | 工作流 + 权限 + 附属文件 | 独立上下文的并行 Agent |
| 存放 | `.claude/commands/` | `.claude/skills/name/SKILL.md` | `.claude/agents/` |
| 触发 | 只能手动 | 手动 `/名称` 或 Claude 自动触发 | Claude 自动调度 |
| 工具权限 | 继承主会话 | 可独立限制（allowed-tools） | 可独立限制 |
| 附属文件 | 无 | 脚本、模板、参考文档 | 无 |

**SKILL.md 核心 Frontmatter：**
```yaml
---
name: code-review
description: |                         # Claude 据此决定是否自动触发
  对 Git 改动进行代码审查。当用户说"审查代码"或准备提交 PR 时触发。
disable-model-invocation: false        # true = 只能手动调用
allowed-tools: [Read, Grep, Glob, "Bash(git diff *)"]  # 工具白名单
model: opus[1m]                        # 可选：覆盖模型
context: fork                          # 可选：上下文隔离
maxTurns: 15                           # 可选：防死循环
---
```

**目录结构与附属文件：**
```
.claude/skills/code-review/
├── SKILL.md             ← 主文件（必须）
├── REFERENCE.md         ← 参考资料（按需加载）
└── templates/           ← 用 ${CLAUDE_SKILL_DIR} 引用
```

**关键设计原则：**
- 单一职责：每个 Skill 只做一件事
- 安全默认：有副作用 → `disable-model-invocation: true`
- 精准描述：description 决定自动触发准确性
- 最小权限：allowed-tools 只列必要工具

**演示（15min）**
- 创建代码审查 Skill，对比 Command 版本差异
- 演示自动触发 vs 手动触发
- 演示 allowed-tools 限制只读访问

**实战练习（35min）**
```
练习 3.3：创建只读分析 Skill
         → .claude/skills/dep-analyzer/SKILL.md
         → 权限：只读（Read, Grep, Glob）
         → 可自动触发

练习 3.4：创建手动触发 Skill
         → .claude/skills/db-migrate/SKILL.md
         → disable-model-invocation: true

练习 3.5：升级 Command 为 Skill
         → 把 /project:review 升级为 Skill 版本
         → 添加 allowed-tools + REFERENCE.md
```

### 第八节：Hooks 自动化（60min）

> 📖 深度展开材料：`day3-hooks-deep-dive.md`（含 8 大实战场景完整脚本）

**理论（20min）**

**CLAUDE.md vs Skills vs Hooks 的确定性梯度：**
```
CLAUDE.md 说 "编辑后运行 Prettier"  → 可能忘记（概率性）
Skill 流程中写 "最后运行格式化"     → 大概率执行（高概率）
Hook 配置 "编辑后运行 Prettier"     → 100% 执行（确定性）

黄金法则：必须每次发生 → Hook；需要判断力 → CLAUDE.md / Skill
```

**六大实战场景：**

| 场景 | Hook 事件 | 实现 |
|------|-----------|------|
| 自动格式化 | PostToolUse (Edit/Write) | 编辑后自动 Prettier/Black |
| 危险命令拦截 | PreToolUse (Bash) | 阻止 rm -rf、git push --force |
| 敏感文件保护 | PreToolUse (Edit/Write) | 禁止编辑 .env、lock 文件 |
| 提交前测试门禁 | PreToolUse (Bash) | git commit 前跑测试 |
| 会话启动注入 | SessionStart | 显示项目状态、注入环境变量 |
| 任务完成通知 | Notification | 发送 Slack/Discord 通知 |

**推荐：外部脚本模式**
```
.claude/hooks/
├── auto-format.sh        ← 自动格式化
├── block-dangerous.sh    ← 危险命令拦截
├── protect-files.sh      ← 敏感文件保护
└── session-welcome.sh    ← 会话启动
```

**演示（15min）**
- 配置自动格式化 Hook + 危险命令拦截 Hook
- 演示 Hook stderr 消息如何传递给 Claude

**实战练习（25min）**
```
练习 3.6：配置自动格式化 Hook
         → 创建 .claude/hooks/auto-format.sh
         → PostToolUse 匹配 Edit|Write

练习 3.7：配置提交前测试门禁
         → 创建 .claude/hooks/pre-commit-gate.sh
         → 故意破坏测试 → 提交被阻止 → Claude 修复 → 再提交
```

### Day 3 课后作业
```
为你团队的项目创建完整的 .claude/ 配置：
1. commands/ — 至少 3 个团队命令
2. skills/ — 至少 2 个技能（1 个只读 + 1 个手动触���）
3. hooks/ — 至少 2 个脚本（格式化 + 安全拦截）
4. settings.json — 权限 + Hook 注册
5. 提交 PR，请团队成员试用并反馈
```

---

## Day 4：安全篇 — 权限、团队配置与生态联动

### 第九节：权限管理（45min）

**理论（15min）**

**三层权限体系：**
```
Layer 1: settings.json permissions（全局权限基线）
Layer 2: SKILL.md allowed-tools（技能级收窄）
Layer 3: Hook PreToolUse（最后一道确定性防线）
```

**权限模式对比：**
```
全程确认模式（默认）  → 每个工具调用都需要确认（初学者/高安全场景）
自动允许模式          → 读取自动允许，写入需确认（日常开发）
全自动模式            → 全部自动（--dangerously-skip-permissions，CI/CD 专用）
```

**演示（10min）** + **实战练习（20min）**
```
练习 4.1：配置权限基线（allow + deny 列表）
```

### 第十节：团队配置与生态联动（45min）

**理论（15min）**

**团队共享配置策略：**
```
提交到 Git：CLAUDE.md + .claude/{settings.json, commands/, skills/, hooks/}
不提交：.claude/settings.local.json + ~/.claude/（个人偏好）
```

**生态联动全景：**
```
编辑代码 → [Hook] 自动格式化
→ 用户说"审查" → [Skill] code-review 自动触发
→ Skill 参考 [CLAUDE.md] Conventions 段
→ Skill 调用 [MCP] GitHub 获取 PR 信息
→ 用户说"/smart-commit" → [Skill] 生成 commit
→ [Hook] 提交前测试门禁
```

**演示（10min）** + **实战练习（20min）**
```
练习 4.2：搭建完整 .claude 目录（settings + commands + skills + hooks）
```

### 第十一节：Skills 进阶与社区生态（45min）

**理论（15min）**
- 三种 Handler 类型：command / prompt / agent
- 社区技能市场：anthropics/skills（99k+ ★）、MCPmarket（2300+ Skills）

**演示（10min）** + **实战练习（20min）**
```
练习 4.3：安装并使用一个社区技能
练习 4.4：设计一个可发布的团队技能（小组互评）
```

### Day 4 课后作业
```
1. 完善团队 .claude/ 配置，确保权限、Skills、Hooks 联动正常
2. 创建一个带辅助文件的 Skill，解决团队真实痛点
3. （可选）发布到 GitHub
```

---

## Day 5：集成篇 — MCP、多 Agent 与 CI/CD

> 📖 深度展开材料：`day4-mcp-multiagent-deep-dive.md`

### 第十二节：MCP 协议实战（60min）

**理论（20min）**

**MCP = Claude 的外部工具插件系统**

| 服务器 | npm 包 | 能力 |
|--------|--------|------|
| GitHub | `@modelcontextprotocol/server-github` | PR、Issue、代码搜索 |
| PostgreSQL | `@modelcontextprotocol/server-postgres` | SQL 查询 |
| Filesystem | `@modelcontextprotocol/server-filesystem` | 沙盒化文件操作 |
| Puppeteer | `@modelcontextprotocol/server-puppeteer` | 浏览器自动化 |
| Slack | `@modelcontextprotocol/server-slack` | 消息管理 |

**演示（15min）** + **实战练习（25min）**
```
练习 5.1：配置 GitHub MCP，让 Claude 操作 PR
练习 5.2：（可选）用 FastMCP 自建一个 MCP 服务器
```

### 第十三节：多 Agent 协作模式（60min）

**理论（20min）**

**四种编排模式：**

| 模式 | 速度 | 质量 | 适用场景 |
|------|------|------|----------|
| 顺序管道 | ★★ | ★★★ | 标准功能开发 |
| 并行扇出 | ★★★★★ | ★★ | 前后端并行、大规模迁移 |
| 角色专精 | ★★ | ★★★★★ | 高质量要求的功能 |
| /batch 批量 | ★★★★★ | ★★★ | 批量重复任务（5-30 个） |

**演示（15min）** + **实战练习（25min）**
```
练习 5.3：编写顺序管道脚本（分析 → 实现 → 测试）
练习 5.4：用 Git Worktree 并行运行 2 个 Agent
```

### 第十四节：CI/CD 集成（60min）

**理论（15min）** — GitHub Action 配置（anthropics/claude-code-action）

**演示（15min）** + **实战练习（30min）**
```
练习 5.5：配置 GitHub Action 自动 PR 审查
练习 5.6：设计团队 CI/CD 集成方案（小组讨论）
```

### Day 5 课后作业
```
1. 配置至少 1 个 MCP 服务器并实际使用
2. 编写一个多 Agent 编排脚本
3. （可选）配置 GitHub Action 自动审查
```

---

## Day 6：实战篇 — 真实场景演练与团队落地

> 📖 深度展开材料：`day5-practical-deep-dive.md`（含 6 个场景完整剧本）

### 第十五节：真实项目实战（90min，6 选 3 分组）

| 场景 | 难度 | 核心技能 |
|------|------|----------|
| 接手陌生代码库 | 入门 | 鸟瞰 → 深潜 → 提问 → 生成 CLAUDE.md |
| 生产 Bug 紧急排查 | 进阶 | 5 步调试法 |
| 大规模重构/迁移 | 进阶 | 基线快照 + 分阶段 + 并行 Agent |
| 全栈功能开发 | 综合 | /plan → 分层实现 → 每步测试 |
| 遗留代码现代化 | 高级 | Characterization Test + 渐进改造 |
| 新人入职引导 | 管理 | /get-started Skill + Onboarding 套件 |

### 第十六节：踩坑全集与应对策略（45min）

**Top 15 高频问题（按严重度分级）：**

| 级别 | 代表问题 | 核心解法 |
|------|---------|----------|
| 致命 | Claude 打转、修 A 破 B、费用飙升 | /compact + 每步测试 + /cost 监控 |
| 高频 | 风格不一致、用错框架、忽略指令 | CLAUDE.md + "用 X 不用 Y" |
| 中频 | 并发冲突、编辑敏感文件、幻觉 | Worktree 隔离 + Hook 保护 + @引用 |

**课堂讨论：** 学员分享踩坑经历，集体讨论解决方案

### 第十七节：团队落地方案设计（45min，工作坊）

**每组产出《Claude Code 团队落地方案》（6 大板块）：**
1. 基础设施 — CLAUDE.md + .claude/ 配置
2. 工作流 — 适用场景矩阵 + CI/CD + MCP
3. 规范安全 — 权限基线 + 审查流程 + 分级制度
4. 培训推广 — 新人 Onboarding + 周分享 + CLAUDE.md 月度 Review
5. 成本控制 — 模型选择 + 预算 + 监控
6. 时间线 — 4 周落地里程碑

**各组展示 + 讲师点评**

---

## 附录 A：速查卡片

```
┌──────────────────────────────────────────────────┐
│           Claude Code 日常速查卡                   │
├──────────────────────────────────────────────────┤
│ 启动         claude                               │
│ 规划模式     /plan                                │
│ 压缩上下文   /compact                             │
│ 查看费用     /cost                                │
│ 清空会话     /clear                               │
│ 引用文件     @path/to/file                        │
│ 项目命令     /project:命令名                       │
│ 技能调用     /skill-name                          │
│ 无头模式     claude -p "提示内容"                   │
│ 查看帮助     /help                                │
├──────────────────────────────────────────────────┤
│ 高效提示 = 意图 + 约束 + @引用 + 验证标准          │
│ 复杂任务 = /plan → 确认 → 分步执行                │
│ 每步完成 = 跑测试 + Git commit                    │
├──────────────────────────────────────────────────┤
│ 扩展层级 = Command → Skill → Subagent → MCP      │
│ 确定性   = Hook > Skill > CLAUDE.md              │
└──────────────────────────────────────────────────┘
```

## 附录 B：推荐学习资源

| 类别 | 资源 | 链接 |
|------|------|------|
| 官方仓库 | anthropics/claude-code | [GitHub](https://github.com/anthropics/claude-code) |
| 官方 Action | anthropics/claude-code-action | [GitHub](https://github.com/anthropics/claude-code-action) |
| 官方技能库 | anthropics/skills | [GitHub](https://github.com/anthropics/skills) |
| 综合指南 | rosmur/claudecode-best-practices | [GitHub](https://github.com/rosmur/claudecode-best-practices) |
| Awesome 列表 | pascalporedda/awesome-claude-code | [GitHub](https://github.com/pascalporedda/awesome-claude-code) |
| CLAUDE.md 模板 | abhishekray07/claude-md-templates | [GitHub](https://github.com/abhishekray07/claude-md-templates) |
| 技能市场 | MCPmarket（2300+ Skills） | [mcpmarket.com](https://mcpmarket.com) |
| Awesome Skills | ComposioHQ/awesome-claude-skills | [GitHub](https://github.com/ComposioHQ/awesome-claude-skills) |
| 50 条实用技巧 | Builder.io 博客 | [Builder.io](https://www.builder.io/blog/claude-code-tips-best-practices) |
| Hooks 示例 | decider/claude-hooks | [GitHub](https://github.com/decider/claude-hooks) |
| Hooks 官方文档 | Automate workflows with hooks | [Docs](https://code.claude.com/docs/en/hooks-guide) |
| Skills 官方文档 | Extend Claude with skills | [Docs](https://code.claude.com/docs/en/skills) |
| MCP 官方文档 | Model Context Protocol | [modelcontextprotocol.io](https://modelcontextprotocol.io) |
| 子Agent集合 | awesome-claude-code-subagents | [GitHub](https://github.com/VoltAgent/awesome-claude-code-subagents) |

## 附录 C：培训效果评估

### 考核方式
- **Day 1-2**：提交个人 CLAUDE.md（占 15%）
- **Day 3**：提交 .claude/ 配置 PR（含 Commands + Skills + Hooks）（占 20%）
- **Day 4**：Skills 进阶 + 生态联动实战（占 15%）
- **Day 5**：CI/CD 集成或多 Agent 脚本（占 15%）
- **Day 6**：团队落地方案（占 35%，小组评分）

### 培训后跟踪
- 第 1 周：每人完成 1 个真实任务并分享经验
- 第 2 周：团队 .claude/ 配置（含 Skills）统一上线
- 第 4 周：复盘会 — 收集使用数据、痛点、改进建议

### 建议学习路径

```
CLAUDE.md → 提示工程 → Commands → Skills → Hooks
→ 权限与团队配置 → MCP → 多Agent → CI/CD → 实战落地
```
