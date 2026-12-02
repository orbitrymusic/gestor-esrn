// Ficha del alumno (pantalla Información del alumno) para una materia y curso.
// La arma la base (ficha_alumno), que también decide si se muestra el contacto
// de la familia (solo docentes del curso actual del alumno y el admin).
import { supabase } from '../../lib/supabase/client';
import type { EstadoEntrega, MotivoSalida } from '../../lib/data/mock/types';

export type FichaAlumno = {
  area: string;
  alumno: {
    apellido: string;
    nombre: string;
    activo: boolean;
    curso_actual: string | null;
    observaciones: string | null;
  };
  contacto: Record<string, string | null> | null;
  // Lo acumulado en la materia
  resumen: {
    clases: number;
    presentes: number;
    ausentes: number;
    tardes: number;
    no_trabaja: number;
    participa: number;
    salidas: number;
    pct_asistencia: number | null;
  };
  dias: {
    fecha: string;
    presente: boolean;
    tarde: boolean;
    hora: string | null;
    trabaja: boolean;
    participa: boolean;
    salidas: number;
  }[];
  salidas: {
    fecha: string;
    salida: string;
    regreso: string | null;
    minutos: number | null;
    motivo: MotivoSalida;
    otro_motivo: string | null;
  }[];
  tps: { nombre: string; estado: EstadoEntrega; nota: number | null; devoluciones: number }[];
  trayectorias: {
    anio_del_ciclo: number;
    anio_lectivo: number | null;
    situacion: 'aprobada' | 'adeudada' | 'cursando';
    via: 'cursada' | 'regularizacion' | 'externa' | 'forzada_sage' | null;
    origen: 'escuela' | 'pase' | 'externa';
    perdida_por_correlatividad: boolean;
    proxima_a_rendir: boolean;
  }[];
};

export async function obtenerFicha(alumnoId: string, cursoId: string, materiaId: string): Promise<FichaAlumno> {
  const { data, error } = await supabase.rpc('ficha_alumno', {
    p_alumno: alumnoId,
    p_curso: cursoId,
    p_materia: materiaId,
  });
  if (error) throw new Error(error.message);
  return data as FichaAlumno;
}
