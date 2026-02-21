import { FastifyRequest, FastifyReply } from 'fastify';
import crypto from 'node:crypto';
import { User } from '@prisma/client';
import { prisma } from '../db/prisma.js';

/**
 * MED-7: Basic token management (expiry & revocation)
 *
 * NOTE: This is a basic in-memory implementation suitable for a single-process
 * deployment. In production, tokens should be replaced with JWTs that carry
 * their own expiry (`exp` claim) and revocation should be backed by a shared
 * store (e.g. Redis) so that it works across multiple server instances.
 */

// ── Token revocation ───────────────────────────────────────────────────────
// Tokens added here via POST /api/v1/auth/revoke will be rejected on all
// subsequent requests until the server is restarted.
const revokedTokens = new Set<string>();

// ── Token issuance timestamps ──────────────────────────────────────────────
// Records the first time a token is seen. Tokens older than TOKEN_EXPIRY_HOURS
// are rejected. On server restart the map is empty, so every token gets a fresh
// window — acceptable for a static-token scheme.
const tokenFirstSeenAt = new Map<string, number>();

function getTokenExpiryMs(): number {
  const hours = parseInt(process.env.TOKEN_EXPIRY_HOURS || '720', 10);
  // Fallback to 720 hours (30 days) if the value is not a positive integer
  const safeHours = Number.isFinite(hours) && hours > 0 ? hours : 720;
  return safeHours * 60 * 60 * 1000;
}

/** Revoke a token so it can no longer be used. */
export function revokeToken(token: string): void {
  revokedTokens.add(token);
  // Also remove from the first-seen map so it cannot be re-used
  tokenFirstSeenAt.delete(token);
}

/** Check whether a token has been explicitly revoked. */
export function isTokenRevoked(token: string): boolean {
  return revokedTokens.has(token);
}

/** Exported for testing — clears all revocation and issuance state. */
export function _resetTokenState(): void {
  revokedTokens.clear();
  tokenFirstSeenAt.clear();
}

// ── Helpers ────────────────────────────────────────────────────────────────

function parseBearerToken(headerValue: string | undefined): string | null {
  if (!headerValue) {
    return null;
  }
  const [scheme, token] = headerValue.split(' ');
  if (scheme?.toLowerCase() !== 'bearer' || !token) {
    return null;
  }
  return token;
}

function getAllowedTokens(): string[] {
  const envTokens = process.env.API_AUTH_TOKENS?.split(',').map((value) => value.trim()).filter(Boolean) ?? [];
  const singleToken = process.env.API_AUTH_TOKEN?.trim();
  if (singleToken) {
    envTokens.push(singleToken);
  }
  return Array.from(new Set(envTokens));
}

function timingSafeMatch(candidate: string, expected: string): boolean {
  const left = Buffer.from(candidate);
  const right = Buffer.from(expected);
  if (left.length !== right.length) {
    return false;
  }
  return crypto.timingSafeEqual(left, right);
}

// ── Main middleware ────────────────────────────────────────────────────────

export async function authenticateDevice(
  request: FastifyRequest,
  reply: FastifyReply
): Promise<void> {
  const authHeader = request.headers.authorization;
  const token = parseBearerToken(authHeader);
  const allowedTokens = getAllowedTokens();

  if (allowedTokens.length === 0) {
    request.log.error('API auth is misconfigured. Set API_AUTH_TOKEN or API_AUTH_TOKENS.');
    return reply.status(500).send({
      error: 'Internal Server Error',
      message: 'Authentication is not configured',
    });
  }

  if (!token || !allowedTokens.some((value) => timingSafeMatch(token, value))) {
    return reply.status(401).send({
      error: 'Unauthorized',
      message: 'Invalid or missing bearer token',
    });
  }

  // ── MED-7: Check token revocation ──────────────────────────────────────
  if (isTokenRevoked(token)) {
    return reply.status(401).send({
      error: 'Unauthorized',
      message: 'Token has been revoked',
    });
  }

  // ── MED-7: Check token expiry ──────────────────────────────────────────
  const now = Date.now();
  if (!tokenFirstSeenAt.has(token)) {
    tokenFirstSeenAt.set(token, now);
  }
  const firstSeen = tokenFirstSeenAt.get(token)!;
  if (now - firstSeen > getTokenExpiryMs()) {
    return reply.status(401).send({
      error: 'Unauthorized',
      message: 'Token has expired. Please request a new token.',
    });
  }

  try {
    const deviceHeader = request.headers['x-device-id'];
    const deviceId = typeof deviceHeader === 'string' && deviceHeader.trim().length > 0
      ? deviceHeader.trim()
      : `token:${crypto.createHash('sha256').update(token).digest('hex').slice(0, 24)}`;

    // Find or create user by deviceId
    let user = await prisma.user.findUnique({
      where: { deviceId },
    });

    if (!user) {
      user = await prisma.user.create({
        data: { deviceId },
      });
    }

    // Attach user to request
    (request as FastifyRequest & { user: User }).user = user;
  } catch (error) {
    request.log.error(error, 'Authentication error');
    return reply.status(500).send({
      error: 'Internal Server Error',
      message: 'Failed to authenticate user',
    });
  }
}
