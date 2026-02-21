import Fastify, { FastifyInstance } from 'fastify';
import { shareLinkRoutes } from '../src/routes/shareLinks.js';
import { prisma, hasDatabase } from './setup.js';
import { WorkoutPayload } from '../src/types.js';

const describeDb = hasDatabase ? describe : describe.skip;

describeDb('Share Link Routes', () => {
  let fastify: FastifyInstance;
  let testDeviceId: string;
  let testUserId: string;
  const authHeader = {
    authorization: `Bearer ${process.env.API_AUTH_TOKEN || 'test-api-token'}`,
  };

  const validWorkoutPayload: WorkoutPayload = {
    workoutName: 'Test Workout',
    date: new Date().toISOString(),
    duration: 3600,
    exercises: [
      {
        name: 'Bench Press',
        sets: [
          { reps: 10, weight: 100, unit: 'kg', completed: true },
          { reps: 8, weight: 110, unit: 'kg', completed: true },
        ],
      },
    ],
  };

  beforeAll(async () => {
    fastify = Fastify();
    await fastify.register(shareLinkRoutes);

    // Create test user
    testDeviceId = `test-device-${Date.now()}`;
    const user = await prisma.user.create({
      data: { deviceId: testDeviceId },
    });
    testUserId = user.id;
  });

  afterAll(async () => {
    await fastify.close();
  });

  it('POST /api/v1/share-links with valid payload should return 201', async () => {
    const response = await fastify.inject({
      method: 'POST',
      url: '/api/v1/share-links',
      headers: {
        ...authHeader,
        'x-device-id': testDeviceId,
      },
      payload: {
        payload: validWorkoutPayload,
      },
    });

    expect(response.statusCode).toBe(201);
    const body = JSON.parse(response.body);
    expect(body.id).toBeDefined();
    expect(body.expiresAt).toBeDefined();
    expect(body.url).toContain(body.id);
  });

  it('POST /api/v1/share-links with invalid payload should return 400', async () => {
    const response = await fastify.inject({
      method: 'POST',
      url: '/api/v1/share-links',
      headers: {
        ...authHeader,
        'x-device-id': testDeviceId,
      },
      payload: {
        payload: {
          workoutName: '', // Invalid: empty string
          exercises: [], // Invalid: empty array
        },
      },
    });

    expect(response.statusCode).toBe(400);
    const body = JSON.parse(response.body);
    expect(body.error).toBe('Validation Error');
  });

  it('GET /api/v1/share-links/:id with existing link should return 200', async () => {
    // Create a share link first
    const createResponse = await fastify.inject({
      method: 'POST',
      url: '/api/v1/share-links',
      headers: {
        ...authHeader,
        'x-device-id': testDeviceId,
      },
      payload: {
        payload: validWorkoutPayload,
      },
    });

    const { id } = JSON.parse(createResponse.body);

    // Resolve the share link
    const response = await fastify.inject({
      method: 'GET',
      url: `/api/v1/share-links/${id}`,
    });

    expect(response.statusCode).toBe(200);
    const body = JSON.parse(response.body);
    expect(body.payload).toBeDefined();
    expect(body.payload.workoutName).toBe(validWorkoutPayload.workoutName);
    expect(body.createdAt).toBeDefined();
  });

  it('GET /api/v1/share-links/:id with expired link should return 404', async () => {
    // Create an expired share link
    const expiredLink = await prisma.sharedWorkout.create({
      data: {
        id: 'expired-link',
        userId: testUserId,
        payload: validWorkoutPayload as any,
        expiresAt: new Date(Date.now() - 86400000), // Expired yesterday
      },
    });

    const response = await fastify.inject({
      method: 'GET',
      url: `/api/v1/share-links/${expiredLink.id}`,
    });

    expect(response.statusCode).toBe(404);
    const body = JSON.parse(response.body);
    expect(body.error).toBe('Not Found');
  });

  it('GET /api/v1/share-links/:id with non-existent link should return 404', async () => {
    const response = await fastify.inject({
      method: 'GET',
      url: '/api/v1/share-links/non-existent-id',
    });

    expect(response.statusCode).toBe(404);
    const body = JSON.parse(response.body);
    expect(body.error).toBe('Not Found');
  });

  it('POST /api/v1/share-links without token should return 401', async () => {
    const response = await fastify.inject({
      method: 'POST',
      url: '/api/v1/share-links',
      headers: {
        'x-device-id': testDeviceId,
      },
      payload: {
        payload: validWorkoutPayload,
      },
    });

    expect(response.statusCode).toBe(401);
    const body = JSON.parse(response.body);
    expect(body.error).toBe('Unauthorized');
  });
});
