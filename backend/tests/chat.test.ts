import Fastify from 'fastify';
import { chatRoutes } from '../src/routes/chat.js';
import { hasDatabase } from './setup.js';

function buildApp() {
  const fastify = Fastify();
  fastify.register(chatRoutes);
  return fastify;
}

describe('Chat Routes', () => {
  describe('POST /api/v1/chat — Authentication', () => {
    it('should return 401 without auth header', async () => {
      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/api/v1/chat',
        payload: {
          messages: [{ role: 'user', content: 'Hello' }],
          healthContext: 'test context',
        },
      });

      expect(response.statusCode).toBe(401);
      await app.close();
    });

    it('should return 401 with invalid bearer token', async () => {
      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/api/v1/chat',
        headers: {
          authorization: 'Bearer invalid-token',
          'x-device-id': 'test-device',
        },
        payload: {
          messages: [{ role: 'user', content: 'Hello' }],
          healthContext: 'test context',
        },
      });

      expect(response.statusCode).toBe(401);
      await app.close();
    });
  });

  // Database-dependent tests
  const describeWithDB = hasDatabase ? describe : describe.skip;

  describeWithDB('POST /api/v1/chat — Validation (requires DB)', () => {
    function buildAuthenticatedApp() {
      const app = buildApp();
      return app;
    }

    it('should return 400 for empty messages array', async () => {
      const app = buildAuthenticatedApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/api/v1/chat',
        headers: {
          authorization: `Bearer ${process.env.API_AUTH_TOKEN}`,
          'x-device-id': 'test-device-1',
        },
        payload: {
          messages: [],
          healthContext: 'test',
        },
      });

      expect(response.statusCode).toBe(400);
      const body = JSON.parse(response.body);
      expect(body.error).toContain('messages');
      await app.close();
    });

    it('should return 400 for missing messages field', async () => {
      const app = buildAuthenticatedApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/api/v1/chat',
        headers: {
          authorization: `Bearer ${process.env.API_AUTH_TOKEN}`,
          'x-device-id': 'test-device-2',
        },
        payload: {
          healthContext: 'test',
        },
      });

      expect(response.statusCode).toBe(400);
      await app.close();
    });

    it('should return 503 when no BotConfig exists', async () => {
      const app = buildAuthenticatedApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/api/v1/chat',
        headers: {
          authorization: `Bearer ${process.env.API_AUTH_TOKEN}`,
          'x-device-id': 'test-device-3',
        },
        payload: {
          messages: [{ role: 'user', content: 'Hello' }],
          healthContext: 'test context',
        },
      });

      expect(response.statusCode).toBe(503);
      const body = JSON.parse(response.body);
      expect(body.error).toContain('not configured');
      await app.close();
    });
  });

  describe('POST /api/v1/summary — Authentication', () => {
    it('should return 401 without auth header', async () => {
      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/api/v1/summary',
        payload: {
          type: 'daily',
          healthContext: 'test context',
        },
      });

      expect(response.statusCode).toBe(401);
      await app.close();
    });
  });

  describeWithDB('POST /api/v1/summary — Validation (requires DB)', () => {
    it('should return 400 for invalid summary type', async () => {
      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/api/v1/summary',
        headers: {
          authorization: `Bearer ${process.env.API_AUTH_TOKEN}`,
          'x-device-id': 'test-device-summary-1',
        },
        payload: {
          type: 'invalid',
          healthContext: 'test context',
        },
      });

      expect(response.statusCode).toBe(400);
      const body = JSON.parse(response.body);
      expect(body.error).toContain('type');
      await app.close();
    });

    it('should return 503 when no BotConfig exists for summary', async () => {
      const app = buildApp();
      await app.ready();

      const response = await app.inject({
        method: 'POST',
        url: '/api/v1/summary',
        headers: {
          authorization: `Bearer ${process.env.API_AUTH_TOKEN}`,
          'x-device-id': 'test-device-summary-2',
        },
        payload: {
          type: 'daily',
          healthContext: 'test context',
        },
      });

      expect(response.statusCode).toBe(503);
      await app.close();
    });
  });
});
