-- =====================================================================
-- GestorESRN · Migración 14 · Dashboards por área, curso y materia
-- =====================================================================
-- Consulta (todos los docentes del área; el admin ve todas las áreas):
--   areas_del_docente        → áreas que el usuario puede consultar
--   cursos_del_area          → cursos del año con materias del área, por turno
--   dashboard_curso_area     → asistencia promedio por materia, docentes a cargo,
--                              alumnos con 1° cuatrimestre / área aprobada
--   dashboard_materia_curso  → por alumno: asistencia, TPs adeudados, cuatrimestres,
--                              trayectorias anteriores adeudadas
-- Carga (docente a cargo o admin):
--   marcar_cuatrimestre      → 1° o 2° cuatrimestre aprobado de una materia;
--                              con los dos aprobados, la materia queda aprobada.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Áreas y cursos
-- ---------------------------------------------------------------------
create function public.areas_del_docente()
returns setof public.area_enum
language sql
stable
security definer
set search_path = ''
as $$
  select distinct m.area_asignatura
    from public.materias m
   where public.es_admin()
      or public.es_docente_del_area(m.area_asignatura)
   order by 1
$$;

create function public.exigir_area(p_area public.area_enum)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not (public.es_admin() or public.es_sesion_sistema() or public.es_docente_del_area(p_area)) then
    raise exception 'No tenés acceso a esta área' using errcode = '42501';
  end if;
end;
$$;

-- Cursos del año lectivo actual que tienen al menos una materia del área asignada.
create function public.cursos_del_area(p_area public.area_enum)
returns table (id uuid, agrupamiento text, turno public.turno_enum, anio_lectivo smallint, alumnos integer)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.exigir_area(p_area);
  return query
  select c.id, c.agrupamiento, c.turno, c.anio_lectivo,
         (select count(*) from public.matricula mt where mt.fk_curso = c.id and mt.activa)::integer
    from public.cursos c
   where c.anio_lectivo = extract(year from public.hoy_ar())::smallint
     and exists (
       select 1 from public.asignacion_dictado a
       join public.materias m on m.id = a.fk_materia
        where a.fk_curso = c.id and m.area_asignatura = p_area and a.fecha_inactivacion is null
     )
   order by c.turno, c.agrupamiento;
end;
$$;


-- ---------------------------------------------------------------------
-- 2. Dashboard del curso (para un área)
-- ---------------------------------------------------------------------
create function public.dashboard_curso_area(p_curso uuid, p_area public.area_enum)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v jsonb;
begin
  perform public.exigir_area(p_area);

  with materias_area as (
    select distinct m.id, m.nombre
      from public.asignacion_dictado a
      join public.materias m on m.id = a.fk_materia
     where a.fk_curso = p_curso and m.area_asignatura = p_area and a.fecha_inactivacion is null
  ),
  alumnos_curso as (
    select al.id, al.apellido, al.nombre
      from public.matricula mt join public.alumnos al on al.id = mt.fk_alumno
     where mt.fk_curso = p_curso and mt.activa
  ),
  tray as (
    select t.id, t.fk_alumno, t.estado,
           (select count(*) from public.trayectoria_materia tm where tm.fk_trayectoria = t.id) as materias,
           (select count(*) from public.trayectoria_materia tm where tm.fk_trayectoria = t.id
              and tm.primer_cuat_aprobado is not null) as cuat1
      from public.trayectoria t
     where t.fk_curso = p_curso and t.area = p_area
  ),
  asis as (  -- asistencia del alumno sumando todas las materias del área en este curso
    select d.fk_alumno,
           count(*) as clases,
           count(*) filter (where d.presente) as presentes
      from public.desempeno_diario_por_materia d
      join public.clases_dictadas c on c.id = d.fk_clase_dictada
     where c.fk_curso = p_curso and c.hubo_clase and c.fk_materia in (select id from materias_area)
     group by d.fk_alumno
  ),
  filas as (
    select ac.id, ac.apellido, ac.nombre,
           coalesce(tr.materias > 0 and tr.cuat1 = tr.materias, false) as primer_cuat,
           coalesce(tr.estado = 'aprobada', false) as area_aprobada,
           exists (
             select 1 from public.trayectoria t2
              where t2.fk_alumno = ac.id and t2.area = p_area and t2.estado = 'en curso'
                and t2.anio_del_ciclo < (select substring(c.agrupamiento from 1 for 1)::smallint
                                           from public.cursos c where c.id = p_curso)
           ) as adeuda_anteriores,
           case when coalesce(asis.clases, 0) = 0 then null
                else round(100.0 * asis.presentes / asis.clases, 1) end as pct_asistencia
      from alumnos_curso ac
      left join tray tr on tr.fk_alumno = ac.id
      left join asis on asis.fk_alumno = ac.id
  )
  select jsonb_build_object(
    'curso', (select c.agrupamiento || ' ' || c.turno || ' ' || c.anio_lectivo from public.cursos c where c.id = p_curso),
    'area', p_area,
    'totales', jsonb_build_object(
      'alumnos', (select count(*) from filas),
      'primer_cuat', (select count(*) from filas where primer_cuat),
      'area_aprobada', (select count(*) from filas where area_aprobada),
      'adeudan_anteriores', (select count(*) from filas where adeuda_anteriores)
    ),
    'materias', coalesce((
      select jsonb_agg(jsonb_build_object(
               'materia_id', ma.id,
               'nombre', ma.nombre,
               'docente_a_cargo', (select p.apellido || ', ' || p.nombre from public.personal p
                                    where p.id = public.docente_a_cargo(ma.id, p_curso)),
               'docentes', (select string_agg(distinct p.apellido || ', ' || p.nombre, ' · ')
                              from public.asignacion_dictado a join public.personal p on p.id = a.fk_personal
                             where a.fk_materia = ma.id and a.fk_curso = p_curso and a.fecha_inactivacion is null),
               'clases', (select count(*) from public.clases_dictadas c
                           where c.fk_curso = p_curso and c.fk_materia = ma.id and c.hubo_clase),
               'pct_asistencia', (select round(100.0 * count(*) filter (where d.presente) / nullif(count(*), 0), 1)
                                    from public.desempeno_diario_por_materia d
                                    join public.clases_dictadas c on c.id = d.fk_clase_dictada
                                   where c.fk_curso = p_curso and c.fk_materia = ma.id and c.hubo_clase)
             ) order by ma.nombre)
        from materias_area ma
    ), '[]'::jsonb),
    'alumnos', coalesce((
      select jsonb_agg(jsonb_build_object(
               'fk_alumno', f.id, 'apellido', f.apellido, 'nombre', f.nombre,
               'primer_cuat', f.primer_cuat, 'area_aprobada', f.area_aprobada,
               'adeuda_anteriores', f.adeuda_anteriores, 'pct_asistencia', f.pct_asistencia
             ) order by f.apellido, f.nombre)
        from filas f
    ), '[]'::jsonb)
  ) into v;
  return v;
end;
$$;


-- ---------------------------------------------------------------------
-- 3. Dashboard de una materia en un curso
-- ---------------------------------------------------------------------
create function public.dashboard_materia_curso(p_curso uuid, p_materia uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v      jsonb;
  v_area public.area_enum;
  v_anio smallint;
begin
  if not public.puede_consultar_materia(p_materia) then
    raise exception 'No tenés acceso a esta materia' using errcode = '42501';
  end if;
  select m.area_asignatura into v_area from public.materias m where m.id = p_materia;
  select substring(c.agrupamiento from 1 for 1)::smallint into v_anio from public.cursos c where c.id = p_curso;

  with alumnos_curso as (
    select al.id, al.apellido, al.nombre
      from public.matricula mt join public.alumnos al on al.id = mt.fk_alumno
     where mt.fk_curso = p_curso and mt.activa
  )
  select jsonb_build_object(
    'materia', (select m.nombre from public.materias m where m.id = p_materia),
    'curso', (select c.agrupamiento || ' ' || c.turno || ' ' || c.anio_lectivo from public.cursos c where c.id = p_curso),
    'area', v_area,
    'docente_a_cargo', (select p.apellido || ', ' || p.nombre from public.personal p
                         where p.id = public.docente_a_cargo(p_materia, p_curso)),
    'puede_cargar', public.puede_cargar(p_materia, p_curso),
    'tps', (select count(*) from public.actividades a where a.fk_curso = p_curso and a.fk_materia = p_materia),
    'alumnos', coalesce((
      select jsonb_agg(jsonb_build_object(
               'fk_alumno', ac.id, 'apellido', ac.apellido, 'nombre', ac.nombre,
               'pct_asistencia', asis.pct,
               'clases', coalesce(asis.clases, 0),
               'tps_adeudados', (
                 select count(*) from public.actividades a
                  left join public.entrega_actividad e on e.fk_actividad = a.id and e.fk_alumno = ac.id
                  where a.fk_curso = p_curso and a.fk_materia = p_materia
                    and coalesce(e.estado, 'pendiente') in ('pendiente', 'devuelto')),
               'cuat1', tm.primer_cuat_aprobado is not null,
               'cuat2', tm.segundo_cuat_aprobado is not null,
               'materia_aprobada', coalesce(tm.aprobada, false),
               'adeuda_anteriores', exists (
                 select 1 from public.trayectoria t2
                  where t2.fk_alumno = ac.id and t2.area = v_area and t2.estado = 'en curso'
                    and t2.anio_del_ciclo < v_anio)
             ) order by ac.apellido, ac.nombre)
        from alumnos_curso ac
        left join lateral (
          select count(*) as clases,
                 round(100.0 * count(*) filter (where d.presente) / nullif(count(*), 0), 1) as pct
            from public.desempeno_diario_por_materia d
            join public.clases_dictadas c on c.id = d.fk_clase_dictada
           where d.fk_alumno = ac.id and c.fk_curso = p_curso and c.fk_materia = p_materia and c.hubo_clase
        ) asis on true
        left join lateral (
          select tm.* from public.trayectoria_materia tm
            join public.trayectoria t on t.id = tm.fk_trayectoria
           where t.fk_alumno = ac.id and t.fk_curso = p_curso and t.area = v_area and tm.fk_materia = p_materia
           limit 1
        ) tm on true
    ), '[]'::jsonb)
  ) into v;
  return v;
end;
$$;


-- ---------------------------------------------------------------------
-- 4. Marcar un cuatrimestre aprobado (docente a cargo o admin)
-- ---------------------------------------------------------------------
-- Usa la trayectoria del alumno en este curso y área (la crea si no existe) y la
-- fila de la materia en su checklist (la crea si no existe).
-- Con los dos cuatrimestres aprobados, la materia queda aprobada; si se desmarca
-- uno, deja de estarlo. La trayectoria del ÁREA la aprueba el cierre de año.
create function public.marcar_cuatrimestre(
  p_alumno uuid, p_curso uuid, p_materia uuid, p_cuatrimestre smallint, p_aprobado boolean
)
returns public.trayectoria_materia
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_area  public.area_enum;
  v_tray  uuid;
  v      public.trayectoria_materia;
  v_fecha date := public.hoy_ar();
begin
  perform public.exigir_carga(p_materia, p_curso, v_fecha);
  if p_cuatrimestre not in (1, 2) then
    raise exception 'El cuatrimestre es 1 o 2';
  end if;
  if not exists (select 1 from public.matricula m where m.fk_alumno = p_alumno and m.fk_curso = p_curso and m.activa) then
    raise exception 'El alumno no está matriculado en este curso';
  end if;

  select m.area_asignatura into v_area from public.materias m where m.id = p_materia;

  select t.id into v_tray from public.trayectoria t
   where t.fk_alumno = p_alumno and t.fk_curso = p_curso and t.area = v_area;
  if v_tray is null then
    insert into public.trayectoria (fk_alumno, fk_curso, area, ciclo_institucional)
    select p_alumno, p_curso, v_area,
           public.ciclo_de_anio(substring(c.agrupamiento from 1 for 1)::integer)
      from public.cursos c where c.id = p_curso
    returning id into v_tray;
  end if;

  insert into public.trayectoria_materia (fk_trayectoria, fk_materia)
  values (v_tray, p_materia)
  on conflict on constraint trayectoria_materia_uk do nothing;

  update public.trayectoria_materia tm
     set primer_cuat_aprobado  = case when p_cuatrimestre = 1 then (case when p_aprobado then coalesce(tm.primer_cuat_aprobado, v_fecha) end)
                                      else tm.primer_cuat_aprobado end,
         segundo_cuat_aprobado = case when p_cuatrimestre = 2 then (case when p_aprobado then coalesce(tm.segundo_cuat_aprobado, v_fecha) end)
                                      else tm.segundo_cuat_aprobado end
   where tm.fk_trayectoria = v_tray and tm.fk_materia = p_materia
  returning * into v;

  -- Materia aprobada = los dos cuatrimestres aprobados.
  update public.trayectoria_materia tm
     set aprobada = (tm.primer_cuat_aprobado is not null and tm.segundo_cuat_aprobado is not null),
         fecha_aprobacion_materia = case when tm.primer_cuat_aprobado is not null and tm.segundo_cuat_aprobado is not null
                                         then greatest(tm.primer_cuat_aprobado, tm.segundo_cuat_aprobado) end,
         nota = case when tm.primer_cuat_aprobado is not null and tm.segundo_cuat_aprobado is not null then tm.nota end
   where tm.id = v.id
  returning * into v;

  return v;
end;
$$;


-- ---------------------------------------------------------------------
-- 5. Quién puede llamar a las funciones
-- ---------------------------------------------------------------------
do $$
declare
  f text;
begin
  foreach f in array array[
    'public.areas_del_docente()',
    'public.cursos_del_area(public.area_enum)',
    'public.dashboard_curso_area(uuid, public.area_enum)',
    'public.dashboard_materia_curso(uuid, uuid)',
    'public.marcar_cuatrimestre(uuid, uuid, uuid, smallint, boolean)'
  ]
  loop
    execute format('revoke execute on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated', f);
  end loop;
end;
$$;
