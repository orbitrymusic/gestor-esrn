// MateriaDictada no es una tabla del modelo de datos: es la forma "ya cruzada"
// que necesita la pantalla "Mis materias" para no tener que hacer el join en el componente.
export type MateriaDictada = {
  asignacionId: string;
  cursoId: string;
  materiaId: string;
  nombreMateria: string;
  cursoLabel: string; // ej. "1°2° Tarde"
  areaAsignatura: string;
  // true = este docente carga la cursada (titular a cargo o suplencia vigente);
  // false = la ve solo para consultar (ej. otro docente del taller está a cargo).
  aCargo: boolean;
  esSuplencia: boolean;
};
