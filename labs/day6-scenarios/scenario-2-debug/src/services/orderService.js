/**
 * 订单服务 — 包含一个隐藏 Bug
 *
 * Bug：在高并发下，createOrder 中的 db.create 可能超时返回 undefined，
 * 但 processPayment 没有做空值检查就访问了 order.id
 */

const { processPayment } = require('./paymentService');

// 模拟数据库
const db = {
  orders: [],
  nextId: 1,

  async create(data) {
    // 模拟高并发下偶发的超时（10% 概率返回 undefined）
    if (Math.random() < 0.1) {
      return undefined; // Bug: 超时时返回 undefined 而非抛出错误
    }

    const order = {
      id: this.nextId++,
      ...data,
      status: 'pending',
      createdAt: new Date().toISOString(),
    };
    this.orders.push(order);
    return order;
  },

  async findById(id) {
    return this.orders.find((o) => o.id === id);
  },
};

async function createOrder(userId, items, paymentMethod) {
  // 计算总价
  const total = items.reduce((sum, item) => sum + item.price * item.quantity, 0);

  // 创建订单
  const order = await db.create({
    userId,
    items,
    total,
  });

  // Bug: 没有检查 order 是否为 undefined
  // 当 db.create 超时时，order 为 undefined，
  // processPayment 会访问 undefined.id 导致 TypeError
  const payment = await processPayment(order.id, total, paymentMethod);

  // 更新订单状态
  order.status = 'paid';
  order.paymentId = payment.id;

  return order;
}

async function getOrder(orderId) {
  const order = await db.findById(orderId);
  if (!order) {
    throw new Error(`Order ${orderId} not found`);
  }
  return order;
}

module.exports = { createOrder, getOrder, db };
