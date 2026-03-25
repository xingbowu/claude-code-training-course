# Day 5 实操：MCP 配置

## 练习 5.1：GitHub MCP

```bash
# 1. 创建 GitHub Token: https://github.com/settings/tokens
# 权限：public_repo（公开仓库）或 repo（私有仓库）

# 2. 设置环境变量
export GITHUB_TOKEN="ghp_your_token_here"

# 3. 用 CLI 添加
claude mcp add github -e GITHUB_PERSONAL_ACCESS_TOKEN=$GITHUB_TOKEN

# 或手动配置（见 github-mcp.json）
```

## 练习 5.2：自建 MCP 服务器

```bash
# 安装 FastMCP
pip install fastmcp

# 运行示例服务器
python3 custom-mcp-server.py

# 用 Inspector 调试
npx @modelcontextprotocol/inspector python3 custom-mcp-server.py
```
