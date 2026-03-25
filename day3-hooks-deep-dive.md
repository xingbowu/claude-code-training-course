# Day 3 深度展开：Hooks 自动化实战全集

> 本文档是培训课程 Day 3 第七节的补充材料
> 包含：Hooks 原理、12 种事件类型、stdin 数据流、8 大实战场景、
>       外部脚本模式、调试排错、团队落地方案、课堂练习

---

## 目录

1. [核心心智模型：Hooks 到底是什么](#1-核心心智模型)
2. [完整事件类型与触发时机](#2-完整事件类型)
3. [数据流：stdin / 退出码 / stderr](#3-数据流详解)
4. [八大实战场景（从入门到生产级）](#4-八大实战场景)
5. [外部脚本模式：告别一行流](#5-外部脚本模式)
6. [三种 Handler 类型对比](#6-三种-handler-类型)
7. [反面案例与调试排错](#7-反面案例与调试)
8. [团队落地：配置层级与共享策略](#8-团队落地)
9. [课堂练习](#9-课堂练习)

---

## 1. 核心心智模型

### Hooks ≠ 提示词，Hooks = 确定性自动化

```
┌─────────────────────────────────────────────────────────┐
│                                                          │
│  CLAUDE.md 说："编辑后请运行 Prettier"                    │
│  → Claude 可能忘记（概率性的）                            │
│                                                          │
│  Hook 配置："编辑后自动运行 Prettier"                     │
│  → 100% 执行（确定性的，由系统强制触发）                   │
│                                                          │
└─────────────────────────────────────────────────────────┘
```

**核心区别：**

| 维度 | CLAUDE.md | Hooks |
|------|-----------|-------|
| 执行保证 | 概率性（Claude 可能忽略） | 确定性（系统强制执行） |
| 适合场景 | 编码风格、架构决策 | 格式化、安全防护、通知 |
| 配置位置 | `CLAUDE.md` | `.claude/settings.json` |
| 类比 | 团队规范文档 | CI/CD Pipeline |

**黄金法则：**
> 如果一件事"必须每次都发生"，用 Hook。
> 如果一件事"需要判断力"，写 CLAUDE.md。

### Hooks 在 Claude Code 生命周期中的位置

```
用户输入提示
    │
    ▼
[UserPromptSubmit Hook] ← 预处理用户输入
    │
    ▼
Claude 思考 → 决定使用工具
    │
    ▼
[PreToolUse Hook] ← 拦截/验证/放行
    │
    ├── 退出码 0 → 放行，执行工具
    │                  │
    │                  ▼
    │            [PostToolUse Hook] ← 格式化/测试/日志
    │                  │
    │                  ▼
    │            Claude 继续思考...
    │
    └── 退出码 2 → 阻止，Claude 收到 stderr 错误信息
                       │
                       ▼
                  Claude 调整策略（不会重试同一操作）

Claude 完成回合
    │
    ▼
[Stop Hook] ← 任务完成通知
```

---

## 2. 完整事件类型

### 核心事件（必须掌握）

| 事件 | 触发时机 | 典型用途 | 重要性 |
|------|----------|----------|--------|
| **PreToolUse** | 工具执行**前** | 安全拦截、文件保护、命令过滤 | ★★★★★ |
| **PostToolUse** | 工具执行**后** | 自动格式化、Lint、日志记录 | ★★★★★ |
| **SessionStart** | 会话启动时 | 注入环境变量、显示欢迎信息 | ★★★★ |
| **Notification** | 需要用户注意时 | 发送 Slack/Discord/桌面通知 | ★★★★ |
| **Stop** | Claude 完成当前回合 | 任务完成通知、回调 | ★★★ |

### 进阶事件（按需使用）

| 事件 | 触发时机 | 典型用途 | 重要性 |
|------|----------|----------|--------|
| **UserPromptSubmit** | 用户提交输入时 | 预处理、上下文注入 | ★★★ |
| **SessionEnd** | 会话结束时 | 清理、最终日志 | ★★ |
| **PreCompact** | 上下文压缩前 | 保存重要状态 | ★★ |
| **SubAgentStart** | 子 Agent 启动时 | 子 Agent 上下文设置 | ★★ |
| **SubAgentStop** | 子 Agent 结束时 | 结果收集 | ★★ |

### 工具匹配器（Matcher）

```
Bash      — Shell 命令执行
Edit      — 文件编辑（部分替换）
Write     — 文件写入（完整覆盖）
Read      — 文件读取
Glob      — 文件模式搜索
Grep      — 内容搜索
Agent     — 子 Agent 调度
WebFetch  — URL 内容获取
WebSearch — 网络搜索
```

**匹配语法：**
```jsonc
"matcher": "Edit"              // 精确匹配单个工具
"matcher": "Edit|Write"        // 管道符匹配多个工具
"matcher": "Bash"              // 匹配所有 Shell 命令
```

---

## 3. 数据流详解

### 3.1 Hook 接收的 stdin（JSON 格式）

每个 Hook 通过标准输入（stdin）接收一个 JSON 对象：

**PreToolUse / PostToolUse 收到的数据：**
```json
{
  "session_id": "abc123-def456",
  "working_directory": "/home/user/my-project",
  "tool_name": "Edit",
  "tool_input": {
    "file_path": "/home/user/my-project/src/utils.ts",
    "old_string": "function oldName(",
    "new_string": "function newName("
  }
}
```

**不同工具的 tool_input 差异：**

```jsonc
// Edit 工具
"tool_input": {
  "file_path": "/path/to/file.ts",
  "old_string": "原内容",
  "new_string": "新内容"
}

// Write 工具
"tool_input": {
  "file_path": "/path/to/file.ts",
  "content": "完整文件内容"
}

// Bash 工具
"tool_input": {
  "command": "npm run test"
}

// Read 工具
"tool_input": {
  "file_path": "/path/to/file.ts"
}
```

### 3.2 退出码语义

```
┌──────────┬──────────────────────────────────────────┐
│ 退出码    │ 含义                                     │
├──────────┼──────────────────────────────────────────┤
│    0     │ 成功放行（PreToolUse）/ 操作完成（Post） │
│    1     │ Hook 自身出错（不影响 Claude 流程）       │
│    2     │ 阻止操作（仅 PreToolUse），stderr → Claude │
└──────────┴──────────────────────────────────────────┘
```

**关键理解：退出码 2 的行为**
```bash
# PreToolUse 中返回退出码 2 时：
# 1. 工具操作被阻止（不会执行）
# 2. stderr 中的内容作为错误消息发送给 Claude
# 3. Claude 会看到这个消息，并调整策略
# 4. Claude 不会重试同样的操作

echo "BLOCKED: 不允许编辑 .env 文件，这是安全策略" >&2
exit 2
```

### 3.3 用 jq 解析 stdin

```bash
#!/bin/bash
# 从 stdin 读取完整 JSON
input=$(cat)

# 提取常用字段
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
command=$(echo "$input" | jq -r '.tool_input.command // empty')
tool_name=$(echo "$input" | jq -r '.tool_name // empty')
session_id=$(echo "$input" | jq -r '.session_id // empty')
cwd=$(echo "$input" | jq -r '.working_directory // empty')
```

> **重要提示：** 不要依赖环境变量 `$CLAUDE_TOOL_INPUT` 等���它们可能为空。
> 始终从 stdin 用 jq 解析数据。

---

## 4. 八大实战场景

### 场景 1：自动格式化（最常用，必配）

**目标：** 每次 Claude 编辑/创建文件后，自动运行格式化工具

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

`.claude/hooks/auto-format.sh`：
```bash
#!/bin/bash
input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')

# 空路径则跳过
[[ -z "$file_path" || ! -f "$file_path" ]] && exit 0

# 按文件类型选择格式化工具
case "$file_path" in
  *.ts|*.tsx|*.js|*.jsx|*.json|*.css|*.md)
    npx prettier --write "$file_path" 2>/dev/null
    ;;
  *.py)
    python3 -m black "$file_path" --quiet 2>/dev/null
    python3 -m isort "$file_path" --quiet 2>/dev/null
    ;;
  *.go)
    gofmt -w "$file_path" 2>/dev/null
    ;;
  *.rs)
    rustfmt "$file_path" 2>/dev/null
    ;;
esac

exit 0
```

**讲解要点：**
- `// empty` 确保空值时返回空字符串而非 "null"
- `2>/dev/null` 抑制格式化工具的输出噪音
- 每种语言用不同的格式化器，一个脚本通吃
- `exit 0` 确保格式化失败不阻断 Claude 工作流

---

### 场景 2：危险命令拦截（安全必配）

**目标：** 阻止破坏性 Shell 命令

```jsonc
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/block-dangerous.sh"
          }
        ]
      }
    ]
  }
}
```

`.claude/hooks/block-dangerous.sh`：
```bash
#!/bin/bash
input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // empty')

# 定义危险命令模式
dangerous_patterns=(
  "rm -rf /"
  "rm -rf ~"
  "rm -rf \."
  "git push --force"
  "git push -f"
  "git reset --hard"
  "git clean -fd"
  "chmod 777"
  ":(){ :|:& };:"
  "> /dev/sda"
  "mkfs\."
  "dd if="
  "curl.*| bash"
  "curl.*| sh"
  "wget.*| bash"
)

for pattern in "${dangerous_patterns[@]}"; do
  if echo "$cmd" | grep -qiF "$pattern"; then
    cat >&2 << EOF
🚫 BLOCKED: 检测到危险命令

命令: $cmd
匹配规则: $pattern

如果确实需要执行此操作，请：
1. 手动在终端中执行
2. 或联系团队负责人获取授权
EOF
    exit 2
  fi
done

exit 0
```

**讲解要点：**
- 多行 stderr 会完整传递给 Claude
- Claude 看到阻止消息后会尝试替代方案
- `grep -iF` 大小写不敏感 + 固定字符串匹配
- 可根据团队需求扩展危险命令列表

---

### 场景 3：敏感文件保护

**目标：** 禁止编辑特定文件（生产配置、密钥、锁文件等）

```jsonc
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/protect-files.sh"
          }
        ]
      }
    ]
  }
}
```

`.claude/hooks/protect-files.sh`：
```bash
#!/bin/bash
input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')

[[ -z "$file_path" ]] && exit 0

# 获取相对路径（方便匹配）
cwd=$(echo "$input" | jq -r '.working_directory // empty')
rel_path="${file_path#$cwd/}"

# 受保护的文件/目录模式
protected_patterns=(
  ".env"
  ".env.*"
  "*.pem"
  "*.key"
  "*credentials*"
  "*secret*"
  "package-lock.json"
  "pnpm-lock.yaml"
  "yarn.lock"
  ".git/*"
  "dist/*"
  "node_modules/*"
)

for pattern in "${protected_patterns[@]}"; do
  # 使用 bash 的 pattern matching
  if [[ "$rel_path" == $pattern ]]; then
    cat >&2 << EOF
🔒 BLOCKED: 受保护文件

文件: $rel_path
规则: $pattern

受保护的原因：
- .env / 密钥文件：包含敏感信息，不应被 AI 修改
- lock 文件：应由包管理器自动生成
- dist / node_modules：构建产物，不应直接编辑
EOF
    exit 2
  fi
done

exit 0
```

**讲解要点：**
- lock 文件被保护 — Claude 经常试图直接修改 lock 文件
- 密钥文件通配 — `*secret*`、`*credentials*` 宽泛匹配
- 相对路径匹配 — 比绝对路径更可移植

---

### 场景 4：编辑后自动 Lint + 反馈

**目标：** 编辑后运行 Lint，将错误反馈给 Claude 自动修复

```jsonc
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/auto-lint.sh"
          }
        ]
      }
    ]
  }
}
```

`.claude/hooks/auto-lint.sh`：
```bash
#!/bin/bash
input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')

[[ -z "$file_path" || ! -f "$file_path" ]] && exit 0

lint_output=""
lint_failed=false

case "$file_path" in
  *.ts|*.tsx|*.js|*.jsx)
    # 先格式化
    npx prettier --write "$file_path" 2>/dev/null

    # 再 Lint（--fix 自动修复可修复的问题）
    lint_output=$(npx eslint "$file_path" --fix --format compact 2>&1)
    if [[ $? -ne 0 ]]; then
      lint_failed=true
    fi
    ;;
  *.py)
    # 格式化
    python3 -m black "$file_path" --quiet 2>/dev/null

    # Lint
    lint_output=$(python3 -m ruff check "$file_path" --fix 2>&1)
    if [[ $? -ne 0 ]]; then
      lint_failed=true
    fi
    ;;
esac

# 如果 Lint 有不可自动修复的错误，输出到 stderr 让 Claude 看到
if [[ "$lint_failed" == "true" && -n "$lint_output" ]]; then
  echo "⚠️ Lint 发现以下问题需要手动修复：" >&2
  echo "$lint_output" >&2
  # 退出码 0：不阻断流程，但 Claude 会看到 stderr 中的信息
fi

exit 0
```

**讲解要点：**
- PostToolUse 的 stderr 同样会被 Claude 看到
- 退出码仍然是 0（不阻断），但 Claude 会注意到 lint 错误
- 先 `--fix` 自动修复，剩余问题让 Claude 处理
- 这创造了一个"自动修复循环"：Claude 编辑 → Lint → Claude 看到错误 → 再编辑

---

### 场景 5：提交前测试门禁

**目标：** Claude 尝试 git commit 时，自动运行测试，测试不过则阻止提交

```jsonc
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/pre-commit-gate.sh"
          }
        ]
      }
    ]
  }
}
```

`.claude/hooks/pre-commit-gate.sh`：
```bash
#!/bin/bash
input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // empty')

# 只拦截 git commit 命令
if ! echo "$cmd" | grep -q "git commit"; then
  exit 0
fi

echo "🧪 检测到 git commit，正在运行测试门禁..." >&2

# 运行测试（根据项目调整命令）
test_output=$(npm test 2>&1)
test_exit=$?

if [[ $test_exit -ne 0 ]]; then
  cat >&2 << EOF
🚫 BLOCKED: 测试未通过，禁止提交

测试输出（最后 30 行）：
$(echo "$test_output" | tail -30)

请先修复测试再提交。
EOF
  exit 2
fi

# 运行 Lint 检查
lint_output=$(npm run lint 2>&1)
lint_exit=$?

if [[ $lint_exit -ne 0 ]]; then
  cat >&2 << EOF
🚫 BLOCKED: Lint 检查未通过，禁止提交

Lint 输出（最后 20 行）：
$(echo "$lint_output" | tail -20)

请先修复 Lint 错误再提交。
EOF
  exit 2
fi

echo "✅ 测试和 Lint 均通过，允许提交" >&2
exit 0
```

**讲解要点：**
- 只拦截 `git commit`，不影响其他命令
- 先跑测试、再跑 Lint，全通过才放行
- 输出最后 N 行避免 stderr 信息过长
- Claude 看到阻止消息后会去修复测试

---

### 场景 6：会话启动注入上下文

**目标：** 每次启动 Claude Code 时自动显示项目状态

```jsonc
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/session-welcome.sh"
          }
        ]
      }
    ]
  }
}
```

`.claude/hooks/session-welcome.sh`：
```bash
#!/bin/bash

# 注入环境变量（持久化到整个会话）
if [[ -n "$CLAUDE_ENV_FILE" ]]; then
  cat >> "$CLAUDE_ENV_FILE" << 'ENVEOF'
export NODE_ENV=development
export LOG_LEVEL=debug
ENVEOF
fi

# 输出到 stderr 供 Claude 参考
cat >&2 << EOF
📋 项目状态摘要：
  分支: $(git branch --show-current 2>/dev/null || echo "非 Git 仓库")
  未提交改动: $(git status --porcelain 2>/dev/null | wc -l | tr -d ' ') 个文件
  最近提交: $(git log --oneline -1 2>/dev/null || echo "无")
  Node 版本: $(node -v 2>/dev/null || echo "未安装")
  TODO 数量: $(grep -r "TODO" src/ 2>/dev/null | wc -l | tr -d ' ') 个
EOF

exit 0
```

**讲解要点：**
- `$CLAUDE_ENV_FILE` 是 SessionStart 专有的环境变量持久化机制
- 写入的变量在整个会话期间可用
- stderr 输出让 Claude 了解当前项目状态
- 帮助 Claude "热启动"，减少探索时间

---

### 场景 7：任务完成通知（Slack / Discord / 桌面）

**目标：** Claude 完成任务后自动发送通知

```jsonc
{
  "hooks": {
    "Notification": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/notify.sh"
          }
        ]
      }
    ]
  }
}
```

`.claude/hooks/notify.sh`：
```bash
#!/bin/bash
input=$(cat)
message=$(echo "$input" | jq -r '.message // "Claude Code 需要你的注意"')

# ===== 选择通知渠道（按需启用） =====

# 方式 1：macOS 桌面通知
if command -v osascript &>/dev/null; then
  osascript -e "display notification \"$message\" with title \"Claude Code\""
fi

# 方式 2：Linux 桌面通知
if command -v notify-send &>/dev/null; then
  notify-send "Claude Code" "$message"
fi

# 方式 3：Slack Webhook
if [[ -n "$SLACK_WEBHOOK_URL" ]]; then
  curl -s -X POST "$SLACK_WEBHOOK_URL" \
    -H "Content-Type: application/json" \
    -d "{\"text\": \"🤖 Claude Code: $message\"}" \
    >/dev/null 2>&1
fi

# 方式 4：Discord Webhook
if [[ -n "$DISCORD_WEBHOOK_URL" ]]; then
  curl -s -X POST "$DISCORD_WEBHOOK_URL" \
    -H "Content-Type: application/json" \
    -d "{\"content\": \"🤖 Claude Code: $message\"}" \
    >/dev/null 2>&1
fi

# 方式 5：声音提醒
if command -v afplay &>/dev/null; then
  afplay /System/Library/Sounds/Glass.aiff &
elif command -v paplay &>/dev/null; then
  paplay /usr/share/sounds/freedesktop/stereo/complete.oga &
fi

exit 0
```

**讲解要点：**
- `Notification` 事件在 Claude 等待用户输入时触发
- 适合长时间任务 — 你可以离开去喝咖啡，完成后收到通知
- Webhook URL 通过环境变量传入，不硬编码在脚本中
- 声音提醒在本地开发时非常实用

---

### 场景 8：审计日志（合规场景）

**目标：** 记录 Claude 的所有操作，用于安全审计

```jsonc
{
  "hooks": {
    "PreToolUse": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/audit-log.sh"
          }
        ]
      }
    ]
  }
}
```

`.claude/hooks/audit-log.sh`：
```bash
#!/bin/bash
input=$(cat)

tool=$(echo "$input" | jq -r '.tool_name // "unknown"')
session=$(echo "$input" | jq -r '.session_id // "unknown"')
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
command=$(echo "$input" | jq -r '.tool_input.command // empty')

# 构建日志条目
timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
log_dir=".claude/logs"
mkdir -p "$log_dir"

# JSON Lines 格式日志，方便后续用 jq 分析
jq -n \
  --arg ts "$timestamp" \
  --arg session "$session" \
  --arg tool "$tool" \
  --arg file "$file_path" \
  --arg cmd "$command" \
  '{timestamp: $ts, session: $session, tool: $tool, file: $file, command: $cmd}' \
  >> "$log_dir/audit.jsonl"

# 不阻止任何操作
exit 0
```

**事后分析：**
```bash
# 查看今天 Claude 编辑了哪些文件
cat .claude/logs/audit.jsonl | jq -r 'select(.tool == "Edit") | .file'

# 查看 Claude 执行了哪些命令
cat .claude/logs/audit.jsonl | jq -r 'select(.tool == "Bash") | .command'

# 统计各工具使用次数
cat .claude/logs/audit.jsonl | jq -r '.tool' | sort | uniq -c | sort -rn
```

---

## 5. 外部脚本模式：告别一行流

### 为什么不要在 JSON 中写 bash

```jsonc
// ❌ 可读性极差，难以维护和调试
{
  "command": "bash -c 'CMD=$(jq -r \".tool_input.command\" <<< \"$(cat)\"); if echo \"$CMD\" | grep -qiF \"rm -rf\"; then echo \"Blocked\" >&2; exit 2; fi; exit 0'"
}

// ✅ 外部脚本，清晰可维护
{
  "command": "bash .claude/hooks/block-dangerous.sh"
}
```

### 推荐的项目结构

```
.claude/
├── settings.json              ← Hook 注册（简洁的 JSON）
├── settings.local.json        ← 个人覆盖（git ignored）
├── hooks/                     ← Hook 脚��目录
│   ├── auto-format.sh         ← 场景 1：自动格式化
│   ├── block-dangerous.sh     ← 场景 2：危险命令拦截
│   ├── protect-files.sh       ← 场景 3：敏感文件保护
│   ├── auto-lint.sh           ← 场景 4：自动 Lint
│   ├── pre-commit-gate.sh     ← 场景 5：提交前测试门禁
│   ├── session-welcome.sh     ← 场景 6：会话启动
│   ├── notify.sh              ← 场景 7：任务通知
│   └── audit-log.sh           ← 场景 8：审计日志
├── logs/                      ← 日志输出目录（git ignored）
│   └── audit.jsonl
└── commands/                  ← 自定义 Slash Commands
    ├── review.md
    └── commit.md
```

**对应的 `.gitignore`：**
```
.claude/settings.local.json
.claude/logs/
```

### 统一的脚本模板

```bash
#!/bin/bash
# .claude/hooks/_template.sh
# 用途：<描述这个 Hook 做什么>
# 事件：<PreToolUse|PostToolUse|SessionStart|...>
# 匹配：<Edit|Write|Bash|...>

set -euo pipefail

# === 读取输入 ===
input=$(cat)
tool_name=$(echo "$input" | jq -r '.tool_name // empty')
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
command=$(echo "$input" | jq -r '.tool_input.command // empty')
cwd=$(echo "$input" | jq -r '.working_directory // empty')

# === 主逻辑 ===

# TODO: 在这里写你的逻辑

# === 退出 ===
# exit 0  → 放行 / 成功
# exit 2  → 阻止（仅 PreToolUse），stderr 消息传给 Claude
exit 0
```

---

## 6. 三种 Handler 类型

### 对比总览

| 类型 | 执行者 | 速度 | 能力 | 适用场景 |
|------|--------|------|------|----------|
| **command** | Shell | 最快 | 执行命令、读写文件 | 格式化、拦截、日志 |
| **prompt** | Haiku 模型 | 中等 | LLM 推理判断 | 复杂条件判断 |
| **agent** | 子 Agent | 最慢 | Read/Grep/Glob | 需要理解代码才能决策 |

### Type: command（最常用）

```jsonc
{
  "type": "command",
  "command": "bash .claude/hooks/format.sh"
}
```
- 执行 Shell 命令
- 通过 stdin 接收 JSON，通过退出码和 stderr 返回结果
- 适合确定性操作

### Type: prompt（需要判断力时）

```jsonc
{
  "type": "prompt",
  "prompt": "检查这个编辑是否引入了安全漏洞。如果安全则回复 ALLOW，如果有风险则回复 DENY 并说明原因。"
}
```
- 使用轻量模型（Haiku）做快速判断
- 适合无法用简单规则表达的复杂条件
- 比 command 慢，比 agent 快

### Type: agent（需要代码理解时）

```jsonc
{
  "type": "agent",
  "prompt": "检查这次编辑是否与现有测试文件中的断言产生冲突。如果有冲突，返回 DENY 并列出冲突的测试。"
}
```
- 生成一个具有 Read/Grep/Glob 能力的子 Agent
- 可以浏览代码库做深度验证
- 最慢但最强，适合复杂代码审查场景

### 现场演示：同一个需求的三种实现

**需求：** 阻止编辑包含 TODO(urgent) 的文件

```jsonc
// 方式 1: command — 简单 grep 匹配
{
  "type": "command",
  "command": "bash -c 'FILE=$(jq -r \".tool_input.file_path\" <<< \"$(cat)\"); grep -q \"TODO(urgent)\" \"$FILE\" 2>/dev/null && { echo \"该文件有 urgent TODO，请先处理\" >&2; exit 2; } || exit 0'"
}

// 方式 2: prompt — 让模型判断
{
  "type": "prompt",
  "prompt": "这个文件是否包含紧急待办事项（如 TODO(urgent)、FIXME(critical)）？如果有，回复 DENY 并列出这些待办事项。"
}

// 方式 3: agent — 让子 Agent 深度分析
{
  "type": "agent",
  "prompt": "搜索被编辑文件及其关联文件，检查是否存在未解决的紧急待办事项。如有，列出所有待办事项并建议先处理它们。"
}
```

---

## 7. 反面案例与调试排错

### 反面案例 1：Hook 太慢

```bash
# ❌ 每次编辑后跑完整测试套件（可能需要几分钟）
{
  "matcher": "Edit|Write",
  "hooks": [{ "type": "command", "command": "npm test" }]
}

# ✅ 只在 git commit 时跑测试，编辑时只做格式化和 lint
# PostToolUse (Edit|Write) → prettier + eslint（秒级）
# PreToolUse (Bash, git commit) → npm test（分钟级，但频次低）
```

**原则：** PostToolUse 的 Hook 要快（< 5秒），重操作放到 commit 门禁。

### 反面案例 2：吞掉所有错误

```bash
# ❌ 所有错误都被忽略，Hook 等于没有
command || true
jq ... 2>/dev/null || true

# ✅ 区分"可忽略"和"需要处理"的错误
# 格式化失败 → 可忽略（不阻断流程）
npx prettier --write "$file" 2>/dev/null || true

# 测试失败 → 必须处理（阻止提交）
if ! npm test 2>&1; then
  echo "测试失败，禁止提交" >&2
  exit 2
fi
```

### 反面案例 3：JSON 中写复杂逻辑

```jsonc
// ❌ 不可读、不可调试、不可维护
{
  "command": "bash -c 'INPUT=$(cat); FILE=$(echo $INPUT | jq -r .tool_input.file_path); if [[ -n \"$FILE\" ]]; then if echo \"$FILE\" | grep -q \\.ts$; then npx prettier --write \"$FILE\"; npx eslint \"$FILE\" --fix; fi; if echo \"$FILE\" | grep -q \\.py$; then black \"$FILE\"; fi; fi'"
}

// ✅ 一行引用，逻辑在外部脚本
{
  "command": "bash .claude/hooks/auto-format.sh"
}
```

### 反面案例 4：没有空值保护

```bash
# ❌ file_path 可能为空或 "null"，导致误操作
file_path=$(echo "$input" | jq -r '.tool_input.file_path')
npx prettier --write "$file_path"
# 如果 file_path 是空的，prettier 会扫描整个目录！

# ✅ 空值保护
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
[[ -z "$file_path" || ! -f "$file_path" ]] && exit 0
npx prettier --write "$file_path"
```

### 反面案例 5：忘记 chmod +x

```bash
# ❌ 脚本没有执行权限，Hook 静默失败
# 创建脚本后忘记 chmod

# ✅ 创建脚本后立即赋权
chmod +x .claude/hooks/*.sh

# 或者用 bash 显式调用（不需要 +x）
{
  "command": "bash .claude/hooks/my-hook.sh"
}
```

### 调试技巧

**技巧 1：手动测试 Hook**
```bash
# 构造测试输入
echo '{
  "session_id": "test",
  "working_directory": "/home/user/project",
  "tool_name": "Edit",
  "tool_input": {
    "file_path": "/home/user/project/src/index.ts"
  }
}' | bash .claude/hooks/auto-format.sh

echo "退出码: $?"
```

**技巧 2：给 Hook 加调试日志**
```bash
# 在脚本开头加
echo "[DEBUG $(date)] Hook triggered: tool=$tool_name file=$file_path" >> /tmp/claude-hooks-debug.log

# 在另一个终端窗口实时查看
tail -f /tmp/claude-hooks-debug.log
```

**技巧 3：在 Claude Code 中检查 Hook 状态**
```
/hooks          ← 列出所有已注册的 Hooks
```

**技巧 4：逐步启用**
```jsonc
// 先用日志模式验证触发条件
{
  "command": "bash -c 'cat | jq . >> /tmp/hook-input.json; exit 0'"
}

// 确认触发正常后，再替换为实际逻辑
{
  "command": "bash .claude/hooks/real-logic.sh"
}
```

---

## 8. 团队落地

### 配置层级与优先级

```
优先级从低到高：

1. ~/.claude/settings.json        ← 全局（个人默认配置）
2. .claude/settings.json          ← 项目（团队共享，提交到 Git）
3. .claude/settings.local.json    ← 本地覆盖（git ignored，个人调整）
```

**同一事件的 Hook 会合并执行，不是覆盖。** 即：全局 Hook + 项目 Hook 都会��发。

### 团队共享配置模板

**`.claude/settings.json`（提交到 Git）：**
```jsonc
{
  "permissions": {
    "allow": [
      "Read",
      "Glob",
      "Grep",
      "Bash(npm run *)",
      "Bash(npx *)",
      "Bash(git status)",
      "Bash(git diff *)",
      "Bash(git log *)"
    ],
    "deny": [
      "Bash(rm -rf *)",
      "Bash(git push --force *)",
      "Bash(git reset --hard *)"
    ]
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/block-dangerous.sh"
          }
        ]
      },
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/protect-files.sh"
          }
        ]
      }
    ],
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
    ],
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/session-welcome.sh"
          }
        ]
      }
    ]
  }
}
```

**`.claude/settings.local.json`（个人，不提交）：**
```jsonc
{
  "hooks": {
    "Notification": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/notify.sh"
          }
        ]
      }
    ]
  }
}
```

### 新人 Onboarding 检查清单

```
□ Clone 项目后，.claude/ 目录自动包含 Hook 配置
□ 运行 chmod +x .claude/hooks/*.sh 赋予执行权限
□ 首次启动 Claude Code，SessionStart Hook 显示项目状态
□ 编辑代码后，自动格式化生效
□ 尝试 rm -rf 被拦截
□ （可选）配置 .claude/settings.local.json 添加个人通知
```

---

## 9. 课堂练习

### 练习 3.3：自动格式化 Hook（20min，入门级）

**目标：** 配置 PostToolUse Hook，编辑后自动运行 Prettier

```
步骤：
1. 创建一个简单的 Node.js 项目（或用现有项目）
2. 安装 Prettier：npm install -D prettier
3. 创建 .claude/settings.json，配置 PostToolUse Hook
4. 创建 .claude/hooks/auto-format.sh
5. 让 Claude 编辑一个 .ts 文件（故意写出格式混乱的代码）
6. 观察：编辑完成后是否自动格式化

验证方法：
- 让 Claude 写一个格式混乱的函数
- 查看文件是否被自动格式化
- 对比有 Hook 和无 Hook 的差异
```

### 练习 3.4：危险命令拦截（20min，入门级）

**目标：** 配置 PreToolUse Hook，阻止危险 Shell 命令

```
步骤：
1. 创建 .claude/hooks/block-dangerous.sh
2. 在 settings.json 中注册 PreToolUse Hook
3. 测试拦截效果：
   → 让 Claude 执行 "rm -rf /" — 应该被拦截
   → 让 Claude 执行 "git push --force" — 应该被拦截
   → 让 Claude 执行 "npm test" — 应该正常放行
4. 观察 Claude 收到拦截消息后的行为

验证方法：
- Claude 是否收到了 stderr 中的错误消息？
- Claude 是否尝试了替代方案？
```

### 练习 3.5：提交门禁（25min，进阶级）

**目标：** git commit 前自动跑测试，不通过则阻止提交

```
步骤：
1. 创建一个有测试的项目（或用现有项目）
2. 创建 .claude/hooks/pre-commit-gate.sh
3. 故意破坏一个测试（让测试失败）
4. 让 Claude 尝试 git commit
5. 观察：commit 是否被阻止？Claude 是否去修复测试？

进阶挑战：
- 修改 Hook，同时检查 lint
- 修改 Hook，只在 main/master 分支上强制测试门禁
```

### 练习 3.6：组合实战（30min，综合级）

**目标：** 为你的项目配置完整的 Hook 体系

```
任务清单：
□ PreToolUse (Bash) — 危险命令拦截
□ PreToolUse (Edit|Write) — 敏感文件保护
□ PostToolUse (Edit|Write) — 自动格式化
□ PreToolUse (Bash, git commit) — 提交前测试门禁
□ SessionStart — 显示项目状态

验收标准：
1. 所有 Hook 脚本放在 .claude/hooks/ 目录
2. settings.json 简洁清晰，只有注册信息
3. 手动测试每个 Hook 均工作正常
4. .gitignore 排除了 settings.local.json 和 logs/
5. 团队成员 clone 后无需额外配置即可使用
```

---

## 附录：Hook 速查卡

```
┌──────────────────────────────────────────────────────┐
│                Hook 速查卡                            │
├──────────────────────────────────────────────────────┤
│                                                       │
│  配置文件     .claude/settings.json                   │
│  脚本目录     .claude/hooks/                          │
│  检查 Hook    /hooks                                  │
│                                                       │
│  ─── 事件 ───                                         │
│  PreToolUse    工具执行前（拦截/放行）                  │
│  PostToolUse   工具执行后（格式化/日志）                │
│  SessionStart  会话启动时（环境/状态）                  │
│  Notification  需要注意时（通知）                       │
│  Stop          回合完成时（回调）                       │
│                                                       │
│  ─── 匹配器 ───                                       │
│  Bash          Shell 命令                              │
│  Edit|Write    文件编辑/写入                           │
│  Read          文件读取                                │
│  Glob|Grep     文件/内容搜索                           │
│                                                       │
│  ─── 退出码 ───                                       │
│  0   放行/成功                                        │
│  1   Hook 出错（不影响 Claude）                        │
│  2   阻止操作（stderr → Claude）                      │
│                                                       │
│  ─── stdin 解析 ───                                   │
│  input=$(cat)                                         │
│  jq -r '.tool_input.file_path // empty'              │
│  jq -r '.tool_input.command // empty'                │
│  jq -r '.tool_name // empty'                         │
│                                                       │
│  ─── 黄金法则 ───                                     │
│  必须每次发生 → Hook                                   │
│  需要判断力   → CLAUDE.md                              │
│  Post Hook 要快（< 5s）                                │
│  复杂逻辑放外部脚本                                    │
│  始终做空值保护                                        │
│                                                       │
└──────────────────────────────────────────────────────┘
```

---

## 附录：推荐资源

| 资源 | 链接 |
|------|------|
| Hooks 官方文档 | [code.claude.com/docs/en/hooks-guide](https://code.claude.com/docs/en/hooks-guide) |
| Hooks 参考手册 | [code.claude.com/docs/en/hooks](https://code.claude.com/docs/en/hooks) |
| Hook 大师级示例 | [disler/claude-code-hooks-mastery](https://github.com/disler/claude-code-hooks-mastery) |
| 社区 Hook 集合 | [decider/claude-hooks](https://github.com/decider/claude-hooks) |
| 安全与通知 Hook | [karanb192/claude-code-hooks](https://github.com/karanb192/claude-code-hooks) |
| DataCamp 教程 | [Claude Code Hooks Tutorial](https://www.datacamp.com/tutorial/claude-code-hooks) |
