const express = require('express');
const app = express();

app.get('/hello', (req, res) => {
  res.json({ message: 'Hello World' });
});

// 练习 1.4 的目标：让 Claude 添加这个接口
// app.get('/health', (req, res) => {
//   res.json({ status: 'ok', uptime: process.uptime() });
// });

const PORT = process.env.PORT || 3000;

if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Server running on http://localhost:${PORT}`);
  });
}

module.exports = app;
