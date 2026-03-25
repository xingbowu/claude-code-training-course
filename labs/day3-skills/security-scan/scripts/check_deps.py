#!/usr/bin/env python3
"""安全扫描辅助脚本：检查 npm audit 结果"""
import json
import subprocess
import sys


def run_npm_audit():
    """运行 npm audit 并解析结果"""
    try:
        result = subprocess.run(
            ["npm", "audit", "--json"],
            capture_output=True,
            text=True,
            timeout=30,
        )
        data = json.loads(result.stdout)
        vulnerabilities = data.get("vulnerabilities", {})

        summary = {"critical": 0, "high": 0, "moderate": 0, "low": 0, "details": []}

        for name, info in vulnerabilities.items():
            severity = info.get("severity", "low")
            summary[severity] = summary.get(severity, 0) + 1
            summary["details"].append(
                {
                    "package": name,
                    "severity": severity,
                    "title": info.get("via", [{}])[0].get("title", "Unknown")
                    if isinstance(info.get("via", [{}])[0], dict)
                    else str(info.get("via", ["Unknown"])[0]),
                    "fix_available": info.get("fixAvailable", False),
                }
            )

        return summary
    except FileNotFoundError:
        return {"error": "npm not found"}
    except subprocess.TimeoutExpired:
        return {"error": "npm audit timed out"}
    except json.JSONDecodeError:
        return {"error": "Failed to parse npm audit output"}


if __name__ == "__main__":
    result = run_npm_audit()
    print(json.dumps(result, indent=2))
    if result.get("critical", 0) > 0 or result.get("high", 0) > 0:
        sys.exit(1)
