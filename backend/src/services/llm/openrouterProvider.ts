import { BotConfig } from '@prisma/client';
import { parseSSEStream } from '../../utils/sseParser.js';
import {
  ChatMessage,
  LLMProvider,
  LLMConfigError,
  LLMRateLimitError,
  LLMProviderError,
} from './types.js';

export class OpenRouterProvider implements LLMProvider {
  async *streamChat(
    messages: ChatMessage[],
    config: BotConfig,
    apiKey: string
  ): AsyncGenerator<string> {
    const body = {
      model: config.model,
      max_tokens: config.maxTokens,
      temperature: config.temperature,
      top_p: config.topP,
      frequency_penalty: config.frequencyPenalty,
      presence_penalty: config.presencePenalty,
      stream: true,
      messages: messages.map((m) => ({ role: m.role, content: m.content })),
    };

    const response = await fetch('https://openrouter.ai/api/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${apiKey}`,
        'HTTP-Referer': 'https://aleo.health',
        'X-Title': 'Aleo Health Coach',
      },
      body: JSON.stringify(body),
    });

    if (!response.ok) {
      await this.handleError(response);
    }

    for await (const data of parseSSEStream(response)) {
      try {
        const parsed = JSON.parse(data) as {
          choices?: Array<{ delta?: { content?: string } }>;
        };
        const content = parsed.choices?.[0]?.delta?.content;
        if (content) {
          yield content;
        }
      } catch {
        // Skip non-JSON lines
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

    if (status === 401 || status === 403) {
      throw new LLMConfigError('Invalid OpenRouter API key. Check the key in admin settings.');
    }
    if (status === 429) {
      const retryAfter = response.headers.get('retry-after');
      throw new LLMRateLimitError(
        'OpenRouter rate limit exceeded.',
        retryAfter ? parseInt(retryAfter, 10) : undefined
      );
    }
    throw new LLMProviderError(`OpenRouter API error (${status}): ${message}`);
  }
}
