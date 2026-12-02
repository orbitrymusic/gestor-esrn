// Trabajos prácticos: cada acción llama a una función de la base
// (migración 20261201150000_tps_ficha_alumno.sql), que controla los permisos.
import { supabase } from '../../lib/supabase/client';
import type { EstadoEntrega } from '../../lib/data/mock/types';

export type ResumenTp = {
  id: string;
  nombre: string;
  contenidos: string | null;
  fecha: string;
  alumnos: number;
  pendientes: number;
  entregados: number;
  devueltos: number;
  aprobados: number;
};

export type EntregaAlumno = {
  fkAlumno: string;
  apellido: string;
  nombre: string;
  estado: EstadoEntrega;
  nota: number | null;
  devoluciones: number;
  anotaciones: string | null;
};

async function rpc<T>(nombre: string, params: Record<string, unknown>): Promise<T> {
  const { data, error } = await supabase.rpc(nombre, params);
  if (error) throw new Error(error.message);
  return data as T;
}

// ¿El usuario carga esta materia en este curso (docente a cargo, suplencia o admin)?
export function puedeCargar(materiaId: string, cursoId: string): Promise<boolean> {
  return rpc<boolean>('puede_cargar', { p_materia: materiaId, p_curso: cursoId, p_fecha: null });
}

export async function listaTps(cursoId: string, materiaId: string): Promise<ResumenTp[]> {
  const filas = await rpc<
    {
      id: string;
      nombre: string;
      contenidos: string | null;
      fecha_incorpora_actividad: string;
      alumnos: number;
      pendientes: number;
      entregados: number;
      devueltos: number;
      aprobados: number;
    }[]
  >('lista_actividades', { p_curso: cursoId, p_materia: materiaId });
  return filas.map((f) => ({ ...f, fecha: f.fecha_incorpora_actividad }));
}

export function crearTp(cursoId: string, materiaId: string, nombre: string, contenidos?: string) {
  return rpc('crear_actividad', {
    p_curso: cursoId,
    p_materia: materiaId,
    p_nombre: nombre,
    p_contenidos: contenidos ?? null,
  });
}

export async function entregasTp(actividadId: string): Promise<EntregaAlumno[]> {
  const filas = await rpc<
    {
      fk_alumno: string;
      apellido: string;
      nombre: string;
      estado: EstadoEntrega;
      nota: number | null;
      cantidad_devoluciones: number;
      anotaciones: string | null;
    }[]
  >('entregas_actividad', { p_actividad: actividadId });
  return filas.map((f) => ({
    fkAlumno: f.fk_alumno,
    apellido: f.apellido,
    nombre: f.nombre,
    estado: f.estado,
    nota: f.nota,
    devoluciones: f.cantidad_devoluciones,
    anotaciones: f.anotaciones,
  }));
}

export function registrarEntrega(actividadId: string, alumnoId: string, estado: EstadoEntrega, nota?: number) {
  return rpc('registrar_entrega', {
    p_actividad: actividadId,
    p_alumno: alumnoId,
    p_estado: estado,
    p_nota: nota ?? null,
  });
}
