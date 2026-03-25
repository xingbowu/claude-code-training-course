---
name: smart-commit
description: |
  分析 Git 改动，生成 Conventional Commits 格式的提交信息并提交。
  必须手动调用 /smart-commit 触发。
disable-model-invocation: true
allowed-tools:
  - Read
  - Bash(git status)
  - Bash(git diff *)
  - Bash(git log *)
  - Bash(git add *)
  - Bash(git commit *)
---

# 智能提交技能

## 流程

### 1. 分析改动
- 运行 `git status` 查看改动范围
- 运行 `git diff --staged` 查看暂存内容
- 如果暂存区为空，提示用户先 `git add`

### 2. 确定 Commit 类型
根据改动内容自动判断：
- 新文件 + 新功能 → `feat`
- 修改已有逻辑 + 修复问题 → `fix`
- 仅移动/重命名/拆分代码 → `refactor`
- 只改测试 → `test`
- 只改文档/注释 → `docs`
- 依赖/配置 → `chore`
- 性能优化 → `perf`

### 3. 生成 Commit Message
格式：
```
<type>(<scope>): <description>

<body>  (可选：解释 WHY，不要解释 WHAT)

<footer>  (可选：Fixes #123, BREAKING CHANGE: ...)
```

规则：
- description 用中文，50 字以内
- scope 是改动涉及的模块名
- 如果改动涉及多个不相关模块，建议拆分提交

### 4. 确认并提交
- 展示生成的 commit message
- 等待用��确认
- 如果 pre-commit hook 失败，分析错误并建议修复
- 不要用 `--no-verify`
