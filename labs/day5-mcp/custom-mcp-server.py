"""
Day 5 练习 5.2：自建 MCP 服务器示例
一个简单的"团队日报"MCP 服务器

安装：pip install fastmcp
运行：python3 custom-mcp-server.py
调试：npx @modelcontextprotocol/inspector python3 custom-mcp-server.py
"""

from datetime import datetime, date
from fastmcp import FastMCP

mcp = FastMCP("Team Daily Report")

# 内存存储（生产环境换成数据库）
reports: list[dict] = [
    {
        "id": 1,
        "author": "Alice",
        "content": "Completed user auth module, PR #42 merged",
        "date": "2026-03-24",
    },
    {
        "id": 2,
        "author": "Bob",
        "content": "Fixed N+1 query in order listing, 3x speedup",
        "date": "2026-03-24",
    },
    {
        "id": 3,
        "author": "Alice",
        "content": "Started working on payment integration",
        "date": "2026-03-25",
    },
]

next_id = 4


@mcp.tool()
def add_entry(author: str, content: str) -> str:
    """Add a daily report entry for today"""
    global next_id
    entry = {
        "id": next_id,
        "author": author,
        "content": content,
        "date": date.today().isoformat(),
    }
    reports.append(entry)
    next_id += 1
    return f"Entry #{entry['id']} added by {author}"


@mcp.tool()
def list_today() -> str:
    """List all report entries for today"""
    today = date.today().isoformat()
    today_reports = [r for r in reports if r["date"] == today]
    if not today_reports:
        return "No entries for today yet."
    lines = []
    for r in today_reports:
        lines.append(f"[{r['id']}] {r['author']}: {r['content']}")
    return "\n".join(lines)


@mcp.tool()
def list_by_date(target_date: str) -> str:
    """List all report entries for a specific date (YYYY-MM-DD)"""
    day_reports = [r for r in reports if r["date"] == target_date]
    if not day_reports:
        return f"No entries for {target_date}."
    lines = []
    for r in day_reports:
        lines.append(f"[{r['id']}] {r['author']}: {r['content']}")
    return "\n".join(lines)


@mcp.tool()
def search(keyword: str) -> str:
    """Search report entries by keyword"""
    matches = [r for r in reports if keyword.lower() in r["content"].lower()]
    if not matches:
        return f"No entries matching '{keyword}'."
    lines = []
    for r in matches:
        lines.append(f"[{r['date']}] {r['author']}: {r['content']}")
    return "\n".join(lines)


@mcp.tool()
def summarize_week() -> str:
    """Summarize this week's entries grouped by author"""
    from collections import defaultdict

    by_author = defaultdict(list)
    for r in reports:
        by_author[r["author"]].append(f"- ({r['date']}) {r['content']}")

    lines = ["## Weekly Summary\n"]
    for author, entries in sorted(by_author.items()):
        lines.append(f"### {author}")
        lines.extend(entries)
        lines.append("")

    return "\n".join(lines)


@mcp.resource("json://reports")
def get_all_reports() -> str:
    """Get all reports as JSON resource"""
    import json

    return json.dumps(reports, indent=2)


if __name__ == "__main__":
    mcp.run()
