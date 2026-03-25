# Day 1 实操：从零到跑通第一个任务

## 练习 1.2：用 Claude Code 完成任务链

在此目录下启动 Claude Code，逐步给出以下提示：

```
1. "创建一个 Node.js 项目，使用 Express 框架，端口 3000，
    包含一个 GET /hello 接口返回 { message: 'Hello World' }"

2. "为 GET /hello 接口编写单元测试，使用 vitest + supertest"

3. "运行测试确保通过"

4. "用 git init 初始化仓库并提交所有文件"
```

## 练习 1.3：探索陌生代码库

```bash
# 先 clone 一个开源项目
git clone --depth=1 https://github.com/expressjs/express.git /tmp/express-explore
cd /tmp/express-explore

# 启动 Claude Code，依次提示：
# "这个项目的入口文件在哪？"
# "路由系统是怎么实现的？"
# "画一个 ASCII 架构图"
```

## 练习 1.4：规划模式

```
在上面的项目中，输入：
/plan 为这个项目添加一个健康检查接口 GET /health，返回 { status: 'ok', uptime: process.uptime() }
```
