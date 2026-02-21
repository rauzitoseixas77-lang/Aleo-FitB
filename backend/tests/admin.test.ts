import Fastify from 'fastify';
import fastifyStatic from '@fastify/static';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { adminRoutes } from '../src/routes/admin.js';
import { hasDatabase } from './setup.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

function buildApp() {
  const fastify = Fastify();
  // Register static file serving for admin page
  fastify.register(fastifyStatic, {
    root: path.join(__dirname, '..', 'public'),
    prefix: '/admin/',
    decorateReply: true,
  });
  fastify.register(adminRoutes);
  return fastify;
}

describe('Admin Routes', () => {
  describe('POST /admin/login', () => {
    it('should return 401 for wrong password', async () => {
      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/admin/login',
        payload: { password: 'wrong-password' },
      });

      expect(response.statusCode).toBe(401);
      expect(JSON.parse(response.body).error).toBe('Invalid password');
      await app.close();
    });

    it('should return 200 and set session cookie for correct password', async () => {
      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/admin/login',
        payload: { password: process.env.ADMIN_PASSWORD },
      });

      expect(response.statusCode).toBe(200);
      expect(JSON.parse(response.body).ok).toBe(true);
      expect(response.headers['set-cookie']).toBeDefined();
      expect(response.headers['set-cookie']).toContain('aleo_admin_session=');
      await app.close();
    });

    it('should return 500 if ADMIN_PASSWORD not configured', async () => {
      const savedPassword = process.env.ADMIN_PASSWORD;
      delete process.env.ADMIN_PASSWORD;

      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/admin/login',
        payload: { password: 'anything' },
      });

      expect(response.statusCode).toBe(500);
      expect(JSON.parse(response.body).error).toContain('not configured');

      process.env.ADMIN_PASSWORD = savedPassword;
      await app.close();
    });

    it('should rate-limit login attempts (5 per minute)', async () => {
      const app = buildApp();
      await app.ready();

      // Exhaust rate limit with 5 failed attempts
      for (let i = 0; i < 5; i++) {
        await app.inject({
          method: 'POST',
          url: '/admin/login',
          payload: { password: 'wrong' },
        });
      }

      // 6th attempt should be rate-limited
      const response = await app.inject({
        method: 'POST',
        url: '/admin/login',
        payload: { password: 'wrong' },
      });

      expect(response.statusCode).toBe(429);
      await app.close();
    });
  });

  describe('Protected endpoints (require auth)', () => {
    it('GET /admin/api/config should return 401 without session', async () => {
      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'GET',
        url: '/admin/api/config',
      });

      expect(response.statusCode).toBe(401);
      await app.close();
    });

    it('GET /admin/api/stats should return 401 without session', async () => {
      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'GET',
        url: '/admin/api/stats',
      });

      expect(response.statusCode).toBe(401);
      await app.close();
    });

    it('PUT /admin/api/config should return 401 without session', async () => {
      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'PUT',
        url: '/admin/api/config',
        payload: { provider: 'openai' },
      });

      expect(response.statusCode).toBe(401);
      await app.close();
    });

    it('POST /admin/api/test should return 401 without session', async () => {
      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/admin/api/test',
      });

      expect(response.statusCode).toBe(401);
      await app.close();
    });
  });

  // Database-dependent tests
  const describeWithDB = hasDatabase ? describe : describe.skip;

  describeWithDB('Authenticated admin operations (requires DB)', () => {
    async function loginAndGetCookie(app: ReturnType<typeof buildApp>): Promise<string> {
      const loginRes = await app.inject({
        method: 'POST',
        url: '/admin/login',
        payload: { password: process.env.ADMIN_PASSWORD },
      });
      const cookieHeader = loginRes.headers['set-cookie'] as string;
      const match = cookieHeader.match(/aleo_admin_session=([^;]+)/);
      return `aleo_admin_session=${match![1]}`;
    }

    it('GET /admin/api/config should return config after login', async () => {
      const app = buildApp();
      await app.ready();
      const cookie = await loginAndGetCookie(app);

      const response = await app.inject({
        method: 'GET',
        url: '/admin/api/config',
        headers: { cookie },
      });

      expect(response.statusCode).toBe(200);
      const body = JSON.parse(response.body);
      expect(body.provider).toBeDefined();
      expect(body.model).toBeDefined();
      // API key should be masked
      expect(body.apiKey).toMatch(/^(••••••••|)$/);
      await app.close();
    });

    it('PUT /admin/api/config should update config', async () => {
      const app = buildApp();
      await app.ready();
      const cookie = await loginAndGetCookie(app);

      const response = await app.inject({
        method: 'PUT',
        url: '/admin/api/config',
        headers: { cookie },
        payload: {
          provider: 'openai',
          model: 'gpt-4o',
          temperature: 0.5,
          maxTokens: 4096,
        },
      });

      expect(response.statusCode).toBe(200);
      const body = JSON.parse(response.body);
      expect(body.provider).toBe('openai');
      expect(body.model).toBe('gpt-4o');
      expect(body.temperature).toBe(0.5);
      expect(body.maxTokens).toBe(4096);
      await app.close();
    });

    it('GET /admin/api/stats should return message stats', async () => {
      const app = buildApp();
      await app.ready();
      const cookie = await loginAndGetCookie(app);

      const response = await app.inject({
        method: 'GET',
        url: '/admin/api/stats',
        headers: { cookie },
      });

      expect(response.statusCode).toBe(200);
      const body = JSON.parse(response.body);
      expect(typeof body.totalMessages).toBe('number');
      await app.close();
    });
  });
});
