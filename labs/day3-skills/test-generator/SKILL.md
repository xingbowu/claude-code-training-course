---
name: test-generator
description: |
  为指定文件或模块生成全面的测试用例。覆盖正常路径、边界条件、错误处理。
  当用户说"写测试"、"生成测试"、"test this"时自动触发。
allowed-tools:
  - Read
  - Grep
  - Glob
  - Write
  - Bash(npm test *)
  - Bash(npx vitest *)
  - Bash(pytest *)
---

# 测试生成技能

## 流程

### 1. 分析目标
- 读取目标文件，理解所有公开函数/方法
- 搜索现有测试目录，理解测试风格和框架
- 确定测试框架（vitest / jest / pytest / go test）

### 2. ���计测试矩阵
对每个公开函数，设计三类测试：

| 类别 | 覆盖内容 | 示例 |
|------|----------|------|
| Happy Path | 标准输入→期望输出 | 合法参数→正确返回 |
| Edge Cases | 边界值、空值、极值 | null, 空数组, MAX_INT |
| Error Cases | 无效输入、依赖异常 | 错误参数, 网络超时 |

### 3. 编写测试
规则：
- 遵循现有测试的 describe/it 风格
- 测试名称清晰描述意图（"should return 404 when user not found"）
- Mock 只 mock 外部依赖（HTTP、数据库），不 mock 内部模块
- 每个测试独立，不依赖执行顺序

### 4. 运行验证
- 运行测试确保全部通过
- 如果有失败，分析是测试写错了还是被测代码有 bug
- 如果是测试问题，修复测试
- 如果是代码 bug，报告给用户
