#!/bin/bash
# session-welcome.sh — 会话启动时显示项目状态
# Hook 事件：SessionStart

# 注入环境变量（可选）
if [[ -n "$CLAUDE_ENV_FILE" ]]; then
  cat >> "$CLAUDE_ENV_FILE" << 'ENVEOF'
export NODE_ENV=development
export LOG_LEVEL=debug
ENVEOF
fi

# 输出项目状态到 stderr（Claude 可以看到）
cat >&2 << EOF
Project Status:
  Branch: $(git branch --show-current 2>/dev/null || echo "not a git repo")
  Uncommitted: $(git status --porcelain 2>/dev/null | wc -l | tr -d ' ') files
  Last commit: $(git log --oneline -1 2>/dev/null || echo "none")
  Node: $(node -v 2>/dev/null || echo "not installed")
  TODOs: $(grep -r "TODO" src/ 2>/dev/null | wc -l | tr -d ' ')
EOF

exit 0
