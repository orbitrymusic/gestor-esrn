// Hojas QR de los TPs y escaneo de entregas
// (migración 20261202130000_qr_entregas.sql). La base controla que solo el
// docente a cargo (o el admin) genere hojas y registre entregas.
import { supabase } from '../../lib/supabase/client';
import type { EstadoEntrega } from '../../lib/data/mock/types';

export type HojaQr = {
  entregaId: string;
  codigo: string; // gestoresrn:entrega:<id>
  apellido: string;
  nombre: string;
  estado: EstadoEntrega;
  tp: string;
  materia: string;
  curso: string;
  anioLectivo: number;
};

export type ResultadoEscaneo = {
  resultado: 'entregado' | 'reentregado' | 'ya_entregado' | 'ya_aprobado';
  alumno: string;
  tp: string;
  estado: EstadoEntrega;
  devoluciones: number;
};

export async function generarHojasQr(actividadId: string): Promise<HojaQr[]> {
  const { data, error } = await supabase.rpc('generar_qr_actividad', { p_actividad: actividadId });
  if (error) throw new Error(error.message);
  return (
    (data ?? []) as {
      entrega_id: string;
      codigo: string;
      apellido: string;
      nombre: string;
      estado: EstadoEntrega;
      tp: string;
      materia: string;
      curso: string;
      anio_lectivo: number;
    }[]
  ).map((f) => ({
    entregaId: f.entrega_id,
    codigo: f.codigo,
    apellido: f.apellido,
    nombre: f.nombre,
    estado: f.estado,
    tp: f.tp,
    materia: f.materia,
    curso: f.curso,
    anioLectivo: f.anio_lectivo,
  }));
}

export async function registrarEntregaQr(codigo: string): Promise<ResultadoEscaneo> {
  const { data, error } = await supabase.rpc('registrar_entrega_qr', { p_codigo: codigo });
  if (error) throw new Error(error.message);
  return data as ResultadoEscaneo;
}
