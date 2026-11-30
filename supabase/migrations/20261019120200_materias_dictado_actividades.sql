-- =====================================================================
-- GestorESRN · Migración 03 · Materias, Asignación de dictado,
--                             Actividades y Entregas
-- =====================================================================

-- ---------------------------------------------------------------------
-- MATERIAS
-- ---------------------------------------------------------------------
-- Un cambio de contenidos = una materia NUEVA (otro id, otro `programa`).
-- Las versiones viejas NO se borran ni se cierran: siguen siendo necesarias
-- para las trayectorias de quienes cursaron con ese programa.
-- vigente_hasta solo se completa si la escuela deja de dictar la materia por completo.
create table public.materias (
  id                   uuid primary key default gen_random_uuid(),
  anio_del_ciclo        smallint not null,
  nombre               text not null,
  programa             smallint not null,           -- año de creación del programa
  contenidos           text,
  area_asignatura      public.area_enum not null,
  categorizacion_ciclo public.ciclo_enum not null,
  vigente_desde        date not null,
  vigente_hasta        date,
  constraint materias_nombre_ck check (btrim(nombre) <> ''),
  constraint materias_anio_del_ciclo_ck check (anio_del_ciclo between 1 and 5),
  constraint materias_programa_ck check (programa between 2000 and 2100),
  constraint materias_vigencia_ck check (vigente_hasta is null or vigente_hasta >= vigente_desde),
  -- 1° y 2° año son Ciclo Básico; de 3° a 5° es Superior u Orientado.
  -- Evita que "año" y "ciclo" se desincronicen por un error de carga.
  constraint materias_ciclo_coherente_ck check (
    (anio_del_ciclo <= 2 and categorizacion_ciclo = 'Ciclo Basico')
    or (anio_del_ciclo >= 3 and categorizacion_ciclo in ('Ciclo Superior', 'Ciclo Orientado'))
  ),
  constraint materias_version_uk unique (nombre, anio_del_ciclo, programa)
);

-- ---------------------------------------------------------------------
-- ASIGNACION_DICTADO (qué docente dicta qué materia en qué curso)
-- ---------------------------------------------------------------------
-- Relación muchos-a-muchos: un taller puede tener varios docentes
-- (una fila por docente) y un docente varias materias.
create table public.asignacion_dictado (
  id                 uuid primary key default gen_random_uuid(),
  fk_personal        uuid not null references public.personal (id) on delete restrict,
  fk_materia         uuid not null references public.materias (id) on delete restrict,
  fk_curso           uuid not null references public.cursos (id) on delete restrict,
  fecha_asignacion   date not null default current_date,
  fecha_inactivacion date,
  constraint asignacion_dictado_fechas_ck check (
    fecha_inactivacion is null or fecha_inactivacion >= fecha_asignacion
  )
);

-- No puede haber dos asignaciones ACTIVAS idénticas (mismo docente, materia y curso).
create unique index asignacion_dictado_activa_uk
  on public.asignacion_dictado (fk_personal, fk_materia, fk_curso)
  where fecha_inactivacion is null;
create index asignacion_dictado_fk_personal_idx on public.asignacion_dictado (fk_personal);
create index asignacion_dictado_fk_curso_idx on public.asignacion_dictado (fk_curso);
create index asignacion_dictado_fk_materia_idx on public.asignacion_dictado (fk_materia);

-- ---------------------------------------------------------------------
-- ACTIVIDADES (trabajos prácticos propuestos por materia EN UN CURSO)
-- ---------------------------------------------------------------------
-- Cada TP pertenece a una materia dictada en un curso concreto. Como el curso es
-- de un año lectivo, el TP también queda atado a ese año:
--   * dos cursos de la misma materia pueden tener cada uno su "TP N°1";
--   * un alumno que repite tiene un curso nuevo → TPs nuevos → entregas nuevas.
-- En un taller con varios docentes, los TPs del curso son compartidos por todos.
create table public.actividades (
  id                        uuid primary key default gen_random_uuid(),
  fk_materia                uuid not null references public.materias (id) on delete restrict,
  fk_curso                  uuid not null references public.cursos (id) on delete restrict,
  nombre                    text not null,
  contenidos                text,
  fecha_incorpora_actividad date not null default current_date,
  constraint actividades_nombre_ck check (btrim(nombre) <> ''),
  constraint actividades_curso_materia_nombre_uk unique (fk_curso, fk_materia, nombre)
);

create index actividades_fk_materia_idx on public.actividades (fk_materia);

-- Solo se puede crear un TP para una materia que se dicta (o se dictó) en ese curso.
-- Se aceptan asignaciones ya inactivas para poder cargar datos retroactivos.
create function public.actividades_validate()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if not exists (
    select 1 from public.asignacion_dictado a
     where a.fk_materia = new.fk_materia and a.fk_curso = new.fk_curso
  ) then
    raise exception 'La materia % no tiene docentes asignados en el curso %: no se puede crear el TP',
      new.fk_materia, new.fk_curso
      using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger actividades_validate_trg
  before insert or update on public.actividades
  for each row execute function public.actividades_validate();

-- ---------------------------------------------------------------------
-- ENTREGA_ACTIVIDAD (seguimiento de cada TP por alumno)
-- ---------------------------------------------------------------------
-- Una fila por alumno y actividad (el curso y el año salen del TP). Incluye el registro de entrega por QR (experimental).
-- Las TRANSICIONES de estado (pendiente → entregado → devuelto → aprobado) las controla
-- la app, no la base: el administrador debe poder cargar datos retroactivos "a la fuerza"
-- (ej. saltar de pendiente a aprobado con las planillas de papel de fin de año).
create table public.entrega_actividad (
  id                    uuid primary key default gen_random_uuid(),
  fk_alumno             uuid not null references public.alumnos (id) on delete restrict,
  fk_actividad          uuid not null references public.actividades (id) on delete restrict,
  estado                public.estado_entrega_enum not null default 'pendiente',
  nota                  smallint,
  fecha_aprobacion      date,
  cantidad_devoluciones smallint not null default 0,
  anotaciones           text,
  qr_generado_en        timestamptz,
  fecha_entrega         timestamptz,
  fk_registrado_por     uuid references public.personal (id) on delete restrict,
  constraint entrega_actividad_unica_uk unique (fk_alumno, fk_actividad),
  constraint entrega_actividad_devoluciones_ck check (cantidad_devoluciones >= 0),
  -- Aprobado desde 7 (Ap=7, B=8, MB=9, E=10). Por debajo de 7 no se registra nota:
  -- el TP queda "devuelto"/"en curso" hasta aprobarse.
  constraint entrega_actividad_nota_ck check (nota is null or nota between 7 and 10),
  -- nota y fecha de aprobación existen si y solo si el estado es 'aprobado'.
  constraint entrega_actividad_aprobado_ck check (
    (estado = 'aprobado' and nota is not null and fecha_aprobacion is not null)
    or (estado <> 'aprobado' and nota is null and fecha_aprobacion is null)
  ),
  -- Un TP pendiente todavía no tiene entrega registrada ni quién la registró.
  constraint entrega_actividad_pendiente_ck check (
    estado <> 'pendiente' or (fecha_entrega is null and fk_registrado_por is null)
  )
);

create index entrega_actividad_fk_actividad_idx on public.entrega_actividad (fk_actividad);

-- El alumno tiene que haber estado matriculado en el curso del TP
-- (matrícula activa o histórica: un alumno que cambió de curso conserva sus entregas viejas).
create function public.entrega_actividad_validate()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if not exists (
    select 1
      from public.actividades act
      join public.matricula m on m.fk_curso = act.fk_curso
     where act.id = new.fk_actividad and m.fk_alumno = new.fk_alumno
  ) then
    raise exception 'El alumno % no está ni estuvo matriculado en el curso del TP %',
      new.fk_alumno, new.fk_actividad
      using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger entrega_actividad_validate_trg
  before insert or update on public.entrega_actividad
  for each row execute function public.entrega_actividad_validate();

comment on column public.entrega_actividad.qr_generado_en is
  'Cuándo se generó el QR de esta entrega. NULL = no se generó QR. El QR contiene solo el id de esta fila (sin nombre ni DNI).';
comment on column public.entrega_actividad.fecha_entrega is
  'Fecha y hora de la PRIMERA entrega (escaneo o carga manual). La app no debe pisarla en un segundo escaneo.';
comment on column public.entrega_actividad.fk_registrado_por is
  'Docente que registró la entrega.';
