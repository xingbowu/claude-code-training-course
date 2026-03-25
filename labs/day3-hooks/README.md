# Day 3 实操：Hooks 自动化

## 安装方式

```bash
# 1. 复制脚本到项目
mkdir -p your-project/.claude/hooks
cp hooks/*.sh your-project/.claude/hooks/
chmod +x your-project/.claude/hooks/*.sh

# 2. 复制 settings.json 到项目（或合并到已有的）
cp settings.json your-project/.claude/settings.json
```

## 测试 Hook

```bash
# 手动测试格式化 Hook
echo '{"tool_name":"Edit","tool_input":{"file_path":"test.ts"}}' | bash hooks/auto-format.sh

# 手动测试危险命令拦截
echo '{"tool_input":{"command":"rm -rf /"}}' | bash hooks/block-dangerous.sh
echo "退出码: $?"  # 应该是 2（阻止）

# 手动测试安全命令
echo '{"tool_input":{"command":"npm test"}}' | bash hooks/block-dangerous.sh
echo "退出码: $?"  # 应该是 0（放行）
```
