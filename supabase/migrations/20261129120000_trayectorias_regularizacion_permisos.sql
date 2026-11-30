-- =====================================================================
-- GestorESRN · Migración 09 · Trayectorias, regularización y permisos
-- =====================================================================
-- Implementa supabase/diseno_trayectorias.md:
--   * Trayectoria con DOS estados guardados: 'en curso' y 'aprobada'
--     (desaparece 'vencida-perdida'). "Adeudada" se CALCULA: en curso con su
--     año lectivo ya cerrado (o cargada por pase sin curso).
--   * Una trayectoria por alumno + área + año del ciclo (nadie repite; si cambia
--     de división o turno en el año, se actualiza el curso de la misma fila).
--   * Bloqueo: no se aprueba un año si en esa área hay uno anterior sin aprobar.
--   * Vías de aprobación: cursada, regularización (guía + defensa), externa
--     (FinEs, ministerio, otra escuela) y forzada por SAGE (solo admin, con motivo).
--   * Instancias de regularización: máx. 6 por alumno y área por año, 3 por cuatrimestre.
--   * Cierre de año con vista previa; carga externa / pase; forzado por SAGE.
--   * asignacion_dictado: un solo docente "a cargo" por materia y curso, y suplencias.
--   * alumnos.fecha_egreso (el título se calcula desde las trayectorias).
--
-- Las POLÍTICAS RLS (quién lee y quién escribe) van en la próxima migración,
-- junto con Supabase Auth. Acá quedan las funciones auxiliares que van a usar.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Enums
-- ---------------------------------------------------------------------

-- Estado de trayectoria: solo 'en curso' y 'aprobada'.
-- Postgres no permite quitar un valor de un enum: se recrea el tipo.
-- 'vencida-perdida' pasa a 'en curso' (con su año cerrado cuenta como adeudada).
alter table public.trayectoria drop constraint trayectoria_aprobada_fecha_ck;
alter table public.trayectoria alter column estado drop default;
alter type public.estado_trayectoria_enum rename to estado_trayectoria_enum_old;
create type public.estado_trayectoria_enum as enum ('en curso', 'aprobada');
alter table public.trayectoria
  alter column estado type public.estado_trayectoria_enum
  using (case when estado::text = 'aprobada' then 'aprobada' else 'en curso' end)::public.estado_trayectoria_enum;
alter table public.trayectoria alter column estado set default 'en curso';
drop type public.estado_trayectoria_enum_old;

create type public.via_aprobacion_enum as enum ('cursada', 'regularizacion', 'externa', 'forzada_sage');
create type public.origen_trayectoria_enum as enum ('escuela', 'pase', 'externa');
create type public.resultado_instancia_enum as enum ('aprobado', 'desaprobado', 'ausente');
create type public.tipo_asignacion_enum as enum ('titular', 'suplente');


-- ---------------------------------------------------------------------
-- 2. Parámetros por año lectivo (cuatrimestres y cierre)
-- ---------------------------------------------------------------------
create table public.parametros_anio_lectivo (
  id                      uuid primary key default gen_random_uuid(),   -- la bitácora necesita un id uuid
  anio_lectivo            smallint not null unique,
  fin_primer_cuatrimestre date not null,
  fecha_cierre            date not null,
  cierre_ejecutado_en     timestamptz,
  fk_cierre_por           uuid references public.personal (id) on delete restrict,
  constraint parametros_anio_ck check (anio_lectivo between 2000 and 2100),
  constraint parametros_cuatrimestre_ck check (
    extract(year from fin_primer_cuatrimestre) = anio_lectivo
  ),
  -- Cierre: 15/12 en general, nunca después del 20/12.
  constraint parametros_cierre_ck check (
    extract(year from fecha_cierre) = anio_lectivo
    and fecha_cierre <= make_date(anio_lectivo, 12, 20)
    and fecha_cierre > fin_primer_cuatrimestre
  )
);

comment on table public.parametros_anio_lectivo is
  'Configuración de cada año lectivo. Una trayectoria en curso cuyo año tiene cierre_ejecutado_en cuenta como ADEUDADA.';


-- ---------------------------------------------------------------------
-- 3. Trayectoria: columnas nuevas
-- ---------------------------------------------------------------------
alter table public.trayectoria
  add column anio_del_ciclo             smallint,
  add column aprobada_via               public.via_aprobacion_enum,
  add column origen                     public.origen_trayectoria_enum not null default 'escuela',
  add column institucion_o_plan         text,
  add column motivo_forzado             text,
  add column fk_forzado_por             uuid references public.personal (id) on delete restrict,
  add column forzado_en                 timestamptz,
  add column perdida_por_correlatividad boolean not null default false;

-- Datos existentes (en una base con datos reales): año del ciclo desde el curso
-- y vía 'cursada' para lo ya aprobado.
update public.trayectoria t
   set anio_del_ciclo = substring(c.agrupamiento from 1 for 1)::smallint
  from public.cursos c
 where c.id = t.fk_curso;
update public.trayectoria set aprobada_via = 'cursada' where estado = 'aprobada';

alter table public.trayectoria alter column anio_del_ciclo set not null;

-- Pases y vías externas no tienen curso (ni a veces año lectivo) en esta escuela.
alter table public.trayectoria alter column fk_curso drop not null;
alter table public.trayectoria alter column anio_lectivo drop not null;

-- Una sola trayectoria por alumno, área y año del ciclo.
alter table public.trayectoria drop constraint trayectoria_alumno_curso_area_uk;
alter table public.trayectoria
  add constraint trayectoria_alumno_area_anio_uk unique (fk_alumno, area, anio_del_ciclo);

alter table public.trayectoria
  add constraint trayectoria_anio_del_ciclo_ck check (anio_del_ciclo between 1 and 5),
  -- 1° y 2° Ciclo Básico; 3° a 5° Superior u Orientado (igual que en materias).
  add constraint trayectoria_ciclo_coherente_ck check (
    (anio_del_ciclo <= 2 and ciclo_institucional = 'Ciclo Basico')
    or (anio_del_ciclo >= 3 and ciclo_institucional in ('Ciclo Superior', 'Ciclo Orientado'))
  ),
  -- Aprobada ⇔ fecha y vía de aprobación.
  add constraint trayectoria_aprobada_fecha_ck check (
    (estado = 'aprobada' and aprobado_fecha is not null and aprobada_via is not null)
    or (estado <> 'aprobada' and aprobado_fecha is null and aprobada_via is null)
  ),
  -- Lo cursado en la escuela tiene curso y año lectivo.
  add constraint trayectoria_origen_escuela_ck check (
    origen <> 'escuela' or (fk_curso is not null and anio_lectivo is not null)
  ),
  -- Pases y vías externas dicen de dónde vienen.
  add constraint trayectoria_origen_externo_ck check (
    origen = 'escuela' or (institucion_o_plan is not null and btrim(institucion_o_plan) <> '')
  ),
  add constraint trayectoria_via_externa_ck check (
    aprobada_via is distinct from 'externa'
    or (institucion_o_plan is not null and btrim(institucion_o_plan) <> '')
  ),
  -- Forzado por SAGE: motivo escrito obligatorio y fecha del forzado.
  add constraint trayectoria_forzada_ck check (
    (aprobada_via = 'forzada_sage' and motivo_forzado is not null and btrim(motivo_forzado) <> '' and forzado_en is not null)
    or (aprobada_via is distinct from 'forzada_sage' and motivo_forzado is null and fk_forzado_por is null and forzado_en is null)
  );

create index trayectoria_fk_curso_idx on public.trayectoria (fk_curso);

comment on column public.trayectoria.perdida_por_correlatividad is
  'true = en el cierre la cursada estaba completa, pero se perdió por adeudar el año anterior del área.';


-- ---------------------------------------------------------------------
-- 4. Validación de trayectoria (reemplaza la de la migración 04)
-- ---------------------------------------------------------------------
create or replace function public.trayectoria_validate()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_anio_curso   smallint;
  v_ciclo_curso  smallint;
  v_total        integer;
  v_falta        integer;
  v_anterior     integer;
begin
  -- Con curso: año lectivo y año del ciclo salen del curso.
  if new.fk_curso is not null then
    select c.anio_lectivo, substring(c.agrupamiento from 1 for 1)::smallint
      into v_anio_curso, v_ciclo_curso
      from public.cursos c where c.id = new.fk_curso;

    if new.anio_del_ciclo is null then
      new.anio_del_ciclo := v_ciclo_curso;
    end if;
    if new.anio_lectivo is null then
      new.anio_lectivo := v_anio_curso;
    end if;

    if new.anio_lectivo is distinct from v_anio_curso then
      raise exception 'trayectoria.anio_lectivo (%) debe coincidir con el año lectivo del curso (%)',
        new.anio_lectivo, v_anio_curso
        using errcode = '23514';
    end if;
    if new.anio_del_ciclo is distinct from v_ciclo_curso then
      raise exception 'trayectoria.anio_del_ciclo (%) debe coincidir con el año del curso (%)',
        new.anio_del_ciclo, v_ciclo_curso
        using errcode = '23514';
    end if;
  end if;

  -- Reglas al APROBAR (pasar a 'aprobada' o insertar ya aprobada).
  if new.estado = 'aprobada'
     and (tg_op = 'INSERT' or old.estado is distinct from 'aprobada') then

    -- Bloqueo por orden: todos los años anteriores del área cargados y aprobados.
    select count(*) into v_anterior
      from generate_series(1, new.anio_del_ciclo - 1) as g(anio)
     where not exists (
       select 1 from public.trayectoria t
        where t.fk_alumno = new.fk_alumno
          and t.area = new.area
          and t.anio_del_ciclo = g.anio
          and t.estado = 'aprobada'
     );
    if v_anterior > 0 then
      raise exception 'No se puede aprobar % año de %: hay % año(s) anterior(es) del área sin aprobar o sin cargar',
        new.anio_del_ciclo || '°', new.area, v_anterior
        using errcode = '23514',
              hint = 'Se aprueba siempre el año más antiguo adeudado. Si faltan cargar años (pase), cargarlos primero.';
    end if;

    if new.aprobada_via = 'cursada' then
      -- Todo o nada: materias cargadas y TODAS aprobadas.
      select count(*), count(*) filter (where not tm.aprobada)
        into v_total, v_falta
        from public.trayectoria_materia tm
       where tm.fk_trayectoria = new.id;
      if v_total = 0 or v_falta > 0 then
        raise exception 'No se puede aprobar por cursada la trayectoria %: % materia(s) sin aprobar de % cargada(s) (todo o nada)',
          new.id, v_falta, v_total
          using errcode = '23514';
      end if;

    elsif new.aprobada_via = 'regularizacion' then
      -- El área completa se aprueba con una instancia aprobada (sin pasar por materias).
      if not exists (
        select 1 from public.instancia_regularizacion i
         where i.fk_trayectoria = new.id and i.resultado = 'aprobado'
      ) then
        raise exception 'No se puede aprobar por regularización la trayectoria %: no tiene una instancia aprobada',
          new.id
          using errcode = '23514';
      end if;
    end if;
    -- 'externa' y 'forzada_sage': las controlan los checks de la tabla y,
    -- en la app, solo el admin las usa (funciones de la sección 9).
  end if;

  return new;
end;
$$;


-- ---------------------------------------------------------------------
-- 5. Instancias de regularización (guía + defensa) y sus docentes
-- ---------------------------------------------------------------------
create table public.instancia_regularizacion (
  id                 uuid primary key default gen_random_uuid(),
  fk_trayectoria     uuid not null references public.trayectoria (id) on delete restrict,
  fecha              date not null default current_date,   -- fecha de la instancia (define año y cuatrimestre)
  contenidos         text,                                  -- contenidos seleccionados por el docente
  guia_entregada_en  date,
  guia_devuelta_en   date,
  defensa_fecha      date,
  resultado          public.resultado_instancia_enum,       -- null = todavía sin resultado
  nota               smallint,
  observaciones      text,
  fk_registrado_por  uuid references public.personal (id) on delete restrict,
  creado_en          timestamptz not null default now(),
  constraint instancia_nota_ck check (
    (resultado = 'aprobado' and (nota is null or nota between 7 and 10))
    or (resultado is distinct from 'aprobado' and nota is null)
  ),
  constraint instancia_guia_fechas_ck check (
    guia_devuelta_en is null or guia_entregada_en is null or guia_devuelta_en >= guia_entregada_en
  )
);

create index instancia_regularizacion_fk_trayectoria_idx on public.instancia_regularizacion (fk_trayectoria);

create table public.instancia_docente (
  id           uuid primary key default gen_random_uuid(),   -- la bitácora necesita un id uuid
  fk_instancia uuid not null references public.instancia_regularizacion (id) on delete cascade,
  fk_personal  uuid not null references public.personal (id) on delete restrict,
  responsable  boolean not null default false,
  constraint instancia_docente_uk unique (fk_instancia, fk_personal)
);

create index instancia_docente_fk_personal_idx on public.instancia_docente (fk_personal);

-- Cuatrimestre (1 o 2) de una fecha, según los parámetros de su año lectivo.
create function public.cuatrimestre_de(p_fecha date)
returns smallint
language sql
stable
set search_path = ''
as $$
  select case when p_fecha <= p.fin_primer_cuatrimestre then 1 else 2 end::smallint
    from public.parametros_anio_lectivo p
   where p.anio_lectivo = extract(year from p_fecha)::smallint
$$;

-- ¿La trayectoria está adeudada? (en curso + año cerrado, o cargada sin curso)
create function public.trayectoria_adeudada(p_trayectoria uuid)
returns boolean
language sql
stable
set search_path = ''
as $$
  select t.estado = 'en curso'
         and (t.fk_curso is null
              or exists (select 1 from public.parametros_anio_lectivo p
                          where p.anio_lectivo = t.anio_lectivo
                            and p.cierre_ejecutado_en is not null))
    from public.trayectoria t
   where t.id = p_trayectoria
$$;

create function public.instancia_regularizacion_validate()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_alumno  uuid;
  v_area    public.area_enum;
  v_anio    smallint;
  v_cuat    smallint;
  v_en_anio integer;
  v_en_cuat integer;
begin
  select t.fk_alumno, t.area, t.anio_del_ciclo
    into v_alumno, v_area, v_anio
    from public.trayectoria t where t.id = new.fk_trayectoria;

  -- Solo sobre una trayectoria adeudada.
  if tg_op = 'INSERT' and not public.trayectoria_adeudada(new.fk_trayectoria) then
    raise exception 'La trayectoria % no está adeudada (está aprobada o su año lectivo todavía no cerró)',
      new.fk_trayectoria
      using errcode = '23514';
  end if;

  -- Orden: solo la adeudada MÁS ANTIGUA del área.
  if tg_op = 'INSERT' and exists (
    select 1 from public.trayectoria t
     where t.fk_alumno = v_alumno and t.area = v_area
       and t.anio_del_ciclo < v_anio and t.estado = 'en curso'
  ) then
    raise exception 'Primero hay que rendir el año adeudado más antiguo del área (este es %°)', v_anio
      using errcode = '23514';
  end if;

  -- Límites: 6 por año y 3 por cuatrimestre, por alumno en el área.
  v_cuat := public.cuatrimestre_de(new.fecha);
  if v_cuat is null then
    raise exception 'Falta configurar el año lectivo % en parametros_anio_lectivo', extract(year from new.fecha)
      using errcode = '23514';
  end if;

  select count(*),
         count(*) filter (where public.cuatrimestre_de(i.fecha) = v_cuat)
    into v_en_anio, v_en_cuat
    from public.instancia_regularizacion i
    join public.trayectoria t on t.id = i.fk_trayectoria
   where t.fk_alumno = v_alumno and t.area = v_area
     and extract(year from i.fecha) = extract(year from new.fecha)
     and i.id <> new.id;

  if v_en_anio >= 6 then
    raise exception 'El alumno ya tiene 6 instancias de % en %: es el máximo por año', v_area, extract(year from new.fecha)
      using errcode = '23514';
  end if;
  if v_en_cuat >= 3 then
    raise exception 'El alumno ya tiene 3 instancias de % en el %° cuatrimestre: es el máximo', v_area, v_cuat
      using errcode = '23514';
  end if;

  return new;
end;
$$;

create trigger instancia_regularizacion_validate_trg
  before insert or update on public.instancia_regularizacion
  for each row execute function public.instancia_regularizacion_validate();

-- Instancia aprobada → la trayectoria pasa a 'aprobada' por regularización.
create function public.instancia_regularizacion_aprobar()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.resultado = 'aprobado'
     and (tg_op = 'INSERT' or old.resultado is distinct from 'aprobado') then
    update public.trayectoria
       set estado = 'aprobada',
           aprobada_via = 'regularizacion',
           aprobado_fecha = coalesce(new.defensa_fecha, new.fecha)
     where id = new.fk_trayectoria
       and estado = 'en curso';
  end if;
  return new;
end;
$$;

create trigger instancia_regularizacion_aprobar_trg
  after insert or update on public.instancia_regularizacion
  for each row execute function public.instancia_regularizacion_aprobar();


-- ---------------------------------------------------------------------
-- 6. Asignación de dictado: docente a cargo y suplencias
-- ---------------------------------------------------------------------
alter table public.asignacion_dictado
  add column tipo          public.tipo_asignacion_enum not null default 'titular',
  add column a_cargo       boolean not null default false,
  add column vigente_hasta date;

alter table public.asignacion_dictado
  add constraint asignacion_suplente_ck check (
    (tipo = 'suplente' and vigente_hasta is not null and vigente_hasta >= fecha_asignacion)
    or (tipo = 'titular' and vigente_hasta is null)
  );

-- Datos existentes: un titular a cargo por materia y curso (el primero asignado).
update public.asignacion_dictado a
   set a_cargo = true
 where a.id in (
   select distinct on (fk_materia, fk_curso) id
     from public.asignacion_dictado
    where fecha_inactivacion is null and tipo = 'titular'
    order by fk_materia, fk_curso, fecha_asignacion, id
 );

-- Un solo TITULAR a cargo por materia y curso. Una suplencia vigente tiene
-- prioridad sobre él mientras dura (ver docente_a_cargo).
create unique index asignacion_dictado_un_titular_a_cargo_uk
  on public.asignacion_dictado (fk_materia, fk_curso)
  where a_cargo and tipo = 'titular' and fecha_inactivacion is null;

comment on column public.asignacion_dictado.a_cargo is
  'Titular que carga la cursada de esta materia en este curso (en talleres, uno solo). Lo cambia el admin.';
comment on column public.asignacion_dictado.vigente_hasta is
  'Solo suplencias: hasta cuándo. Al vencer, la carga vuelve sola al titular a cargo.';

-- Docente que carga hoy (o en p_fecha) una materia en un curso:
-- la suplencia vigente más reciente; si no hay, el titular a cargo.
create function public.docente_a_cargo(p_materia uuid, p_curso uuid, p_fecha date default current_date)
returns uuid
language sql
stable
set search_path = ''
as $$
  select a.fk_personal
    from public.asignacion_dictado a
   where a.fk_materia = p_materia and a.fk_curso = p_curso
     and a.fecha_inactivacion is null
     and (
       (a.tipo = 'suplente' and p_fecha between a.fecha_asignacion and a.vigente_hasta)
       or (a.tipo = 'titular' and a.a_cargo)
     )
   order by (a.tipo = 'suplente') desc, a.fecha_asignacion desc
   limit 1
$$;


-- ---------------------------------------------------------------------
-- 7. Alumnos: fecha de egreso
-- ---------------------------------------------------------------------
alter table public.alumnos add column fecha_egreso date;

comment on column public.alumnos.fecha_egreso is
  'Terminó su paso por la escuela. El título NO se guarda: se calcula desde las trayectorias (v_situacion_alumno).';


-- ---------------------------------------------------------------------
-- 8. Funciones auxiliares de permisos (las usarán las políticas RLS)
-- ---------------------------------------------------------------------

-- Fila de personal del usuario logueado.
create function public.mi_personal_id()
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select p.id from public.personal p
   where p.auth_user_id = auth.uid() and p.activo
   limit 1
$$;

create function public.es_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.personal p
     where p.auth_user_id = auth.uid() and p.activo and p.rol = 'admin'
  )
$$;

-- Ejecución "de sistema" (SQL directo, Studio, seed, migraciones): sin usuario de la app.
create function public.es_sesion_sistema()
returns boolean
language sql
stable
set search_path = ''
as $$
  select session_user in ('postgres', 'supabase_admin')
$$;

-- ¿El docente dicta (o dictó, si la asignación sigue activa) alguna materia del área en el curso?
create function public.docente_del_area_en_curso(p_personal uuid, p_area public.area_enum, p_curso uuid)
returns boolean
language sql
stable
set search_path = ''
as $$
  select exists (
    select 1
      from public.asignacion_dictado a
      join public.materias m on m.id = a.fk_materia
     where a.fk_personal = p_personal
       and a.fk_curso = p_curso
       and m.area_asignatura = p_area
       and a.fecha_inactivacion is null
       and (a.tipo = 'titular' or current_date between a.fecha_asignacion and a.vigente_hasta)
  )
$$;

-- Curso actual del alumno (matrícula activa).
create function public.curso_actual(p_alumno uuid)
returns uuid
language sql
stable
set search_path = ''
as $$
  select m.fk_curso from public.matricula m
   where m.fk_alumno = p_alumno and m.activa
   limit 1
$$;


-- ---------------------------------------------------------------------
-- 9. Funciones del admin: carga externa / pase, forzar por SAGE, cierre de año
-- ---------------------------------------------------------------------

create function public.ciclo_de_anio(p_anio integer)
returns public.ciclo_enum
language sql
immutable
as $$
  select case when p_anio <= 2 then 'Ciclo Basico'
              when p_anio <= 4 then 'Ciclo Superior'
              else 'Ciclo Orientado' end::public.ciclo_enum
$$;

create function public.exigir_admin()
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not (public.es_admin() or public.es_sesion_sistema()) then
    raise exception 'Solo el administrador puede hacer esta operación'
      using errcode = '42501';
  end if;
end;
$$;

-- Carga de trayectorias que vienen de afuera (pase desde otra escuela) o
-- aprobadas por una vía externa (FinEs, ministerio). Carga los años en orden.
--   p_estado = 'aprobada' → años aprobados (vía 'externa');
--   p_estado = 'en curso' → años que el alumno trae adeudados (solo pases).
create function public.cargar_trayectorias_externas(
  p_alumno      uuid,
  p_area        public.area_enum,
  p_desde       smallint,
  p_hasta       smallint,
  p_estado      public.estado_trayectoria_enum,
  p_origen      public.origen_trayectoria_enum,
  p_institucion text,
  p_fecha       date default current_date
)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_anio smallint;
  v_n    integer := 0;
begin
  perform public.exigir_admin();
  if p_origen = 'escuela' then
    raise exception 'Para cargas externas el origen es pase o externa';
  end if;
  if p_desde < 1 or p_hasta > 5 or p_desde > p_hasta then
    raise exception 'Rango de años inválido (% a %)', p_desde, p_hasta;
  end if;

  for v_anio in p_desde .. p_hasta loop
    if exists (select 1 from public.trayectoria t
                where t.fk_alumno = p_alumno and t.area = p_area and t.anio_del_ciclo = v_anio) then
      if p_estado = 'aprobada' then
        update public.trayectoria
           set estado = 'aprobada', aprobada_via = 'externa', aprobado_fecha = p_fecha,
               institucion_o_plan = coalesce(institucion_o_plan, p_institucion)
         where fk_alumno = p_alumno and area = p_area and anio_del_ciclo = v_anio
           and estado = 'en curso';
      end if;
    else
      insert into public.trayectoria
        (fk_alumno, fk_curso, area, ciclo_institucional, anio_lectivo, anio_del_ciclo,
         estado, aprobado_fecha, aprobada_via, origen, institucion_o_plan)
      values
        (p_alumno, null, p_area, public.ciclo_de_anio(v_anio), null, v_anio,
         p_estado,
         case when p_estado = 'aprobada' then p_fecha end,
         case when p_estado = 'aprobada' then 'externa'::public.via_aprobacion_enum end,
         p_origen, p_institucion);
    end if;
    v_n := v_n + 1;
  end loop;
  return v_n;
end;
$$;

-- Forzar por SAGE: copia lo que hace SAGE (aprobar un año aprueba los anteriores).
-- Marca como aprobados, con vía 'forzada_sage' y el motivo, el año pedido y
-- todos los anteriores del área que no estén aprobados.
create function public.forzar_por_sage(
  p_alumno uuid,
  p_area   public.area_enum,
  p_anio   smallint,
  p_motivo text
)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_anio smallint;
  v_n    integer := 0;
  v_yo   uuid := public.mi_personal_id();
begin
  perform public.exigir_admin();
  if p_motivo is null or btrim(p_motivo) = '' then
    raise exception 'El motivo del forzado es obligatorio';
  end if;

  for v_anio in 1 .. p_anio loop
    if exists (select 1 from public.trayectoria t
                where t.fk_alumno = p_alumno and t.area = p_area and t.anio_del_ciclo = v_anio) then
      update public.trayectoria
         set estado = 'aprobada', aprobada_via = 'forzada_sage', aprobado_fecha = current_date,
             motivo_forzado = p_motivo, fk_forzado_por = v_yo, forzado_en = now()
       where fk_alumno = p_alumno and area = p_area and anio_del_ciclo = v_anio
         and estado = 'en curso';
      v_n := v_n + (case when found then 1 else 0 end);
    else
      insert into public.trayectoria
        (fk_alumno, fk_curso, area, ciclo_institucional, anio_lectivo, anio_del_ciclo,
         estado, aprobado_fecha, aprobada_via, origen, institucion_o_plan,
         motivo_forzado, fk_forzado_por, forzado_en)
      values
        (p_alumno, null, p_area, public.ciclo_de_anio(v_anio), null, v_anio,
         'aprobada', current_date, 'forzada_sage', 'externa', 'SAGE',
         p_motivo, v_yo, now());
      v_n := v_n + 1;
    end if;
  end loop;
  return v_n;
end;
$$;

-- Cierre de año. Con p_aplicar = false (por defecto) es solo VISTA PREVIA:
-- devuelve qué pasaría con cada trayectoria en curso del año, sin cambiar nada.
-- Con p_aplicar = true aplica y registra el cierre en parametros_anio_lectivo.
create function public.cierre_anio_lectivo(p_anio smallint, p_aplicar boolean default false)
returns table (
  fk_trayectoria uuid,
  fk_alumno      uuid,
  area           public.area_enum,
  anio_del_ciclo smallint,
  resultado      text
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_param public.parametros_anio_lectivo%rowtype;
begin
  perform public.exigir_admin();

  select * into v_param from public.parametros_anio_lectivo p where p.anio_lectivo = p_anio;
  if not found then
    raise exception 'Falta configurar el año lectivo % en parametros_anio_lectivo', p_anio;
  end if;
  if v_param.cierre_ejecutado_en is not null then
    raise exception 'El año lectivo % ya fue cerrado el %', p_anio, v_param.cierre_ejecutado_en;
  end if;

  create temporary table if not exists cierre_tmp (
    fk_trayectoria uuid, fk_alumno uuid, area public.area_enum,
    anio_del_ciclo smallint, resultado text
  ) on commit drop;
  delete from cierre_tmp;

  insert into cierre_tmp
  select t.id, t.fk_alumno, t.area, t.anio_del_ciclo,
         case
           when not completa.ok then 'adeudada: cursada incompleta'
           when t.anio_del_ciclo > 1 and not anterior.ok then 'adeudada: perdida por correlatividad'
           else 'aprobada por cursada'
         end
    from public.trayectoria t
    cross join lateral (
      select count(*) > 0 and count(*) filter (where not tm.aprobada) = 0 as ok
        from public.trayectoria_materia tm where tm.fk_trayectoria = t.id
    ) completa
    cross join lateral (
      select exists (
        select 1 from public.trayectoria tp
         where tp.fk_alumno = t.fk_alumno and tp.area = t.area
           and tp.anio_del_ciclo = t.anio_del_ciclo - 1 and tp.estado = 'aprobada'
      ) as ok
    ) anterior
   where t.anio_lectivo = p_anio
     and t.estado = 'en curso'
     and t.origen = 'escuela';

  if p_aplicar then
    update public.trayectoria t
       set estado = 'aprobada', aprobada_via = 'cursada', aprobado_fecha = v_param.fecha_cierre
      from cierre_tmp c
     where c.fk_trayectoria = t.id and c.resultado = 'aprobada por cursada';

    update public.trayectoria t
       set perdida_por_correlatividad = true
      from cierre_tmp c
     where c.fk_trayectoria = t.id and c.resultado = 'adeudada: perdida por correlatividad';

    update public.parametros_anio_lectivo
       set cierre_ejecutado_en = now(), fk_cierre_por = public.mi_personal_id()
     where parametros_anio_lectivo.anio_lectivo = p_anio;
  end if;

  return query select * from cierre_tmp order by 2, 3, 4;
end;
$$;

-- Solo usuarios logueados pueden llamar a las funciones del admin
-- (adentro, exigir_admin() verifica que sea admin).
revoke execute on function public.cargar_trayectorias_externas(uuid, public.area_enum, smallint, smallint, public.estado_trayectoria_enum, public.origen_trayectoria_enum, text, date) from public, anon;
revoke execute on function public.forzar_por_sage(uuid, public.area_enum, smallint, text) from public, anon;
revoke execute on function public.cierre_anio_lectivo(smallint, boolean) from public, anon;
grant execute on function public.cargar_trayectorias_externas(uuid, public.area_enum, smallint, smallint, public.estado_trayectoria_enum, public.origen_trayectoria_enum, text, date) to authenticated;
grant execute on function public.forzar_por_sage(uuid, public.area_enum, smallint, text) to authenticated;
grant execute on function public.cierre_anio_lectivo(smallint, boolean) to authenticated;


-- ---------------------------------------------------------------------
-- 10. Vistas de consulta (respetan el RLS de quien consulta)
-- ---------------------------------------------------------------------

-- Estado calculado de cada trayectoria: cursando / adeudada / aprobada,
-- y si es la próxima a rendir (la adeudada más antigua del área).
create view public.v_trayectoria_situacion
with (security_invoker = true) as
select t.id,
       t.fk_alumno,
       t.area,
       t.anio_del_ciclo,
       t.anio_lectivo,
       t.fk_curso,
       t.estado,
       t.aprobada_via,
       t.origen,
       t.perdida_por_correlatividad,
       case
         when t.estado = 'aprobada' then 'aprobada'
         when t.fk_curso is null or p.cierre_ejecutado_en is not null then 'adeudada'
         else 'cursando'
       end as situacion,
       (t.estado = 'en curso'
        and (t.fk_curso is null or p.cierre_ejecutado_en is not null)
        and not exists (
          select 1 from public.trayectoria t2
           where t2.fk_alumno = t.fk_alumno and t2.area = t.area
             and t2.anio_del_ciclo < t.anio_del_ciclo and t2.estado = 'en curso'
        )) as proxima_a_rendir
  from public.trayectoria t
  left join public.parametros_anio_lectivo p on p.anio_lectivo = t.anio_lectivo;

-- Alerta de noviembre/diciembre: cursada completa este año, pero adeuda el año
-- anterior del área → si no lo aprueba antes del cierre, pierde este año.
create view public.v_cursada_condicionada
with (security_invoker = true) as
select s.id as fk_trayectoria, s.fk_alumno, s.area, s.anio_del_ciclo, s.fk_curso,
       ant.id as fk_trayectoria_adeudada, ant.anio_del_ciclo as anio_adeudado
  from public.v_trayectoria_situacion s
  join public.trayectoria ant
    on ant.fk_alumno = s.fk_alumno and ant.area = s.area
   and ant.anio_del_ciclo = s.anio_del_ciclo - 1 and ant.estado = 'en curso'
 where s.situacion = 'cursando'
   and exists (select 1 from public.trayectoria_materia tm where tm.fk_trayectoria = s.id)
   and not exists (select 1 from public.trayectoria_materia tm where tm.fk_trayectoria = s.id and not tm.aprobada);

-- Instancias usadas por alumno, área, año y cuatrimestre (máx. 6 por año, 3 por cuatrimestre).
create view public.v_instancias_usadas
with (security_invoker = true) as
select t.fk_alumno, t.area,
       extract(year from i.fecha)::smallint as anio,
       public.cuatrimestre_de(i.fecha) as cuatrimestre,
       count(*) as usadas
  from public.instancia_regularizacion i
  join public.trayectoria t on t.id = i.fk_trayectoria
 group by 1, 2, 3, 4;

-- Situación de cada alumno: cursando / egresado con título / egresado sin título / baja.
-- Con título = egresado sin trayectorias en curso y con 5° aprobado en sus áreas.
create view public.v_situacion_alumno
with (security_invoker = true) as
select a.id as fk_alumno,
       case
         when a.fecha_egreso is not null
              and not exists (select 1 from public.trayectoria t where t.fk_alumno = a.id and t.estado = 'en curso')
              and exists (select 1 from public.trayectoria t where t.fk_alumno = a.id and t.anio_del_ciclo = 5 and t.estado = 'aprobada')
           then 'egresado con título'
         when a.fecha_egreso is not null then 'egresado sin título'
         when not a.activo then 'baja'
         else 'cursando'
       end as situacion,
       (select count(*) from public.trayectoria t where t.fk_alumno = a.id and t.estado = 'en curso') as trayectorias_en_curso
  from public.alumnos a;


-- ---------------------------------------------------------------------
-- 11. Auditoría y RLS para las tablas nuevas
-- ---------------------------------------------------------------------
create trigger parametros_anio_lectivo_audit_trg
  after insert or update or delete on public.parametros_anio_lectivo
  for each row execute function public.audit_row_change();
create trigger instancia_regularizacion_audit_trg
  after insert or update or delete on public.instancia_regularizacion
  for each row execute function public.audit_row_change();
create trigger instancia_docente_audit_trg
  after insert or update or delete on public.instancia_docente
  for each row execute function public.audit_row_change();

alter table public.parametros_anio_lectivo  enable row level security;
alter table public.instancia_regularizacion enable row level security;
alter table public.instancia_docente        enable row level security;
