import { z, ZodError } from 'zod';

export const ShareLinkIdSchema = z.string().regex(/^[A-Za-z0-9_-]{10,21}$/, 'Invalid share link ID format');

/** Converts Zod errors to a sanitized list of field-level messages safe for API responses. */
export function sanitizeZodError(error: ZodError): { field: string; message: string }[] {
  return error.issues.map((issue) => ({
    field: issue.path.join('.') || 'body',
    message: issue.message,
  }));
}

export const SetPayloadSchema = z.object({
  reps: z.number().int().min(0),
  weight: z.number().min(0),
  unit: z.enum(['kg', 'lbs']),
  completed: z.boolean(),
});

export const ExercisePayloadSchema = z.object({
  name: z.string().min(1).max(200),
  sets: z.array(SetPayloadSchema).min(1),
  notes: z.string().max(1000).optional(),
});

export const WorkoutPayloadSchema = z.object({
  workoutName: z.string().min(1).max(200),
  date: z.string().datetime(),
  duration: z.number().int().min(0).max(86400), // Max 24 hours in seconds
  exercises: z.array(ExercisePayloadSchema).min(1),
  notes: z.string().max(2000).optional(),
});

export const CreateShareLinkSchema = z.object({
  payload: WorkoutPayloadSchema,
  expiresInDays: z.number().int().min(1).max(30).optional().default(7),
});

export const ReportPreferenceInputSchema = z.object({
  email: z.string().email().max(255),
  frequency: z.enum(['weekly', 'monthly', 'both', 'none']),
});

export const GenerateReportSchema = z.object({
  type: z.enum(['weekly', 'monthly']),
});
