// Cada botón de la pantalla de asistencia llama a una función de la base
// (migración 20261201130000_asistencia_funciones.sql). La hora la pone la base,
// y la base verifica quién puede cargar y quién solo consultar.
import { supabase } from '../../lib/supabase/client';
import type { ClaseAbierta, FilaAsistencia, MotivoSalida } from './asistencia.types';

async function rpc<T>(nombre: string, params: Record<string, unknown>): Promise<T> {
  const { data, error } = await supabase.rpc(nombre, params);
  if (error) throw new Error(error.message);
  return data as T;
}

export async function abrirClase(cursoId: string, materiaId: string): Promise<ClaseAbierta> {
  const filas = await rpc<{ clase_id: string | null; puede_cargar: boolean; fecha: string }[]>(
    'abrir_clase',
    { p_curso: cursoId, p_materia: materiaId }
  );
  const f = filas[0];
  return { claseId: f?.clase_id ?? null, puedeCargar: !!f?.puede_cargar, fecha: f?.fecha ?? '' };
}

type FilaRpc = {
  fk_alumno: string;
  apellido: string;
  nombre: string;
  presente: boolean;
  tarde: boolean;
  hora_asistencia: string | null;
  trabaja: boolean;
  participa_oralmente: boolean;
  salidas: number;
  salida_abierta: boolean;
  adeuda_area: boolean;
};

export async function listaAsistencia(cursoId: string, materiaId: string): Promise<FilaAsistencia[]> {
  const filas = await rpc<FilaRpc[]>('lista_asistencia', { p_curso: cursoId, p_materia: materiaId });
  return filas.map((f) => ({
    fkAlumno: f.fk_alumno,
    apellido: f.apellido,
    nombre: f.nombre,
    presente: f.presente,
    tarde: f.tarde,
    horaAsistencia: f.hora_asistencia,
    trabaja: f.trabaja,
    participa: f.participa_oralmente,
    salidas: f.salidas,
    estadoSalida: f.salida_abierta ? 'afuera' : f.salidas > 0 ? 'volvio' : 'nunca',
    adeudaArea: f.adeuda_area,
  }));
}

export function marcarAsistencia(claseId: string, alumnoId: string, presente: boolean) {
  return rpc('marcar_asistencia', { p_clase: claseId, p_alumno: alumnoId, p_presente: presente });
}

export function registrarSalida(claseId: string, alumnoId: string, motivo: MotivoSalida, otroMotivo?: string) {
  return rpc('registrar_salida', {
    p_clase: claseId,
    p_alumno: alumnoId,
    p_motivo: motivo,
    p_otro_motivo: otroMotivo ?? null,
  });
}

export function registrarRegreso(claseId: string, alumnoId: string) {
  return rpc('registrar_regreso', { p_clase: claseId, p_alumno: alumnoId });
}

export function marcarTrabaja(claseId: string, alumnoId: string, trabaja: boolean) {
  return rpc('marcar_trabaja', { p_clase: claseId, p_alumno: alumnoId, p_trabaja: trabaja });
}

export function marcarParticipa(claseId: string, alumnoId: string, participa: boolean) {
  return rpc('marcar_participa', { p_clase: claseId, p_alumno: alumnoId, p_participa: participa });
}
