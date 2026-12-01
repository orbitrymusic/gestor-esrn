import type { MotivoSalida } from '../../lib/data/mock/types';

// Estado del botón Salida/Regreso de un alumno en la clase.
//   nunca  → gris  (no salió en esta clase)
//   afuera → rojo  (salió y no volvió)
//   volvio → verde (salió y volvió; puede volver a salir)
export type EstadoSalida = 'nunca' | 'afuera' | 'volvio';

// Una fila de la pantalla de asistencia (lo que devuelve lista_asistencia en la base).
export type FilaAsistencia = {
  fkAlumno: string;
  apellido: string;
  nombre: string;
  presente: boolean;
  tarde: boolean;
  horaAsistencia: string | null;
  trabaja: boolean;
  participa: boolean;
  salidas: number;
  estadoSalida: EstadoSalida;
  // fila en rojo: adeuda una trayectoria de un año anterior del área de esta materia
  adeudaArea: boolean;
};

export type ClaseAbierta = {
  claseId: string | null; // null si el docente solo consulta y hoy no se abrió la clase
  puedeCargar: boolean;
  fecha: string;
};

export type { MotivoSalida };
