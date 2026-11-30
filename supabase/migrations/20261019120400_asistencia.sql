-- =====================================================================
-- GestorESRN · Migración 05 · Asistencia diaria
--                             (Clases dictadas, Desempeño, Control de salidas)
-- =====================================================================

-- ---------------------------------------------------------------------
-- CLASES_DICTADAS (una por curso + materia + fecha)
-- ---------------------------------------------------------------------
-- Si dos docentes de un taller abren la asistencia el mismo día, el segundo
-- encuentra la clase ya creada por el primero (la restricción única lo garantiza).
create table public.clases_dictadas (
  id                      uuid primary key default gen_random_uuid(),
  fk_curso                uuid not null references public.cursos (id) on delete restrict,
  fk_materia              uuid not null references public.materias (id) on delete restrict,
  fecha                   date not null,
  fk_docente_responsable  uuid not null references public.personal (id) on delete restrict,
  -- Hora del primer "Presente" de la clase: base para calcular "Tarde" (> 15 min).
  hora_primer_presente    time,
  hubo_clase              boolean not null default true,   -- false: paro, feriado, ausencia docente
  cerrada                 boolean not null default false,
  observaciones_generales text,
  constraint clases_dictadas_uk unique (fk_curso, fk_materia, fecha),
  constraint clases_dictadas_sin_clase_ck check (hubo_clase or hora_primer_presente is null)
);

create index clases_dictadas_fk_docente_idx on public.clases_dictadas (fk_docente_responsable);
create index clases_dictadas_fecha_idx on public.clases_dictadas (fecha);

-- ---------------------------------------------------------------------
-- DESEMPENO_DIARIO_POR_MATERIA (una fila por alumno y clase)
-- ---------------------------------------------------------------------
create table public.desempeno_diario_por_materia (
  id                     uuid primary key default gen_random_uuid(),
  fk_clase_dictada       uuid not null references public.clases_dictadas (id) on delete restrict,
  fk_alumno              uuid not null references public.alumnos (id) on delete restrict,
  fk_trayectoria         uuid references public.trayectoria (id) on delete restrict,
  fk_actividades         uuid references public.actividades (id) on delete restrict,
  hora_asistencia        time,
  presente               boolean not null,
  tarde                  boolean not null default false,
  anotaciones_docente    text,
  anotaciones_alumno     text,
  retirada_anticipada    time,
  trabaja                boolean not null default true,
  participa_oralmente    boolean not null default false,
  situacion_problematica text,
  constraint desempeno_clase_alumno_uk unique (fk_clase_dictada, fk_alumno)
);

create index desempeno_fk_alumno_idx on public.desempeno_diario_por_materia (fk_alumno);
create index desempeno_fk_trayectoria_idx on public.desempeno_diario_por_materia (fk_trayectoria);
create index desempeno_fk_actividades_idx on public.desempeno_diario_por_materia (fk_actividades);

comment on column public.desempeno_diario_por_materia.trabaja is
  'Solo tiene significado si presente = true. Al calcular porcentajes SIEMPRE filtrar por presente.';

-- Validaciones y normalización del desempeño:
--  * el alumno debe coincidir con el alumno de la trayectoria (denormalización validada);
--  * no se registra desempeño en una clase marcada como "no hubo clase";
--  * el TP trabajado (fk_actividades) debe ser del mismo curso y materia de la clase;
--  * si presente = false, se limpian los datos que solo aplican a quien estuvo
--    (hora, tarde, participación, retiro). Así, destildar "Presente" por error
--    no deja datos incoherentes. `trabaja` no se toca: si se vuelve a marcar
--    presente, conserva su valor y no queda un "no trabaja" fantasma.
create function public.desempeno_validate()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_alumno_trayectoria uuid;
  v_hubo_clase         boolean;
  v_curso_clase        uuid;
  v_materia_clase      uuid;
begin
  if new.fk_trayectoria is not null then
    select t.fk_alumno into v_alumno_trayectoria
      from public.trayectoria t where t.id = new.fk_trayectoria;

    if v_alumno_trayectoria is distinct from new.fk_alumno then
      raise exception 'El alumno del desempeño (%) no coincide con el alumno de la trayectoria (%)',
        new.fk_alumno, v_alumno_trayectoria
        using errcode = '23514';
    end if;
  end if;

  select c.hubo_clase, c.fk_curso, c.fk_materia into v_hubo_clase, v_curso_clase, v_materia_clase
    from public.clases_dictadas c where c.id = new.fk_clase_dictada;

  if new.fk_actividades is not null and not exists (
    select 1 from public.actividades act
     where act.id = new.fk_actividades
       and act.fk_curso = v_curso_clase and act.fk_materia = v_materia_clase
  ) then
    raise exception 'El TP % no corresponde al curso y la materia de la clase %',
      new.fk_actividades, new.fk_clase_dictada
      using errcode = '23514';
  end if;

  if v_hubo_clase is false then
    raise exception 'No se puede registrar desempeño en una clase marcada como "no hubo clase" (%)',
      new.fk_clase_dictada
      using errcode = '23514';
  end if;

  if not new.presente then
    new.hora_asistencia     := null;
    new.tarde               := false;
    new.participa_oralmente := false;
    new.retirada_anticipada := null;
  end if;

  return new;
end;
$$;

create trigger desempeno_validate_trg
  before insert or update on public.desempeno_diario_por_materia
  for each row execute function public.desempeno_validate();

-- ---------------------------------------------------------------------
-- CONTROL_SALIDAS (salidas y regresos durante la clase; una fila por salida)
-- ---------------------------------------------------------------------
-- Las horas las toma la app desde una API externa. Si la API no responde,
-- la hora se carga a mano y se deja constancia en `notas`.
create table public.control_salidas (
  id            uuid primary key default gen_random_uuid(),
  fk_desempeno  uuid not null references public.desempeno_diario_por_materia (id) on delete restrict,
  fk_alumno     uuid not null references public.alumnos (id) on delete restrict,
  salida_clase  time not null,
  motivo        public.motivo_salida_enum not null,
  otro_motivo   text,
  vuelta_clase  time,
  -- Calculado por la base: no se puede desincronizar de las horas ni editar a mano.
  tiempo_salida interval generated always as (vuelta_clase - salida_clase) stored,
  notas         text,
  constraint control_salidas_horas_ck check (vuelta_clase is null or vuelta_clase >= salida_clase),
  constraint control_salidas_otro_motivo_ck check (
    motivo <> 'Otro' or (otro_motivo is not null and btrim(otro_motivo) <> '')
  )
);

create index control_salidas_fk_desempeno_idx on public.control_salidas (fk_desempeno);
create index control_salidas_fk_alumno_idx on public.control_salidas (fk_alumno);

-- El alumno debe coincidir con el del desempeño, y debe haber estado presente
-- (el botón Salida/Regreso solo se activa para alumnos presentes).
create function public.control_salidas_validate()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_alumno   uuid;
  v_presente boolean;
begin
  select d.fk_alumno, d.presente into v_alumno, v_presente
    from public.desempeno_diario_por_materia d where d.id = new.fk_desempeno;

  if v_alumno is distinct from new.fk_alumno then
    raise exception 'El alumno de la salida (%) no coincide con el alumno del desempeño (%)',
      new.fk_alumno, v_alumno
      using errcode = '23514';
  end if;

  if v_presente is not true then
    raise exception 'No se puede registrar una salida de clase para un alumno ausente'
      using errcode = '23514';
  end if;

  return new;
end;
$$;

create trigger control_salidas_validate_trg
  before insert or update on public.control_salidas
  for each row execute function public.control_salidas_validate();
