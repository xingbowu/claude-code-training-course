# Day 2 实操：CLAUDE.md 与提示工程

## 练习 2.1：为项目编写 CLAUDE.md

使用 `sample-project/` 目录作为练习项目。
该项目故意**没有 CLAUDE.md**，请为它编写一份。

## 练习 2.2：A/B 对比测试

1. 进入 `sample-project/`，启动 Claude Code
2. 提示："添加一个 GET /api/users 接口，返回用户列表，支持分页"
3. 记录 Claude 的输出（技术选型、代码风格）
4. 把 `claude-md-templates/` 下的模板复制为 `sample-project/CLAUDE.md`
5. `/clear` 清空会话，再次给出相同提示
6. 对比两次输出

## 练习 2.3：诊断与修复

`bad-claude-md.md` 是一个有问题的 CLAUDE.md 范例。
找出所有问题并修复为 `fixed-claude-md.md`。
