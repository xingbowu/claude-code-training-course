# Day 4 深度展开：MCP 协议与多 Agent 实战全集

> 本文档是培训课程 Day 4 第九、十、十一节的补充材料
> 包含：MCP 原理与配置、6 类官方服务器实战、自建 MCP 服务器、
>       多 Agent 编排模式、Headless 管道、CI/CD 集成、课堂练习

---

## 目录

**Part A — MCP 协议**
1. [核心心智模型：MCP 是什么](#1-核心心智模型mcp)
2. [配置与连接方式](#2-配置与连接)
3. [六类官方服务器实战](#3-官方服务器实战)
4. [自建 MCP 服务器（FastMCP）](#4-自建-mcp-服务器)
5. [调试与安全](#5-调试与安全)

**Part B — 多 Agent 与 CI/CD**
6. [多 Agent 心智模型](#6-多-agent-心智模型)
7. [Headless 模式详解](#7-headless-模式)
8. [四种编排模式](#8-四种编排模式)
9. [CI/CD 集成（GitHub Actions）](#9-cicd-集成)
10. [成本控制](#10-成本控制)
11. [课堂练习](#11-课堂练习)

---

# Part A — MCP 协议

## 1. 核心心智模型：MCP

### 一句话理解

```
没有 MCP：Claude Code 只有"眼"（读文件）和"手"（写文件、执行命令）
有了 MCP：Claude Code 还有了"电话"（调 API）、"数据库终端"（查 DB）、
          "浏览器"（读网页）、"对讲机"（发 Slack）……
```

### MCP 的架构

```
┌─────────────────────────────────────────────────────────┐
│                     Claude Code（客户端）                 │
│                                                          │
│  内置工具：Read / Edit / Write / Bash / Grep / Glob      │
│                                                          │
│  MCP 扩展工具（通过协议动态注册）：                        │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐    │
│  │ GitHub   │ │ Postgres │ │ Slack    │ │ 自建服务  │    │
│  │ MCP      │ │ MCP      │ │ MCP      │ │ MCP      │    │
│  └────┬─────┘ └────┬─────┘ └────┬─────┘ └────┬─────┘    │
└───────┼─────────────┼────────────┼────────────┼──────────┘
        │ stdio       │ stdio      │ stdio      │ SSE/HTTP
        ▼             ▼            ▼            ▼
   GitHub API    PostgreSQL    Slack API    你的服务
```

### MCP 服务器提供三种能力

| 能力 | 说明 | 示例 |
|------|------|------|
| **Tools（工具）** | Claude 可以调用的函数 | `search_issues`、`run_query` |
| **Resources（资源）** | Claude 可以读取的数据 | 数据库 schema、配置文件 |
| **Prompts（模板）** | 预定义的提示模板 | 代码审查模板、SQL 分析模板 |

### 通信协议

所有 MCP 通信基于 **JSON-RPC 2.0**：

```jsonc
// Claude Code → MCP 服务器（请求）
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "tools/call",
  "params": {
    "name": "search_issues",
    "arguments": { "query": "bug label:critical" }
  }
}

// MCP 服务器 → Claude Code（响应）
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "content": [{ "type": "text", "text": "Found 3 critical issues..." }]
  }
}
```

> Claude Code 用户无需关心协议细节 — 配好服务器后，Claude 自动发现并调用工具。

---

## 2. 配置与连接

### 2.1 三种传输方式

| 传输方式 | 延迟 | 部署位置 | 适用场景 |
|----------|------|----------|----------|
| **stdio** | 最低（~0ms） | 本地进程 | 本地开发、敏感数据 |
| **SSE** | 中等（~50-200ms） | 远程服务器 | 团队共享、云服务 |
| **HTTP** | 基准 | Web 服务 | 第三方 API |

### 2.2 配置文件位置与优先级

```
1. ~/.claude/settings.json           ← 全局（个人所有项目）
2. .claude/settings.json             ← 项目（团队共享，提交 Git）
3. .claude/settings.local.json       ← 本地覆盖（gitignored，个人 token）
```

### 2.3 基础配置语法

```jsonc
// .claude/settings.json
{
  "mcpServers": {
    "服务器名称": {
      "command": "启动命令",
      "args": ["参数1", "参数2"],
      "type": "stdio",              // stdio | sse | http
      "env": {
        "环境变量": "值"
      }
    }
  }
}
```

### 2.4 CLI 快捷添加

```bash
# 添加文件系统服务器
claude mcp add filesystem -- npx @modelcontextprotocol/server-filesystem /allowed/path

# 添加 GitHub 服务器
claude mcp add github -e GITHUB_PERSONAL_ACCESS_TOKEN=ghp_xxx

# 添加 PostgreSQL 服务器
claude mcp add postgres -e DATABASE_URL=postgresql://user:pass@host/db

# 查看已配置的服务器
claude mcp list

# 移除服务器
claude mcp remove github
```

### 2.5 混合部署（本地 + 远程）

```jsonc
{
  "mcpServers": {
    // 本地：敏感数据不出机器
    "local-files": {
      "command": "npx",
      "args": ["@modelcontextprotocol/server-filesystem", "/home/user/projects"],
      "type": "stdio"
    },
    // 远程：团队共享的数据库
    "team-database": {
      "url": "https://db-mcp.company.com/mcp",
      "type": "sse",
      "env": {
        "DB_TOKEN": "${process.env.DB_TOKEN}"
      }
    }
  }
}
```

---

## 3. 六类官方服务器实战

### 3.1 Filesystem — 文件系统（沙盒化）

**安装与配置：**
```jsonc
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": [
        "@modelcontextprotocol/server-filesystem",
        "/home/user/projects",       // 允许访问的目录 1
        "/home/user/documents"       // 允许访问的目录 2
      ],
      "type": "stdio"
    }
  }
}
```

**能力：**
- 在沙盒目录内读写文件
- 创建/删除目录
- 搜索文件内容
- **安全特性：** 只能操作指定目录，无法访问 `/etc`、`~/.ssh` 等敏感路径

**使用场景：**
```
"读取 /home/user/documents 目录下所有 .csv 文件的内容，
 然后在 /home/user/projects/report 下生成分析报告"
```

**讲解要点：**
- Claude Code 本身已有文件读写能力，Filesystem MCP 的价值在于**沙盒隔离**
- 适合需要限制 Claude 访问范围的场景
- 永远不要把 `/` 或 `/home/user` 加入允许列表

---

### 3.2 GitHub — 代码仓库与协作

**配置：**
```jsonc
{
  "mcpServers": {
    "github": {
      "command": "npx",
      "args": ["@modelcontextprotocol/server-github"],
      "type": "stdio",
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "ghp_xxxxxxxxxxxx"
      }
    }
  }
}
```

**Token 权限建议（最小权限原则）：**
```
公开仓库：public_repo
私有仓库：repo
只读场景：repo:status + public_repo
```

**能力：**

| 工具 | 用途 |
|------|------|
| `search_repositories` | 搜索仓库 |
| `search_code` | 跨仓库搜索代码 |
| `get_file_contents` | 读取仓库文件 |
| `create_or_update_file` | 创建/更新文件 |
| `create_issue` | 创建 Issue |
| `list_issues` | 列出 Issue |
| `create_pull_request` | 创建 PR |
| `get_pull_request_diff` | 获取 PR diff |
| `add_issue_comment` | 评论 Issue/PR |

**使用场景演示：**
```
场景 1："搜索我们组织里所有包含 TODO(security) 的代码"
场景 2："列出 my-org/api-service 仓库里所有标记为 bug 的 open issue"
场景 3："为 issue #42 创建一个修复 PR，包含代码改动和测试"
```

---

### 3.3 PostgreSQL — 数据库查询

**配置：**
```jsonc
{
  "mcpServers": {
    "postgres": {
      "command": "npx",
      "args": ["@modelcontextprotocol/server-postgres"],
      "type": "stdio",
      "env": {
        "DATABASE_URL": "postgresql://user:password@localhost:5432/mydb"
      }
    }
  }
}
```

**能力：**
- 执行 SQL 查询（SELECT / INSERT / UPDATE / DELETE）
- 查看数据库 schema
- 事务支持

**使用场景演示：**
```
场景 1："查看 users 表的结构和最近 10 条记录"
场景 2："统计过去 30 天每日新增用户数，生成趋势分析"
场景 3："找出订单金额异常的记录（超过均值 3 个标准差）"
```

**安全提醒：**
```
⚠️ 生产环境建议：
1. 创建只读数据库用户
   CREATE USER readonly WITH PASSWORD 'xxx';
   GRANT SELECT ON ALL TABLES IN SCHEMA public TO readonly;

2. 或使用只读副本的连接串
3. 永远不要把生产主库的读写账号配给 MCP
```

---

### 3.4 Slack — 团队通信

**配置：**
```jsonc
{
  "mcpServers": {
    "slack": {
      "command": "npx",
      "args": ["@modelcontextprotocol/server-slack"],
      "type": "stdio",
      "env": {
        "SLACK_BOT_TOKEN": "xoxb-your-bot-token",
        "SLACK_SIGNING_SECRET": "your-signing-secret"
      }
    }
  }
}
```

**能力：** 发送/读取消息、管理频道、查看用户信息

**使用场景：**
```
"读取 #incidents 频道最近的消息，总结当前未解决的事故"
"在 #dev-updates 频道发送本周代码变更摘要"
```

---

### 3.5 Puppeteer — 浏览器自动化

**配置：**
```jsonc
{
  "mcpServers": {
    "puppeteer": {
      "command": "npx",
      "args": ["@modelcontextprotocol/server-puppeteer"],
      "type": "stdio"
    }
  }
}
```

**能力：** 打开网页、截图、点击元素、填写表单、执行 JS

**使用场景：**
```
"打开 http://localhost:3000，截图首页，检查是否有布局问题"
"自动化测试：登录 → 进入设置页 → 修改用户名 → 截图确认"
```

---

### 3.6 Sequential Thinking — 增强推理

**配置：**
```jsonc
{
  "mcpServers": {
    "thinking": {
      "command": "npx",
      "args": ["@modelcontextprotocol/server-sequential-thinking"],
      "type": "stdio"
    }
  }
}
```

**能力：** 让 Claude 进行更深度的分步推理

**使用场景：**
```
"用分步推理分析这个并发 bug 的根因"
"逐步推理这个系统的所有可能故障模式"
```

---

### 全家桶配置模板（Web 开发团队）

```jsonc
// .claude/settings.json — 团队标准 MCP 配置
{
  "mcpServers": {
    "github": {
      "command": "npx",
      "args": ["@modelcontextprotocol/server-github"],
      "type": "stdio",
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "${process.env.GITHUB_TOKEN}"
      }
    },
    "database": {
      "command": "npx",
      "args": ["@modelcontextprotocol/server-postgres"],
      "type": "stdio",
      "env": {
        "DATABASE_URL": "${process.env.DATABASE_URL}"
      }
    },
    "puppeteer": {
      "command": "npx",
      "args": ["@modelcontextprotocol/server-puppeteer"],
      "type": "stdio"
    }
  }
}
```

Token 等敏感信息通过环境变量注入，不硬编码在配置文件中。

---

## 4. 自建 MCP 服务器

### 为什么要自建

```
官方服务器覆盖通用场景。但你的团队可能有：
- 内部 API（用户系统、订单系统、监控系统）
- 专有数据库（非 PostgreSQL）
- 自定义工作流（发布流程、审批流程）
- 特殊工具链（内部 CLI、自研平台）

→ 自建 MCP 服务器 = 让 Claude 直接调用你的内部系统
```

### 使用 FastMCP（Python，推荐）

**安装：**
```bash
pip install fastmcp
# 或
uv pip install fastmcp
```

**示例 1：内部用户系统 MCP**

```python
# internal_api_mcp.py
from fastmcp import FastMCP
import httpx

mcp = FastMCP("Internal User API")

API_BASE = "https://internal-api.company.com"

@mcp.tool()
async def search_users(query: str, limit: int = 10) -> str:
    """根据关键词搜索内部用户"""
    async with httpx.AsyncClient() as client:
        resp = await client.get(
            f"{API_BASE}/users/search",
            params={"q": query, "limit": limit},
            headers={"Authorization": f"Bearer {os.environ['INTERNAL_TOKEN']}"}
        )
        return resp.text

@mcp.tool()
async def get_user_activity(user_id: str, days: int = 7) -> str:
    """获取用户最近的活动日志"""
    async with httpx.AsyncClient() as client:
        resp = await client.get(
            f"{API_BASE}/users/{user_id}/activity",
            params={"days": days},
            headers={"Authorization": f"Bearer {os.environ['INTERNAL_TOKEN']}"}
        )
        return resp.text

@mcp.resource("json://user-schema")
def get_user_schema() -> str:
    """获取用户数据模型 Schema"""
    import json
    return json.dumps({
        "id": "string (UUID)",
        "name": "string",
        "email": "string",
        "department": "string",
        "role": "enum: admin | developer | viewer",
        "created_at": "datetime (ISO 8601)"
    })

if __name__ == "__main__":
    mcp.run()
```

**注册到 Claude Code：**
```jsonc
{
  "mcpServers": {
    "internal-api": {
      "command": "uv",
      "args": ["run", "internal_api_mcp.py"],
      "type": "stdio",
      "env": {
        "INTERNAL_TOKEN": "${process.env.INTERNAL_API_TOKEN}"
      }
    }
  }
}
```

**使用：**
```
"搜索部门为 engineering 的所有用户"
"查看用户 u-12345 最近 30 天的活动日志"
```

---

**示例 2：监控系统 MCP**

```python
# monitoring_mcp.py
from fastmcp import FastMCP
import httpx

mcp = FastMCP("Monitoring System")

GRAFANA_URL = "https://grafana.company.com"

@mcp.tool()
async def get_service_health(service_name: str) -> str:
    """检查服务健康状态"""
    async with httpx.AsyncClient() as client:
        resp = await client.get(
            f"{GRAFANA_URL}/api/health/{service_name}",
            headers={"Authorization": f"Bearer {os.environ['GRAFANA_TOKEN']}"}
        )
        return resp.text

@mcp.tool()
async def get_error_logs(service_name: str, hours: int = 1) -> str:
    """获取服务最近的错误日志"""
    async with httpx.AsyncClient() as client:
        resp = await client.get(
            f"{GRAFANA_URL}/api/logs",
            params={
                "service": service_name,
                "level": "error",
                "hours": hours
            },
            headers={"Authorization": f"Bearer {os.environ['GRAFANA_TOKEN']}"}
        )
        return resp.text

@mcp.tool()
async def get_metrics(service_name: str, metric: str, hours: int = 24) -> str:
    """获取服务指标（cpu, memory, latency, error_rate, qps）"""
    async with httpx.AsyncClient() as client:
        resp = await client.get(
            f"{GRAFANA_URL}/api/metrics",
            params={
                "service": service_name,
                "metric": metric,
                "hours": hours
            },
            headers={"Authorization": f"Bearer {os.environ['GRAFANA_TOKEN']}"}
        )
        return resp.text

if __name__ == "__main__":
    mcp.run()
```

**使用：**
```
"检查 order-service 的健康状态"
"order-service 最近 2 小时的错误日志有哪些？分析根因"
"对比 order-service 和 payment-service 过去 24 小时的 P99 延迟趋势"
```

---

**示例 3：TypeScript MCP 服务器**

```typescript
// deploy-mcp.ts
import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";

const server = new Server({
  name: "deploy-tools",
  version: "1.0.0",
});

// 注册工具列表
server.setRequestHandler("tools/list", async () => ({
  tools: [
    {
      name: "list_deployments",
      description: "列出最近的部署记录",
      inputSchema: {
        type: "object",
        properties: {
          environment: {
            type: "string",
            enum: ["staging", "production"],
            description: "环境"
          },
          limit: { type: "number", description: "返回数量", default: 10 }
        },
        required: ["environment"]
      }
    },
    {
      name: "get_deploy_status",
      description: "获取指定部署的状态",
      inputSchema: {
        type: "object",
        properties: {
          deploy_id: { type: "string", description: "部署 ID" }
        },
        required: ["deploy_id"]
      }
    }
  ]
}));

// 处理工具调用
server.setRequestHandler("tools/call", async (request) => {
  const { name, arguments: args } = request.params;

  if (name === "list_deployments") {
    // 调用内部部署 API
    const resp = await fetch(
      `https://deploy.company.com/api/deployments?env=${args.environment}&limit=${args.limit}`
    );
    const data = await resp.json();
    return { content: [{ type: "text", text: JSON.stringify(data, null, 2) }] };
  }

  if (name === "get_deploy_status") {
    const resp = await fetch(
      `https://deploy.company.com/api/deployments/${args.deploy_id}`
    );
    const data = await resp.json();
    return { content: [{ type: "text", text: JSON.stringify(data, null, 2) }] };
  }

  throw new Error(`Unknown tool: ${name}`);
});

// 启动
const transport = new StdioServerTransport();
await server.connect(transport);
```

---

### MCP Inspector：调试神器

```bash
# 安装并启动 Inspector
npx @modelcontextprotocol/inspector

# 测试本地 stdio 服务器
npx @modelcontextprotocol/inspector npx @modelcontextprotocol/server-filesystem /tmp

# 测试自建服务器
npx @modelcontextprotocol/inspector uv run internal_api_mcp.py

# 测试远程 SSE 服务器
npx @modelcontextprotocol/inspector --url https://api.example.com/mcp
```

**Inspector 提供：**
- 工具列表浏览 — 查看服务器注册了哪些工具
- 手动调用工具 — 传参测试每个工具
- 资源浏览 — 查看暴露的资源
- JSON-RPC 监控 — 查看原始请求/响应

> **调试顺序：** 先在 Inspector 中确认工具正常 → 再接入 Claude Code

---

## 5. 调试与安全

### 常见问题排查

| 问题 | 原因 | 解决 |
|------|------|------|
| "Command not found" | 包未安装 | `npm install -g @modelcontextprotocol/server-xxx` |
| 连接超时 | 服务器未启动 / 路径错误 | 用 Inspector 手动测试 |
| 认证失败 | Token 过期或无效 | 检查环境变量和 Token 权限 |
| 工具未出现 | 配置语法错误 | `claude mcp list` 验证 |
| JSON 解析错误 | 服务器输出了非 JSON 内容 | 检查服务器 stdout 是否干净 |

### 安全最佳实践

```
1. 最小权限原则
   ✅ GitHub Token 只给 public_repo 权限
   ✅ 数据库用只读账户
   ❌ 给 admin / all scopes

2. Token 不入代码
   ✅ 通过环境变量注入：${process.env.TOKEN}
   ✅ 敏感配置放 .claude/settings.local.json（gitignored）
   ❌ 硬编码在 settings.json 里提交 Git

3. 文件系统沙盒
   ✅ 只开放必要的目录
   ❌ 开放 / 或 /home/user

4. 生产数据隔离
   ✅ MCP 连接只读副本
   ✅ 使用 staging 环境的数据库
   ❌ 直连生产主库的读写账户
```

---

# Part B — 多 Agent 与 CI/CD

## 6. 多 Agent 心智模型

### 为什么需要多 Agent

```
单 Agent 的局限：
├── 上下文窗口有限 — 大项目塞不下
├── 串行执行 — 一次只做一件事
├── 角色模糊 — 既要规划又要实现又要测试
└── 无法并行 — 前端后端只能轮着来

多 Agent 的优势：
├── 上下文隔离 — 每个 Agent 只关注自己的任务
├── 并行加速 — 多个 Agent 同时工作
├── 角色专精 — 规划师、实现者、测试员各司其职
└── 容错性 — 一个 Agent 失败不影响其他
```

### Claude Code 的三层 Agent 体系

```
┌────────────────────────────────────────────────────┐
│  第 1 层：内置 Subagent（自动调度）                   │
│  Claude Code 自动创建，用于代码搜索、方案规划等        │
│  类型：Explore / Plan / general-purpose               │
│  触发：Claude 自行判断或用户请求                       │
│  隔离：共享会话上下文                                  │
├────────────────────────────────────────────────────┤
│  第 2 层：Headless 模式（脚本编排）                    │
│  用 claude -p "..." 在脚本中调用                      │
│  每个调用是独立进程，独立上下文                         │
│  可并行、可管道串联、可集成到 CI/CD                    │
├────────────────────────────────────────────────────┤
│  第 3 层：Agent SDK（编程构建）                        │
│  用 Python/TypeScript SDK 构建自定义 Agent 系统       │
│  完全可编程，生产级多 Agent 编排                       │
│  适合需要复杂协调逻辑的场景                            │
└────────────────────────────────────────────────────┘
```

---

## 7. Headless 模式详解

### 核心标志：`-p`（print / headless）

```bash
# 基本用法：执行提示并输出结果
claude -p "分析这段代码的性能问题"

# 指定工作目录
claude -p "生成测试" --cwd ~/projects/my-app

# 跳过所有权限确认（CI/CD 必需）
claude -p "重构代码" --dangerously-skip-permissions

# 继续上一个会话
claude -p "继续完成上次的任务" --continue

# 恢复特定会话
claude -p "检查结果" --resume <session-id>
```

### 输出格式

```bash
# 纯文本（默认，人类可读）
claude -p "解释这段代码" --output-format text

# JSON（程序化处理）
claude -p "列出所有 TODO" --output-format json
# 输出：{ "content": "...", "cost": 0.05, "tokens": 1234 }

# 流式 JSON（实时处理，适合管道）
claude -p "大规模分析" --output-format stream-json
```

### 管道串联

```bash
# 模式 1：输出作为下一个 Agent 的输入
result=$(claude -p "分析 src/ 下的架构" --output-format json)
echo "$result" | jq -r '.content' | \
  claude -p "基于以下分析结果，生成重构方案：$(cat)"

# 模式 2：条件路由
complexity=$(claude -p "评估任务复杂度，回复 high 或 low" --output-format text)
if [[ "$complexity" == *"high"* ]]; then
  claude -p "使用详细规划模式完成任务" --cwd .
else
  claude -p "直接实现任务" --cwd .
fi

# 模式 3：外部数据注入
git log --oneline -20 | claude -p "分析最近的提交趋势，给出代码质量建议"
npm audit --json | claude -p "分析安全审计结果，列出需要立即修复的漏洞"
```

---

## 8. 四种编排模式

### 模式 1：顺序管道（最简单）

```
Agent A → Agent B → Agent C
(分析)     (实现)     (测试)
```

```bash
#!/bin/bash
# sequential-pipeline.sh

echo "=== 阶段 1：需求分析 ==="
analysis=$(claude -p "阅读 requirements.md，提取所有功能需求，输出 JSON 格式" \
  --output-format json --dangerously-skip-permissions)

echo "=== 阶段 2：方案设计 ==="
requirements=$(echo "$analysis" | jq -r '.content')
design=$(claude -p "基于以下需求设计技术方案：
$requirements

输出：1. 需要修改的文件列表  2. 每个文件的改动描述  3. 实现顺序" \
  --output-format json --dangerously-skip-permissions)

echo "=== 阶段 3：代码实现 ==="
plan=$(echo "$design" | jq -r '.content')
claude -p "按照以下方案实现代码：
$plan

要求：每个文件改完后运行相关测试确认通过" \
  --dangerously-skip-permissions

echo "=== 阶段 4：最终审查 ==="
claude -p "审查当前所有 git diff 改动，检查：
1. 是否遗漏了任何需求
2. 是否有 Bug 风险
3. 测试是否充分" \
  --dangerously-skip-permissions

echo "Pipeline 完成！"
```

**适用场景：** 功能开发的标准流程
**优点：** 简单可靠，每步都能验证
**缺点：** 串行执行，速度慢

---

### 模式 2：并行扇出（最快）

```
              ┌── Agent A（前端）──┐
Orchestrator ─┼── Agent B（后端）──┼── Merge
              └── Agent C（测试）──┘
```

```bash
#!/bin/bash
# parallel-fanout.sh

PROJECT_DIR=$(pwd)

echo "=== 并行开发阶段 ==="

# 创建 Git Worktree 隔离
git worktree add /tmp/work-frontend feature/frontend
git worktree add /tmp/work-backend feature/backend
git worktree add /tmp/work-tests feature/tests

# 并行启动 3 个 Agent
(
  cd /tmp/work-frontend && \
  claude -p "实现用户列表页面：
    - 参考 @src/pages/Home.tsx 的模式
    - 使用 @tanstack/react-query 获取数据
    - 添加分页和搜索功能" \
  --dangerously-skip-permissions \
  --output-format json > /tmp/result-frontend.json
) &
PID_FE=$!

(
  cd /tmp/work-backend && \
  claude -p "实现用户列表 API：
    - GET /api/users 支持分页和搜索
    - 参考 @src/api/routes/products.ts 的模式
    - 添加请求校验和错误处理" \
  --dangerously-skip-permissions \
  --output-format json > /tmp/result-backend.json
) &
PID_BE=$!

(
  cd /tmp/work-tests && \
  claude -p "为用户模块编写测试：
    - API 集成测试（正常/异常路径）
    - 前端组件测试
    - 参考 @tests/ 目录的模式" \
  --dangerously-skip-permissions \
  --output-format json > /tmp/result-tests.json
) &
PID_TEST=$!

# 等待所有 Agent 完成
echo "等待 3 个 Agent 完成..."
wait $PID_FE $PID_BE $PID_TEST
echo "全部完成！"

# 清理 Worktree
git worktree remove /tmp/work-frontend
git worktree remove /tmp/work-backend
git worktree remove /tmp/work-tests

# 合并审查
echo "=== 合并审查阶段 ==="
claude -p "审查以下三个 Agent 的产出，检查前后端接口是否匹配：
Frontend: $(cat /tmp/result-frontend.json | jq -r '.content' | head -100)
Backend: $(cat /tmp/result-backend.json | jq -r '.content' | head -100)
Tests: $(cat /tmp/result-tests.json | jq -r '.content' | head -100)" \
  --dangerously-skip-permissions
```

**适用场景：** 前后端并行开发、大规模代码迁移
**优点：** 速度最快，3 个 Agent 同时工作
**缺点：** 需要合并协调，可能有接口不一致

---

### 模式 3：角色专精（最严谨）

```
Architect ──→ Builder ──→ Reviewer ──→ 人工确认
  (设计)       (实现)      (审查)
     ↑                       │
     └───── 打回重做 ────────┘
```

```bash
#!/bin/bash
# role-specialist.sh

MAX_ITERATIONS=3
iteration=0

# 阶段 1：架构师设计
echo "=== 架构师 Agent ==="
design=$(claude -p "你是一位资深架构师。
为以下需求设计技术方案：'添加用户评论功能'

输出格式：
1. 数据模型设计
2. API 接口设计
3. 前端组件设计
4. 需要修改的现有文件
5. 风险评估" \
  --output-format json --dangerously-skip-permissions)

while [[ $iteration -lt $MAX_ITERATIONS ]]; do
  iteration=$((iteration + 1))
  echo "=== 实现迭代 $iteration ==="

  # 阶段 2：开发者实现
  echo "--- 开发者 Agent ---"
  claude -p "你是一位全栈开发者。
按照以下设计方案实现代码：
$(echo "$design" | jq -r '.content')

每个文件改完后运行测试。" \
    --dangerously-skip-permissions

  # 阶段 3：审查者审查
  echo "--- 审查者 Agent ---"
  review=$(claude -p "你是一位代码审查专家。
审查 git diff 中的所有改动：
1. 是否符合架构设计？
2. 是否有 Bug 或安全漏洞？
3. 测试是否充分？
4. 代码风格是否一致？

如果全部通过，回复 APPROVED。
如果有问题，回复 CHANGES_NEEDED 并列出具体问题。" \
    --output-format text --dangerously-skip-permissions)

  if echo "$review" | grep -q "APPROVED"; then
    echo "✅ 代码审查通过！"
    break
  else
    echo "🔄 审查未通过，修复后重新迭代..."
    # 把审查意见传给下一轮的开发者 Agent
    design="$review"
  fi
done

if [[ $iteration -ge $MAX_ITERATIONS ]]; then
  echo "⚠️ 达到最大迭代次数，请人工介入"
fi
```

**适用场景：** 高质量要求的功能开发
**优点：** 自带审查循环，质量最高
**缺点：** 迭代消耗更多 token

---

### 模式 4：/batch 批量处理（大规模并行）

Claude Code 内置的 `/batch` 技能可以并行处理 5-30 个独立任务：

```
使用场景：
- 将 50 个文件从 Jest 迁移到 Vitest
- 为 30 个 API 端点批量生成测试
- 批量更新 20 个组件的 Props 类型
- 批量审查多个 PR

使用方式：
/batch

Claude 会自动：
1. 分析任务范围
2. 拆分为独立子任务
3. 并行创建 Worktree
4. 分配 Agent 到每个 Worktree
5. 执行并收集结果
6. 为每个子任务创建 PR
```

**性能收益：**
- 执行时间减少最多 90%
- 成本降低约 50%（比顺序执行）
- 单次可处理 5-30 个独立项

---

### 四种模式对比

| 模式 | 速度 | 质量 | 复杂度 | Token 成本 | 适用场景 |
|------|------|------|--------|-----------|----------|
| 顺序管道 | ★★ | ★★★ | ★ | ★★ | 标准功能开发 |
| 并行扇出 | ★★★★★ | ★★ | ★★★ | ★★★ | 前后端并行、大规模迁移 |
| 角色专精 | ★★ | ★★★★★ | ★★★★ | ★★★★ | 高质量要求、复杂功能 |
| /batch | ★★★★★ | ★★★ | ★ | ★★ | 批量重复任务 |

---

## 9. CI/CD 集成

### GitHub Actions：自动 PR 审查

```yaml
# .github/workflows/claude-review.yml
name: Claude Code Review

on:
  pull_request:
    types: [opened, synchronize]

permissions:
  contents: read
  pull-requests: write

jobs:
  review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - uses: anthropics/claude-code-action@v1
        with:
          anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}
          prompt: |
            审查这个 PR 的代码改动，关注以下方面：

            1. **Bug 风险**：逻辑错误、边界条件、空指针
            2. **安全漏洞**：注入、XSS、敏感信息泄露
            3. **性能问题**：N+1 查询、不必要的循环
            4. **代码规范**：是否符合项目约定
            5. **测试覆盖**：改动是否有对应测试

            对每个发现的问题，使用以下格式：
            - 🔴 必须修复
            - 🟡 建议修复
            - 🟢 可选优化
```

### 进阶：多角色并行审查

```yaml
# .github/workflows/claude-multi-review.yml
name: Multi-Agent Review

on:
  pull_request:
    types: [opened, synchronize]

permissions:
  contents: read
  pull-requests: write

jobs:
  # 安全审查 Agent
  security-review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: anthropics/claude-code-action@v1
        with:
          anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}
          prompt: |
            你是安全专家。仅审查安全相关问题：
            - SQL 注入、XSS、CSRF
            - 认证/授权漏洞
            - 敏感数据暴露
            - 依赖漏洞

  # 性能审查 Agent
  performance-review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: anthropics/claude-code-action@v1
        with:
          anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}
          prompt: |
            你是性能专家。仅审查性能问题：
            - N+1 查询
            - 不必要的重渲染
            - 内存泄漏风险
            - 大 O 复杂度问题

  # 架构审查 Agent
  architecture-review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: anthropics/claude-code-action@v1
        with:
          anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}
          prompt: |
            你是架构师。仅审查架构问题：
            - 是否违反分层原则
            - 依赖方向是否正确
            - 是否引入了不必要的耦合
            - 公共接口的变更是否向后兼容
```

### GitHub Actions：Issue 自动响应

```yaml
# .github/workflows/claude-issue.yml
name: Claude Issue Triage

on:
  issues:
    types: [opened]

permissions:
  issues: write
  contents: read

jobs:
  triage:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: anthropics/claude-code-action@v1
        with:
          anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}
          prompt: |
            分析这个新 Issue：
            1. 判断类别（bug / feature / question / docs）
            2. 评估优先级（P0-P3）
            3. 识别可能相关的代码文件
            4. 建议分配给哪个团队
            5. 如果是 bug，提供初步排查方向
```

### Headless 模式在 CI 中的用法

```yaml
# .github/workflows/claude-ci.yml
name: Claude CI Tasks

on:
  push:
    branches: [main]

jobs:
  auto-docs:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4

      - name: Install Claude Code
        run: npm install -g @anthropic-ai/claude-code

      - name: Generate API Docs
        env:
          ANTHROPIC_API_KEY: ${{ secrets.ANTHROPIC_API_KEY }}
        run: |
          claude -p "扫描 src/api/routes/ 下所有路由文件，
            生成 API 文档到 docs/api-reference.md，
            包含端点、请求参数、响应格式、示例" \
            --dangerously-skip-permissions \
            --output-format text

      - name: Commit Docs
        run: |
          git config user.name "Claude Code Bot"
          git config user.email "bot@company.com"
          git add docs/
          git diff --staged --quiet || git commit -m "docs: auto-update API reference"
          git push
```

---

## 10. 成本控制

### 模型选择策略

| 任务类型 | 推荐模型 | Token 单价 | 理由 |
|----------|----------|-----------|------|
| 代码搜索和浏览 | Haiku 4.5 | $ | 简单查找不需要强推理 |
| 日常编码和修 Bug | Sonnet 4.6 | $$ | 性价比最高 |
| 架构设计和重构 | Opus 4.6 | $$$$ | 复杂推理需要最强模型 |
| CI/CD 自动审查 | Sonnet 4.6 | $$ | 批量运行需要控制成本 |

### 多 Agent 成本优化技巧

```bash
# 技巧 1：规划阶段用便宜模型，实现阶段用贵模型
claude -p "分析需求并输出实现步骤" --model haiku  # 规划
claude -p "按照以下步骤实现代码：..." --model sonnet  # 实现

# 技巧 2：查看当前会话成本
# 在交互模式中输入 /cost

# 技巧 3：CLAUDE.md 写得好 = 减少无效迭代 = 省钱
# 好的 CLAUDE.md 通常能减少 30-50% 的 token 消耗

# 技巧 4：及时 /compact 压缩上下文
# 长会话中定期压缩，避免上下文膨胀

# 技巧 5：并行 Agent 用 Worktree 隔离
# 每个 Agent 有独立上下文，避免上下文膨胀
```

### 成本监控脚本

```bash
#!/bin/bash
# cost-monitor.sh — 监控多 Agent 成本

BUDGET_LIMIT=10.00  # 美元

for result_file in /tmp/result-*.json; do
  agent_name=$(basename "$result_file" .json)
  cost=$(jq -r '.cost // 0' "$result_file")
  tokens=$(jq -r '.tokens // 0' "$result_file")
  echo "Agent $agent_name: \$$cost ($tokens tokens)"
  total=$(echo "$total + $cost" | bc)
done

echo "──────────────────"
echo "Total: \$$total"

if (( $(echo "$total > $BUDGET_LIMIT" | bc -l) )); then
  echo "⚠️ 超出预算限制 \$$BUDGET_LIMIT！"
fi
```

---

## 11. 课堂练习

### 练习 4.1：配置并使用 GitHub MCP（20min，入门）

```
步骤：
1. 创建 GitHub Personal Access Token（public_repo 权限���
2. 配置 GitHub MCP 服务器到 .claude/settings.json
3. 启动 Claude Code，验证 MCP 加载
4. 执行以下任务：
   → "列出我仓库里所有 open 的 Issue"
   → "搜索项目中包含 TODO 的代码"
   → "获取最近一个 PR 的 diff 并审查"

验证：Claude 是否成功调用了 GitHub MCP 的工具？
```

### 练习 4.2：自建简易 MCP 服务器（30min，进阶）

```
任务：用 FastMCP 创建一个"团队日报"MCP 服务器

功能：
1. add_entry(author, content) — 添加一条日报
2. list_today() — 列出今天的所有日报
3. search(keyword) — 搜索历史日报

步骤：
1. pip install fastmcp
2. 编写 daily_report_mcp.py
3. 用 MCP Inspector 测试
4. 注册到 Claude Code
5. 用 Claude 添加和查询日报

挑战：能否加一个 summarize_week() 工具？
```

### 练习 4.3：顺序管道编排（20min，入门）

```
任务：编写一个脚本，让 Claude 完成"分析→实现→测试"流水线

步骤：
1. 创建一个简单的 Node.js 项目
2. 编写 pipeline.sh：
   Agent 1: 分析项目结构，输出 JSON
   Agent 2: 基于分析结果，添加一个新功能
   Agent 3: 为新功能生成测试
3. 运行脚本，观察三个阶段的产出
4. 检查最终结果：功能是否可用？测试是否通过？
```

### 练习 4.4：并行 Worktree 实战（30min，进阶）

```
任务：用 Git Worktree + 并行 Agent 同时开发前端和后端

步骤：
1. 创建一个全栈项目（或用现有项目）
2. 编写 parallel-dev.sh：
   → 创建两个 Worktree
   → Agent A 在 worktree-1 开发前端组件
   → Agent B 在 worktree-2 开发后端 API
   → 等待两个 Agent 完成
   → Agent C 审查两边的接口是否匹配
3. 运行脚本
4. 检查：前后端接口是否对齐？

反思问题：
- 并行 Agent 之间如何确保接口一致？
- 如果出现冲突，如何处理？
```

### 练习 4.5：GitHub Action 配置（25min，进阶）

```
任务：为你的项目配置 Claude Code 自动 PR 审查

步骤：
1. 在 GitHub 仓库添加 ANTHROPIC_API_KEY Secret
2. 创建 .github/workflows/claude-review.yml
3. 提交并推送
4. 创建一个测试 PR（故意引入一些问题）
5. 观察 Claude 的自动审查评论

验证：
- Claude 是否自动评论了 PR？
- 评论质量如何？是否发现了故意引入的问题？
```

---

## 附录：速查卡

```
┌─────────────────────────────────────────────────────┐
│              MCP & 多 Agent 速查卡                    │
├─────────────────────────────────────────────────────┤
│                                                      │
│  ─── MCP 配置 ───                                    │
│  配置文件     .claude/settings.json                   │
│  添加服务器   claude mcp add <name>                   │
��  查看服务器   claude mcp list                         │
│  调试工具     npx @modelcontextprotocol/inspector    │
│                                                      │
│  ─── 官方 MCP 包 ───                                 │
│  @modelcontextprotocol/server-filesystem             │
│  @modelcontextprotocol/server-github                 │
│  @modelcontextprotocol/server-postgres               │
│  @modelcontextprotocol/server-slack                  │
│  @modelcontextprotocol/server-puppeteer              │
│                                                      │
│  ─── Headless 模式 ───                               │
│  claude -p "提示"                 执行并输出          │
│  --output-format json            JSON 输出            │
│  --output-format stream-json     流式 JSON            │
│  --dangerously-skip-permissions  跳过确认             │
│  --cwd /path                     指定目录             │
│  --continue                      继续上次             │
│                                                      │
│  ─── 多 Agent 模式 ───                               │
│  顺序管道     A → B → C（简单可靠）                   │
│  并行扇出     A + B + C → Merge（速度最快）           │
│  角色专精     设计 → 实现 → 审查 循环（质量最高）     │
│  /batch       5-30 个并行任务（批量处理）             │
│                                                      │
│  ─── 成本策略 ───                                    │
│  搜索浏览 → Haiku（最便宜）                           │
│  日常编码 → Sonnet（性价比最高）                      │
│  架构重构 → Opus（最强推理）                          │
│                                                      │
└─────────────────────────────────────────────────────┘
```

---

## 附录：推荐资源

| 资源 | 链接 |
|------|------|
| MCP 官方文档 | [modelcontextprotocol.io](https://modelcontextprotocol.io) |
| MCP 规范 | [Specification 2025-06-18](https://modelcontextprotocol.io/specification/2025-06-18) |
| 官方 MCP 服务器 | [github.com/modelcontextprotocol/servers](https://github.com/modelcontextprotocol/servers) |
| FastMCP 框架 | [gofastmcp.com](https://gofastmcp.com) |
| MCP Inspector | [MCP Inspector Docs](https://modelcontextprotocol.io/docs/tools/inspector) |
| Awesome MCP | [punkpeye/awesome-mcp-servers](https://github.com/punkpeye/awesome-mcp-servers) |
| Claude Code Action | [anthropics/claude-code-action](https://github.com/anthropics/claude-code-action) |
| Agent SDK 文档 | [Agent SDK Overview](https://platform.claude.com/docs/en/agent-sdk/overview) |
| 多 Agent 编排指南 | [shipyard.build/blog/claude-code-multi-agent](https://shipyard.build/blog/claude-code-multi-agent/) |
| Worktree 并行技巧 | [mejba.me — Parallel Agents](https://www.mejba.me/public/index.php/blog/claude-code-git-worktrees-parallel-agents) |
| 成本管理 | [stevekinney.com — Cost Management](https://stevekinney.com/courses/ai-development/cost-management) |
