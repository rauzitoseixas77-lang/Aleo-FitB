import Fastify from 'fastify';
import { healthRoutes } from '../src/routes/health.js';

describe('Health Routes', () => {
  const fastify = Fastify();

  beforeAll(async () => {
    await fastify.register(healthRoutes);
  });

  afterAll(async () => {
    await fastify.close();
  });

  it('GET /health should return 200 with status ok', async () => {
    const response = await fastify.inject({
      method: 'GET',
      url: '/health',
    });

    expect(response.statusCode).toBe(200);
    const body = JSON.parse(response.body);
    expect(body.status).toBe('ok');
    expect(body.version).toBeDefined();
    expect(body.timestamp).toBeDefined();
  });
});
