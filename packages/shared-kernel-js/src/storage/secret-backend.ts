/** The system's own safe, as `expo-secure-store` offers it. Any other fits with three small functions. */
export interface SecretBackend {
  getItemAsync(key: string): Promise<string | null>;
  setItemAsync(key: string, value: string): Promise<void>;
  deleteItemAsync(key: string): Promise<void>;
}
