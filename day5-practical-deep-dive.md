# Day 5 深度展开：真实场景实战与团队落地

> 本文档是培训课程 Day 5 第十二、十三、十四节的补充材料
> 包含：6 个真实场景实战剧本、踩坑全集与系统性调试法、
>       团队落地方案模板、治理框架、考核与跟踪

---

## 目录

1. [Day 5 的核心目标](#1-核心目标)
2. [场景一：接手陌生代码库](#2-场景一接手陌生代码库)
3. [场景二：生产 Bug 紧急排查](#3-场景二生产-bug-紧急排查)
4. [场景三：大规模重构与迁移](#4-场景三大规模重构与迁移)
5. [场景四：全栈功能开发（端到端）](#5-场景四全栈功能开发)
6. [场景五：遗留代码现代化](#6-场景五遗留代码现代化)
7. [场景六：新人用 Claude Code 入职一个项目](#7-场景六新人入职)
8. [踩坑全集：Top 15 高频问题与系统性解法](#8-踩坑全集)
9. [团队落地方案设计（小组工作坊）](#9-团队落地方案)
10. [AI 生成代码的治理框架](#10-治理框架)
11. [培训考核与后续跟踪](#11-考核与跟踪)

---

## 1. 核心目标

```
Day 1-4 你学会了"怎么用"
Day 5 你要学会"怎么用好"

今天的三个关键词：
┌─────────┐ ┌─────────┐ ┌─────────┐
│  实战感   │ │  避坑力   │ │  落地力   │
│ 真实场景  │ │ 知道什么  │ │ 从个人到  │
│ 不是玩具  │ │ 会出错    │ │ 团队规模  │
└─────────┘ └─────────┘ └─────────┘
```

### 今日时间表

| 时段 | 内容 | 时长 |
|------|------|------|
| 09:00 | 场景实战（6 选 3，分组进行） | 90min |
| 10:30 | ���息 | 15min |
| 10:45 | 踩坑全集 + 系统性调试法 | 45min |
| 11:30 | 团队落地方案设计（工作坊） | 45min |
| 12:15 | 方案展示 + 讲师点评 + 结业 | 30min |

---

## 2. 场景一：接手陌生代码库

### 背景设定

```
你刚加入一个新团队。面前是一个 8 万行的 TypeScript 全栈项目，
没有任何文档（README 是空的），前任开发者已经离职。
你的 Tech Lead 告诉你：
"下周要做一个新功能，这周先熟悉代码库。"
```

### 实战步骤（30min）

**第一步：全局鸟瞰（5min）**

```
提示：
"扫描整个项目，给我一个架构概览：
1. 项目用了什么技术栈（框架、数据库、包管理器）
2. 目录结构树（只列前两层）
3. 入口文件在哪里
4. 画一个 ASCII 架构图，标注数据流方向"
```

**预期产出：**
```
┌──────────┐    ┌──────────┐    ┌──────────┐
│  Next.js  │───▶│ Express  │───▶│ Postgres │
│  Frontend │◀───│   API    │◀───│   DB     │
└──────────┘    └──────────┘    └──────────┘
      │               │
      ▼               ▼
  React Query    Prisma ORM
```

**第二步：核心模块深潜（10min）**

```
提示：
"我需要理解用户认证模块：
1. 读取所有认证相关的文件（auth、login、session、token）
2. 画出认证流程图（从用户登录到获取 JWT 到路由守卫）
3. 列出所有中间件和它们的执行顺序
4. 这个模块有没有明显的安全隐患？"
```

**第三步：用提问验证理解（5min）**

```
提示：
"我来考考你对这个项目的理解，回答以下问题：
1. 如果我要添加一个新的 API 端点 GET /api/orders，需要创建哪些文件？
2. 数据库 migration 怎么跑？
3. 前端页面的路由是在哪里定义的？
4. 环境变量从哪里加载？"
```

**第四步：生成 CLAUDE.md（10min）**

```
提示：
"基于你对项目的理解，生成一份 CLAUDE.md 文件，包含：
1. Commands — 开发、测试、构建命令
2. Structure — 核心目录说明
3. Conventions — 项目中使用的编码约定（从现有代码推断）
4. Critical — 你在分析中发现的需要特别注意的地方

控制在 60 行以内。"
```

### 讲解要点

- **从宏观到微观**：先鸟瞰再深潜，避免一开始就陷入细节
- **让 Claude 画图**：ASCII 架构图、流程图比文字描述更直观
- **用提问验证**：不要盲信 Claude 的分析，用提问交叉验证
- **立即产出 CLAUDE.md**：第一天就应该创建，后续迭代完善

### 成功标准

```
□ 30 分钟内能说出项目的技术栈和核心架构
□ 知道如何运行项目、跑测试
□ 能指出 3 个关键模块的位置和作用
□ 产出了一份可用的 CLAUDE.md
```

---

## 3. 场景二：生产 Bug 紧急排查

### 背景设定

```
凌晨 2 点，你收到 PagerDuty 告警：
"订单服务 500 错误率飙升至 15%，影响用户下单"

Sentry 错误：
TypeError: Cannot read properties of undefined (reading 'id')
  at processPayment (/app/src/services/paymentService.ts:47:23)
  at createOrder (/app/src/services/orderService.ts:112:18)
  at POST /api/orders (/app/src/api/routes/orders.ts:34:5)
```

### 系统性调试法（The 5-Step Method）

**第一步：映射错误路径（5min）**

```
提示：
"我有一个生产错误，Stack Trace 如下：
[粘贴 Stack Trace]

请：
1. 读取 Stack Trace 中涉及的所有文件
2. 画出完整的调用链路图（从 HTTP 请求到错误点）
3. 标注哪一层出了问题
4. 不要急着修复，先帮我理解错误的完整路径"
```

**第二步：形成假设（3min）**

```
提示：
"基于代码分析，列出导致这个错误的所有可能原因，按概率排序：

格式：
1. [概率 高/中/低] 原因描述 — 证据
2. ...

只分析，不修复。"
```

**预期产出：**
```
1. [高] paymentService.processPayment 接收的 order 对象缺少 id 字段
   — 证据：orderService.ts:112 在创建订单后立即调用了 processPayment，
     但 Prisma 的 create 返回可能在高并发下超时返回 undefined

2. [中] 数据库连接池耗尽导致 create 操作返回 null
   — 证据：500 错误率突然飙升（非渐进式），可能是资源竞争

3. [低] 前端发送了畸形请求，缺少必要字段
   — 证据：但 Zod 校验应该会在路由层拦截
```

**第三步：写失败测试（5min）**

```
提示：
"基于最可能的假设（#1），编写一个失败的测试来复现这个 Bug：
- 模拟 Prisma create 超时返回 undefined 的情况
- 验证 processPayment 被调用时 order 确实为 undefined
- 这个测试现在应该失败（红色），因为我们还没修复"
```

**第四步：最小化修复（5min）**

```
提示：
"现在实施修复：
1. 只修复根因，不做任何额外重构
2. 在 orderService.ts 中添加空值检查
3. 添加适当的错误处理和日志
4. 修复后运行刚才写的测试，确保变绿
5. 运行完整测试套件，确保没有副作用"
```

**第五步：验证与复盘（5min）**

```
提示：
"修复已完成。帮我做最终检查：
1. 全局搜索是否有其他地方有同样的模式（未做空值检查就访问 .id）
2. 这类问题是否需要加一条 CLAUDE.md 规则来预防
3. 是否需要添加监控或告警来提前发现类似问题"
```

### 关键原则

```
┌──────────────────────────────────────────────┐
│        调试黄金法则                            │
│                                               │
│  1. 先理解，后修复  — 不要上来就改代码         │
│  2. 先假设，后验证  — 列出原因，逐个排除       │
│  3. 先测试，后修复  — 写失败测试，再让它变绿   │
│  4. 最小修复        — 只改必须改的，别顺手重构  │
│  5. 全局排查        — 同类问题可能还有其他实例  │
│                                               │
│  反模式：                                      │
│  ❌ "帮我修这个 Bug" — 太模糊                  │
│  ❌ 不看 Stack Trace 就猜原因                  │
│  ❌ 修完不跑测试                               │
│  ❌ 顺手重构周围代码（引入新风险）              │
└──────────────────────────────────────────────┘
```

---

## 4. 场景三：大规模重构与迁移

### 背景设定

```
Tech Lead 决定将项目从 Jest 迁移到 Vitest。
项目有 200 个测试文件，涉及：
- jest.config.js → vitest.config.ts
- 所有 jest.mock() → vi.mock()
- 所有 jest.fn() → vi.fn()
- 所有 expect(x).toMatchSnapshot() 需验证兼容性
- package.json 依赖更新

手动估计：3 人 × 5 天 = 15 人天
```

### 策略：分阶段 + 并行 + 门禁

**阶段 0：Characterization Tests（保命阶段）**

```
提示：
"在迁移之前，我需要确认当前所有测试都是通过的：
1. 运行 npx jest --ci 并记录结果
2. 列出所有测试文件和用例数量
3. 记录当前测试覆盖率
4. 这些数据将作为迁移后的验证基线"
```

> **Characterization Test = 迁移前的"快照"**
> 如果迁移后的测试结果和迁移前不一致，说明迁移引入了问题。

**阶段 1：基础设施迁移**

```
提示：
"/plan 将测试框架从 Jest 迁移到 Vitest。

第一阶段只做基础设施：
1. 创建 vitest.config.ts（参考当前 jest.config.js 的所有配置）
2. 更新 package.json：移除 jest 相关依赖，添加 vitest
3. 更新 tsconfig.json 的 types 字段
4. 不要改任何测试文件

完成后运行 pnpm install 确保依赖安装正确。"
```

**阶段 2：批量语法替换（用 /batch 或并行 Agent）**

```
提示：
"现在做语法替换。对 tests/ 目录下的所有文件：
1. jest.mock() → vi.mock()
2. jest.fn() → vi.fn()
3. jest.spyOn() → vi.spyOn()
4. jest.useFakeTimers() → vi.useFakeTimers()
5. jest.advanceTimersByTime() → vi.advanceTimersByTime()
6. 文件顶部添加 import { describe, it, expect, vi } from 'vitest'
7. 移除 @jest/globals 相关 import

每改完 10 个文件就运行 pnpm test 验证。"
```

**并行方案（200 个文件拆为 4 批）：**
```bash
#!/bin/bash
# migrate-tests-parallel.sh

# 把测试文件分为 4 批
find tests/ -name "*.test.ts" | split -n l/4 - /tmp/batch-

for batch_file in /tmp/batch-*; do
  files=$(cat "$batch_file" | tr '\n' ' ')
  git worktree add "/tmp/migrate-$(basename $batch_file)" -b "migrate-$(basename $batch_file)"
  (
    cd "/tmp/migrate-$(basename $batch_file)"
    claude -p "将以下测试文件从 Jest 语法迁移到 Vitest 语法：
    $files
    替换规则：jest.mock→vi.mock, jest.fn→vi.fn, jest.spyOn→vi.spyOn
    每个文件顶部添加 vitest import。
    改完后运行 pnpm test 验证。" \
      --dangerously-skip-permissions
  ) &
done

wait
echo "所有批次完成，开始合并..."
```

**阶段 3：验证与清理**

```
提示：
"迁移完成后的验证：
1. 运行 pnpm test 确认所有测试通过
2. 对比迁移前后的测试用例数量（应该一致）
3. 对比迁移前后的覆盖率（应该接近）
4. 搜索是否还有残留的 jest 引用
5. 删除 jest.config.js 和 jest 相关依赖
6. 更新 CLAUDE.md 中的测试命令"
```

### 迁移类任务的通用公式

```
┌──────────────────────────────────────────────┐
│  迁移公式                                     │
│                                               │
│  1. 基线快照  — 记录当前状态（测试数、覆盖率） │
│  2. 基础设施  — 先改配置，不改业务代码         │
│  3. 批量替换  — 机械式语法替换（可并行）       │
│  4. 逐步验证  — 每改 N 个文件就跑测试         │
│  5. 基线对比  — 最终结果 vs 初始快照           │
│  6. 清理残留  — 删旧依赖、更新文档             │
│                                               │
│  关键：每个阶段都可以独立部署到生产环境         │
└──────────────────────────────────────────────┘
```

### 常见迁移场景参考

| 迁移类型 | 估计手动时间 | Claude Code 时间 | 风险点 |
|----------|-------------|------------------|--------|
| Jest → Vitest | 15 人天 | 1-2 天 | 快照测试兼容性 |
| JS → TypeScript | 20 人天 | 3-5 天 | 隐式类型推断失败 |
| Class Component → Hooks | 10 人天 | 1-2 天 | useEffect 时序差异 |
| REST → GraphQL | 30 人天 | 5-7 天 | 查询复杂度和 N+1 |
| Monolith → Microservice | 60+ 人天 | 需人工设计边界 | 领域划分是核心 |

---

## 5. 场景四：全栈功能开发

### 背景设定

```
产品经理的需求：
"用户需要能够对商品发表评论，支持文字和评分（1-5星）。
需要审核功能，管理员可以隐藏不当评论。"
```

### 端到端开发流程（30min）

**第一步：/plan 设计方案**

```
提示：
"/plan 为电商平台添加商品评论功能：

需求：
- 用户可以对商品发表评论（文字 + 1-5 星评分）
- 每个用户每个商品只能评论一次
- 管理员可以隐藏/显示评论
- 商品详情页显示评论列表和平均评分
- 支持分页（每页 20 条）

请设计：
1. 数据模型（参考现有的 @src/models/ 模式）
2. API 接口（RESTful，参考现有的 @src/api/routes/）
3. 前端组件（参考现有的 @src/components/ 模式）
4. 需要修改的现有文件列表
5. 测试计划"
```

**预期方案产出：**
```
数据模型：
  Review {
    id, productId, userId, rating (1-5), content,
    isHidden, createdAt, updatedAt
  }
  唯一约束: (productId, userId)

API 接口：
  POST   /api/products/:id/reviews     — 发表评论
  GET    /api/products/:id/reviews     — 获取评论列表（分页）
  PATCH  /api/reviews/:id/visibility   — 管理员切换可见性
  GET    /api/products/:id/rating      — 获取平均评分

前端组件：
  ReviewForm      — 评论表单（星级选择 + 文本输入）
  ReviewList      — 评论列表（分页）
  ReviewCard      — 单条评论卡片
  StarRating      — 星级显示/选择组件
  AdminReviewPanel — 管理员审核面板

需要修改：
  - src/models/index.ts      — 导出新模型
  - src/api/routes/index.ts  — 注册新路由
  - src/pages/ProductDetail  — 集成评论组件
```

**第二步：分步实现（确认方案后）**

```
步骤 2a — 数据层：
"按照方案实现数据模型和数据库迁移。完成后运行迁移确认无误。"

步骤 2b — Service 层：
"实现 reviewService.ts，包含所有业务逻辑。
参考 @src/services/productService.ts 的模式。"

步骤 2c — API 层：
"实现 API 路由和控制器。参考 @src/api/routes/products.ts 的模式。
添加 Zod 请求校验。"

步骤 2d — 测试：
"为 reviewService 编写单元测试，覆盖：
- 正常发表评论
- 重复评论（应拒绝）
- 评分越界（应拒绝）
- 管理员切换可见性
- 分页逻辑
运行确保全部通过。"

步骤 2e — 前端：
"实现前端组件和页面集成。
使用 @tanstack/react-query 获取数据。
参考 @src/components/ 的组件模式。"

步骤 2f — 集成测试：
"用 curl 测试完整流程：
1. 创建评论 → 验证返回
2. 获取评论列表 → 验证数据
3. 管理员隐藏评论 → 验证不再显示
4. 获取平均评分 → 验证计算正确"
```

**第三步：提交**

```
"审查所有改动（git diff），确认无遗漏。
用 Conventional Commits 格式提交：feat(review): add product review system"
```

### 关键节奏

```
/plan（5min）→ 确认（2min）→ 数据层（5min）→ Service（5min）→
API（5min）→ 测试（5min）→ 前端（5min）→ 集成测试（3min）→ 提交（2min）

总计约 37min，关键在于：
- 每步完成后跑测试
- 用 Git commit 作为检查点（每步一个 commit）
- 不要跳步（先 Service 再 API，不要直接写 API）
```

---

## 6. 场景五：遗留代码现代化

### 背景设定

```
团队接手了一个 5 年前的 Express + JavaScript 项目：
- 纯 JavaScript，没有 TypeScript
- 回调嵌套（Callback Hell）
- 手动 SQL 拼接（有注入风险）
- 没有测试
- 3 万行代码
```

### 分阶段现代化策略

**阶段 0：加锁 — Characterization Tests**

```
提示：
"这个项目没有测试。在做任何修改之前，我需要为核心 API 端点
添加 Characterization Tests（表征测试）：

1. 读取 src/routes/ 下的所有路由文件
2. 列出所有 API 端点
3. 为每个端点编写集成测试：
   - 发送合法请求，记录当前返回值
   - 这些测试不判断"正确性"，只记录"当前行为"
   - 未来重构后，如果行为改变，测试会失败

先做 5 个最关键的端点。"
```

> **Characterization Test 是什么？**
>
> 传统测试："输入 A 应该返回 B"（你知道正确答案）
> Characterization 测试："输入 A **当前**返回 B"（你不确定 B 是否正确，但你要确保重构后仍然返回 B）
>
> 它的价值：给遗留代码加上"保险"，保证重构不改变行为。

**阶段 1：安全修复（最高优先级）**

```
提示：
"扫描整个项目，找出所有安全漏洞：
1. SQL 注入：手动拼接 SQL 字符串
2. XSS：未转义的用户输入
3. 硬编码密钥/密码
4. 不安全的依赖版本

对每个发现：
- 标注严重程度（Critical / High / Medium / Low）
- 给出修复建议
- 先修复所有 Critical 和 High

修复后运行 Characterization Tests 确保行为不变。"
```

**阶段 2：渐进式 TypeScript 迁移**

```
提示：
"将项目逐步迁移到 TypeScript：

Phase 2a — 基础设施：
1. 添加 tsconfig.json（allowJs: true, strict: false）
2. 将入口文件 app.js → app.ts
3. 确认项目仍然能运行

Phase 2b — 核心模块（每次一个目录）：
1. 先迁移 src/models/（最独立）
2. 然后 src/services/
3. 然后 src/routes/
4. 每个文件：.js → .ts，添加类型注解
5. 每改完一个目录运行测试

Phase 2c — 收紧类型：
1. tsconfig: strict: true
2. 修复所有类型错误
3. 用 Zod 替换手动参数校验"
```

**阶段 3：回调 → async/await**

```
提示：
"将所有回调模式重构为 async/await：

示例（迁移前）：
db.query('SELECT * FROM users', (err, results) => {
  if (err) return callback(err);
  processResults(results, (err, data) => {
    if (err) return callback(err);
    callback(null, data);
  });
});

示例（迁移后）：
const results = await db.query('SELECT * FROM users');
const data = await processResults(results);
return data;

每改完一个文件运行测试。"
```

**阶段 4：手动 SQL → ORM**

```
提示：
"将手动 SQL 替换为 Prisma ORM：

1. 分析现有 SQL 查询，推断数据库 Schema
2. 创建 prisma/schema.prisma
3. 运行 prisma db pull 验证 Schema
4. 逐文件替换：
   - db.query('SELECT * FROM users WHERE id = ?', [id])
   → await prisma.user.findUnique({ where: { id } })
5. 每改完一个文件运行测试

重点：确保 SQL 注入风险随替换一起消除。"
```

### 遗留代码现代化原则

```
┌──────────────────────────────────────────────────┐
│  遗留代码黄金法则                                  │
│                                                   │
│  1. 先加测试，后改代码  — 没测试就不改             │
│  2. 安全修复最优先      — SQL 注入不等人           │
│  3. 每次只改一层        — 配置→语言→异步→ORM      │
│  4. 每步可独立部署      — 不存在"半完成的迁移"     │
│  5. Feature Flag 过渡   — 新旧代码并行运行验证     │
│                                                   │
│  Claude Code 的优势：                              │
│  - 擅长模式识别和批量替换                          │
│  - 能看懂 5 年前的代码风格                         │
│  - 不会嫌代码丑、不会抱怨                          │
│  - 持续高效，不会因重复工作而疲劳                   │
│                                                   │
│  Claude Code 的局限：                              │
│  - 不理解业务上下文（需要你告诉它）                 │
│  - 可能过度重构（需要你约束范围）                   │
│  - 上下文窗口有限（大文件需要分段处理）             │
└──────────────────────────────────────────────────┘
```

---

## 7. 场景六：新人入职

### 背景设定

```
你是 Tech Lead。一名新工程师（小张）下周一入职。
你希望他第一天就能用 Claude Code 快速熟悉项目并做出第一个贡献。
```

### 新人 Onboarding 套件

**准备清单（你需要提前做）：**

```
项目/
├── CLAUDE.md                          ← 项目约定（Day 2 学的）
├── .claude/
│   ├── settings.json                  ← 权限 + Hooks（Day 3 学的）
│   ├── commands/
│   │   ├── get-started.md             ← 新人入门命令 ✨
│   │   ├── find-good-first-issue.md   ← 找适合新人的 Issue ✨
│   │   ├── review.md
│   │   └── commit.md
│   └── hooks/
│       ├── auto-format.sh
│       └── block-dangerous.sh
└── docs/
    ├── architecture.md                ← 架构文档
    ├── onboarding.md                  ← 入职指南
    └── glossary.md                    ← 业务术语表
```

**`/project:get-started` 命令：**

```markdown
你是一位耐心的导师，帮助新加入团队的工程师熟悉项目。

请执行以下步骤：

1. **项目概览**
   - 读取 CLAUDE.md，总结项目的核心信息
   - 读取 @docs/architecture.md，画一个简化的架构图
   - 用通俗语言解释"这个项目做什么、怎么做"

2. **环境验证**
   - 运行 pnpm install，确认依赖安装
   - 运行 pnpm dev，确认开发服务器能启动
   - 运行 pnpm test，确认测试能通过
   - 如果有错误，帮助诊断并修复

3. **代码地图**
   - 列出 5 个最重要的文件及其作用
   - 画出一个请求从前端到数据库的完整路径
   - 解释 @docs/glossary.md 中的核心业务术语

4. **第一个任务**
   - 读取 @docs/onboarding.md 找到推荐的第一个任务
   - 分析任务涉及的文件
   - 给出完成任务的步骤建议（不要直接实现）

最后，问新人是否有任何疑问。
```

**`/project:find-good-first-issue` 命令：**

```markdown
帮我在 GitHub Issue 列表中找到适合新人的任务：

1. 列出标记为 "good first issue" 或 "beginner" 的 open Issue
2. 对每个 Issue：
   - 分析涉及哪些文件和模块
   - 评估难度（简单 / 中等 / 有挑战）
   - 估计需要改动的代码量
3. 推荐最适合新人的 1-2 个 Issue
4. 为推荐的 Issue 提供实现思路
```

### 新人第一天的工作流

```
09:00  Clone 项目，运行 /project:get-started
09:30  阅读 Claude 生成的项目概览，提问不理解的地方
10:00  运行 /project:find-good-first-issue，选择一个任务
10:30  用 /plan 规划任务实现方案
11:00  分步实现（有 Claude Code 辅助）
12:00  午餐
13:00  继续实现 + 写测试
14:00  运行 /project:review 自审代码
14:30  提交 PR
15:00  和 Tech Lead 一对一回顾第一天

预期产出：
- 理解项目架构 ✅
- 环境能跑起来 ✅
- 提交第一个 PR ✅
```

---

## 8. 踩坑全集：Top 15 高频问题与系统性解法

### 按严重程度排列

#### Tier 1 — 致命级（立即影响效率）

| # | 问题 | 根因 | 解法 |
|---|------|------|------|
| 1 | **Claude 反复在同一个错误上打转** | 上下文被错误信息污染 | `/compact` 压缩或 `/clear` 重开；把正确方向写在新提示中 |
| 2 | **修了 A 破了 B** | 改动范围失控，没跑测试 | 每步改完跑测试；用 `git commit` 做检查点；出错时 `git stash` 回退 |
| 3 | **Token 费用不可控地飙升** | 无效迭代、上下文膨胀 | 先 /plan；分步执行；定期 /compact；/cost 监控 |

#### Tier 2 — 高频级（几乎每个人都会遇到）

| # | 问题 | 根因 | 解法 |
|---|------|------|------|
| 4 | **代码风格不一致** | 没有 CLAUDE.md 或约定不够明确 | 写好 CLAUDE.md 的 Conventions 段；配置 PostToolUse 自动格式化 |
| 5 | **Claude 用了错误的框架/库** | 上下文不足，Claude 默认用最流行的 | CLAUDE.md 中明确写"用 X 不用 Y" |
| 6 | **Claude 忽略你的指令** | 指令被过长的上下文淹没 | 关键约束放 CLAUDE.md（每次都加载）；或在提示开头用 MUST/NEVER 强调 |
| 7 | **文件越写越臃肿** | Claude 倾向在现有文件追加而非拆分 | 明确指示"如果文件超过 200 行，拆分到新文件" |
| 8 | **生成了不安全的代码** | 没有安全约束 | CLAUDE.md 加安全规则；PreToolUse Hook 拦截；配置自动 Lint |

#### Tier 3 — 中频级（特定场景会遇到）

| # | 问题 | 根因 | 解法 |
|---|------|------|------|
| 9 | **多人同时用 Claude 改同一文件** | 并发冲突 | 分 Feature Branch；用 Worktree 隔离 |
| 10 | **Claude 编辑了不该编辑的文件** | 权限过宽 | PreToolUse Hook 保护敏感文件；permissions deny 列表 |
| 11 | **CI 中 Claude 执行超时** | 任务太复杂或死循环 | 拆分任务；设置 timeout；用更简洁的提示 |
| 12 | **Claude 产生幻觉（引用不存在的 API/方法）** | 训练数据过时或上下文不足 | 用 `@` 指向实际文件；让 Claude 先 Read 再 Write |
| 13 | **/compact 后 Claude 忘记了关键上下文** | 压缩丢失了重要细节 | 关键信息放 CLAUDE.md（不会被压缩）；压缩前先 commit |

#### Tier 4 — 低频但致命

| # | 问题 | 根因 | 解法 |
|---|------|------|------|
| 14 | **Claude 删除了有用的代码** | Claude 认为代码"不需要"就删了 | 明确说"不要删除任何现有代码，只添加新代码"；Git 做检查点 |
| 15 | **迁移到一半上下文耗尽** | 大任务超过上下文窗口 | 拆分为独立子任务，每个子任务一个会话；用 Git commit 做接力 |

### 防御性工作流总结

```
每个任务开始前：
  □ CLAUDE.md 是否就绪？
  □ 是否需要 /plan 先规划？

每步改动后：
  □ 运行测试了吗？
  □ Git commit 了吗？

遇到问题时：
  □ 先 /compact，不行就 /clear
  □ 检查 CLAUDE.md 是否缺少相关约定
  □ 把正确方向明确写在新提示中

任务完成后：
  □ Claude 犯过的错是否需要加到 CLAUDE.md？
  □ 是否有可复用的命令值得加到 .claude/commands/？
```

---

## 9. 团队落地方案设计（工作坊）

### 工作坊流程（45min）

```
5min   讲师介绍方案模板
25min  各组填写方案（4-5 人一组）
15min  各组展示（每组 3min）+ 讲师点评
```

### 方案模板

每个小组填写以下模板，产出一份可执行的《Claude Code 团队落地方案》。

---

```markdown
# Claude Code 团队落地方案

## 团队信息
- 团队名称：_______________
- 团队规模：___ 人
- 技术栈：_______________
- 核心项目数量：___

## 一、基础设施（第 1 周完成）

### 1.1 CLAUDE.md
- [ ] 核心项目的 CLAUDE.md 已编写并提交
- [ ] 通过团队 Code Review
- [ ] 指定 CLAUDE.md 维护责任人：_______________

### 1.2 .claude/ 配置
- [ ] settings.json 权限基线（allow / deny 列表）
- [ ] 自动格式化 Hook（PostToolUse）
- [ ] 危险命令拦截 Hook（PreToolUse）
- [ ] 敏感文件保护 Hook（PreToolUse）

### 1.3 自定义命令
- [ ] /project:review — 代码审查
- [ ] /project:commit — 标准化提交
- [ ] /project:test-this — 生成测试
- [ ] （团队自定义）_______________
- [ ] （团队自定义）_______________

## 二、工作流集成（第 2-3 周完成）

### 2.1 Claude Code 适用场景矩阵
| 场景 | 是否使用 | 模型选择 | 备注 |
|------|---------|---------|------|
| 探索陌生代码 | □ 是 □ 否 | _________ | |
| 日常功能开发 | □ 是 □ 否 | _________ | |
| Bug 修复 | □ 是 □ 否 | _________ | |
| 代码审查 | □ 是 □ 否 | _________ | |
| 测试生成 | □ 是 □ 否 | _________ | |
| 文档生成 | □ 是 □ 否 | _________ | |
| 大规模重构 | □ 是 □ 否 | _________ | |

### 2.2 CI/CD 集成
- [ ] GitHub Action PR 自动审查
- [ ] Issue 自动分类
- [ ] 其他：_______________

### 2.3 MCP 集成
- [ ] GitHub MCP
- [ ] 数据库 MCP
- [ ] 其他：_______________

## 三、规范与安全（第 1 周制定）

### 3.1 权限策略
- 读取类操作：□ 自动允许 □ 逐次确认
- 文件编辑：□ 自动允许 □ 逐次确认
- Shell 命令：□ 自动允许 □ 逐次确认
- 敏感文件：□ 禁止编辑（列表：_______________）

### 3.2 代码审查流程
```
Claude 生成代码
    │
    ▼
Hook 自动格式化 + Lint
    │
    ▼
Claude /project:review 自审
    │
    ▼
人工 Code Review
    │
    ├── 关键模块（业务逻辑、安全）：资深工程师审
    └── 工具代码（测试、文档）：同行审
    │
    ▼
合并
```

### 3.3 禁止事项
- [ ] 禁止将 API Key / Token 写入 CLAUDE.md 或提示中
- [ ] 禁止让 Claude 直接操作生产环境
- [ ] 禁止跳过测试直接提交 Claude 生成的代码
- [ ] 其他：_______________

## 四、培训与推广（持续进行）

### 4.1 新人 Onboarding
- [ ] /project:get-started 命令已创建
- [ ] 新人第一天使用 Claude Code 探索项目
- [ ] 指派 Claude Code 导师（buddy）

### 4.2 知识共享
- [ ] 每周 15min "Claude Code Tips" 分享（轮流）
- [ ] 团队 Wiki 记录最佳实践和踩坑经验
- [ ] CLAUDE.md 月度 Review（添加新规则、删除过时规则）

### 4.3 推广指标
- [ ] 周活跃用户数：目标 ___% 团队成员
- [ ] PR 中 Claude Code 辅助占比：目标 ___%
- [ ] 单次 PR Review 时间变化：基线 ___ min，目标 ___ min

## 五、成本控制（持续监控）

### 5.1 模型使用策略
| 场景 | 模型 | 月预算 |
|------|------|--------|
| 日常编码 | Sonnet | $___/人 |
| 架构设计 | Opus | $___/人 |
| CI/CD | Sonnet | $___/月 |
| 总预算 | | $___/月 |

### 5.2 成本监控
- [ ] 设置每人每月 Token 上限
- [ ] 每周查看 /cost 统计
- [ ] 月度成本 Review

## 六、实施时间线

| 周次 | 里程碑 | 负责人 |
|------|--------|--------|
| 第 1 周 | CLAUDE.md + .claude/ 配置上线 | _______ |
| 第 2 周 | 全员完成培训，开始使用 | _______ |
| 第 3 周 | CI/CD + MCP 集成 | _______ |
| 第 4 周 | 复盘会，收集反馈，迭代方案 | _______ |
```

---

## 10. 治理框架

### AI 生成代码的审查分级制度

```
┌──────────────────────────────────────────────────────────┐
│                                                           │
│  Tier 1 — 严格审查（资深工程师 Review）                    │
│  ├── 认证/授权模块                                        │
│  ├── 支付/金融逻辑                                        │
│  ├── 数据加密/解密                                        │
│  ├── 用户敏感数据处理                                     │
│  └── 基础设施/部署配置                                    │
│                                                           │
│  Tier 2 — 标准审查（同行 Review + 自动测试）               │
│  ├── 业务逻辑                                             │
│  ├── API 端点                                             │
│  ├── 数据库查询                                           │
│  └── 前端交互逻辑                                         │
│                                                           │
│  Tier 3 — 轻量审查（自动扫描 + 抽查）                     │
│  ├── 单元测试                                             │
│  ├── 工具函数                                             │
│  ├── 配置文件                                             │
│  └── 文档                                                 │
│                                                           │
└──────────────────────────────────────────────────────────┘
```

### 团队准入检查清单

在团队全面采用 Claude Code 之前，确认以下条件：

```
技术准备：
□ 项目有自动化测试（覆盖率 > 60%）
□ 有 CI/CD Pipeline
□ 有代码格式化工具（Prettier/Black/gofmt）
□ 有 Linter（ESLint/Ruff/clippy）
□ 有 Git 分支管理策略

安全准备：
□ 敏感信息不在代码库中（.env gitignored）
□ 有依赖安全扫描（npm audit / dependabot）
□ 有 Secret 管理方案

团队准备：
□ CLAUDE.md 已编写
□ .claude/ 配置已就绪
□ 至少 1 人完成了完整培训
□ 代码审查流程已更新（纳入 AI 生成代码的审查）
```

### 合规与审计

```
对于有合规要求的团队（金融、医疗、政府等）：

1. 审计日志（Day 3 的 audit-log Hook）
   - 记录 Claude 的所有操作
   - 保存到安全的日志存储

2. 代码溯源
   - Git commit message 标注 AI 辅助：
     "feat: add review system (AI-assisted)"
   - 或使用 Co-authored-by 标记

3. 数据分类
   - 不在提示中包含 PII（个人身份信息）
   - 不在提示中包含密钥/凭证
   - 不在提示中包含客户数据

4. 模型版本记录
   - 记录使用的模型版本
   - 保留历史配置
```

---

## 11. 考核与跟踪

### 培训考核评分表

| 考核项 | 权重 | 评分标准 |
|--------|------|----------|
| CLAUDE.md 质量 | 20% | 精简度、可操作性、通过删除测试 |
| .claude/ 配置完整性 | 20% | Hooks + 权限 + 命令齐全可用 |
| 实战任务完成度 | 20% | 功能是否实现、测试是否通过 |
| 团队落地方案 | 30% | 方案的可执行性、覆盖完整性 |
| 课堂参与 | 10% | 分享、提问、小组协作 |

### 培训后 30 天跟踪计划

```
第 1 周（培训后立即）：
  □ 每人在真实项目中完成 1 个 Claude Code 辅助的任务
  □ 在团队 Slack 频道分享使用体验
  □ CLAUDE.md PR 完成合并

第 2 周：
  □ .claude/ 配置在所有核心项目统一上线
  □ 团队开始使用 /project:review 命令
  □ 收集第一批使用数据（PR 速度、Bug 率）

第 3 周：
  □ CI/CD 集成上线（如有计划）
  □ 新人 Onboarding 套件测试
  □ 第一批 CLAUDE.md 规则迭代

第 4 周：
  □ 团队复盘会（60min）
  □ 议题：
    - 哪些场景效果好 / 不好？
    - CLAUDE.md 需要补充什么？
    - 成本是否在预算内？
    - 是否有安全事件或风险？
  □ 产出：迭代后的团队落地方案 v2
```

### 持续改进指标

```
效率指标（每月 Review）：
  - PR 从创建到合并的平均时间
  - Bug 修复的平均响应时间
  - 代码审查的平均轮次
  - 新功能交付速度

质量指标（每月 Review）：
  - 生产 Bug 数量趋势
  - 测试覆盖率趋势
  - 代码审查中发现的问题数

成本指标（每月 Review）：
  - Claude Code API 费用
  - 每人每月平均消耗
  - 费用 vs 效率提升的 ROI
```

---

## 附录：Day 5 速查卡

```
┌──────────────────────────────────────────────────────┐
│              Day 5 实战速查卡                          │
├──────────────────────────────────────────────────────┤
│                                                       │
│  ─── 探索陌生代码库 ───                               │
│  全局鸟瞰 → 核心深潜 → 提问验证 → 生成 CLAUDE.md     │
│                                                       │
│  ─── 调试黄金法则 ───                                 │
│  映射错误路径 → 形成假设 → 写失败测试                 │
│  → 最小修复 → 全局排查                                │
│                                                       │
│  ─── 迁移公式 ───                                     │
│  基线快照 → 基础设施 → 批量替换 → 验证 → 清理         │
│                                                       │
│  ─── 全栈开发节奏 ───                                 │
│  /plan → 数据层 → Service → API → 测试 → 前端 → 提交  │
│  每步：跑测试 + Git commit                             │
│                                                       │
│  ─── 遗留代码现代化 ───                               │
│  加锁(表征测试) → 安全修复 → TS 迁移                  │
│  → async/await → ORM 替换                             │
│                                                       │
│  ─── 防御性工作流 ───                                 │
│  开始前：CLAUDE.md + /plan                             │
│  每步后：测试 + commit                                 │
│  出错时：/compact → /clear → 重述方向                  │
│  完成后：更新 CLAUDE.md + 复用命令                     │
│                                                       │
│  ─── 团队落地优先级 ───                               │
│  Week 1: CLAUDE.md + .claude/ 配置                    │
│  Week 2: 全员培训 + 开始使用                          │
│  Week 3: CI/CD + MCP 集成                             │
│  Week 4: 复盘 + 迭代                                  │
│                                                       │
└──────────────────────────────────────────────────────┘
```

---

## 附录：推荐资源

| 资源 | 链接 |
|------|------|
| Anthropic 团队使用 Claude Code | [PDF](https://www-cdn.anthropic.com/58284b19e702b49db9302d5b6f135ad8871e7658.pdf) |
| Claude Code 最佳实践综合指南 | [rosmur/claudecode-best-practices](https://github.com/rosmur/claudecode-best-practices) |
| 系统性调试技能 | [claude-code-showcase/systematic-debugging](https://github.com/ChrisWiles/claude-code-showcase) |
| 遗留代码现代化指南 | [Tribe AI](https://www.tribe.ai/applied-ai/legacy-code-modernization-with-claude-code-breaking-through-context-window-barriers) |
| 团队 Onboarding 18 条技巧 | [Medium](https://medium.com/@joe.njenga/18-proven-claude-code-onboarding-tips-for-teams-that-ship-faster-copy-them-now-7be8cdb871ce) |
| AI 生成代码治理框架 | [ArmorCode](https://www.armorcode.com/blog/ai-code-governance-addressing-hidden-risks-and-maturity-gaps) |
| Claude Code 生产力悖论 | [Collin Wilkins](https://collinwilkins.com/articles/claude-code-productivity-paradox) |
| 30 条团队使用技巧 | [getpushtoprod](https://getpushtoprod.substack.com/p/30-tips-for-claude-code-agent-teams) |
