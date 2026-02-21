import { BotConfig } from '@prisma/client';
import { parseSSEStream } from '../../utils/sseParser.js';
import {
  ChatMessage,
  LLMProvider,
  LLMConfigError,
  LLMRateLimitError,
  LLMProviderError,
} from './types.js';

export class AnthropicProvider implements LLMProvider {
  async *streamChat(
    messages: ChatMessage[],
    config: BotConfig,
    apiKey: string
  ): AsyncGenerator<string> {
    // Anthropic separates system messages from the conversation
    const systemMessages = messages
      .filter((m) => m.role === 'system')
      .map((m) => m.content)
      .join('\n\n');

    const conversationMessages = messages
      .filter((m) => m.role !== 'system')
      .map((m) => ({ role: m.role, content: m.content }));

    const body: Record<string, unknown> = {
      model: config.model,
      max_tokens: config.maxTokens,
      temperature: config.temperature,
      top_p: config.topP,
      stream: true,
      messages: conversationMessages,
    };

    if (systemMessages) {
      body.system = systemMessages;
    }

    const response = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: JSON.stringify(body),
    });

    if (!response.ok) {
      await this.handleError(response);
    }

    for await (const data of parseSSEStream(response)) {
      try {
        const parsed = JSON.parse(data) as Record<string, unknown>;
        if (parsed.type === 'content_block_delta') {
          const delta = parsed.delta as { text?: string } | undefined;
          if (delta?.text) {
            yield delta.text;
          }
        }
      } catch {
        // Skip non-JSON lines (e.g. event: message_start)
      }
    }
  }

  private async handleError(response: Response): Promise<never> {
    const status = response.status;
    let message = 'Unknown error';
    try {
      const body = (await response.json()) as { error?: { message?: string } };
      message = body.error?.message ?? message;
    } catch {
      // ignore parse error
    }

    if (status === 401) {
      throw new LLMConfigError('Invalid Anthropic API key. Check the key in admin settings.');
    }
    if (status === 429) {
      const retryAfter = response.headers.get('retry-after');
      throw new LLMRateLimitError(
        'Anthropic rate limit exceeded.',
        retryAfter ? parseInt(retryAfter, 10) : undefined
      );
    }
    throw new LLMProviderError(`Anthropic API error (${status}): ${message}`);
  }
}
