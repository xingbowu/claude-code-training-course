# {{项目名}} — Next.js 前端

## Commands
- `pnpm dev` — 开发服务器（端口 3000）
- `pnpm test` — vitest 测试
- `pnpm storybook` — 组件文档（端口 6006）

## Structure
- `src/app/` — App Router 页面和布局
- `src/components/ui/` — shadcn/ui 基础组件（不要修改）
- `src/components/biz/` — 业务组件
- `src/hooks/` — 自定义 hooks
- `src/lib/api/` — API 请求封装（@tanstack/react-query）
- `src/stores/` — Zustand 状态管理

## Conventions
- 服务端状态用 React Query，客户端状态用 Zustand，不用 Redux
- 默认 Server Component，只在需要交互时加 'use client'
- 样式只用 Tailwind，禁止 inline style 和 CSS Modules
- 所有 API 请求走 src/lib/api/ 封装，不要裸 fetch
- 图片用 next/image，禁止 <img>
- 表单用 react-hook-form + zod

## Critical
- 不要修改 src/components/ui/ 下的 shadcn 组件
- 不要用 Redux
- 不要裸写 fetch
