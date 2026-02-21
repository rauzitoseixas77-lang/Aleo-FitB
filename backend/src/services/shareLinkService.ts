import { Prisma } from '@prisma/client';
import { customAlphabet } from 'nanoid';
import { WorkoutPayload } from '../types.js';
import { prisma } from '../db/prisma.js';

const nanoid = customAlphabet('0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz', 12);

export async function createShareLink(
  userId: string,
  payload: WorkoutPayload,
  expiresInDays: number = 7
): Promise<{ id: string; expiresAt: Date }> {
  const id = nanoid();
  const expiresAt = new Date();
  expiresAt.setDate(expiresAt.getDate() + expiresInDays);

  const sharedWorkout = await prisma.sharedWorkout.create({
    data: {
      id,
      userId,
      payload: payload as unknown as Prisma.InputJsonValue,
      expiresAt,
    },
  });

  return {
    id: sharedWorkout.id,
    expiresAt: sharedWorkout.expiresAt,
  };
}

export async function resolveShareLink(id: string): Promise<{
  payload: WorkoutPayload;
  createdAt: Date;
} | null> {
  const sharedWorkout = await prisma.sharedWorkout.findUnique({
    where: { id },
  });

  if (!sharedWorkout) {
    return null;
  }

  // Check if expired
  if (sharedWorkout.expiresAt < new Date()) {
    return null;
  }

  return {
    payload: sharedWorkout.payload as unknown as WorkoutPayload,
    createdAt: sharedWorkout.createdAt,
  };
}
