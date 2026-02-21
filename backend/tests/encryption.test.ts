import { encrypt, decrypt } from '../src/utils/encryption.js';

describe('Encryption Utility', () => {
  // Store original env and set a known key
  const TEST_KEY = 'a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2';

  beforeAll(() => {
    process.env.ENCRYPTION_KEY = TEST_KEY;
  });

  it('should round-trip encrypt and decrypt a simple string', () => {
    const plaintext = 'sk-ant-test-key-12345';
    const encrypted = encrypt(plaintext);
    const decrypted = decrypt(encrypted);
    expect(decrypted).toBe(plaintext);
  });

  it('should produce iv:authTag:ciphertext format', () => {
    const encrypted = encrypt('test');
    const parts = encrypted.split(':');
    expect(parts).toHaveLength(3);
    // IV is 12 bytes = 24 hex chars
    expect(parts[0]).toHaveLength(24);
    // Auth tag is 16 bytes = 32 hex chars
    expect(parts[1]).toHaveLength(32);
    // Ciphertext should be non-empty
    expect(parts[2]!.length).toBeGreaterThan(0);
  });

  it('should generate unique IVs (different ciphertexts for same plaintext)', () => {
    const plaintext = 'same-key-same-plaintext';
    const encrypted1 = encrypt(plaintext);
    const encrypted2 = encrypt(plaintext);
    expect(encrypted1).not.toBe(encrypted2);
    // But both should decrypt to the same value
    expect(decrypt(encrypted1)).toBe(plaintext);
    expect(decrypt(encrypted2)).toBe(plaintext);
  });

  it('should handle unicode strings', () => {
    const plaintext = 'Ключ API 🔑 日本語テスト';
    const encrypted = encrypt(plaintext);
    const decrypted = decrypt(encrypted);
    expect(decrypted).toBe(plaintext);
  });

  it('should handle empty string', () => {
    const encrypted = encrypt('');
    const decrypted = decrypt(encrypted);
    expect(decrypted).toBe('');
  });

  it('should handle very long strings', () => {
    const plaintext = 'a'.repeat(10000);
    const encrypted = encrypt(plaintext);
    const decrypted = decrypt(encrypted);
    expect(decrypted).toBe(plaintext);
  });

  it('should throw on invalid encrypted format', () => {
    expect(() => decrypt('not-valid')).toThrow('Invalid encrypted format');
    expect(() => decrypt('aa:bb')).toThrow('Invalid encrypted format');
  });

  it('should throw on tampered ciphertext', () => {
    const encrypted = encrypt('secret');
    const parts = encrypted.split(':');
    // Tamper with ciphertext
    const tampered = `${parts[0]}:${parts[1]}:${'ff'.repeat(parts[2]!.length / 2)}`;
    expect(() => decrypt(tampered)).toThrow();
  });

  it('should throw when ENCRYPTION_KEY is missing', () => {
    const savedKey = process.env.ENCRYPTION_KEY;
    delete process.env.ENCRYPTION_KEY;
    expect(() => encrypt('test')).toThrow('ENCRYPTION_KEY must be set');
    process.env.ENCRYPTION_KEY = savedKey;
  });

  it('should throw when ENCRYPTION_KEY is wrong length', () => {
    const savedKey = process.env.ENCRYPTION_KEY;
    process.env.ENCRYPTION_KEY = 'tooshort';
    expect(() => encrypt('test')).toThrow('ENCRYPTION_KEY must be set');
    process.env.ENCRYPTION_KEY = savedKey;
  });
});
