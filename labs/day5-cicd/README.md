# Day 5 实操：CI/CD 集成

## 安装方式

```bash
# 复制到你的项目
cp -r .github your-project/

# 在 GitHub 仓库设置中添加 Secret：
# Settings → Secrets → Actions → New repository secret
# Name: ANTHROPIC_API_KEY
# Value: sk-ant-xxxx
```

## 工作流列表

| 文件 | 触发条件 | 用途 |
|------|----------|------|
| `claude-pr-review.yml` | PR 创建/更新 | 自动代码审查 |
| `claude-issue-triage.yml` | Issue 创建 | 自动分类和分析 |
| `claude-auto-docs.yml` | push 到 main | 自动更新 API 文档 |
