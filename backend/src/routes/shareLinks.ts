import { FastifyInstance } from 'fastify';
import { ZodError } from 'zod';
import { authenticateDevice } from '../middleware/auth.js';
import { checkDeviceRateLimit } from '../middleware/deviceRateLimit.js';
import { createShareLink, resolveShareLink } from '../services/shareLinkService.js';
import { CreateShareLinkSchema, ShareLinkIdSchema, sanitizeZodError } from '../utils/validation.js';
import {
  CreateShareLinkRequest,
  ResolveShareLinkRequest,
  AuthenticatedRequest,
} from '../types.js';

export async function shareLinkRoutes(fastify: FastifyInstance): Promise<void> {
  // POST /api/v1/share-links - Create share link
  fastify.post<CreateShareLinkRequest>(
    '/api/v1/share-links',
    {
      preHandler: [authenticateDevice, checkDeviceRateLimit],
    },
    async (request, reply) => {
      try {
        const authRequest = request as AuthenticatedRequest;
        // Validate request body
        const validatedData = CreateShareLinkSchema.parse(request.body);

        const result = await createShareLink(
          authRequest.user.id,
          validatedData.payload,
          validatedData.expiresInDays
        );

        return reply.status(201).send({
          id: result.id,
          expiresAt: result.expiresAt.toISOString(),
          url: `/api/v1/share-links/${result.id}`,
        });
      } catch (error) {
        if (error instanceof ZodError) {
          request.log.warn({ zodErrors: error.issues }, 'Share link validation failed');
          return reply.status(400).send({
            error: 'Validation Error',
            message: 'Invalid request payload',
            details: sanitizeZodError(error),
          });
        }
        throw error;
      }
    }
  );

  // GET /api/v1/share-links/:id - Resolve share link
  fastify.get<ResolveShareLinkRequest>(
    '/api/v1/share-links/:id',
    async (request, reply) => {
      const { id } = request.params;

      const idResult = ShareLinkIdSchema.safeParse(id);
      if (!idResult.success) {
        return reply.status(400).send({
          error: 'Bad Request',
          message: 'Invalid share link ID format',
        });
      }

      const result = await resolveShareLink(id);

      if (!result) {
        return reply.status(404).send({
          error: 'Not Found',
          message: 'Share link not found or expired',
        });
      }

      return reply.send({
        payload: result.payload,
        createdAt: result.createdAt.toISOString(),
      });
    }
  );
}
