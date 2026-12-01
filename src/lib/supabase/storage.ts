// Dónde guarda Supabase la sesión del usuario (para no pedir login en cada apertura).
//
// Web: el localStorage propio del navegador.
// Android / iOS: Metro usa storage.native.ts en lugar de este archivo.
export const authStorage: Storage | undefined =
  typeof window !== 'undefined' ? window.localStorage : undefined;
