import { FastifyRequest, FastifyReply } from 'fastify';
import { User } from '@prisma/client';

/**
 * MED-6: Per-device rate limiting
 *
 * In-memory rate limiter keyed by deviceId.
 * Complements the global IP-based rate limit (100 req/min) with a
 * per-device limit (60 req/min) to prevent a single device from
 * monopolising the shared IP budget.
 *
 * This runs after authenticateDevice has attached `request.user`.
 */

const DEVICE_MAX_REQUESTS = 60;
const DEVICE_WINDOW_MS = 60_000; // 1 minute

interface DeviceBucket {
  count: number;
  resetAt: number;
}

const deviceBuckets = new Map<string, DeviceBucket>();

// Periodic cleanup of expired entries every 5 minutes
const CLEANUP_INTERVAL_MS = 5 * 60_000;
let cleanupTimer: ReturnType<typeof setInterval> | null = null;

function ensureCleanupTimer(): void {
  if (cleanupTimer) return;
  cleanupTimer = setInterval(() => {
    const now = Date.now();
    for (const [key, bucket] of deviceBuckets) {
      if (bucket.resetAt <= now) {
        deviceBuckets.delete(key);
      }
    }
  }, CLEANUP_INTERVAL_MS);
  // Allow the process to exit even if the timer is still running
  if (cleanupTimer && typeof cleanupTimer === 'object' && 'unref' in cleanupTimer) {
    cleanupTimer.unref();
  }
}

/**
 * Check per-device rate limit. Must be called AFTER authenticateDevice
 * so that `request.user` is available.
 *
 * If the request is not authenticated (no user attached), this middleware
 * is a no-op — the IP-based global limiter still applies.
 */
export async function checkDeviceRateLimit(
  request: FastifyRequest,
  reply: FastifyReply
): Promise<void> {
  const user = (request as FastifyRequest & { user?: User }).user;
  if (!user) {
    // Not an authenticated request; nothing to throttle per-device
    return;
  }

  ensureCleanupTimer();

  const deviceId = user.deviceId;
  const now = Date.now();
  let bucket = deviceBuckets.get(deviceId);

  if (!bucket || bucket.resetAt <= now) {
    // Window expired or first request — start a new window
    bucket = { count: 1, resetAt: now + DEVICE_WINDOW_MS };
    deviceBuckets.set(deviceId, bucket);
    return;
  }

  bucket.count += 1;

  if (bucket.count > DEVICE_MAX_REQUESTS) {
    const retryAfterSecs = Math.ceil((bucket.resetAt - now) / 1000);
    reply.header('Retry-After', String(retryAfterSecs));
    return reply.status(429).send({
      error: 'Too Many Requests',
      message: `Per-device rate limit exceeded. Maximum ${DEVICE_MAX_REQUESTS} requests per minute. Try again in ${retryAfterSecs}s.`,
    });
  }
}

/** Exported for testing — clears all buckets and stops the cleanup timer. */
export function _resetDeviceRateLimiter(): void {
  deviceBuckets.clear();
  if (cleanupTimer) {
    clearInterval(cleanupTimer);
    cleanupTimer = null;
  }
}
