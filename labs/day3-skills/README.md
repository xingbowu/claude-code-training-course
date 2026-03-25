# Day 3 实操：Skills 技能系统

8 个可直接使用的 SKILL.md 文件。

## 安装方式

```bash
# 安装单个技能到项目
cp -r dep-analyzer your-project/.claude/skills/

# 安装所有技能到项目
cp -r */ your-project/.claude/skills/

# 安装到全局（所有项目可用）
cp -r dep-analyzer ~/.claude/skills/
```

## 技能清单

| 技能 | 触发方式 | 权限 | 用途 |
|------|----------|------|------|
| dep-analyzer | 自动 | 只读 | 依赖健康度分析 |
| code-review | 自动 | 只读 | 代码审查 |
| security-scan | 自动 | 只读+npm audit | 安全扫描 |
| test-generator | 自动 | 读写+测试 | 测试生成 |
| perf-analyzer | 自动 | 只读 | 性能分析 |
| smart-commit | 手动 | 读+git | 智能提交 |
| db-migrate | 手动 | 读写+数据库 | 数据库迁移 |
| onboard-guide | 自动 | 只读+运行 | 新人引导 |
