# ShopApp — 电商全栈应用

## Commands
- `pnpm dev` — 启动开发服务器（端口 3000）
- `pnpm test` — 运行 vitest 测试
- `pnpm lint` — ESLint 检查

## Structure
- `src/routes/` — Express API 路由（每个资源一个文件）
- `src/services/` — 业务逻辑层
- `src/models/` — 数据模型
- `tests/` — 测试文件，镜像 src 目录结构

## Conventions
- 用 Zod 做请求校验，不用 express-validator
- API 响应统一格式：`{ code: 0, data: ..., error?: string }`
- 状态码：200 成功、400 参数错误、404 未找到、500 内部错误
- 路由文件只做参数解析和响应，业务逻辑放 services/
- 错误处理：service 层 throw Error，路由层 try-catch 统一返回

## Critical
- 不要硬编码密钥/密码（用环境变量）
- 不要在路由层写业务逻辑
- 不要用 `any` 类型

## References
- @docs/api-design.md — 设计新接口时参考
- @docs/testing-guide.md — 写测试时参考
