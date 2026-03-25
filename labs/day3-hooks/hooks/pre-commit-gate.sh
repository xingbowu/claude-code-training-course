#!/bin/bash
# pre-commit-gate.sh — 提交前自动跑测试，不过则阻止
# Hook 事件：PreToolUse (Bash)
# 只拦截 git commit 命令

input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // empty')

# 只拦截 git commit 命令
if ! echo "$cmd" | grep -q "git commit"; then
  exit 0
fi

echo "Running pre-commit checks..." >&2

# 1. 运行测试
test_output=$(npm test 2>&1)
test_exit=$?

if [[ $test_exit -ne 0 ]]; then
  cat >&2 << EOF
BLOCKED: Tests failed — commit not allowed

Test output (last 20 lines):
$(echo "$test_output" | tail -20)

Please fix the failing tests before committing.
EOF
  exit 2
fi

# 2. 运行 lint（如果有）
if npm run lint --if-present >/dev/null 2>&1; then
  lint_output=$(npm run lint 2>&1)
  lint_exit=$?

  if [[ $lint_exit -ne 0 ]]; then
    cat >&2 << EOF
BLOCKED: Lint check failed — commit not allowed

Lint output (last 15 lines):
$(echo "$lint_output" | tail -15)

Please fix lint errors before committing.
EOF
    exit 2
  fi
fi

echo "All checks passed. Commit allowed." >&2
exit 0
