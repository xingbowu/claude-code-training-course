# Day 5 实操：多 Agent 编排

## 脚本列表

| 脚本 | 模式 | 用途 |
|------|------|------|
| `sequential-pipeline.sh` | 顺序管道 | 分析→实现→测试 |
| `parallel-fanout.sh` | 并行扇出 | 前后端并行开发 |
| `role-specialist.sh` | 角色专精 | 设计→实现→审查循环 |

## 使用方式

```bash
# 所有脚本需要 --dangerously-skip-permissions
# 建议在测试项目中使用，不要在生产项目中无监督运行

chmod +x *.sh
./sequential-pipeline.sh
```
