import { FastifyInstance, FastifyRequest, FastifyReply } from 'fastify';
import { User } from '@prisma/client';
import { prisma } from '../db/prisma.js';
import { authenticateDevice } from '../middleware/auth.js';
import { getConfig } from '../services/llm/configCache.js';
import { createProvider } from '../services/llm/factory.js';
import { decrypt } from '../utils/encryption.js';
import {
  initSSEResponse,
  writeSSEChunk,
  writeSSEDone,
} from '../utils/sseParser.js';
import {
  ChatMessage,
  LLMConfigError,
  LLMRateLimitError,
  LLMProviderError,
} from '../services/llm/types.js';

// Per-device chat rate limit (30 requests/hour)
const deviceChatCounts = new Map<string, { count: number; resetAt: number }>();
const CHAT_RATE_LIMIT = 30;
const CHAT_RATE_WINDOW_MS = 60 * 60 * 1000; // 1 hour

function checkChatRateLimit(deviceId: string): { allowed: boolean; retryAfterSeconds?: number } {
  const now = Date.now();
  const entry = deviceChatCounts.get(deviceId);

  if (!entry || now >= entry.resetAt) {
    deviceChatCounts.set(deviceId, { count: 1, resetAt: now + CHAT_RATE_WINDOW_MS });
    return { allowed: true };
  }

  if (entry.count >= CHAT_RATE_LIMIT) {
    const retryAfterSeconds = Math.ceil((entry.resetAt - now) / 1000);
    return { allowed: false, retryAfterSeconds };
  }

  entry.count++;
  return { allowed: true };
}

// 30-day TTL for chat messages
const THIRTY_DAYS_MS = 30 * 24 * 60 * 60 * 1000;

async function pruneOldMessages(userId: string): Promise<void> {
  const cutoff = new Date(Date.now() - THIRTY_DAYS_MS);
  await prisma.chatMessage.deleteMany({
    where: {
      userId,
      createdAt: { lt: cutoff },
    },
  });
}

interface ChatBody {
  messages: Array<{ role: string; content: string }>;
  healthContext: string;
}

interface SummaryBody {
  type: 'daily' | 'weekly';
  healthContext: string;
}

export async function chatRoutes(fastify: FastifyInstance): Promise<void> {
  // POST /api/v1/chat — Streaming chat endpoint
  fastify.post(
    '/api/v1/chat',
    { preHandler: [authenticateDevice] },
    async (request: FastifyRequest, reply: FastifyReply) => {
      const user = (request as FastifyRequest & { user: User }).user;
      const body = request.body as ChatBody;

      if (!body.messages || !Array.isArray(body.messages) || body.messages.length === 0) {
        return reply.status(400).send({ error: 'messages array is required' });
      }

      // Rate limit check
      const rateCheck = checkChatRateLimit(user.deviceId);
      if (!rateCheck.allowed) {
        return reply
          .status(429)
          .header('Retry-After', String(rateCheck.retryAfterSeconds ?? 60))
          .send({
            error: 'Rate limited',
            message: `Too many requests. Try again in ${rateCheck.retryAfterSeconds} seconds.`,
          });
      }

      // Load config
      const config = await getConfig();
      if (!config || !config.apiKey) {
        return reply.status(503).send({
          error: 'Bot not configured',
          message: 'The AI assistant has not been configured yet.',
        });
      }

      // Decrypt API key
      let apiKey: string;
      try {
        apiKey = decrypt(config.apiKey);
      } catch {
        return reply.status(503).send({
          error: 'Configuration error',
          message: 'Failed to decrypt API key. Check admin settings.',
        });
      }

      // Build messages
      const llmMessages: ChatMessage[] = [];

      // System prompt + health context
      const systemContent = [config.systemPrompt, body.healthContext]
        .filter(Boolean)
        .join('\n\n---\n\n');
      if (systemContent) {
        llmMessages.push({ role: 'system', content: systemContent });
      }

      // User conversation messages
      for (const msg of body.messages) {
        if (msg.role === 'user' || msg.role === 'assistant') {
          llmMessages.push({ role: msg.role as 'user' | 'assistant', content: msg.content });
        }
      }

      // Stream response
      try {
        const provider = createProvider(config);
        initSSEResponse(reply);

        const chunks: string[] = [];
        for await (const chunk of provider.streamChat(llmMessages, config, apiKey)) {
          chunks.push(chunk);
          writeSSEChunk(reply, chunk);
        }
        writeSSEDone(reply);

        // Persist messages asynchronously (non-blocking)
        const lastUserMessage = body.messages.filter((m) => m.role === 'user').pop();
        const fullResponse = chunks.join('');

        if (lastUserMessage && fullResponse) {
          // Fire-and-forget persistence
          void (async () => {
            try {
              await prisma.chatMessage.createMany({
                data: [
                  { userId: user.id, role: 'user', content: lastUserMessage.content },
                  {
                    userId: user.id,
                    role: 'assistant',
                    content: fullResponse,
                    model: config.model,
                  },
                ],
              });
              // On-write prune
              await pruneOldMessages(user.id);
            } catch (err) {
              request.log.error(err, 'Failed to persist chat messages');
            }
          })();
        }
      } catch (err) {
        return handleLLMError(reply, err);
      }
    }
  );

  // POST /api/v1/summary — Streaming summary endpoint
  fastify.post(
    '/api/v1/summary',
    { preHandler: [authenticateDevice] },
    async (request: FastifyRequest, reply: FastifyReply) => {
      const user = (request as FastifyRequest & { user: User }).user;
      const body = request.body as SummaryBody;

      if (!body.type || !['daily', 'weekly'].includes(body.type)) {
        return reply.status(400).send({ error: 'type must be "daily" or "weekly"' });
      }

      // Rate limit check
      const rateCheck = checkChatRateLimit(user.deviceId);
      if (!rateCheck.allowed) {
        return reply
          .status(429)
          .header('Retry-After', String(rateCheck.retryAfterSeconds ?? 60))
          .send({
            error: 'Rate limited',
            message: `Too many requests. Try again in ${rateCheck.retryAfterSeconds} seconds.`,
          });
      }

      const config = await getConfig();
      if (!config || !config.apiKey) {
        return reply.status(503).send({
          error: 'Bot not configured',
          message: 'The AI assistant has not been configured yet.',
        });
      }

      let apiKey: string;
      try {
        apiKey = decrypt(config.apiKey);
      } catch {
        return reply.status(503).send({
          error: 'Configuration error',
          message: 'Failed to decrypt API key. Check admin settings.',
        });
      }

      const summaryPrompt =
        body.type === 'daily'
          ? 'Provide a concise daily health summary based on the following data. Focus on key metrics, recent trends, and actionable insights.'
          : 'Provide a comprehensive weekly health trends report based on the following data. Highlight patterns, improvements, and areas needing attention.';

      const llmMessages: ChatMessage[] = [
        {
          role: 'system',
          content: [config.systemPrompt, body.healthContext].filter(Boolean).join('\n\n---\n\n'),
        },
        { role: 'user', content: summaryPrompt },
      ];

      try {
        const provider = createProvider(config);
        initSSEResponse(reply);

        for await (const chunk of provider.streamChat(llmMessages, config, apiKey)) {
          writeSSEChunk(reply, chunk);
        }
        writeSSEDone(reply);
      } catch (err) {
        return handleLLMError(reply, err);
      }
    }
  );
}

function handleLLMError(reply: FastifyReply, err: unknown): FastifyReply {
  if (err instanceof LLMConfigError) {
    return reply.status(503).send({ error: 'Configuration error', message: err.message });
  }
  if (err instanceof LLMRateLimitError) {
    return reply
      .status(429)
      .header('Retry-After', String(err.retryAfterSeconds ?? 60))
      .send({ error: 'Rate limited', message: err.message });
  }
  if (err instanceof LLMProviderError) {
    return reply.status(502).send({ error: 'AI service error', message: err.message });
  }
  return reply.status(500).send({
    error: 'Internal error',
    message: 'An unexpected error occurred.',
  });
}
