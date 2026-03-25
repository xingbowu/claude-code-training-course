# 场景 5 提示脚本

## 阶段 0：加锁 — Characterization Tests
```
这个项目没有测试。在做任何修改之前，我需要为核心 API 端点
添加 Characterization Tests（表征测试）。

Characterization Test 不是测"正确性"，而是记录"当前行为"：
- 发送请求，记录当前返回值
- 如果未来重构后行为改变，测试会失败

请为以下端点添加表征测试：
1. GET /api/users
2. GET /api/users?search=alice
3. GET /api/users/1
4. POST /api/orders（构造合法请求体）

运行测试确保全部通过。
```

## 阶段 1：安全修复
```
扫描代码，找出所有 SQL 注入漏洞：
1. 列出每个拼接 SQL 的位置（文件:行号��
2. 标注严重程度
3. 逐个修复：改为参数化查询
4. 每修复一个，运行表征测试确保行为不变

注意：database.js 是模拟实现，修复方式是把 query 接口改为
支持参数化调用：query(sql, params, callback)
```

## 阶段 2：回调 → async/await
```
将所有回调模式重构为 async/await：

1. 先把 database.js 的 query 函数改为返回 Promise
2. 然后将 legacy-routes.js 中的回调改为 async/await
3. 每改完一个路由，运行测试确保通过

不要改变任何 API 的外部行为（请求参数和响应格式不变）。
```

## 阶段 3：验证
```
所有重构完成后：
1. 运行完整测试套件
2. 对比重构前后的 API 行为是否一致
3. 列出这次重构消除了哪些安全风险
4. 建议下一步的现代化方向（如 TypeScript 迁移）
```
