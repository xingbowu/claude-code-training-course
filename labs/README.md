# Claude Code 培训课程 — 实操代码

本目录包含培训课程所有章节的可运行代码、配置模板和提示脚本。

## 目录结构

```
labs/
├── day1-basics/              ← Day 1：项目脚手架 + 练习项目
│   ├── package.json
│   ├── src/app.js
│   └── tests/app.test.js
│
├── day2-claude-md/           ← Day 2：CLAUDE.md 模板和诊断练习
│   ├── sample-project/       ← 无 CLAUDE.md 的练习项目（A/B 测试用）
│   ├── claude-md-templates/  ← 通用、Next.js、FastAPI 模板
│   ├── bad-claude-md.md      ← 诊断练习：有问题的 CLAUDE.md
│   └── fixed-claude-md.md    ← 参考答案
│
├── day3-commands/            ← Day 3：4 个自定义命令模板
│   ├── review.md
│   ├── test-this.md
│   ├── explain.md
│   └── commit.md
│
├── day3-skills/              ← Day 3：8 个完整 SKILL.md
│   ├── dep-analyzer/         ← 依赖分析（只读，自动触发）
│   ├── code-review/          ← 代码审查（含审查清单模板）
│   ├── security-scan/        ← 安全扫描（含 Python 辅助脚本）
│   ├── test-generator/       ← 测试生成
│   ├── perf-analyzer/        ← 性能分析（context: fork）
│   ├── smart-commit/         ← 智能提交（手动触发）
│   ├── db-migrate/           ← 数据库迁移（手动触发）
│   └── onboard-guide/        ← 新人引导
│
├── day3-hooks/               ← Day 3：6 个 Hook 脚本 + settings.json
│   ├── hooks/
│   │   ├── auto-format.sh    ← 自动格式化
│   │   ├── block-dangerous.sh ← 危险命令拦截
│   │   ├── protect-files.sh  ← 敏感文件保护
│   │   ├── pre-commit-gate.sh ← 提交前测试门禁
│   │   ├── session-welcome.sh ← 会话启动注入
│   │   └── audit-log.sh      ← 审计日志
│   └── settings.json         ← 完整的 Hook 注册配置
│
├── day4-permissions/         ← Day 4：权限配置模板
│   └── settings.json
│
├── day4-team-config/         ← Day 4：团队配置完整模板
│   └── project-template/     ← 可直接复制到项目的 .claude/ 目录
│       ├── CLAUDE.md
│       └── .claude/
│           ├── settings.json
│           ├── commands/
│           ├── skills/
│           └── hooks/
│
├── day5-mcp/                 ← Day 5：MCP 配置 + 自建服务器
│   ├── github-mcp.json       ← GitHub MCP 配置
│   ├── full-stack-mcp.json   ← 全栈 MCP 配置模板
│   └── custom-mcp-server.py  ← FastMCP 自建服务器示例
│
├── day5-multi-agent/         ← Day 5：3 个多 Agent 编排脚本
│   ├── sequential-pipeline.sh ← 顺序管道
│   ├── parallel-fanout.sh    ← 并行扇出（Worktree 隔离）
│   └── role-specialist.sh    ← 角色专精（设计→实现→审查循环）
│
├── day5-cicd/                ← Day 5：3 个 GitHub Actions 工作流
│   └── .github/workflows/
│       ├── claude-pr-review.yml   ← PR 自动审查
│       ├── claude-issue-triage.yml ← Issue 自动分类
│       └── claude-auto-docs.yml   ← 自动更新文档
│
└── day6-scenarios/           ← Day 6：真实场景演练
    ├── scenario-2-debug/     ← 生产 Bug 排查（含故意埋入的 Bug）
    │   ├── src/services/     ← 有 Bug 的订单和支付服务
    │   ├── tests/            ← 偶尔失败的测试
    │   └── prompts.md        ← 5 步调试法提示脚本
    └── scenario-5-legacy/    ← 遗留代码��代化
        ├── src/              ← 回调地狱 + SQL 注入的旧代码
        └── prompts.md        ← 4 阶段改造提示脚本
```

## 快速开始

```bash
# Day 1：运行练习项目
cd day1-basics && npm install && npm test

# Day 3：安装 Skills 和 Hooks 到你的项目
cp -r day3-skills/* your-project/.claude/skills/
cp -r day3-hooks/hooks/* your-project/.claude/hooks/
cp day3-hooks/settings.json your-project/.claude/settings.json

# Day 4：使用团队配置模板
cp -r day4-team-config/project-template/.claude your-project/

# Day 5：运行多 Agent 脚本
cd day5-multi-agent && ./sequential-pipeline.sh /path/to/project

# Day 6：场景演练
cd day6-scenarios/scenario-2-debug && npm install
# 然后按 prompts.md 操作
```

## 文件统计

| 类型 | 数量 |
|------|------|
| SKILL.md 技能文件 | 8 |
| Hook 脚本 | 6 |
| Command 模板 | 4 |
| CLAUDE.md 模板 | 3 |
| 编排脚本 | 3 |
| GitHub Actions | 3 |
| MCP 配置 | 3 |
| 实战场景项目 | 2 |
| 辅助脚本（Python） | 2 |
