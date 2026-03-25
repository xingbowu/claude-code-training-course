#!/bin/bash
# block-dangerous.sh — 拦截危险 Shell 命令
# Hook 事件：PreToolUse (Bash)
# 退出码：0=放行 | 2=阻止（stderr 消息传给 Claude）

input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // empty')

[[ -z "$cmd" ]] && exit 0

# 危险命令模式列表
dangerous_patterns=(
  "rm -rf /"
  "rm -rf ~"
  "rm -rf ."
  "git push --force"
  "git push -f "
  "git reset --hard"
  "git clean -fd"
  "chmod 777"
  ":(){ :|:& };:"
  "> /dev/sda"
  "mkfs."
  "dd if="
  "curl.*| bash"
  "curl.*| sh"
  "wget.*| bash"
  "wget.*| sh"
)

for pattern in "${dangerous_patterns[@]}"; do
  if echo "$cmd" | grep -qiF "$pattern"; then
    cat >&2 << EOF
BLOCKED: Dangerous command detected

Command: $cmd
Pattern: $pattern

If you really need to run this, please execute it manually in the terminal.
EOF
    exit 2
  fi
done

exit 0
