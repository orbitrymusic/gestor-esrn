import { supabase } from '../../lib/supabase/client';
import type { SessionUser } from './auth.types';

// Traduce los mensajes de Supabase Auth a algo claro para el docente.
function traducirError(mensaje: string): string {
  if (/invalid login credentials/i.test(mensaje)) return 'Email o contraseña incorrectos.';
  if (/email not confirmed/i.test(mensaje)) return 'Tu email todavía no fue confirmado.';
  if (/fetch|network|connection/i.test(mensaje)) {
    return 'No se pudo conectar con el servidor. ¿Está prendido Supabase (npx supabase start)?';
  }
  return mensaje;
}

// Login con email y contraseña. Devuelve el id del usuario de Auth.
export async function iniciarSesion(email: string, password: string): Promise<string> {
  const { data, error } = await supabase.auth.signInWithPassword({
    email: email.trim().toLowerCase(),
    password,
  });
  if (error) throw new Error(traducirError(error.message));
  return data.user.id;
}

// Busca la fila de personal vinculada al usuario de Auth.
// Si no existe o está desactivada (soft delete), no se permite el ingreso.
export async function obtenerPersonalDeSesion(authUserId: string): Promise<SessionUser> {
  const { data, error } = await supabase
    .from('personal')
    .select('id, nombre, apellido, email, rol, area_del_personal, activo')
    .eq('auth_user_id', authUserId)
    .maybeSingle();

  if (error) throw new Error(traducirError(error.message));
  if (!data || !data.activo) {
    throw new Error('Tu cuenta no está habilitada. Consultá con el administrador.');
  }
  return {
    id: data.id,
    nombre: data.nombre,
    apellido: data.apellido,
    email: data.email,
    rol: data.rol,
    area_del_personal: data.area_del_personal,
  };
}

export async function cerrarSesion(): Promise<void> {
  await supabase.auth.signOut();
}

// "¿Olvidaste tu contraseña?": Supabase manda un mail de recuperación.
// En Supabase local el mail no sale: queda en la bandeja de prueba (ver npx supabase status).
export async function enviarRecuperacion(email: string): Promise<void> {
  const { error } = await supabase.auth.resetPasswordForEmail(email.trim().toLowerCase());
  if (error) throw new Error(traducirError(error.message));
}
