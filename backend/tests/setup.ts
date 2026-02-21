import { prisma } from '../src/db/prisma.js';

process.env.API_AUTH_TOKEN = process.env.API_AUTH_TOKEN || 'test-api-token';
process.env.ENCRYPTION_KEY = process.env.ENCRYPTION_KEY || 'a'.repeat(64);
process.env.ADMIN_PASSWORD = process.env.ADMIN_PASSWORD || 'test-admin-password';

export const hasDatabase = Boolean(process.env.DATABASE_URL);
const requireDatabaseTests = process.env.REQUIRE_DATABASE_TESTS === '1';

beforeAll(() => {
  if (requireDatabaseTests && !hasDatabase) {
    throw new Error('REQUIRE_DATABASE_TESTS=1 but DATABASE_URL is not set.');
  }
});

async function cleanDatabase(): Promise<void> {
  await prisma.chatMessage.deleteMany();
  await prisma.botConfig.deleteMany();
  await prisma.reportPreference.deleteMany();
  await prisma.sharedWorkout.deleteMany();
  await prisma.user.deleteMany();
}

// Clean up database before each test
beforeEach(async () => {
  if (!hasDatabase) {
    return;
  }
  await cleanDatabase();
});

// Clean up and disconnect after all tests
afterAll(async () => {
  if (!hasDatabase) {
    return;
  }
  await cleanDatabase();
  await prisma.$disconnect();
});

export { prisma };
