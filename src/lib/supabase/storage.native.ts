// Android / iOS: expo-sqlite instala un localStorage que persiste en el teléfono
// (recomendación actual de la documentación de Expo para Supabase).
import 'expo-sqlite/localStorage/install';

export const authStorage: Storage | undefined = globalThis.localStorage;
