---
name: dep-analyzer
description: |
  分析项目依赖的健康度：检查过时包、安全漏洞、未使用的依赖。
  当用户询问"依赖有什么问题"、"检查 package.json"、
  或"dependency audit"时自动触发。
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(npm audit *)
  - Bash(npm outdated *)
  - Bash(npx depcheck *)
---

# 依赖健康度分析

## 流程

### 1. 读取依赖清单
- 读取 `package.json`（Node.js）或 `requirements.txt` / `pyproject.toml`（Python）
- 统计直接依赖和开发依赖数量

### 2. 检查安全漏洞
- Node.js: 运行 `npm audit --json`
- Python: 运行 `pip audit`（如果可用）
- 按严重程度分类：critical / high / moderate / low

### 3. 检查过时的包
- Node.js: 运行 `npm outdated --json`
- 标注：当前版本 vs 最新版本 vs 差距

### 4. 检查未使用的依赖
- Node.js: 运行 `npx depcheck`（如果可用）
- 或通过 Grep 搜索 import/require 语句对比 package.json

### 5. 输出报告

```
## 依赖健康度报告

### 📊 概览
- 直接依赖：X 个
- 开发依赖：X 个
- 安全漏洞：X 个（🔴X / 🟡X / 🟢X）
- 过时的包：X 个
- 未使用的包：X 个

### 🚨 安全漏洞（需立即处理）
| 包名 | 当前版本 | 漏洞 | 严重程度 | 修复版本 |

### ⬆️ 过时的包（建议更新）
| 包名 | 当前版本 | 最新版本 | 类型 |

### 🗑️ 疑似未使用（建议清理）
| 包名 | 原因 |

### 💡 建议
1. ...
2. ...
```
