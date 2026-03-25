请帮我提交当前改动：

1. 运行 `git status` 和 `git diff --staged` 查看改动
2. 如果暂存区为空，提示我先 `git add`
3. 根据改动内容生成 Conventional Commits 格式的提交信息：
   - 格式：`<type>(<scope>): <description>`
   - type: feat|fix|refactor|test|docs|chore|perf
   - scope: 改动涉及的模块
   - description: 用中文简要描述
4. 如果改动涉及多个不相关的模块，建议拆分为多次提交
5. 展示 commit message 等我确认后再执行 `git commit`
