import { FastifyInstance } from 'fastify';
import { authenticateDevice, revokeToken } from '../middleware/auth.js';
import { checkDeviceRateLimit } from '../middleware/deviceRateLimit.js';

export async function authRoutes(fastify: FastifyInstance): Promise<void> {
  /**
   * POST /api/v1/auth/revoke
   *
   * Revokes the bearer token used in the current request so that it can no
   * longer be used for authentication. The caller must be authenticated
   * (the token must still be valid at the time of the call).
   *
   * NOTE: This is an in-memory implementation. Revoked tokens are forgotten
   * on server restart. A production system should persist revoked tokens in
   * a shared store (e.g. Redis) or, better yet, use short-lived JWTs so
   * that explicit revocation is rarely needed.
   */
  fastify.post(
    '/api/v1/auth/revoke',
    {
      preHandler: [authenticateDevice, checkDeviceRateLimit],
    },
    async (request, reply) => {
      // The token has already been validated by authenticateDevice.
      // Extract it again so we can add it to the revoked set.
      const authHeader = request.headers.authorization;
      const token = authHeader?.split(' ')[1];

      if (!token) {
        // Should not happen because authenticateDevice would have rejected
        return reply.status(400).send({
          error: 'Bad Request',
          message: 'No token to revoke',
        });
      }

      revokeToken(token);

      return reply.send({
        message: 'Token has been revoked successfully',
      });
    }
  );
}
