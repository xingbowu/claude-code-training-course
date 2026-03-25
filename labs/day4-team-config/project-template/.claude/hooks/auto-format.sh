#!/bin/bash
# auto-format.sh — 编辑后自动格式化
# Hook 事件：PostToolUse (Edit|Write)
# 退出码：0（始终放行，格式化失败不阻断流程）

input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')

# 空路径或文件不存在则跳过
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
