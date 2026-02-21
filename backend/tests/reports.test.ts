import Fastify, { FastifyInstance } from 'fastify';
import { reportRoutes } from '../src/routes/reports.js';
import { prisma, hasDatabase } from './setup.js';

const describeDb = hasDatabase ? describe : describe.skip;

describeDb('Report Routes', () => {
  let fastify: FastifyInstance;
  let testDeviceId: string;
  const authHeader = {
    authorization: `Bearer ${process.env.API_AUTH_TOKEN || 'test-api-token'}`,
  };

  beforeAll(async () => {
    fastify = Fastify();
    await fastify.register(reportRoutes);

    // Create test user
    testDeviceId = `test-device-${Date.now()}`;
    await prisma.user.create({
      data: { deviceId: testDeviceId },
    });
  });

  afterAll(async () => {
    await fastify.close();
  });

  it('POST /api/v1/report-preferences should return 200', async () => {
    const response = await fastify.inject({
      method: 'POST',
      url: '/api/v1/report-preferences',
      headers: {
        ...authHeader,
        'x-device-id': testDeviceId,
      },
      payload: {
        email: 'test@example.com',
        frequency: 'weekly',
      },
    });

    expect(response.statusCode).toBe(200);
    const body = JSON.parse(response.body);
    expect(body.email).toBe('test@example.com');
    expect(body.frequency).toBe('weekly');
    expect(body.id).toBeDefined();
    expect(body.createdAt).toBeDefined();
    expect(body.updatedAt).toBeDefined();
  });

  it('POST /api/v1/report-preferences with invalid email should return 400', async () => {
    const response = await fastify.inject({
      method: 'POST',
      url: '/api/v1/report-preferences',
      headers: {
        ...authHeader,
        'x-device-id': testDeviceId,
      },
      payload: {
        email: 'invalid-email',
        frequency: 'weekly',
      },
    });

    expect(response.statusCode).toBe(400);
    const body = JSON.parse(response.body);
    expect(body.error).toBe('Validation Error');
  });

  it('GET /api/v1/report-preferences should return 200', async () => {
    // Set preferences first
    await fastify.inject({
      method: 'POST',
      url: '/api/v1/report-preferences',
      headers: {
        ...authHeader,
        'x-device-id': testDeviceId,
      },
      payload: {
        email: 'test@example.com',
        frequency: 'monthly',
      },
    });

    // Get preferences
    const response = await fastify.inject({
      method: 'GET',
      url: '/api/v1/report-preferences',
      headers: {
        ...authHeader,
        'x-device-id': testDeviceId,
      },
    });

    expect(response.statusCode).toBe(200);
    const body = JSON.parse(response.body);
    expect(body.email).toBe('test@example.com');
    expect(body.frequency).toBe('monthly');
  });

  it('GET /api/v1/report-preferences without preferences should return 404', async () => {
    const newDeviceId = `test-device-no-prefs-${Date.now()}`;
    await prisma.user.create({
      data: { deviceId: newDeviceId },
    });

    const response = await fastify.inject({
      method: 'GET',
      url: '/api/v1/report-preferences',
      headers: {
        ...authHeader,
        'x-device-id': newDeviceId,
      },
    });

    expect(response.statusCode).toBe(404);
    const body = JSON.parse(response.body);
    expect(body.error).toBe('Not Found');
  });

  it('POST /api/v1/reports/generate should return 202', async () => {
    const response = await fastify.inject({
      method: 'POST',
      url: '/api/v1/reports/generate',
      headers: {
        ...authHeader,
        'x-device-id': testDeviceId,
      },
      payload: {
        type: 'weekly',
      },
    });

    expect(response.statusCode).toBe(202);
    const body = JSON.parse(response.body);
    expect(body.jobId).toBeDefined();
    expect(body.status).toBe('queued');
    expect(body.message).toContain('weekly report generation queued');
  });

  it('POST /api/v1/reports/generate with invalid type should return 400', async () => {
    const response = await fastify.inject({
      method: 'POST',
      url: '/api/v1/reports/generate',
      headers: {
        ...authHeader,
        'x-device-id': testDeviceId,
      },
      payload: {
        type: 'daily', // Invalid type
      },
    });

    expect(response.statusCode).toBe(400);
    const body = JSON.parse(response.body);
    expect(body.error).toBe('Validation Error');
  });

  it('POST /api/v1/reports/generate without token should return 401', async () => {
    const response = await fastify.inject({
      method: 'POST',
      url: '/api/v1/reports/generate',
      headers: {
        'x-device-id': testDeviceId,
      },
      payload: {
        type: 'weekly',
      },
    });

    expect(response.statusCode).toBe(401);
    const body = JSON.parse(response.body);
    expect(body.error).toBe('Unauthorized');
  });
});
