// Dashboards de consulta por área, curso y materia
// (migración 20261202120000_dashboards.sql). Todos los docentes del área consultan;
// marcar cuatrimestres solo el docente a cargo o el admin (lo controla la base).
import { supabase } from '../../lib/supabase/client';

export type CursoArea = {
  id: string;
  agrupamiento: string;
  turno: 'Mañana' | 'Tarde';
  anio_lectivo: number;
  alumnos: number;
};

export type DashboardCurso = {
  curso: string;
  area: string;
  totales: { alumnos: number; primer_cuat: number; area_aprobada: number; adeudan_anteriores: number };
  materias: {
    materia_id: string;
    nombre: string;
    docente_a_cargo: string | null;
    docentes: string | null;
    clases: number;
    pct_asistencia: number | null;
  }[];
  alumnos: {
    fk_alumno: string;
    apellido: string;
    nombre: string;
    primer_cuat: boolean;
    area_aprobada: boolean;
    adeuda_anteriores: boolean;
    pct_asistencia: number | null;
  }[];
};

export type DashboardMateria = {
  materia: string;
  curso: string;
  area: string;
  docente_a_cargo: string | null;
  puede_cargar: boolean;
  tps: number;
  alumnos: {
    fk_alumno: string;
    apellido: string;
    nombre: string;
    pct_asistencia: number | null;
    clases: number;
    tps_adeudados: number;
    cuat1: boolean;
    cuat2: boolean;
    materia_aprobada: boolean;
    adeuda_anteriores: boolean;
  }[];
};

async function rpc<T>(nombre: string, params: Record<string, unknown> = {}): Promise<T> {
  const { data, error } = await supabase.rpc(nombre, params);
  if (error) throw new Error(error.message);
  return data as T;
}

export const areasDelDocente = () => rpc<string[]>('areas_del_docente');

export const cursosDelArea = (area: string) => rpc<CursoArea[]>('cursos_del_area', { p_area: area });

export const dashboardCurso = (cursoId: string, area: string) =>
  rpc<DashboardCurso>('dashboard_curso_area', { p_curso: cursoId, p_area: area });

export const dashboardMateria = (cursoId: string, materiaId: string) =>
  rpc<DashboardMateria>('dashboard_materia_curso', { p_curso: cursoId, p_materia: materiaId });

export const marcarCuatrimestre = (
  alumnoId: string,
  cursoId: string,
  materiaId: string,
  cuatrimestre: 1 | 2,
  aprobado: boolean
) =>
  rpc('marcar_cuatrimestre', {
    p_alumno: alumnoId,
    p_curso: cursoId,
    p_materia: materiaId,
    p_cuatrimestre: cuatrimestre,
    p_aprobado: aprobado,
  });
