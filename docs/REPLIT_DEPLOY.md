# IronForge Backend - Replit Deployment Guide

This guide walks you through deploying the IronForge fitness app backend API on Replit.

## Prerequisites

- A Replit account (free or paid)
- A PostgreSQL database (Replit provides this, or use external services like Neon, Supabase, or Railway)
- Basic understanding of Node.js and environment variables

## Step 1: Create a Replit Project

1. Go to [Replit](https://replit.com) and sign in
2. Click **+ Create Repl**
3. Select **Import from GitHub** or **Node.js** template
4. If importing from GitHub:
   - Enter your repository URL
   - Set the root directory to `/backend`
5. Name your Repl (e.g., `ironforge-api`)
6. Click **Create Repl**

## Step 2: Configure Database

### Option A: Use Replit PostgreSQL (Recommended)

1. In your Repl, click on **Tools** > **Database**
2. Enable **PostgreSQL**
3. Copy the connection string provided
4. The format will be: `postgresql://username:password@host:port/database`

### Option B: Use External PostgreSQL Provider

Popular options:
- **Neon** (https://neon.tech) - Serverless PostgreSQL
- **Supabase** (https://supabase.com) - Open-source Firebase alternative
- **Railway** (https://railway.app) - Infrastructure platform

Get your `DATABASE_URL` from the provider and proceed to the next step.

## Step 3: Set Environment Secrets

In your Repl, go to **Tools** > **Secrets** (or the lock icon in the sidebar):

Add these secrets:

```
DATABASE_URL=postgresql://user:password@host:port/ironforge
PORT=3000
HOST=0.0.0.0
NODE_ENV=production
LOG_LEVEL=info
API_AUTH_TOKEN=replace-with-a-strong-token
CORS_ALLOWED_ORIGINS=https://app.example.com,https://admin.example.com
```

**Important**: Never commit secrets to your repository. Always use Replit Secrets.

## Step 4: Install Dependencies

In the Replit Shell, run:

```bash
npm install
```

This will install all dependencies listed in `package.json`.

## Step 5: Run Prisma Migrations

Generate the Prisma Client and create database tables:

```bash
npx prisma generate
npx prisma migrate deploy
```

If you're in development and want to create a new migration:

```bash
npm run migrate
```

This creates a migration file and applies it.

## Step 6: Build the Project

Compile TypeScript to JavaScript:

```bash
npm run build
```

This creates a `dist/` directory with compiled JavaScript files.

## Step 7: Test Locally

Before deploying, test the server:

```bash
npm run start
```

Or for development with auto-reload:

```bash
npm run dev
```

The server should start on `http://0.0.0.0:3000` (or the port you configured).

Test the health endpoint:

```bash
curl http://localhost:3000/health
```

Expected response:

```json
{
  "status": "ok",
  "version": "1.0.0",
  "timestamp": "2026-02-11T12:34:56.789Z"
}
```

## Step 8: Configure Replit Deployment

The `.replit` file in the backend directory configures how Replit runs your app:

```toml
run = "npm run start"
entrypoint = "src/server.ts"

[nix]
channel = "stable-24_05"

[env]
PATH = "/home/runner/$REPL_SLUG/node_modules/.bin:$PATH"

[deployment]
run = ["sh", "-c", "npm run build && npm run start"]
build = ["sh", "-c", "npm install && npx prisma generate && npm run build"]
```

This ensures:
- Dependencies are installed
- Prisma Client is generated
- TypeScript is compiled
- Server starts in production mode

## Step 9: Deploy to Production

### Deployment Types

Replit offers two deployment types:

#### 1. **Autoscale Deployments** (Recommended for APIs)

- Automatically scales based on traffic
- Always-on availability
- Better for production workloads
- Costs based on usage

To deploy:

1. Click **Deploy** in the Replit header
2. Select **Autoscale**
3. Configure resources (CPU, RAM)
4. Click **Deploy**

#### 2. **Reserved VM Deployments**

- Fixed resources
- Predictable pricing
- Good for consistent traffic

To deploy:

1. Click **Deploy** in the Replit header
2. Select **Reserved VM**
3. Choose your plan
4. Click **Deploy**

## Step 10: Verify Deployment

After deployment, Replit provides a public URL (e.g., `https://ironforge-api.username.repl.co`).

Test your deployed API:

```bash
curl https://your-repl-url.repl.co/health
```

Test authenticated endpoints:

```bash
# Create a share link
curl -X POST https://your-repl-url.repl.co/api/v1/share-links \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${API_AUTH_TOKEN}" \
  -H "X-Device-ID: test-device-123" \
  -d '{
    "payload": {
      "workoutName": "Morning Workout",
      "date": "2026-02-11T08:00:00Z",
      "duration": 3600,
      "exercises": [
        {
          "name": "Bench Press",
          "sets": [
            { "reps": 10, "weight": 100, "unit": "kg", "completed": true }
          ]
        }
      ]
    }
  }'

# Resolve a share link (use the ID from the response above)
curl https://your-repl-url.repl.co/api/v1/share-links/YOUR_LINK_ID
```

## Local Development Commands

### Run in development mode (with auto-reload)

```bash
npm run dev
```

### Run tests

```bash
npm test
```

Run CI-equivalent backend checks:

```bash
npm run lint
npm run test:ci
npm run build
```

### Run tests in watch mode

```bash
npm run test:watch
```

### Lint code

```bash
npm run lint
```

### Create a new migration

```bash
npm run migrate
```

### Generate Prisma Client

```bash
npm run generate
```

### Build for production

```bash
npm run build
```

### Start production server

```bash
npm run start
```

## Monitoring and Debugging

### View Logs

In Replit, check the **Console** tab to see server logs.

### Database Management

Use Prisma Studio to view and edit database records:

```bash
npx prisma studio
```

This opens a web interface at `http://localhost:5555`.

### Health Check Monitoring

Set up external monitoring (e.g., UptimeRobot, Pingdom) to ping:

```
https://your-repl-url.repl.co/health
```

This ensures your API is always running.

## Troubleshooting

### Error: "Cannot connect to database"

- Verify `DATABASE_URL` is set correctly in Secrets
- Ensure database is running and accessible
- Check firewall rules if using external database

### Error: "Port already in use"

- Change `PORT` in Secrets
- Or use Replit's default port assignment

### Error: "Prisma Client not generated"

Run:

```bash
npx prisma generate
```

### Error: "TypeScript compilation failed"

Check for syntax errors:

```bash
npm run build
```

Fix any errors shown, then rebuild.

### Rate Limiting Issues

The API has rate limiting (100 requests/minute). If you're hitting limits:

- Increase the limit in `src/server.ts`
- Or implement caching on the client side

## API Endpoints

### Health Check

```
GET /health
```

Returns API status and version.

### Share Links

```
POST /api/v1/share-links
```

Create a shareable workout link. Requires `Authorization: Bearer <API_AUTH_TOKEN>` header. `X-Device-ID` is optional but recommended for stable user mapping.

```
GET /api/v1/share-links/:id
```

Resolve a share link by ID.

### Report Preferences

```
POST /api/v1/report-preferences
```

Set email report preferences. Requires `Authorization: Bearer <API_AUTH_TOKEN>` header. `X-Device-ID` is optional but recommended for stable user mapping.

```
GET /api/v1/report-preferences
```

Get current report preferences. Requires `Authorization: Bearer <API_AUTH_TOKEN>` header. `X-Device-ID` is optional but recommended for stable user mapping.

### Report Generation

```
POST /api/v1/reports/generate
```

Trigger report generation (stub). Requires `Authorization: Bearer <API_AUTH_TOKEN>` header. `X-Device-ID` is optional but recommended for stable user mapping.

## Security Best Practices

1. **Never commit secrets** - Use Replit Secrets or environment variables
2. **Use HTTPS** - Replit provides this automatically
3. **Implement authentication** - The current implementation uses device ID; consider adding JWT or OAuth for production
4. **Rate limiting** - Already configured (100 req/min)
5. **Input validation** - Zod schemas validate all inputs
6. **CORS configuration** - Update `src/server.ts` to restrict origins in production

## Scaling Considerations

- **Database connection pooling** - Configure Prisma connection pool size
- **Caching** - Add Redis for caching frequent queries
- **Background jobs** - Implement a job queue (Bull, BullMQ) for report generation
- **CDN** - Use a CDN for static assets
- **Load balancing** - Replit Autoscale handles this automatically

## Support

For issues or questions:

- Check Replit documentation: https://docs.replit.com
- Review Fastify documentation: https://www.fastify.io
- Check Prisma documentation: https://www.prisma.io/docs

## Next Steps

1. Connect your iOS app to the deployed API
2. Implement proper authentication (JWT, OAuth)
3. Add email service for report generation (SendGrid, AWS SES)
4. Set up monitoring and alerting
5. Implement analytics and logging (Sentry, LogRocket)

Happy coding!
