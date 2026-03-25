/**
 * 模拟数据库服务（内存实现，用于练习）
 * 使用回调风格 API（故意模拟旧代码）
 */

var users = [
  { id: 1, name: 'Alice', email: 'alice@example.com' },
  { id: 2, name: 'Bob', email: 'bob@example.com' },
  { id: 3, name: 'Charlie', email: 'charlie@example.com' },
];

var orders = [];
var orderItems = [];
var nextOrderId = 1;

function query(sql, callback) {
  // 模拟异步数据库查询
  setTimeout(function () {
    try {
      // 非常简陋的 SQL 解析（仅用于演示）
      if (sql.indexOf('SELECT') === 0 && sql.indexOf('users') > -1) {
        if (sql.indexOf('WHERE id =') > -1) {
          var idMatch = sql.match(/WHERE id = (\d+)/);
          if (idMatch) {
            var found = users.filter(function (u) {
              return u.id === parseInt(idMatch[1]);
            });
            callback(null, found);
          } else {
            callback(null, users);
          }
        } else if (sql.indexOf('LIKE') > -1) {
          var likeMatch = sql.match(/LIKE '%(.*)%'/);
          var searchTerm = likeMatch ? likeMatch[1] : '';
          var filtered = users.filter(function (u) {
            return u.name.toLowerCase().indexOf(searchTerm.toLowerCase()) > -1;
          });
          callback(null, filtered);
        } else {
          callback(null, users);
        }
      } else if (sql.indexOf('INSERT INTO orders') === 0) {
        var order = { insertId: nextOrderId++ };
        orders.push(order);
        callback(null, order);
      } else if (sql.indexOf('INSERT INTO order_items') === 0) {
        orderItems.push({});
        callback(null, { insertId: orderItems.length });
      } else {
        callback(null, []);
      }
    } catch (e) {
      callback(e);
    }
  }, 10);
}

module.exports = { query: query };
