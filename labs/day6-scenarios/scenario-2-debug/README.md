# 场景 2：生产 Bug 紧急排查

## 背景
凌晨告警：订单服务 500 错误率飙升至 15%。

## 错误信息
```
TypeError: Cannot read properties of undefined (reading 'id')
  at processPayment (src/services/paymentService.js:47:23)
  at createOrder (src/services/orderService.js:89:18)
  at POST /api/orders (src/routes/orders.js:34:5)
```

## 目标
- 在 25 分钟内定位根因并修复
- 写一个失败测试复现 Bug
- 修复后确保所有测试通过

## 提示脚本
见 `prompts.md`
