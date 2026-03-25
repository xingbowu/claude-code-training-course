/**
 * 遗留代码示例 — Express 路由（故意写成旧风格）
 * 问题：回调地狱 + SQL 注入 + 无错误处理
 */

var express = require('express');
var router = express.Router();
var db = require('../services/database');

// SQL 注入漏洞：直接拼接用户输入
router.get('/users', function (req, res) {
  var search = req.query.search || '';
  var sql = "SELECT * FROM users WHERE name LIKE '%" + search + "%'";

  db.query(sql, function (err, results) {
    if (err) {
      console.log('Error: ' + err.message);
      res.status(500).send('Server Error');
      return;
    }
    res.json(results);
  });
});

// 回调地狱
router.post('/orders', function (req, res) {
  var userId = req.body.userId;
  var items = req.body.items;

  db.query(
    "SELECT * FROM users WHERE id = " + userId,
    function (err, users) {
      if (err) {
        console.log('Error: ' + err.message);
        res.status(500).send('Server Error');
        return;
      }
      if (users.length === 0) {
        res.status(404).send('User not found');
        return;
      }

      var total = 0;
      for (var i = 0; i < items.length; i++) {
        total += items[i].price * items[i].quantity;
      }

      db.query(
        "INSERT INTO orders (user_id, total, status) VALUES (" +
          userId + ", " + total + ", 'pending')",
        function (err, result) {
          if (err) {
            console.log('Error: ' + err.message);
            res.status(500).send('Server Error');
            return;
          }

          var orderId = result.insertId;

          // 嵌套第三层
          var insertCount = 0;
          for (var j = 0; j < items.length; j++) {
            db.query(
              "INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (" +
                orderId + ", " + items[j].productId + ", " +
                items[j].quantity + ", " + items[j].price + ")",
              function (err) {
                if (err) {
                  console.log('Error inserting item: ' + err.message);
                }
                insertCount++;
                if (insertCount === items.length) {
                  res.json({ orderId: orderId, total: total, status: 'pending' });
                }
              }
            );
          }
        }
      );
    }
  );
});

// 无参数校验
router.get('/users/:id', function (req, res) {
  db.query(
    "SELECT * FROM users WHERE id = " + req.params.id,
    function (err, results) {
      if (err) {
        res.status(500).send('Error');
        return;
      }
      res.json(results[0]);
    }
  );
});

module.exports = router;
