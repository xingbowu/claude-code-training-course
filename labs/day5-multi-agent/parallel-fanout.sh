#!/bin/bash
# parallel-fanout.sh — 并行扇出：前后端同时开发
# 练习 5.4 对应脚本
set -e

PROJECT_DIR="${1:-.}"
echo "=== Parallel Fan-out ==="
echo "Project: $PROJECT_DIR"
echo ""

# --- 创建 Worktree ---
echo "Creating worktrees..."
WORK_BACKEND="/tmp/claude-work-backend-$$"
WORK_FRONTEND="/tmp/claude-work-frontend-$$"

git -C "$PROJECT_DIR" worktree add "$WORK_BACKEND" -b "feature/backend-$$" 2>/dev/null || {
  echo "Failed to create backend worktree. Is this a git repo?"
  exit 1
}
git -C "$PROJECT_DIR" worktree add "$WORK_FRONTEND" -b "feature/frontend-$$" 2>/dev/null

echo "Backend worktree: $WORK_BACKEND"
echo "Frontend worktree: $WORK_FRONTEND"
echo ""

# --- 并行启动 ---
echo "=== Starting parallel agents ==="

# Agent 1: Backend
(
  echo "[Backend] Starting..."
  claude -p "Implement a REST API endpoint:
  POST /api/comments
  - Request body: { productId: string, userId: string, content: string, rating: 1-5 }
  - Validate with Zod
  - Return: { code: 0, data: { id, productId, userId, content, rating, createdAt } }
  Follow existing route patterns." \
    --cwd "$WORK_BACKEND" \
    --dangerously-skip-permissions \
    --output-format json > /tmp/result-backend-$$.json 2>/dev/null
  echo "[Backend] Done."
) &
PID_BE=$!

# Agent 2: Frontend
(
  echo "[Frontend] Starting..."
  claude -p "Create a CommentForm component:
  - Input fields: content (textarea), rating (1-5 star selector)
  - Submit button that POSTs to /api/comments
  - Show success/error feedback
  - Use existing component patterns if available." \
    --cwd "$WORK_FRONTEND" \
    --dangerously-skip-permissions \
    --output-format json > /tmp/result-frontend-$$.json 2>/dev/null
  echo "[Frontend] Done."
) &
PID_FE=$!

# --- 等待完成 ---
echo "Waiting for both agents..."
wait $PID_BE $PID_FE
echo ""

# --- 结果摘要 ---
echo "=== Results ==="
echo "Backend output:"
cat /tmp/result-backend-$$.json 2>/dev/null | jq -r '.content' 2>/dev/null | head -10
echo ""
echo "Frontend output:"
cat /tmp/result-frontend-$$.json 2>/dev/null | jq -r '.content' 2>/dev/null | head -10
echo ""

# --- 清理 ---
echo "=== Cleanup ==="
git -C "$PROJECT_DIR" worktree remove "$WORK_BACKEND" 2>/dev/null || true
git -C "$PROJECT_DIR" worktree remove "$WORK_FRONTEND" 2>/dev/null || true
git -C "$PROJECT_DIR" branch -D "feature/backend-$$" 2>/dev/null || true
git -C "$PROJECT_DIR" branch -D "feature/frontend-$$" 2>/dev/null || true
rm -f /tmp/result-backend-$$.json /tmp/result-frontend-$$.json

echo "Parallel fan-out complete!"
