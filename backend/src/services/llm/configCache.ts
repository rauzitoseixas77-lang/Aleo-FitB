import { BotConfig } from '@prisma/client';
import { prisma } from '../../db/prisma.js';

let cached: BotConfig | null = null;

/** Get the active BotConfig from cache or DB. */
export async function getConfig(): Promise<BotConfig | null> {
  if (cached) return cached;

  const config = await prisma.botConfig.findFirst({
    where: { isActive: true },
  });

  if (config) {
    cached = config;
  }
  return config;
}

/** Invalidate the in-memory cache (call after admin save). */
export function invalidateConfigCache(): void {
  cached = null;
}

/** Exported for testing. */
export function _getCachedValue(): BotConfig | null {
  return cached;
}
