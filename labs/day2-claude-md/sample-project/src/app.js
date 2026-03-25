const express = require('express');
const app = express();

app.use(express.json());

const productRoutes = require('./routes/products');
app.use('/api/products', productRoutes);

const PORT = process.env.PORT || 3000;

if (require.main === module) {
  app.listen(PORT, () => console.log(`Server on :${PORT}`));
}

module.exports = app;
