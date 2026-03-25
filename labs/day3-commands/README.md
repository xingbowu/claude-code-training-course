# Day 3 实操：自定义命令

将此目录下的 `.md` 文件复制到你项目的 `.claude/commands/` 即可使用。

```bash
# 安装方式
mkdir -p your-project/.claude/commands
cp *.md your-project/.claude/commands/

# 使用方式
# 在 Claude Code 中输入：
# /project:review
# /project:test-this src/services/user.ts
# /project:explain src/routes/products.js
# /project:commit
```
