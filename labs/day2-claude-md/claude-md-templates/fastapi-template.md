# {{项目名}} — FastAPI 后端

## Commands
- `uv run uvicorn src.main:app --reload` — 开发服务器
- `uv run pytest` — 运行测试
- `uv run alembic upgrade head` — 执行数据库迁移

## Structure
- `src/main.py` — FastAPI 入口
- `src/api/routes/` — API 路由
- `src/services/` — 业务逻辑
- `src/models/` — SQLAlchemy ORM 模型
- `src/schemas/` — Pydantic v2 请求/响应模型

## Conventions
- 全部 async/await（AsyncSession）
- Pydantic v2 语法：@field_validator 不是 @validator
- 日志用 loguru，禁止 print() 和标准库 logging
- 数据库查询用 select() 语法，不用旧式 query()
- API 响应：{"code": 0, "data": ..., "message": "ok"}

## Critical
- 不要用 db.query(Model) → 用 select(Model) + await db.execute()
- 不要用 @validator → 用 @field_validator + @classmethod
- 不要同步调用数据库 → 所有 db 操作必须 await
- 不要在 service 层 import Request/Response
