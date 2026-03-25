---
name: onboard-guide
description: |
  引导新工程师熟悉项目：扫描结构、解释架构、验证环境、推荐第一个任务。
  当用户说"帮我熟悉项目"、"get started"、"onboard"时触发。
allowed-tools:
  - Read
  - Grep
  - Glob
  - Bash(npm install)
  - Bash(pnpm install)
  - Bash(npm run dev)
  - Bash(pnpm dev)
  - Bash(npm test)
  - Bash(pnpm test)
  - Bash(git log *)
  - Bash(git branch *)
---

# 新人引导技能

## 流程

### 1. 项目概览（2min）
- 读取 CLAUDE.md 和 README.md
- 总结项目做什么、用什么技术栈
- 画一个 ASCII 架构图，标注核心组件和数据流

### 2. 环境验证（3min）
- 检测包管理器（npm/pnpm/yarn）
- 运行依赖安装
- 运行开发服务器（验证能启动）
- 运行测试套件（验证能通过）
- 如果出错，诊断并给出修复建议

### 3. 代码地图（5min）
- 列出 5 个最重要的文件及作用
- 画一个请求从入口到数据库的完整路径：
  ```
  HTTP Request → Router → Controller → Service → Repository → DB
  ```
- 解释项目中的核心业务概念

### 4. 关键入口点
- 应用入口文件（main/app/index）
- 路由注册位置
- 配置文件位置
- 数据库连接位置

### 5. 推荐第一个任务
- 搜索 Issue 中标记为 "good first issue" 的项目
- 或推荐一个小范围改进（如添加一个简单 API 端点）
- 给出步骤建议（不直接实现）

### 6. 最后
询问新人是否有任何疑问。
