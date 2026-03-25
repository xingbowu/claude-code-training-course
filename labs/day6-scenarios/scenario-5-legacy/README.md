# 场景 5：遗留代码现代化

## 背景
接手了一个 3 年前的 Express + JavaScript 项目：
- 纯 JavaScript，没有 TypeScript
- 回调嵌套（Callback Hell）
- 手动 SQL 拼接（有注入风险！）
- 没有测试

## 目标
用 Claude Code 分阶段现代化：
1. 加 Characterization Tests（不改代码的前提下锁定当前行为）
2. 修复 SQL 注入漏洞
3. 回调 → async/await

## 提示脚本
见 `prompts.md`
