#!/bin/bash
# role-specialist.sh — 角色专精：设计 → 实现 → 审查循环
set -e

PROJECT_DIR="${1:-.}"
MAX_ITERATIONS=3
echo "=== Role Specialist Pipeline ==="
echo "Project: $PROJECT_DIR"
echo "Max iterations: $MAX_ITERATIONS"
echo ""

# --- Phase 1: Architect ---
echo "=== Architect Agent ==="
design=$(claude -p "You are a senior architect. Design a solution for:
'Add a product review system with ratings'

Output:
1. Data model design (fields and types)
2. API endpoints (method, path, request, response)
3. Files to create/modify
4. Implementation order" \
  --output-format json \
  --cwd "$PROJECT_DIR" \
  --dangerously-skip-permissions 2>/dev/null)

echo "Architecture design complete."
plan=$(echo "$design" | jq -r '.content' 2>/dev/null)
echo "$plan" | head -20
echo ""

# --- Phase 2-3: Build → Review Loop ---
iteration=0
while [[ $iteration -lt $MAX_ITERATIONS ]]; do
  iteration=$((iteration + 1))
  echo "=== Iteration $iteration/$MAX_ITERATIONS ==="

  # Builder Agent
  echo "--- Builder Agent ---"
  claude -p "You are a full-stack developer. Implement this design:
$plan

Run tests after each file change." \
    --cwd "$PROJECT_DIR" \
    --dangerously-skip-permissions 2>/dev/null

  # Reviewer Agent
  echo "--- Reviewer Agent ---"
  review=$(claude -p "You are a code review expert. Review all git diff changes:
1. Does the code match the architecture design?
2. Are there bugs or security issues?
3. Are tests sufficient?

If everything is good, respond with APPROVED.
If changes are needed, respond with CHANGES_NEEDED and list specific issues." \
    --output-format text \
    --cwd "$PROJECT_DIR" \
    --dangerously-skip-permissions 2>/dev/null)

  echo "Review result:"
  echo "$review" | head -10
  echo ""

  if echo "$review" | grep -qi "APPROVED"; then
    echo "Code review APPROVED on iteration $iteration!"
    break
  else
    echo "Changes requested, starting next iteration..."
    plan="Fix these review issues: $review"
  fi
done

if [[ $iteration -ge $MAX_ITERATIONS ]]; then
  echo "WARNING: Max iterations reached. Manual review needed."
fi

echo ""
echo "=== Role Specialist Pipeline Complete ==="
