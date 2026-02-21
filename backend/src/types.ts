import { FastifyRequest } from 'fastify';
import { User } from '@prisma/client';

export interface SetPayload {
  reps: number;
  weight: number;
  unit: 'kg' | 'lbs';
  completed: boolean;
}

export interface ExercisePayload {
  name: string;
  sets: SetPayload[];
  notes?: string;
}

export interface WorkoutPayload {
  workoutName: string;
  date: string;
  duration: number;
  exercises: ExercisePayload[];
  notes?: string;
}

export interface ReportPreferenceInput {
  email: string;
  frequency: 'weekly' | 'monthly' | 'both' | 'none';
}

export interface AuthenticatedRequest extends FastifyRequest {
  user: User;
}

export interface CreateShareLinkRequest {
  Body: {
    payload: WorkoutPayload;
    expiresInDays?: number;
  };
}

export interface ResolveShareLinkRequest {
  Params: {
    id: string;
  };
}

export interface SetReportPreferenceRequest {
  Body: ReportPreferenceInput;
}

export interface GenerateReportRequest {
  Body: {
    type: 'weekly' | 'monthly';
  };
}
