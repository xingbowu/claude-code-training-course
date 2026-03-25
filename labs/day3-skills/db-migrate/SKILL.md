---
name: db-migrate
description: |
  分析数据模型变更，生成并执行数据库迁移。
  必须手动调用 /db-migrate 触发（涉及数据库变更，有副作用）。
disable-model-invocation: true
allowed-tools:
  - Read
  - Grep
  - Glob
  - Write
  - Bash(npx prisma *)
  - Bash(uv run alembic *)
---

# 数据库迁移技能

## 流程

### 1. 检测 ORM 类型
- 搜索 `prisma/schema.prisma` → Prisma
- 搜索 `alembic/` 目录 → SQLAlchemy + Alembic
- 搜索 `knexfile` → Knex.js

### 2. 分析模型变更
- 对比当前模型文件和数据库状态
- 列出所有变更：新增字段、删除字段、修改类型、新增表

### 3. 生成迁移
**Prisma:**
```bash
npx prisma migrate dev --name <描述>
```

**Alembic:**
```bash
uv run alembic revision --autogenerate -m "<描述>"
uv run alembic upgrade head
```

### 4. 验证
- 检查生成的迁移文件是否正确
- 确认没有破坏性变更（如删除有数据的列）
- 如果有破坏性变更，警告用户并建议分步迁移

### 5. 安全检查
- 是否有 DROP COLUMN / DROP TABLE？需要确认
- 是否有 NOT NULL 新字段但没有默认值？
- 是否需要数据迁移脚本？
