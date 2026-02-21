import { BotConfig } from '@prisma/client';
import { LLMProvider, LLMConfigError } from './types.js';
import { AnthropicProvider } from './anthropicProvider.js';
import { OpenAIProvider } from './openaiProvider.js';
import { OpenRouterProvider } from './openrouterProvider.js';

const providers: Record<string, () => LLMProvider> = {
  anthropic: () => new AnthropicProvider(),
  openai: () => new OpenAIProvider(),
  openrouter: () => new OpenRouterProvider(),
};

/** Create an LLM provider based on the stored BotConfig. */
export function createProvider(config: BotConfig): LLMProvider {
  const factory = providers[config.provider];
  if (!factory) {
    throw new LLMConfigError(
      `Unknown LLM provider "${config.provider}". Supported: ${Object.keys(providers).join(', ')}`
    );
  }
  return factory();
}
