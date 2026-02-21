import { FastifyInstance, FastifyRequest, FastifyReply } from 'fastify';
import crypto from 'node:crypto';
import { prisma } from '../db/prisma.js';
import { encrypt, decrypt } from '../utils/encryption.js';
import { invalidateConfigCache, getConfig } from '../services/llm/configCache.js';
import { createProvider } from '../services/llm/factory.js';
import { LLMConfigError } from '../services/llm/types.js';

// Session management
const sessions = new Map<string, { expiresAt: number }>();
const SESSION_DURATION_MS = 24 * 60 * 60 * 1000; // 24 hours
const SESSION_COOKIE = 'aleo_admin_session';

// Login rate limiting
const loginAttempts = new Map<string, { count: number; resetAt: number }>();
const MAX_LOGIN_ATTEMPTS = 5;
const LOGIN_WINDOW_MS = 60 * 1000; // 1 minute

function getClientIP(request: FastifyRequest): string {
  return (request.headers['x-forwarded-for'] as string)?.split(',')[0]?.trim() ?? request.ip;
}

function checkLoginRateLimit(ip: string): boolean {
  const now = Date.now();
  const entry = loginAttempts.get(ip);

  if (!entry || now >= entry.resetAt) {
    loginAttempts.set(ip, { count: 1, resetAt: now + LOGIN_WINDOW_MS });
    return true;
  }

  if (entry.count >= MAX_LOGIN_ATTEMPTS) {
    return false;
  }

  entry.count++;
  return true;
}

function createSession(): string {
  const sessionId = crypto.randomBytes(32).toString('hex');
  sessions.set(sessionId, { expiresAt: Date.now() + SESSION_DURATION_MS });
  return sessionId;
}

function validateSession(sessionId: string | undefined): boolean {
  if (!sessionId) return false;
  const session = sessions.get(sessionId);
  if (!session) return false;
  if (Date.now() >= session.expiresAt) {
    sessions.delete(sessionId);
    return false;
  }
  return true;
}

function getSessionFromCookies(request: FastifyRequest): string | undefined {
  const cookieHeader = request.headers.cookie;
  if (!cookieHeader) return undefined;
  const match = cookieHeader.match(new RegExp(`${SESSION_COOKIE}=([^;]+)`));
  return match?.[1];
}

function requireAdmin(request: FastifyRequest, reply: FastifyReply): boolean {
  const sessionId = getSessionFromCookies(request);
  if (!validateSession(sessionId)) {
    reply.status(401).send({ error: 'Unauthorized', message: 'Admin login required' });
    return false;
  }
  return true;
}

interface ConfigUpdateBody {
  provider?: string;
  model?: string;
  apiKey?: string;
  systemPrompt?: string;
  temperature?: number;
  maxTokens?: number;
  topP?: number;
  frequencyPenalty?: number;
  presencePenalty?: number;
  isActive?: boolean;
}

export async function adminRoutes(fastify: FastifyInstance): Promise<void> {
  // Serve admin HTML page
  fastify.get('/admin', async (_request: FastifyRequest, reply: FastifyReply) => {
    return reply.sendFile('admin.html');
  });

  // POST /admin/login
  fastify.post('/admin/login', async (request: FastifyRequest, reply: FastifyReply) => {
    const ip = getClientIP(request);
    if (!checkLoginRateLimit(ip)) {
      return reply.status(429).send({
        error: 'Too many login attempts. Try again in 1 minute.',
      });
    }

    const body = request.body as { password?: string };
    const adminPassword = process.env.ADMIN_PASSWORD;

    if (!adminPassword) {
      return reply.status(500).send({
        error: 'Admin password not configured on server.',
      });
    }

    if (!body.password || body.password !== adminPassword) {
      return reply.status(401).send({ error: 'Invalid password' });
    }

    const sessionId = createSession();
    const isProduction = process.env.NODE_ENV === 'production';

    reply
      .header(
        'Set-Cookie',
        `${SESSION_COOKIE}=${sessionId}; HttpOnly; ${isProduction ? 'Secure; ' : ''}SameSite=Strict; Path=/admin; Max-Age=${SESSION_DURATION_MS / 1000}`
      )
      .send({ ok: true });
  });

  // GET /admin/api/config
  fastify.get('/admin/api/config', async (request: FastifyRequest, reply: FastifyReply) => {
    if (!requireAdmin(request, reply)) return;

    let config = await prisma.botConfig.findUnique({ where: { id: 'default' } });
    if (!config) {
      // Create default config
      config = await prisma.botConfig.create({
        data: { id: 'default' },
      });
    }

    // Don't send the raw encrypted key — just indicate if it's set
    return reply.send({
      ...config,
      apiKey: config.apiKey ? '••••••••' : '',
      hasApiKey: !!config.apiKey,
    });
  });

  // PUT /admin/api/config
  fastify.put('/admin/api/config', async (request: FastifyRequest, reply: FastifyReply) => {
    if (!requireAdmin(request, reply)) return;

    const body = request.body as ConfigUpdateBody;
    const data: Record<string, unknown> = {};

    if (body.provider !== undefined) data.provider = body.provider;
    if (body.model !== undefined) data.model = body.model;
    if (body.systemPrompt !== undefined) data.systemPrompt = body.systemPrompt;
    if (body.temperature !== undefined) data.temperature = body.temperature;
    if (body.maxTokens !== undefined) data.maxTokens = body.maxTokens;
    if (body.topP !== undefined) data.topP = body.topP;
    if (body.frequencyPenalty !== undefined) data.frequencyPenalty = body.frequencyPenalty;
    if (body.presencePenalty !== undefined) data.presencePenalty = body.presencePenalty;
    if (body.isActive !== undefined) data.isActive = body.isActive;

    // Encrypt API key if provided (and not the masked placeholder)
    if (body.apiKey && body.apiKey !== '••••••••') {
      data.apiKey = encrypt(body.apiKey);
    }

    const config = await prisma.botConfig.upsert({
      where: { id: 'default' },
      update: data,
      create: { id: 'default', ...data },
    });

    // Invalidate cache so next chat request picks up new config
    invalidateConfigCache();

    return reply.send({
      ...config,
      apiKey: config.apiKey ? '••••••••' : '',
      hasApiKey: !!config.apiKey,
    });
  });

  // POST /admin/api/test — Test LLM connection
  fastify.post('/admin/api/test', async (request: FastifyRequest, reply: FastifyReply) => {
    if (!requireAdmin(request, reply)) return;

    const config = await getConfig();
    if (!config || !config.apiKey) {
      return reply.status(400).send({ error: 'No API key configured. Save config first.' });
    }

    let apiKey: string;
    try {
      apiKey = decrypt(config.apiKey);
    } catch {
      return reply.status(500).send({ error: 'Failed to decrypt API key.' });
    }

    try {
      const provider = createProvider(config);
      let response = '';
      for await (const chunk of provider.streamChat(
        [{ role: 'user', content: 'Say "Connection successful!" in exactly those words.' }],
        config,
        apiKey
      )) {
        response += chunk;
        if (response.length > 200) break; // Don't consume too many tokens
      }
      return reply.send({ ok: true, response: response.slice(0, 200) });
    } catch (err) {
      if (err instanceof LLMConfigError) {
        return reply.status(400).send({ error: err.message });
      }
      return reply.status(502).send({
        error: err instanceof Error ? err.message : 'Connection test failed',
      });
    }
  });

  // GET /admin/api/stats
  fastify.get('/admin/api/stats', async (request: FastifyRequest, reply: FastifyReply) => {
    if (!requireAdmin(request, reply)) return;

    const [messageCount, lastMessage] = await Promise.all([
      prisma.chatMessage.count(),
      prisma.chatMessage.findFirst({ orderBy: { createdAt: 'desc' } }),
    ]);

    return reply.send({
      totalMessages: messageCount,
      lastActivity: lastMessage?.createdAt ?? null,
    });
  });
}
