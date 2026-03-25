#!/bin/bash
# sequential-pipeline.sh — 顺序管道：分析 → 实现 → 测试
# 练习 5.3 对应脚本
set -e

PROJECT_DIR="${1:-.}"
echo "=== Sequential Pipeline ==="
echo "Project: $PROJECT_DIR"
echo ""

# --- 阶段 1：分析 ---
echo "=== Phase 1: Analysis ==="
analysis=$(claude -p "Analyze the project structure in $PROJECT_DIR:
1. List all API endpoints
2. List all data models
3. Identify areas lacking test coverage
Output as a structured list." \
  --output-format json \
  --cwd "$PROJECT_DIR" \
  --dangerously-skip-permissions 2>/dev/null)

echo "Analysis complete."
echo "$analysis" | jq -r '.content' 2>/dev/null | head -30
echo ""

# --- 阶段 2：实现 ---
echo "=== Phase 2: Implementation ==="
requirements=$(echo "$analysis" | jq -r '.content' 2>/dev/null)

claude -p "Based on this analysis:
$requirements

Add a GET /api/health endpoint that returns:
{ status: 'ok', timestamp: new Date().toISOString(), uptime: process.uptime() }

Follow the existing code patterns." \
  --cwd "$PROJECT_DIR" \
  --dangerously-skip-permissions 2>/dev/null

echo "Implementation complete."
echo ""

# --- 阶段 3：测试 ---
echo "=== Phase 3: Testing ==="
claude -p "Write tests for the new /api/health endpoint:
1. Test that it returns 200
2. Test that response has status, timestamp, uptime fields
3. Run the tests and ensure they pass" \
  --cwd "$PROJECT_DIR" \
  --dangerously-skip-permissions 2>/dev/null

echo ""
echo "=== Pipeline Complete ==="
