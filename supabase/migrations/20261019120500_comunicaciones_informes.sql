-- =====================================================================
-- GestorESRN · Migración 06 · Comunicaciones (cuaderno digital) e Informes
-- =====================================================================

-- ---------------------------------------------------------------------
-- MENSAJES_POTENCIALES (mensaje del cuaderno de comunicaciones, por curso y día)
-- ---------------------------------------------------------------------
create table public.mensajes_potenciales (
  id          uuid primary key default gen_random_uuid(),
  fk_curso    uuid not null references public.cursos (id) on delete restrict,
  fk_personal uuid not null references public.personal (id) on delete restrict,
  fecha       date not null default current_date,
  mensaje     text not null,
  constraint mensajes_potenciales_mensaje_ck check (btrim(mensaje) <> '')
);

create index mensajes_potenciales_fk_curso_idx on public.mensajes_potenciales (fk_curso);
create index mensajes_potenciales_fk_personal_idx on public.mensajes_potenciales (fk_personal);

-- ---------------------------------------------------------------------
-- MENSAJE_FAMILIA_TUTOR (una fila por alumno que recibe el mensaje: firmas/autorizaciones)
-- ---------------------------------------------------------------------
-- Se copia un registro por alumno matriculado AL MOMENTO del envío, así un cambio
-- de curso posterior no hace "desaparecer" al alumno de un mensaje ya enviado.
create table public.mensaje_familia_tutor (
  id               uuid primary key default gen_random_uuid(),
  fk_mensaje       uuid not null references public.mensajes_potenciales (id) on delete restrict,
  fk_alumno        uuid not null references public.alumnos (id) on delete restrict,
  fk_matricula     uuid not null references public.matricula (id) on delete restrict,
  persona_autoriza public.persona_autoriza_enum,
  firmado          boolean not null default false,
  fecha_firma      date,
  medio            public.medio_mensaje_enum,
  constraint mensaje_familia_tutor_uk unique (fk_mensaje, fk_alumno),
  -- Firmado implica saber quién, cuándo y por qué medio. Sin firma, no hay fecha.
  constraint mensaje_familia_tutor_firma_ck check (
    (firmado and fecha_firma is not null and persona_autoriza is not null and medio is not null)
    or (not firmado and fecha_firma is null)
  )
);

create index mensaje_familia_tutor_fk_alumno_idx on public.mensaje_familia_tutor (fk_alumno);
create index mensaje_familia_tutor_fk_matricula_idx on public.mensaje_familia_tutor (fk_matricula);

-- La matrícula debe ser del mismo alumno y del mismo curso al que se dirigió el mensaje.
create function public.mensaje_familia_tutor_validate()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_alumno_matricula uuid;
  v_curso_matricula  uuid;
  v_curso_mensaje    uuid;
begin
  select m.fk_alumno, m.fk_curso into v_alumno_matricula, v_curso_matricula
    from public.matricula m where m.id = new.fk_matricula;
  select mp.fk_curso into v_curso_mensaje
    from public.mensajes_potenciales mp where mp.id = new.fk_mensaje;

  if v_alumno_matricula is distinct from new.fk_alumno then
    raise exception 'El alumno (%) no coincide con el alumno de la matrícula (%)',
      new.fk_alumno, v_alumno_matricula
      using errcode = '23514';
  end if;

  if v_curso_matricula is distinct from v_curso_mensaje then
    raise exception 'La matrícula pertenece a un curso distinto al del mensaje'
      using errcode = '23514';
  end if;

  return new;
end;
$$;

create trigger mensaje_familia_tutor_validate_trg
  before insert or update on public.mensaje_familia_tutor
  for each row execute function public.mensaje_familia_tutor_validate();

-- ---------------------------------------------------------------------
-- INFORMES (cortes de asistencia/trabajo/participación a una fecha)
-- ---------------------------------------------------------------------
-- Cada fila es una "foto" generada al tocar el botón. Los porcentajes se calculan
-- agregando TODAS las filas de desempeño del alumno hasta fecha_generacion:
--   * por materia:        fk_materia con valor, fk_trayectoria vacío
--   * total del área:     fk_trayectoria con valor, fk_materia vacío
--   % asistencia total = Σ presentes de todas las materias / Σ clases dictadas × 100
--   (suma de presentes sobre suma de clases, NO promedio de porcentajes)
create table public.informes (
  id                  uuid primary key default gen_random_uuid(),
  fk_alumno           uuid not null references public.alumnos (id) on delete restrict,
  fk_curso            uuid not null references public.cursos (id) on delete restrict,
  fk_materia          uuid references public.materias (id) on delete restrict,
  fk_trayectoria      uuid references public.trayectoria (id) on delete restrict,
  fecha_generacion    date not null default current_date,
  pct_asistencia      numeric(5,2) not null,
  pct_trabajo         numeric(5,2) not null,
  pct_participacion   numeric(5,2) not null,
  informe_cualitativo text,
  constraint informes_pct_ck check (
    pct_asistencia between 0 and 100
    and pct_trabajo between 0 and 100
    and pct_participacion between 0 and 100
  ),
  -- Exactamente uno de los dos: materia puntual o total del área (trayectoria).
  constraint informes_materia_o_trayectoria_ck check (
    (fk_materia is not null and fk_trayectoria is null)
    or (fk_materia is null and fk_trayectoria is not null)
  )
);

create index informes_fk_alumno_idx on public.informes (fk_alumno);
create index informes_fk_curso_idx on public.informes (fk_curso);

-- La trayectoria del informe debe ser del mismo alumno.
create function public.informes_validate()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_alumno_trayectoria uuid;
begin
  if new.fk_trayectoria is not null then
    select t.fk_alumno into v_alumno_trayectoria
      from public.trayectoria t where t.id = new.fk_trayectoria;

    if v_alumno_trayectoria is distinct from new.fk_alumno then
      raise exception 'El alumno del informe (%) no coincide con el alumno de la trayectoria (%)',
        new.fk_alumno, v_alumno_trayectoria
        using errcode = '23514';
    end if;
  end if;
  return new;
end;
$$;

create trigger informes_validate_trg
  before insert or update on public.informes
  for each row execute function public.informes_validate();
