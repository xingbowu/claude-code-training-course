/**
 * 支付服务
 */

async function processPayment(orderId, amount, method) {
  // 模拟支付处理
  if (!orderId) {
    throw new TypeError("Cannot read properties of undefined (reading 'id')");
  }

  return {
    id: `pay_${Date.now()}`,
    orderId,
    amount,
    method,
    status: 'completed',
  };
}

module.exports = { processPayment };
