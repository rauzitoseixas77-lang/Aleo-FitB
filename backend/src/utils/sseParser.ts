import { FastifyReply } from 'fastify';

/**
 * Parse a Server-Sent Events stream from a fetch Response.
 * Yields the raw `data:` payload strings (excluding the `data: ` prefix).
 */
export async function* parseSSEStream(
  response: Response
): AsyncGenerator<string> {
  const reader = response.body?.getReader();
  if (!reader) return;

  const decoder = new TextDecoder();
  let buffer = '';

  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;

      buffer += decoder.decode(value, { stream: true });
      const lines = buffer.split('\n');
      // Keep the last (possibly incomplete) line in buffer
      buffer = lines.pop() ?? '';

      for (const line of lines) {
        const trimmed = line.trim();
        if (trimmed.startsWith('data: ')) {
          const data = trimmed.slice(6);
          if (data === '[DONE]') return;
          yield data;
        }
      }
    }
  } finally {
    reader.releaseLock();
  }
}

/** Write a single SSE chunk to a Fastify reply stream. */
export function writeSSEChunk(reply: FastifyReply, text: string): void {
  reply.raw.write(`data: ${text}\n\n`);
}

/** Write the SSE terminator. */
export function writeSSEDone(reply: FastifyReply): void {
  reply.raw.write('data: [DONE]\n\n');
  reply.raw.end();
}

/** Set up SSE response headers on a Fastify reply. */
export function initSSEResponse(reply: FastifyReply): void {
  reply.raw.writeHead(200, {
    'Content-Type': 'text/event-stream',
    'Cache-Control': 'no-cache',
    'Connection': 'keep-alive',
    'X-Accel-Buffering': 'no',
  });
}
