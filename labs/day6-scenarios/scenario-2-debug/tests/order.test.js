const { describe, it, expect } = require('vitest');
const { createOrder } = require('../src/services/orderService');

describe('createOrder', () => {
  it('should create order successfully', async () => {
    const order = await createOrder('user-1', [
      { name: 'Laptop', price: 999, quantity: 1 },
    ], 'credit_card');

    // 注意：这个测试大概率通过（90%），但偶尔会失败（10%）
    // 这正是 Bug 的表现
    expect(order).toBeDefined();
    expect(order.status).toBe('paid');
  });
});

// 练习目标：
// 1. 让 Claude 分析为什么这个测试偶尔失败
// 2. 写一个确定性的失败测试来复现 Bug
// 3. 修复 orderService.js 中的 Bug
// 4. 确保所有测试通过
