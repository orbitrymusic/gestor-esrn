import type { Rol } from '../../lib/data/mock/types';

// Usuario de sesión: la fila de Personal del usuario logueado en Supabase Auth,
// sin datos sensibles (DNI, teléfono, dirección).
export type SessionUser = {
  id: string; // id de la fila de personal (no el de Auth)
  nombre: string;
  apellido: string;
  email: string | null;
  rol: Rol;
  area_del_personal: string;
};
