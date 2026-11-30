-- =====================================================================
-- GestorESRN · Migración 02 · Personal, Alumnos, Cursos, Matrícula
-- =====================================================================
-- Convenciones de todo el esquema:
--  * PK uuid generada por la base. Los códigos legibles del mock (A101, C6, P3)
--    eran solo para entender las relaciones; el seed los traduce a uuid.
--  * Nombres de columna idénticos a los de types.ts (snake_case, con ñ donde
--    ya la usa el código: anio_lectivo, anio_del_ciclo, fk_desempeno).
--  * Todas las FK son ON DELETE RESTRICT: el borrado normal es el soft delete
--    (columna `activo`/`activa`); borrar de verdad es una decisión deliberada.
-- =====================================================================

-- ---------------------------------------------------------------------
-- PERSONAL (docentes y administradores)
-- ---------------------------------------------------------------------
-- Una persona con dos roles (ej. admin + profesor) tiene DOS filas, cada una
-- con su propio email y su propia cuenta de login (decisión de diseño "multi-cuenta").
-- Por eso el DNI se repite y la unicidad es (dni, rol), no solo dni.
create table public.personal (
  id                uuid primary key default gen_random_uuid(),
  -- Vínculo con el login de Supabase Auth. Se completa al crear la cuenta de acceso.
  -- NOTA: esta columna no estaba en el bosquejo original; es necesaria para que
  -- las políticas de seguridad (RLS) sepan qué fila de personal es quien está logueado.
  auth_user_id      uuid unique references auth.users (id) on delete set null,
  apellido          text not null,
  nombre            text not null,
  dni               text not null,
  rol               public.rol_enum not null,
  email             text,
  telefono          text,
  direccion         text,
  area_del_personal public.area_enum not null,
  activo            boolean not null default true,
  constraint personal_nombre_ck check (btrim(apellido) <> '' and btrim(nombre) <> ''),
  constraint personal_dni_formato_ck check (dni ~ '^[0-9]{7,9}$'),
  constraint personal_dni_rol_uk unique (dni, rol)
);

-- Un email identifica una sola cuenta (sin distinguir mayúsculas).
create unique index personal_email_uk on public.personal (lower(email)) where email is not null;

-- ---------------------------------------------------------------------
-- ALUMNOS
-- ---------------------------------------------------------------------
-- Contiene datos personales de menores: tratar como información sensible.
create table public.alumnos (
  id                      uuid primary key default gen_random_uuid(),
  dni                     text not null,
  apellido                text not null,
  nombre                  text not null,
  direccion               text,
  email_padre             text,
  tel_padre               text,
  email_madre             text,
  tel_madre               text,
  email_tutor             text,
  tel_tutor               text,
  email_personal          text,
  activo                  boolean not null default true,
  observaciones_generales text,
  constraint alumnos_nombre_ck check (btrim(apellido) <> '' and btrim(nombre) <> ''),
  constraint alumnos_dni_formato_ck check (dni ~ '^[0-9]{7,9}$'),
  constraint alumnos_dni_uk unique (dni)
);

-- ---------------------------------------------------------------------
-- CURSOS
-- ---------------------------------------------------------------------
-- Un curso existe para un año lectivo (ej. "1°2° Tarde 2026").
-- Si un año hay muchos ingresantes se crea una fila nueva (ej. "1°4°").
create table public.cursos (
  id           uuid primary key default gen_random_uuid(),
  agrupamiento text not null,
  turno        public.turno_enum not null,
  anio_lectivo  smallint not null,
  constraint cursos_agrupamiento_formato_ck check (agrupamiento ~ '^[1-5]°[1-9]°$'),
  constraint cursos_anio_lectivo_ck check (anio_lectivo between 2000 and 2100),
  constraint cursos_agrupamiento_turno_anio_uk unique (agrupamiento, turno, anio_lectivo)
);

-- ---------------------------------------------------------------------
-- MATRICULA (historial de en qué curso estuvo cada alumno)
-- ---------------------------------------------------------------------
create table public.matricula (
  id            uuid primary key default gen_random_uuid(),
  fk_alumno     uuid not null references public.alumnos (id) on delete restrict,
  fk_curso      uuid not null references public.cursos (id) on delete restrict,
  fecha_desde   date not null default current_date,
  fecha_hasta   date,
  activa        boolean not null default true,
  motivo_cambio text,
  constraint matricula_fechas_ck check (fecha_hasta is null or fecha_hasta >= fecha_desde),
  -- "activa" y "fecha_hasta" dicen lo mismo; nunca pueden contradecirse.
  constraint matricula_activa_fecha_hasta_ck check (
    (activa and fecha_hasta is null) or (not activa and fecha_hasta is not null)
  )
);

-- Un alumno tiene como máximo UNA matrícula activa a la vez
-- (si cambia de curso, se cierra la anterior y se abre otra).
create unique index matricula_una_activa_por_alumno_uk on public.matricula (fk_alumno) where activa;
create index matricula_fk_curso_idx on public.matricula (fk_curso);

-- Cuando se marca activa = false sin fecha_hasta, la completa con la fecha de hoy;
-- si se reactiva una matrícula, vuelve a dejar fecha_hasta en null.
create function public.matricula_sync_activa()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if not new.activa and new.fecha_hasta is null then
    new.fecha_hasta := current_date;
  elsif new.activa and tg_op = 'UPDATE' and old.activa = false then
    new.fecha_hasta := null;
  end if;
  return new;
end;
$$;

create trigger matricula_sync_activa_trg
  before insert or update on public.matricula
  for each row execute function public.matricula_sync_activa();
