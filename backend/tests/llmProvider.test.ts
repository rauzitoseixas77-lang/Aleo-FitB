import { createProvider } from '../src/services/llm/factory.js';
import {
  LLMConfigError,
  LLMRateLimitError,
  LLMProviderError,
} from '../src/services/llm/types.js';
import { AnthropicProvider } from '../src/services/llm/anthropicProvider.js';
import { OpenAIProvider } from '../src/services/llm/openaiProvider.js';
import { OpenRouterProvider } from '../src/services/llm/openrouterProvider.js';
import type { BotConfig } from '@prisma/client';

function makeBotConfig(overrides: Partial<BotConfig> = {}): BotConfig {
  return {
    id: 'default',
    provider: 'anthropic',
    model: 'claude-sonnet-4-20250514',
    apiKey: 'encrypted-key',
    systemPrompt: 'You are a test bot.',
    temperature: 0.7,
    maxTokens: 1024,
    topP: 1.0,
    frequencyPenalty: 0.0,
    presencePenalty: 0.0,
    isActive: true,
    updatedAt: new Date(),
    createdAt: new Date(),
    ...overrides,
  };
}

describe('LLM Provider Factory', () => {
  it('should create an AnthropicProvider for "anthropic"', () => {
    const config = makeBotConfig({ provider: 'anthropic' });
    const provider = createProvider(config);
    expect(provider).toBeInstanceOf(AnthropicProvider);
  });

  it('should create an OpenAIProvider for "openai"', () => {
    const config = makeBotConfig({ provider: 'openai' });
    const provider = createProvider(config);
    expect(provider).toBeInstanceOf(OpenAIProvider);
  });

  it('should create an OpenRouterProvider for "openrouter"', () => {
    const config = makeBotConfig({ provider: 'openrouter' });
    const provider = createProvider(config);
    expect(provider).toBeInstanceOf(OpenRouterProvider);
  });

  it('should throw LLMConfigError for unknown provider', () => {
    const config = makeBotConfig({ provider: 'unknown-provider' });
    expect(() => createProvider(config)).toThrow(LLMConfigError);
    expect(() => createProvider(config)).toThrow('Unknown LLM provider');
  });
});

describe('Error Classes', () => {
  it('LLMConfigError should have correct name', () => {
    const err = new LLMConfigError('bad config');
    expect(err.name).toBe('LLMConfigError');
    expect(err.message).toBe('bad config');
    expect(err).toBeInstanceOf(Error);
  });

  it('LLMRateLimitError should have retryAfterSeconds', () => {
    const err = new LLMRateLimitError('too fast', 30);
    expect(err.name).toBe('LLMRateLimitError');
    expect(err.retryAfterSeconds).toBe(30);
    expect(err).toBeInstanceOf(Error);
  });

  it('LLMRateLimitError should work without retryAfterSeconds', () => {
    const err = new LLMRateLimitError('too fast');
    expect(err.retryAfterSeconds).toBeUndefined();
  });

  it('LLMProviderError should have correct name', () => {
    const err = new LLMProviderError('server down');
    expect(err.name).toBe('LLMProviderError');
    expect(err.message).toBe('server down');
    expect(err).toBeInstanceOf(Error);
  });
});

describe('AnthropicProvider message formatting', () => {
  // We can't easily test the actual HTTP call without mocking fetch,
  // but we can verify the provider exists and has the right interface.
  it('should implement streamChat method', () => {
    const provider = new AnthropicProvider();
    expect(typeof provider.streamChat).toBe('function');
  });
});

describe('OpenAIProvider message formatting', () => {
  it('should implement streamChat method', () => {
    const provider = new OpenAIProvider();
    expect(typeof provider.streamChat).toBe('function');
  });
});

describe('OpenRouterProvider message formatting', () => {
  it('should implement streamChat method', () => {
    const provider = new OpenRouterProvider();
    expect(typeof provider.streamChat).toBe('function');
  });
});
