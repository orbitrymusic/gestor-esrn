-- =====================================================================
-- GestorESRN · Migración 01 · Tipos enumerados
-- =====================================================================
-- Los valores coinciden EXACTAMENTE con las uniones de TypeScript de
-- lib/data/mock/types.ts (incluidas mayúsculas y tildes).
-- Agregar un valor nuevo más adelante es seguro:
--   alter type public.area_enum add value 'Educacion Fisica';
-- (quitar o renombrar valores es más molesto; por eso se agregan con cuidado).
-- =====================================================================

create type public.rol_enum as enum ('admin', 'profesor');

create type public.turno_enum as enum ('Mañana', 'Tarde');

create type public.ciclo_enum as enum ('Ciclo Basico', 'Ciclo Superior', 'Ciclo Orientado');

-- Áreas de conocimiento (materias, trayectorias) y área del personal.
-- Reemplaza al texto libre que ya nos había dado inconsistencias
-- ("Cientifica y Tecnologica" vs "Ciencia y Tecnologia").
create type public.area_enum as enum (
  'Administracion',
  'Ciencia y Tecnologia',
  'Ciencias Sociales y Humanidades',
  'Matematica',
  'Lengua y Literatura'
);

create type public.estado_trayectoria_enum as enum ('en curso', 'aprobada', 'vencida-perdida');

create type public.estado_entrega_enum as enum ('pendiente', 'entregado', 'devuelto', 'aprobado');

create type public.motivo_salida_enum as enum ('Baño', 'Fotocopias', 'Otro');

create type public.medio_mensaje_enum as enum ('Email', 'Impreso');

create type public.persona_autoriza_enum as enum ('Padre', 'Madre', 'Tutor', 'Otro');
