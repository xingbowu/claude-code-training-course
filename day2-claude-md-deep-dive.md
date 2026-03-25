# Day 2 深度展开：CLAUDE.md 实战案例全集

> 本文档是培训课程 Day 2 第四节的补充材料
> 包含：5 类项目的完整 CLAUDE.md 范例、反面案例、渐进式改造、练习题

---

## 目录

1. [核心心智模型：CLAUDE.md 到底是什么](#1-核心心智模型)
2. [五类项目的完整 CLAUDE.md 范例](#2-五类项目范例)
3. [反面案例：常见的 7 个致命错误](#3-反面案例)
4. [渐进式改造：从 Level 0 到 Level 4](#4-渐进式改造)
5. [高级技巧：分层架构与条件引用](#5-高级技巧)
6. [课堂练习与实战演练](#6-课堂练习)

---

## 1. 核心心智模型

### CLAUDE.md 不是文档，是"AI 同事的入职手册"

想象你招了一个新人：
- 他**极其聪明**，学什么都快
- 但他**完全不了解**你的项目、你的团队习惯、你的技术选型
- 他**每天早上失忆**，忘记昨天学到的一切

CLAUDE.md 就是你给这个新人写的入��手册。它需要：

```
✅ 告诉他"我们不一样"的地方   → Conventions
✅ 告诉他"东西放在哪"          → Structure
✅ 告诉他"怎么跑起来"          → Commands
✅ 告诉他"深入了解去看哪"      → References
❌ 不需要教他 JavaScript 语法   → 他本来就会
❌ 不需要教他 Git 怎么用        → 他本来就会
```

### 黄金法则：每一行都要通过"删除测试"

> 问自己：如果删掉这一行，Claude 是否会犯错？
> - 如果会 → 保留
> - 如果不会 → 删掉

---

## 2. 五类项目的完整 CLAUDE.md 范例

### 范例 A：React + Next.js 前端项目

```markdown
# ShopFront — 电商前端

## Commands
- `pnpm dev` — 启动开发服务器（端口 3000）
- `pnpm test` — 运行 vitest
- `pnpm test -- src/components/Cart` — 测试单个模块
- `pnpm lint` — ESLint + Prettier 检查
- `pnpm storybook` — 启动组件文档（端口 6006）

## Structure
- `src/app/` — Next.js App Router 页面和布局
- `src/components/ui/` — shadcn/ui 基础组件（不要修改）
- `src/components/biz/` — 业务组件
- `src/hooks/` — 自定义 hooks
- `src/lib/api/` — API 请求封装（基于 @tanstack/react-query）
- `src/lib/utils.ts` — 工具函数，包含 cn() 类名合并
- `src/stores/` — Zustand 状态管理
- `src/types/` — 共享类型定义

## Conventions
- 组件文件用 PascalCase：`ProductCard.tsx`，hooks 用 camelCase：`useCart.ts`
- 服务端状态用 React Query，客户端状态用 Zustand，永远不要用 Redux
- 默认使用 Server Component，只在需要交互时加 'use client'
- 样式只用 Tailwind，禁止 inline style 和 CSS Modules
- 用 cn() 合并条件类名：`cn("base", condition && "active")`
- 所有 API 请求必须走 `src/lib/api/` 中的封装，不要裸写 fetch
- 图片统一用 next/image，禁止 <img> 标签
- 表单用 react-hook-form + zod，不要用 formik

## References
- @docs/design-tokens.md — 修改颜色/字号/间距时参考
- @docs/api-contracts.md — 对接后端 API 时参考
```

**讲解要点：**
- 共 35 行，精准覆盖 Claude 最容易犯错的地方
- "永远不要用 Redux" — Claude 在没有约束时经常建议 Redux
- "不要裸写 fetch" — Claude 倾向直接用 fetch 而非项目封装
- shadcn/ui 标记"不要修改" — 防止 Claude 改动第三方组件

---

### 范例 B：Python + FastAPI 后端项目

```markdown
# OrderService — 订单微服务

## Commands
- `uv run uvicorn src.main:app --reload` — 启动开发服务器
- `uv run pytest` — 运行测试
- `uv run pytest -k "test_create_order"` — 运行单个测试
- `uv run alembic upgrade head` — 执行数据库迁移
- `uv run alembic revision --autogenerate -m "描述"` — 生成迁移

## Structure
- `src/main.py` — FastAPI 应用入口
- `src/api/routes/` — API 路由（每个资源一个文件）
- `src/services/` — 业务逻辑层（不依赖 HTTP 概念）
- `src/models/` — SQLAlchemy ORM 模型
- `src/schemas/` — Pydantic v2 请求/响应模型
- `src/core/config.py` — 配置管理（Pydantic Settings）
- `src/core/deps.py` — FastAPI 依赖注入
- `tests/` — 测试，镜像 src 目录结构

## Conventions
- 全部使用 async/await，包括数据库操作（AsyncSession）
- Pydantic 用 v2 语法：@field_validator 不是 @validator
- ���志用 loguru，禁止 print() 和标准库 logging
- 数据库查询用 select() 语法，不用旧式 query()
- API 响应格式统一：{"code": 0, "data": ..., "message": "ok"}
- 错误用 HTTPException，service 层抛自定义 AppError
- 所有路由函数必须有类型注解和 Pydantic 模型

## Critical（Claude 反复犯的错）
- 不要用 `db.query(Model)` → 用 `select(Model)` + `await db.execute()`
- 不要用 `@validator` → 用 `@field_validator` + `@classmethod`
- 不要同步调用数据库 → 所有 db 操作必须 await
- 不要在 service 层 import Request/Response → service 层不感知 HTTP

## References
- @docs/database-schema.md — 修改数据模型时参考
- @docs/error-codes.md — 添加新错误码时参考
```

**讲解要点：**
- **Critical 段**是亮点 — 这些是 Claude 反复犯的错误，需要强调
- Pydantic v1 vs v2 语法混淆是 Claude 的高频错误
- SQLAlchemy 旧式 query vs 新式 select 同理
- service 层不感知 HTTP — 这种架构约束 Claude 不会自己推断

---

### 范例 C：全栈 Monorepo（分层 CLAUDE.md）

**根目录 `/CLAUDE.md`：**
```markdown
# TechStore — 全栈电商平台

## Monorepo 结构
- `packages/api/` — Express + TypeScript 后端
- `packages/web/` — Next.js 前端
- `packages/shared/` — 共享类型和工具（纯类型，无业务逻辑）
- `packages/mobile/` — React Native 移动端

## 全局规则
- 所有包共享 @repo/shared 的类型，禁止跨包直接 import
- pnpm workspace，用 `pnpm --filter <包名>` 执行命令
- TypeScript strict mode 全局开启

## Commands
- `pnpm install` — 安装所有依赖
- `pnpm --filter api dev` — 启动后端
- `pnpm --filter web dev` — 启动前端
- `pnpm -r test` — 全部测试
- `pnpm -r build` — 全部构建
```

**`packages/api/CLAUDE.md`：**
```markdown
# API 包

## 规则
- 路由在 src/routes/，每个资源一个文件
- 请求校验用 Zod，不用 Joi 或 express-validator
- 返回格式：{ success: boolean, data?: T, error?: string }
- 类型从 @repo/shared 导入，不要在本包重复定义
- 数据库用 Prisma，所有查询放在 src/repositories/
```

**`packages/web/CLAUDE.md`：**
```markdown
# Web 前端包

## 规则
- API 类型从 @repo/shared 导入，不要自己定义接口类型
- 数据请求用 @tanstack/react-query，不要裸 fetch
- 组件库用 shadcn/ui，不要引入其他 UI 库
- 状态管理用 Zustand，不要用 Redux 或 Context 做全局状态
```

**`packages/shared/CLAUDE.md`：**
```markdown
# Shared 包 — 严格限制

## 铁律
- 只放类型定义和纯工具函数
- 禁止任何业务逻辑
- 禁止依赖 api/web/mobile 任何一个包
- 所有导出必须从 src/index.ts 统一导出
- 新增类型后运行 `pnpm --filter shared build` 确保编译通过
```

**讲解要点：**
- Monorepo 必须用分层 CLAUDE.md，否则 Claude 会混淆包的边界
- 根 CLAUDE.md 放全局规则，子包 CLAUDE.md 放包专属规则
- Claude 进入某个子目录时，会自动加载该目录的 CLAUDE.md
- shared 包的"铁律"防止 Claude 把业务代码放进共享包

---

### 范例 D：Go 后端项目

```markdown
# PaymentGateway — 支付网关服务

## Commands
- `go run ./cmd/server` — 启动服务
- `go test ./...` — 运行全部测试
- `go test -v ./internal/payment/...` — 测试支付模块
- `make migrate-up` — 执行数据库迁移
- `golangci-lint run` — 代码检查

## Structure
- `cmd/server/` — 应用入口
- `internal/` — 私有业务代码（外部不可导入）
  - `handler/` — HTTP 处理器
  - `service/` — 业务逻辑
  - `repository/` — 数据访问层
  - `model/` — 数据结构定义
  - `middleware/` — 中间件
- `pkg/` — 可复用的公共库
- `migrations/` — SQL 迁移文件

## Conventions
- 错误处理：永远检查 error，永远不要用 `_` 忽略 error
- 错误包装：用 fmt.Errorf("描述: %w", err) 保留错误链
- 接口在使用方定义，不在实现方定义（Go 惯例）
- 依赖注入用构造函数，不用全局变量或 init()
- Context 作为第一个参数传递：func DoX(ctx context.Context, ...) error
- 日志用 slog（标准库），不用第三方日志库
- 并发安全：共享状态必须用 mutex 或 channel 保护

## Critical
- 不要用 panic，只用 error 返回
- 不要用 interface{} 或 any，给出具体类型
- 不要在 handler 层写业务逻辑，必须调用 service 层
- 不要用 gorm，本项目用 sqlx + 原生 SQL
```

**讲解要点：**
- Go 项目最重要的是错误处理约定 — Claude 经常忽略 error
- "接口在使用方定义" 这条 Go 惯例 Claude 经常违反
- "不要用 gorm" — Claude 默认倾向使用最流行的 ORM

---

### 范例 E：Rust 项目

```markdown
# LogProcessor — 日志处理引擎

## Commands
- `cargo run` — 运行程序
- `cargo test` — 运行测试
- `cargo clippy` — Lint 检查（必须零警告）
- `cargo fmt` — 格式化代码
- `cargo bench` — 运行性能基准测试

## Structure
- `src/lib.rs` — 库入口，公开 API
- `src/parser/` — 日志解析器
- `src/pipeline/` — 处理管道
- `src/output/` — 输出适配器
- `src/error.rs` — 错误类型定义（thiserror）
- `benches/` — 性能基准测试

## Conventions
- 错误处理：库代码用 thiserror，应用代码用 anyhow
- 永远不要在库代码中用 .unwrap()，用 ? 操作符
- .expect() 只在逻辑上不可能失败时使用，必须写原因
- 敏感数据用 secrecy::Secret<T> 包装，防止意外打印
- 所有 pub 函数必须有文档注释 (///)
- 性能关键路径避免堆分配，优先用 &str 而非 String

## Critical
- 不要用 .clone() 逃避借用检查 → 思考正确的所有权设计
- 不要用 Rc/Arc 除非确实需要共享所有权
- 不要用 Box<dyn Error> → 用 thiserror 定义具体错误类型
- 编译警告 = 错误，提交前必须 cargo clippy 零警告

## References
- @docs/error-catalog.md — 所有错误类型定义
- @docs/pipeline-design.md — 管道架构说明
```

**讲解要点：**
- Rust 的编译器是天然的代码审查员 — CLAUDE.md 的重点是**设计决策**而非语法
- `.unwrap()` 和 `.clone()` 是 Claude 写 Rust 时的两大恶习
- Rust 项目的 CLAUDE.md 可以更短，因为编译器会兜底

---

## 3. 反面案例：常见的 7 个致命错误

### 错误 1：信息过载（最常见）

```markdown
❌ 错误示范（200+ 行，节选）：

# MyProject

## 关于项目
这是一个2023年启动的项目，最初用JavaScript编写，后来在2024年Q2迁移到了TypeScript。
项目的目标是为中小企业提供客户关系管理解决方案。我们的��队有5名开发者，
使用Scrum方法论，每两周一个Sprint...

## 编码规范
- 使用 const 而非 let（除非需要重新赋值）
- 使用箭头函数
- 使用模板字符串而非字符串拼接
- 使用解构赋值
- 使用 async/await 而非 .then()
- 变量命名用 camelCase
- 常量用 UPPER_SNAKE_CASE
- 类名用 PascalCase
- 文件名用 kebab-case（错了，有些用 PascalCase）
- 缩进用2个空格
- 行尾不要分号（等等，有些文件有分号）
- 字符串用单引号（双引号也行）
...（还有 150 行）
```

**为什么错：**
- 项目历史 Claude 不需要知道
- "使用 const" "使用箭头函数" — 这些是 JS/TS 默认，不需要写
- 自相矛盾（分号/无分号、单引号/双引号）让 Claude 更困惑
- 200+ 行导致后半部分被忽略

```markdown
✅ 修正后（精简到关键差异）：

# CRM Platform

## Commands
- `pnpm dev` — 启动开发服务器
- `pnpm test` — 运行 vitest

## Conventions
- Prettier 已配置（2空格、无分号、单引号），不需要手动关心格式
- 组件文件 PascalCase，其他文件 camelCase
- 状态管理用 Zustand，不用 Redux
- API 请求走 src/lib/api.ts 封装
```

---

### 错误 2：模糊指令

```markdown
❌ "注意代码质量"
❌ "写好测试"
❌ "遵循最佳实践"
❌ "保持代码整洁"
❌ "注意性能"

✅ "函数不超过 50 行，超过则拆分"
✅ "每个 service 方法至少 3 个测试：正常路径、参数校验失败、依赖异常"
✅ "数据库查询必须有索引支撑，禁止全表扫描"
```

---

### 错误 3：没有 Commands 段

```markdown
❌ 缺少 Commands 段

Claude 不知道怎么运行你的项目：
- 猜测 npm start → 实际是 pnpm dev
- 猜测 npm test → 实际是 pnpm vitest run
- 猜测 python main.py → 实际是 uv run uvicorn src.main:app
结果：Claude 花大量 token 试错，甚至跑不起来
```

---

### 错误 4：把 CLAUDE.md 当 README 写

```markdown
❌ 包含安装说明、API 文档、部署流程、变更日志...

CLAUDE.md ≠ README.md
- README 是给人类新人看的完整文档
- CLAUDE.md 是给 AI 看的精简约定
- Claude 已经会 npm install，不需要你教
- 部署流程 Claude 不需要知道（除���你要它帮忙部署）
```

---

### 错误 5：从不更新

```markdown
❌ CLAUDE.md 写了之后再没改过

正确做法：每次 Claude 犯错，问自己
→ "这个错误是否可以通过在 CLAUDE.md 加一行来预防？"
→ 如果是 → 加进 Critical 段
→ 如果不是（偶发错误）→ 不用加

CLAUDE.md 应该像代码一样迭代演进
```

---

### 错误 6：在 CLAUDE.md 里写代码片段

```markdown
❌ 错误示范：把 50 行代码粘贴进 CLAUDE.md 作为"参考"

这样做的问题：
- 占用大量宝贵的上下文空间
- 代码变化后 CLAUDE.md 里的副本容易过时
- Claude 更擅长阅读实际源文件

✅ 正确做法：用 @ 引用

## 参考
- 新建 service 时参考 @src/services/userService.ts 的模式
- 新建路由时参考 @src/api/routes/users.ts 的模式
```

**唯一例外：** 非常短（3-5行）的模式模板，且该模式在项目中无现有范例可参考

---

### 错误 7：全局 CLAUDE.md 写项目专属内容

```markdown
❌ ~/.claude/CLAUDE.md 中写：
"本项目用 React + Zustand"
"数据库用 PostgreSQL"

问题：全局 CLAUDE.md 会加载到你所有项目中，造成干扰

✅ 全局 CLAUDE.md 只放个人偏好：
- 回复用中文
- commit message 用 Conventional Commits 格式
- 优先使用函数式编程风格
- 不要自动提交，先让我审查

✅ 项目专属内容放在项目级 CLAUDE.md 中
```

---

## 4. 渐进式改造：从 Level 0 到 Level 4

### Level 0：裸奔（无 CLAUDE.md）

```
状态：项目中没有 CLAUDE.md
后果：
- Claude 每次会话都要重新"认识"你的项目
- 反复猜测技术栈、框架、代码风格
- 60% 的 Claude Code 支持工单来自这个阶段
```

### Level 1：基础版（10分钟搞定）

```markdown
# 项目名

## Commands
- `npm run dev`
- `npm run test`

## Conventions
- TypeScript strict mode
- 用 Zustand 不用 Redux
```

**效果：** 比裸奔提升 50% 一致性。Claude 至少知道怎么跑项目了。

### Level 2：标准版（30分钟搞定）

在 Level 1 基础上增加：
```markdown
## Structure
- `src/api/` — 路由
- `src/services/` — 业务逻辑
- `src/models/` — 数据模型

## Critical
- 不要用 .query()，用 select() + execute()
- Service 层不要导入 Request/Response

## References
- @docs/api-design.md — 设计 API 时参考
```

**效果：** 比 Level 1 再提升 30%。Claude 遵循你的架构分层了。

### Level 3：工程版（持续迭代）

在 Level 2 基础上增加：
- 子目录 CLAUDE.md（Monorepo）
- 自定义命令 `.claude/commands/`
- Hooks 自动化 `.claude/settings.json`

```
项目/
├── CLAUDE.md
├── .claude/
│   ├── settings.json          ← hooks + 权限
│   └── commands/
│       ├── review.md          ← /project:review
│       ├── test-this.md       ← /project:test-this
│       └── commit.md          ← /project:commit
├── packages/
│   ├── api/CLAUDE.md          ← API 专属规则
│   ├── web/CLAUDE.md          ← 前端专属规则
│   └── shared/CLAUDE.md       ← 共享包铁律
```

**效果：** 团队级一致性，新人（人类和 AI）都能快速上手。

### Level 4：自适应版（高阶玩法）

```markdown
## Critical（持续更新区）
<!-- 每次 Claude 犯错，在这里加一条 -->
- [2025-01-15] 不要把 middleware 写在 route 文件里，放 src/middleware/
- [2025-01-20] 测试 mock 不要 mock 整个模块，只 mock 外部依赖
- [2025-02-03] 分页参数用 cursor-based，不要用 offset-based
```

配合 Hooks 做硬门禁：
```jsonc
// .claude/settings.json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hook": "if echo \"$CLAUDE_BASH_COMMAND\" | grep -q 'git commit'; then npm run test || (echo 'Tests failed, commit blocked' && exit 1); fi"
      }
    ]
  }
}
```

**效果：** Claude 不可能提交破坏测试的代码，CLAUDE.md 随项目一起成长。

---

## 5. 高级技巧

### 技巧 1：渐进式引用（Progressive Disclosure）

**核心思想：** CLAUDE.md 像目录，详细内容放外部文档

```markdown
## References
- @docs/api-design.md — 读取条件：设计新 API 端点时
- @docs/database-schema.md — 读取条件：修改数据模型时
- @docs/auth-flow.md — 读取条件：涉及认证授权逻辑时
- @docs/testing-guide.md — 读取条件：编写或修改测试时
- @docs/deployment.md — 读取条件：修改 CI/CD 或部署配置时
```

**为什么这样做：**
- CLAUDE.md 保持精简（始终在上下文中）
- 详细文档按需加载（不浪费 token）
- Claude 会根据当前任务判断是否需要读取引用文档

### 技巧 2：模块级 CLAUDE.md

```
src/
├── CLAUDE.md                ← 项目级
├── components/
│   ├── CLAUDE.md            ← "组件必须用 forwardRef，必须导出 Props 类型"
│   └── ...
├── api/
│   ├── CLAUDE.md            ← "路由函数必须有 try-catch，错误走全局处理器"
│   └── ...
└── database/
    ├── CLAUDE.md            ← "所有查询必须有事务包裹，使用 select() 语法"
    └── ...
```

**加载规则：** Claude 操作某个文件时，会自动加���该文件所在目录及所有父目录的 CLAUDE.md。

### 技巧 3：CLAUDE.md 与自定义命令的配合

**CLAUDE.md 定义约定，命令模板引用约定：**

`.claude/commands/new-service.md`：
```markdown
创建一个新的 service 模块 $ARGUMENTS：

1. 先阅读 CLAUDE.md 中的 Conventions 段
2. 参考 @src/services/userService.ts 的模式
3. 创建 src/services/$ARGUMENTSService.ts
4. 创建对应测试 tests/services/$ARGUMENTSService.test.ts
5. 在 tests 中覆盖：正常路径、参数校验失败、依赖异常
6. 运行 pnpm test 确保通过
```

调用：`/project:new-service order`

### 技巧 4：用 MUST / NEVER / ALWAYS 强化关键规则

```markdown
## Conventions
- 用 Zod 做校验                        ← 一般规则
- MUST: API 响应必须符合统一格式        ← 强制规则
- NEVER: 禁止在 service 层 import HTTP 对象 ← 禁止规则
- ALWAYS: 每次数据库 schema 变更后运行迁移  ← 始终规则
```

Claude 对 MUST/NEVER/ALWAYS 这些强调词的遵从率明显高于普通描述。但不要滥用——如果每一条都是 MUST，等于没有 MUST。

### 技巧 5：团队共建 CLAUDE.md 的 Git 工作流

```bash
# 每个人都可以提交改进
git checkout -b claude-md/add-testing-convention
# 编辑 CLAUDE.md，添加一条新约定
git commit -m "docs: add test mock convention to CLAUDE.md"
git push && gh pr create

# PR 模板
## 为什么添加这条规则？
Claude 在 PR #123 中错误地 mock 了整个数据库模块，
导致测试通过但实际逻辑有 bug。

## 规则内容
"测试 mock 只 mock 外部依赖（HTTP、数据库），不 mock 内部模块"

## 删除测试
如果删掉这条，Claude 是否会重复犯错？→ 是
```

---

## 6. 课堂练习与实战演练

### 练习 2.1：诊断与修复（20min）

**给学员一个"有问题的" CLAUDE.md，找出问题并修复：**

```markdown
# My Awesome Project v2.3.1

这是一个用React和Node.js构建的全栈应用。它最初是John在2022年创建的，
后来整个团队都参与了开发。我们使用敏捷方法论，每个sprint两周。

## 技术栈
React 18, Node.js 20, Express 4, MongoDB 7, Redis 7,
Docker, Kubernetes, AWS ECS, GitHub Actions,
Prettier, ESLint, Husky, lint-staged, Jest,
React Testing Library, Cypress, Storybook...

## 规范
- 用 const 和 let，不用 var
- 用 async/await
- 用箭头函数
- 组件用函数式
- 遵循 SOLID 原则
- 注意代码质量
- 写好注释
- 保持代码整洁
- 注意性能
- 写好测试

## 完整的用户认证流程代码示例
```javascript
// 以下是我们的认证中间件实现
const jwt = require('jsonwebtoken');
const User = require('../models/User');
// ... (50行代码)
```

## 部署流程
1. 先在本地运行测试
2. 提交代码到 feature 分支
3. 创建 PR 到 develop
4. CI 通过后合并
5. develop 合并到 main
6. 自动部署到 ECS
```

**任务：**
1. 列出这个 CLAUDE.md 的所有问题（至少 5 个）
2. 重写为不超过 40 行的有效版本

**参考答案要点：**
- 删除项目历史叙述
- 删除"用 const""用 async/await"等常识
- 删除"注意代码质量"等模糊指令
- 删除 50 行代码示例 → 改为 @引用
- 删除部署流程（Claude 不需要）
- 添加具体的 Commands 段
- 添加 Claude 容易犯错的 Critical 段

---

### 练习 2.2：从零编写（30min）

**每人为自己的真实项目编写 CLAUDE.md：**

```
检查清单：
□ 有 Commands 段，且命令可以直接复制运行
□ 有 Structure 段，只列关键目录
□ 有 Conventions 段，只写非默认约定
□ 有 Critical 段，至少 2 条 Claude 容易犯的错
□ 总行数 ≤ 80 行
□ 通过"删除测试"：每一行删掉后 Claude 都会犯错
□ 没有模糊指令（"注意质量""写好测试"等）
□ 没有内联代码块（用 @ 引用替代）
```

**同桌互审（10min）：**
- 互相阅读对方的 CLAUDE.md
- 能否在 2 分钟内理解项目的关键约定？
- 是否有冗余或模糊的内容？

---

### 练习 2.3：A/B 对比实验（30min）

**步骤：**
1. 准备一个简单的任务（如"添加一个用户列表 API"）
2. 在**没有 CLAUDE.md** 的情况下让 Claude 完成
3. 在**有 CLAUDE.md** 的情况下让 Claude 做同样的任务
4. 对比：

| 对比维度 | 无 CLAUDE.md | 有 CLAUDE.md |
|----------|-------------|-------------|
| 技术选型是否正确 | | |
| 代码风格是否一致 | | |
| 架构分层是否合理 | | |
| 错误处理是否符合规范 | | |
| 测试是否符合��求 | | |
| 需要人工修正的次数 | | |

---

### 练习 2.4：团队 CLAUDE.md 共建（20min，小组活动）

**场景：** 你的团队要统一所有项目的 CLAUDE.md 标准

**任务：** 小组讨论并产出一份《CLAUDE.md 编写规范》

```markdown
# 团队 CLAUDE.md 编写规范（模板）

## 必须包含
1. Commands — 至少包含 dev、test、lint 三个命令
2. Structure — 列出核心目录（不超过 10 个）
3. Conventions — 只写团队特有约定（3-10 条）

## 建议包含
4. Critical — Claude 反复犯的错误
5. References — @ 引用的详细文档

## 禁止包含
- 项目历史、团队介绍
- 语言/框架的基础常识
- 超过 5 行的代码片段
- 部署流程（除非 Claude 负责部署）
- 模糊的定性描述

## 质量标准
- 总行数 ≤ 80 行
- 每条规则通过"删除测试"
- 新人（人类或 AI）能在 3 分钟内理解核心约定
```

---

## 附录：CLAUDE.md 自查表（打印版）

```
┌───────────────────────────────────────────────────┐
│          CLAUDE.md 质量自查表                       │
├───────────────────────────────────────────────────┤
│                                                    │
│  结构完整性                                        │
│  □ 有 Commands 段                                  │
│  □ 有 Structure 段                                 │
│  □ 有 Conventions 段                               │
│  □ 有 Critical 或 References 段                    │
│                                                    │
│  精简度                                            │
│  □ 总行数 ≤ 80                                     │
│  □ 无项目历史/团队介绍                              │
│  □ 无语言基础常识                                   │
│  □ 无超过 5 行的代码块                              │
│  □ 每一行通过"删除测试"                             │
│                                                    │
│  可操作性                                          │
│  □ Commands 可直接复制运行                          │
│  □ 无模糊指令（"注意质量"等）                       │
│  □ 每条规则都有明确的"做/不做"                      │
│                                                    │
│  进阶                                              │
│  □ 用 @ 引用代替内联代码                            │
│  □ 用 MUST/NEVER 标记关键规则                       │
│  □ Critical 段记录 Claude 的高频错误                │
│  □ Monorepo 有子目录级 CLAUDE.md                    │
│                                                    │
└───────────────────────────────────────────────────┘
```
