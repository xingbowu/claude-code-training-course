# Day 4 实操：团队配置完整模板

## 使用方式

```bash
# 把整个 .claude 目录复制到你的项目根目录
cp -r project-template/.claude your-project/
cp project-template/CLAUDE.md your-project/

# 确保 Hook 脚本有执行权限
chmod +x your-project/.claude/hooks/*.sh

# 在 .gitignore 中排除个人配置
echo ".claude/settings.local.json" >> your-project/.gitignore
echo ".claude/logs/" >> your-project/.gitignore
```
