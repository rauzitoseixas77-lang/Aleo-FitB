import { ReportPreference } from '@prisma/client';
import { customAlphabet } from 'nanoid';
import { prisma } from '../db/prisma.js';

const nanoid = customAlphabet('0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz', 16);

export async function setPreferences(
  userId: string,
  email: string,
  frequency: string
): Promise<ReportPreference> {
  const preference = await prisma.reportPreference.upsert({
    where: { userId },
    update: {
      email,
      frequency,
      updatedAt: new Date(),
    },
    create: {
      userId,
      email,
      frequency,
    },
  });

  return preference;
}

export async function getPreferences(
  userId: string
): Promise<ReportPreference | null> {
  const preference = await prisma.reportPreference.findUnique({
    where: { userId },
  });

  return preference;
}

export async function generateReport(
  type: 'weekly' | 'monthly',
  userId?: string
): Promise<{ jobId: string; status: string }> {
  const jobId = nanoid();

  // Stub implementation: In production, this would queue a job
  // to generate and email the report
  console.log(`[Report Service] Generating ${type} report`, {
    jobId,
    userId: userId || 'all users',
    timestamp: new Date().toISOString(),
  });

  // In a real implementation, you would:
  // 1. Queue a background job (e.g., Bull, BullMQ)
  // 2. Fetch workout data from the database
  // 3. Generate report (PDF, HTML, etc.)
  // 4. Send email via service (SendGrid, SES, etc.)

  return {
    jobId,
    status: 'queued',
  };
}
