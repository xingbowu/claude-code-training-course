# My Awesome Project v2.3.1

这是一个用React和Node.js构建的全栈应用。它最初是John在2022年创建的，
后来整个团队都参与了开发。我们使用敏捷方法论，每个sprint两周。

## 技术栈
React 18, Node.js 20, Express 4, MongoDB 7, Redis 7,
Docker, Kubernetes, AWS ECS, GitHub Actions,
Prettier, ESLint, Husky, lint-staged, Jest,
React Testing Library, Cypress, Storybook...

## 规范
- 用 const 和 let，不用 var
- 用 async/await
- 用箭头函数
- 组件用函数式
- 遵循 SOLID 原则
- 注意代码质量
- 写好注释
- 保持代码整洁
- 注意性能
- 写好测试

## 完整的用户认证流程代码示例

```javascript
const jwt = require('jsonwebtoken');
const bcrypt = require('bcrypt');
const User = require('../models/User');

const SECRET = 'my-super-secret-key-12345';

async function login(req, res) {
  const { email, password } = req.body;
  const user = await User.findOne({ email });
  if (!user) return res.status(401).json({ error: 'Invalid' });
  const valid = await bcrypt.compare(password, user.password);
  if (!valid) return res.status(401).json({ error: 'Invalid' });
  const token = jwt.sign({ id: user._id, role: user.role }, SECRET, { expiresIn: '7d' });
  res.json({ token, user: { id: user._id, name: user.name, email: user.email } });
}

async function register(req, res) {
  const { name, email, password } = req.body;
  const exists = await User.findOne({ email });
  if (exists) return res.status(400).json({ error: 'Email taken' });
  const hash = await bcrypt.hash(password, 10);
  const user = await User.create({ name, email, password: hash });
  const token = jwt.sign({ id: user._id, role: 'user' }, SECRET, { expiresIn: '7d' });
  res.json({ token, user: { id: user._id, name: user.name, email: user.email } });
}

function authMiddleware(req, res, next) {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.status(401).json({ error: 'No token' });
  try {
    req.user = jwt.verify(token, SECRET);
    next();
  } catch (err) {
    res.status(401).json({ error: 'Invalid token' });
  }
}

module.exports = { login, register, authMiddleware };
```

## 部署流程
1. 先在本地运行测试
2. 提交代码到 feature 分支
3. 创建 PR 到 develop
4. CI 通过后合并
5. develop 合并到 main
6. 自动部署到 ECS

## 变更日志
- v2.3.1 (2024-01-15): 修复了登录页面的样式问题
- v2.3.0 (2024-01-10): 添加了用户头像上传功能
- v2.2.0 (2023-12-20): 重构了认证模块
- v2.1.0 (2023-12-01): 添加了搜索功能
...（还有50条）
