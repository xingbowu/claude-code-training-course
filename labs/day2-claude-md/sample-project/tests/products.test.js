const { describe, it, expect } = require('vitest');
const request = require('supertest');
const app = require('../src/app');

describe('GET /api/products', () => {
  it('should return product list', async () => {
    const res = await request(app).get('/api/products');
    expect(res.status).toBe(200);
    expect(res.body.code).toBe(0);
    expect(res.body.data).toBeInstanceOf(Array);
  });

  it('should filter by category', async () => {
    const res = await request(app).get('/api/products?category=electronics');
    expect(res.body.data.every((p) => p.category === 'electronics')).toBe(true);
  });
});
