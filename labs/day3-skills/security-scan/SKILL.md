---
name: security-scan
description: |
  扫描代码改动中的安全漏洞：注入、XSS、硬编码密钥、不安全依赖。
  当用户准备提交代码、创建 PR、或说"安全检查"、"security scan"时触发。
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(npm audit *)
  - Bash(git diff *)
  - Bash(git log *)
---

# 安全扫描技能

## 检查维度

### 1. 注入漏洞
搜索以下模式：
- 字符串拼接 + SQL 执行（`query("SELECT * FROM " + table)`）
- 动态构建 Shell 命令（`exec("rm " + userInput)`）
- 未转义的 HTML 模板插值
- 正则表达式注入

### 2. 硬编码密钥
搜索模式：
```
grep -rn "password\s*=\s*['\"]" --include="*.{js,ts,py}"
grep -rn "secret\s*=\s*['\"]" --include="*.{js,ts,py}"
grep -rn "api_key\s*=\s*['\"]" --include="*.{js,ts,py}"
grep -rn "sk-[a-zA-Z0-9]" --include="*.{js,ts,py}"
grep -rn "ghp_[a-zA-Z0-9]" --include="*.{js,ts,py}"
grep -rn "xoxb-" --include="*.{js,ts,py}"
```

### 3. 敏感数据暴露
- 日志中是否打印了密码/token
- 错误响应中是否暴露了 Stack Trace
- API 响应中是否包含不应暴露的字段（password hash 等）

### 4. 依赖安全
- 运行 `npm audit --json` 解析结果
- 检查 `package-lock.json` 中的已知漏洞

### 5. 认证/授权
- 新增 API 端点是否有认证中间件
- 是否检查了用户权限（不只是认证）
- Token 有效期是否合理

## 输出格式

```
## 安全扫描报告

### 🚨 严重（立即修复）
- [文件:行号] 问题 — 攻击向量 — 修复建议

### ⚠️ 高危
- [文件:行号] 问题 — 修复建议

### 📋 中危
- [文件:行号] 问题 — 修复建议

### 💡 防御性建议
- 建议 1
- 建议 2

### 📊 扫描统计
- 扫描文件：X 个
- 发现问题：🚨X / ⚠️X / 📋X
```
