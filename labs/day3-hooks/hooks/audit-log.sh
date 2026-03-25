#!/bin/bash
# audit-log.sh — 记录 Claude 的所有操作（审计日志）
# Hook 事件：PreToolUse（不限 matcher，记录所有操作）

input=$(cat)

tool=$(echo "$input" | jq -r '.tool_name // "unknown"')
session=$(echo "$input" | jq -r '.session_id // "unknown"')
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
command=$(echo "$input" | jq -r '.tool_input.command // empty')

timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
log_dir=".claude/logs"
mkdir -p "$log_dir"

# JSON Lines 格式，方便用 jq 分析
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
