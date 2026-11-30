-- =====================================================================
-- GestorESRN · Migración 04 · Trayectorias
-- =====================================================================
-- Núcleo del sistema ESRN: la trayectoria se aprueba "todo o nada" por área,
-- año del ciclo y año lectivo. Un alumno puede adeudar varias a la vez.

-- ---------------------------------------------------------------------
-- TRAYECTORIA
-- ---------------------------------------------------------------------
-- Si el alumno cambia de curso, se abre una trayectoria NUEVA (otro fk_curso):
-- puede irle distinto en cada curso. Por eso la clave natural incluye el curso.
create table public.trayectoria (
  id                  uuid primary key default gen_random_uuid(),
  fk_alumno           uuid not null references public.alumnos (id) on delete restrict,
  fk_curso            uuid not null references public.cursos (id) on delete restrict,
  area                public.area_enum not null,
  ciclo_institucional public.ciclo_enum not null,
  anio_lectivo         smallint not null,   -- año en que se cursó (denormalizado a propósito, ver trigger)
  aprobado_fecha      date,
  estado              public.estado_trayectoria_enum not null default 'en curso',
  anotaciones         text,
  constraint trayectoria_anio_lectivo_ck check (anio_lectivo between 2000 and 2100),
  constraint trayectoria_alumno_curso_area_uk unique (fk_alumno, fk_curso, area),
  -- "aprobada" y la fecha de aprobación van siempre juntas.
  constraint trayectoria_aprobada_fecha_ck check (
    (estado = 'aprobada' and aprobado_fecha is not null)
    or (estado <> 'aprobada' and aprobado_fecha is null)
  )
);

-- ---------------------------------------------------------------------
-- TRAYECTORIA_MATERIA (checklist fijo de materias que componen cada trayectoria)
-- ---------------------------------------------------------------------
-- Se crea al abrir la trayectoria y NO depende de que haya clases registradas
-- en la app (muchos docentes llevan sus registros en papel).
create table public.trayectoria_materia (
  id                       uuid primary key default gen_random_uuid(),
  fk_trayectoria           uuid not null references public.trayectoria (id) on delete restrict,
  fk_materia               uuid not null references public.materias (id) on delete restrict,
  primer_cuat_aprobado     date,
  segundo_cuat_aprobado    date,
  aprobada                 boolean not null default false,
  fecha_aprobacion_materia date,
  nota                     smallint,
  fecha_vencimiento_plazo  date,
  contenidos_pendientes    text,
  anotaciones              text,
  constraint trayectoria_materia_uk unique (fk_trayectoria, fk_materia),
  constraint trayectoria_materia_nota_ck check (nota is null or nota between 1 and 10),
  constraint trayectoria_materia_aprobada_nota_ck check (not aprobada or nota is null or nota >= 7),
  constraint trayectoria_materia_aprobada_fecha_ck check (
    (aprobada and fecha_aprobacion_materia is not null)
    or (not aprobada and fecha_aprobacion_materia is null)
  )
);

create index trayectoria_materia_fk_materia_idx on public.trayectoria_materia (fk_materia);

-- ---------------------------------------------------------------------
-- Validaciones de trayectoria
-- ---------------------------------------------------------------------
--  1) anio_lectivo debe coincidir con el año del curso (denormalización validada).
--  2) Regla "todo o nada": una trayectoria solo puede quedar 'aprobada' si tiene
--     materias cargadas y TODAS están aprobadas.
-- (Para marcar una trayectoria como aprobada: primero cargar y aprobar sus
--  materias, después cambiar el estado de la trayectoria.)
create function public.trayectoria_validate()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_anio   smallint;
  v_total integer;
  v_falta integer;
begin
  select c.anio_lectivo into v_anio from public.cursos c where c.id = new.fk_curso;

  if new.anio_lectivo is distinct from v_anio then
    raise exception 'trayectoria.anio_lectivo (%) debe coincidir con el año lectivo del curso (%)',
      new.anio_lectivo, v_anio
      using errcode = '23514';
  end if;

  if new.estado = 'aprobada' then
    select count(*), count(*) filter (where not tm.aprobada)
      into v_total, v_falta
      from public.trayectoria_materia tm
     where tm.fk_trayectoria = new.id;

    if v_total = 0 or v_falta > 0 then
      raise exception 'No se puede aprobar la trayectoria %: % materia(s) sin aprobar de % cargada(s) (todo o nada)',
        new.id, v_falta, v_total
        using errcode = '23514';
    end if;
  end if;

  return new;
end;
$$;

create trigger trayectoria_validate_trg
  before insert or update on public.trayectoria
  for each row execute function public.trayectoria_validate();
