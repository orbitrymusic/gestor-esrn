import { supabase } from '../../lib/supabase/client';
import type { MateriaDictada } from './materias.types';

// Fecha de hoy en hora local, como 'YYYY-MM-DD'.
function hoyLocal(): string {
  const d = new Date();
  const dos = (n: number) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${dos(d.getMonth() + 1)}-${dos(d.getDate())}`;
}

// Supabase puede devolver una relación como objeto o como lista según la consulta.
function uno<T>(valor: T | T[] | null): T | null {
  if (Array.isArray(valor)) return valor[0] ?? null;
  return valor;
}

type FilaAsignacion = {
  id: string;
  fk_materia: string;
  fk_curso: string;
  tipo: 'titular' | 'suplente';
  a_cargo: boolean;
  fecha_asignacion: string;
  vigente_hasta: string | null;
  materias: { nombre: string; area_asignatura: string } | { nombre: string; area_asignatura: string }[] | null;
  cursos: { agrupamiento: string; turno: string } | { agrupamiento: string; turno: string }[] | null;
};

// Materias que dicta el docente: asignaciones activas, y suplencias solo mientras están vigentes.
// Las reglas de seguridad de la base garantizan que nadie lea asignaciones que no le corresponden.
export async function listMateriasPorDocente(fkPersonal: string): Promise<MateriaDictada[]> {
  const { data, error } = await supabase
    .from('asignacion_dictado')
    .select(
      'id, fk_materia, fk_curso, tipo, a_cargo, fecha_asignacion, vigente_hasta, materias(nombre, area_asignatura), cursos(agrupamiento, turno)'
    )
    .eq('fk_personal', fkPersonal)
    .is('fecha_inactivacion', null);

  if (error) throw new Error(error.message);

  const hoy = hoyLocal();
  return ((data ?? []) as FilaAsignacion[])
    .filter(
      (a) =>
        a.tipo === 'titular' ||
        (a.fecha_asignacion <= hoy && a.vigente_hasta !== null && hoy <= a.vigente_hasta)
    )
    .map((a) => {
      const materia = uno(a.materias);
      const curso = uno(a.cursos);
      return {
        asignacionId: a.id,
        cursoId: a.fk_curso,
        materiaId: a.fk_materia,
        nombreMateria: materia?.nombre ?? 'Materia desconocida',
        cursoLabel: curso ? `${curso.agrupamiento} ${curso.turno}` : 'Curso desconocido',
        areaAsignatura: materia?.area_asignatura ?? '',
        aCargo: a.tipo === 'suplente' || a.a_cargo,
        esSuplencia: a.tipo === 'suplente',
      };
    })
    // orden estable: por curso y luego por materia, para que la lista no "salte" entre renders
    .sort((a, b) => a.cursoLabel.localeCompare(b.cursoLabel) || a.nombreMateria.localeCompare(b.nombreMateria));
}
