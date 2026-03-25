# Claude Code 开发最佳实践 — 学习大纲

## 一、基础入门

### 1.1 核心概念
- Claude Code 是什么：基于终端的 Agentic 编码工具，能读写文件、执行命令、自主工作
- 与传统 Copilot 的区别：从"补全代码"到"自主完成任务"

### 1.2 安装与配置
- 安装 CLI：`npm install -g @anthropic-ai/claude-code`
- 模型选择：Opus 4.6 (1M context) 为默认高端模型
- 权限模式配置（自动允许 vs 逐次确认）

**参考资源：**
- [anthropics/claude-code](https://github.com/anthropics/claude-code) — 官方仓库

---

## 二、CLAUDE.md 编写（核心技能）

### 2.1 文件层级结构
| 层级 | 路径 | 用途 |
|------|------|------|
| 全局 | `~/.claude/CLAUDE.md` | 个人偏好、通用规则 |
| 项目 | 项目根目录 `CLAUDE.md` | 项目级约定 |
| 模块 | 子目录 `CLAUDE.md` | 模块级指导 |

### 2.2 四大核心段落
1. **Commands（常用命令）** — 只列非显而易见的命令，如 `npm run dev`、`npm run test`
2. **Project Structure（项目结构）** — 简洁的目录树 + 关键目录说明
3. **Conventions（编码约定）** — 只写 Claude 容易犯错的非默认规则
4. **Reference Documents（参考文档）** — 用 `@docs/filename.md` 渐进式引用

### 2.3 关键原则
- **保持精简**：控制在 80 行以内，过长会被忽略
- **不要堆砌代码**：写模式和规则，不是粘贴示例
- **用 `@` 引用文件**：`@src/utils/api.ts` 直接引用
- **聚焦于错误预防**：记录 Claude 反复犯错的地方

**参考资源：**
- [Builder.io: How to Write a Good CLAUDE.md](https://www.builder.io/blog/claude-md-guide)
- [abhishekray07/claude-md-templates](https://github.com/abhishekray07/claude-md-templates) — 模板集合
- [awattar/claude-code-best-practices](https://github.com/awattar/claude-code-best-practices) — 含预构建 Agent 角色

---

## 三、提示与工作流策略

### 3.1 先规划，后执行
- 使用 `/plan` 命令分解任务，再进入实现阶段
- 复杂任务先要求 Claude 输出步骤计划，确认后再编码
- **这是 Agentic 编码成功率最高的技巧**（来自 X.com 多位用户共识）

### 3.2 提示工程技巧
- 提供清晰的上下文和约束条件
- 用 `@file` 语法指向相关文件
- 把大任务拆解为小步骤，逐步迭代
- 遇到 bug 先让 Claude 定位文件，再修复

### 3.3 成本优化
- 规划阶段前置可大幅减少 token 消耗
- 合理使用 `/compact` 压缩上下文
- 避免无意义的迭代循环

**参考资源：**
- [50 Claude Code Tips - Builder.io](https://www.builder.io/blog/claude-code-tips-best-practices)
- X: @alexchristou_ "I've ran up $2k in Claude Code credits, here's 15 tips"

---

## 四、自定义命令与 Slash Commands

### 4.1 创建自定义命令
- 存放路径：`.claude/commands/` 或 `~/.claude/commands/`
- 文件格式：Markdown 文件，文件名即命令名
- 调用方式：`/project:命令名` 或 `/user:命令名`

### 4.2 常见自定义命令模板
- `/commit` — 标准化的提交流程
- `/review-pr` — PR 代码审查
- `/test` — 运行测试并分析结果
- `/init` — 项目初始化引导

**参考资源：**
- [awattar/claude-code-best-practices](https://github.com/awattar/claude-code-best-practices) — 含 custom-init、commit、issue、reviewpr 等命令

---

## 五、Hooks 自动化

### 5.1 Hook 类型
| Hook | 触发时机 | 典型用途 |
|------|----------|----------|
| `PreToolUse` | 工具执行前 | 阻止危险命令、注入上下文 |
| `PostToolUse` | 工具执行后 | 自动格式化、代码检查 |
| `SessionStart` | 会话启动时 | 加载环境、注入提示 |

### 5.2 实用 Hook 示例
- 编辑后自动运行 `prettier` / `eslint --fix`
- 阻止对 `main` 分支的直接提交
- 执行命令后发送通知到 Slack/Discord

**参考资源：**
- [Hooks 官方文档](https://code.claude.com/docs/en/hooks-guide)
- [decider/claude-hooks](https://github.com/decider/claude-hooks) — 强制代码规范的 hooks
- [karanb192/claude-code-hooks](https://github.com/karanb192/claude-code-hooks) — 安全、自动化、通知

---

## 六、MCP（Model Context Protocol）集成

### 6.1 核心概念
- MCP 是连接 Claude 与外部工具/服务的开放协议
- 让 Claude Code 获得访问数据库、API、设计工具等能力

### 6.2 配置方式
- 在 `.claude/settings.json` 中配置 `mcpServers`
- 支持 stdio、HTTP 等连接方式

### 6.3 常用 MCP 服务器
- GitHub MCP — 自动化 PR 和 Issue 处理
- 数据库 MCP — 直接查询和操作数据库
- 文件系统 MCP — 扩展文件操作能力

**参考资源：**
- [bzsasson/claude-mcp-server-gateway](https://github.com/bzsasson/claude-mcp-server-gateway)
- [grahama1970/claude-code-mcp-enhanced](https://github.com/grahama1970/claude-code-mcp-enhanced)

---

## 七、多 Agent 与 CI/CD 集成

### 7.1 多 Agent 工作流
- 用多个 Claude Code 实例并行工作（规划、实现、审查）
- Subagent 模式：主 Agent 调度专业化子 Agent

### 7.2 GitHub Actions 集成
- [anthropics/claude-code-action](https://github.com/anthropics/claude-code-action) — 自动响应 PR 和 Issue
- 在 CI 中运行 Claude Code 进行自动代码审查

### 7.3 Git 最佳实践
- 利用 Claude 的 Git/GitHub CLI 能力
- 提交前总是 review Claude 的改动
- 使用 GitButler 等工具配合自动提交

**参考资源：**
- X: @JoshuaBaer "This is my multi-agent workflow for Claude"
- [VoltAgent/awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) — 100+ 专用子 Agent

---

## 八、进阶实战场景

### 8.1 不熟悉的代码库
- 用 Claude Code 作为代码库探索的第一站
- 让 Claude 生成可视化 HTML 来解释架构

### 8.2 全栈原型开发
- 非技术人员也可用 Claude Code 构建生产级仪表盘
- 设计工作流集成（无需编码背景）

### 8.3 数据工程与基础设施
- 自动化日常运维任务
- 复杂基础设施问题排查

---

## 九、推荐学习资源汇总

| 类别 | 资源 | 链接 |
|------|------|------|
| 综合指南 | rosmur/claudecode-best-practices | [GitHub](https://github.com/rosmur/claudecode-best-practices) |
| Awesome 列表 | pascalporedda/awesome-claude-code | [GitHub](https://github.com/pascalporedda/awesome-claude-code) |
| 官方仓库 | anthropics/claude-code | [GitHub](https://github.com/anthropics/claude-code) |
| 官方 Action | anthropics/claude-code-action | [GitHub](https://github.com/anthropics/claude-code-action) |
| CLAUDE.md 模板 | abhishekray07/claude-md-templates | [GitHub](https://github.com/abhishekray07/claude-md-templates) |
| 50条实用技巧 | Builder.io 博客 | [Link](https://www.builder.io/blog/claude-code-tips-best-practices) |
| Hooks 示例 | decider/claude-hooks | [GitHub](https://github.com/decider/claude-hooks) |
| 子Agent集合 | VoltAgent/awesome-claude-code-subagents | [GitHub](https://github.com/VoltAgent/awesome-claude-code-subagents) |

---

**建议学习路径：** 二(CLAUDE.md) → 三(工作流) → 四(自定义命令) → 五(Hooks) → 六(MCP) → 七(多Agent/CI) → 八(实战)
