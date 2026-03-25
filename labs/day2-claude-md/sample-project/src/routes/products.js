const express = require('express');
const router = express.Router();
const { z } = require('zod');

const products = [
  { id: 1, name: 'Laptop', price: 999, category: 'electronics' },
  { id: 2, name: 'Book', price: 29, category: 'books' },
  { id: 3, name: 'Headphones', price: 199, category: 'electronics' },
];

const querySchema = z.object({
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().positive().max(100).default(10),
  category: z.string().optional(),
});

router.get('/', (req, res) => {
  const parsed = querySchema.safeParse(req.query);
  if (!parsed.success) {
    return res.status(400).json({ code: 400, error: parsed.error.message });
  }
  const { page, limit, category } = parsed.data;
  let filtered = products;
  if (category) {
    filtered = filtered.filter((p) => p.category === category);
  }
  const start = (page - 1) * limit;
  const paginated = filtered.slice(start, start + limit);
  res.json({ code: 0, data: paginated, total: filtered.length });
});

router.get('/:id', (req, res) => {
  const product = products.find((p) => p.id === Number(req.params.id));
  if (!product) {
    return res.status(404).json({ code: 404, error: 'Product not found' });
  }
  res.json({ code: 0, data: product });
});

module.exports = router;
