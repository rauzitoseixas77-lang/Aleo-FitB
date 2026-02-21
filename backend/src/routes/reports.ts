import { FastifyInstance } from 'fastify';
import { ZodError } from 'zod';
import { authenticateDevice } from '../middleware/auth.js';
import { checkDeviceRateLimit } from '../middleware/deviceRateLimit.js';
import {
  setPreferences,
  getPreferences,
  generateReport,
} from '../services/reportService.js';
import {
  ReportPreferenceInputSchema,
  GenerateReportSchema,
  sanitizeZodError,
} from '../utils/validation.js';
import {
  SetReportPreferenceRequest,
  GenerateReportRequest,
  AuthenticatedRequest,
} from '../types.js';

export async function reportRoutes(fastify: FastifyInstance): Promise<void> {
  // POST /api/v1/report-preferences - Set email report preferences
  fastify.post<SetReportPreferenceRequest>(
    '/api/v1/report-preferences',
    {
      preHandler: [authenticateDevice, checkDeviceRateLimit],
    },
    async (request, reply) => {
      try {
        const authRequest = request as AuthenticatedRequest;
        // Validate request body
        const validatedData = ReportPreferenceInputSchema.parse(request.body);

        const preference = await setPreferences(
          authRequest.user.id,
          validatedData.email,
          validatedData.frequency
        );

        return reply.send({
          id: preference.id,
          email: preference.email,
          frequency: preference.frequency,
          createdAt: preference.createdAt.toISOString(),
          updatedAt: preference.updatedAt.toISOString(),
        });
      } catch (error) {
        if (error instanceof ZodError) {
          request.log.warn({ zodErrors: error.issues }, 'Report preference validation failed');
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

  // GET /api/v1/report-preferences - Get current preferences
  fastify.get(
    '/api/v1/report-preferences',
    {
      preHandler: [authenticateDevice, checkDeviceRateLimit],
    },
    async (request, reply) => {
      const authRequest = request as AuthenticatedRequest;
      const preference = await getPreferences(authRequest.user.id);

      if (!preference) {
        return reply.status(404).send({
          error: 'Not Found',
          message: 'No report preferences found',
        });
      }

      return reply.send({
        id: preference.id,
        email: preference.email,
        frequency: preference.frequency,
        createdAt: preference.createdAt.toISOString(),
        updatedAt: preference.updatedAt.toISOString(),
      });
    }
  );

  // POST /api/v1/reports/generate - Trigger report generation
  fastify.post<GenerateReportRequest>(
    '/api/v1/reports/generate',
    {
      preHandler: [authenticateDevice, checkDeviceRateLimit],
    },
    async (request, reply) => {
      try {
        const authRequest = request as AuthenticatedRequest;
        // Validate request body
        const validatedData = GenerateReportSchema.parse(request.body);

        const result = await generateReport(validatedData.type, authRequest.user.id);

        return reply.status(202).send({
          jobId: result.jobId,
          status: result.status,
          message: `${validatedData.type} report generation queued`,
        });
      } catch (error) {
        if (error instanceof ZodError) {
          request.log.warn({ zodErrors: error.issues }, 'Report generation validation failed');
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
}
