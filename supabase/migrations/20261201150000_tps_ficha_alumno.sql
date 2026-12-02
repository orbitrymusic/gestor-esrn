-- =====================================================================
-- GestorESRN · Migración 13 · Trabajos prácticos y ficha del alumno
-- =====================================================================
-- Funciones que usan las pantallas:
--   lista_actividades   → TPs de una materia en un curso, con el resumen de entregas
--   crear_actividad     → el docente a cargo carga un TP nuevo
--   entregas_actividad  → estado de cada alumno en un TP
--   registrar_entrega   → pendiente / entregado / devuelto / aprobado (con nota 7 a 10)
--   ficha_alumno        → Información del alumno: lo ACUMULADO en la materia
--                         (presentes, tardes, "no trabaja", "participa", salidas),
--                         el detalle por día, las salidas con motivo, los TPs,
--                         las trayectorias del área y, solo para los docentes del
--                         curso actual del alumno, el contacto de la familia.
--
-- Permisos: igual que la asistencia. Carga el docente a cargo (o la suplencia
-- vigente) y el admin; consultan los docentes del área de la materia.
-- Un alumno sin fila de entrega cuenta como "pendiente".
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. TPs de una materia en un curso
-- ---------------------------------------------------------------------
create function public.lista_actividades(p_curso uuid, p_materia uuid)
returns table (
  id                        uuid,
  nombre                    text,
  contenidos                text,
  fecha_incorpora_actividad date,
  alumnos                   integer,
  pendientes                integer,
  entregados                integer,
  devueltos                 integer,
  aprobados                 integer
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not public.puede_consultar_materia(p_materia) then
    raise exception 'No tenés acceso a esta materia' using errcode = '42501';
  end if;

  return query
  select a.id, a.nombre, a.contenidos, a.fecha_incorpora_actividad,
         count(mt.fk_alumno)::integer,
         count(mt.fk_alumno) filter (where coalesce(e.estado, 'pendiente') = 'pendiente')::integer,
         count(mt.fk_alumno) filter (where e.estado = 'entregado')::integer,
         count(mt.fk_alumno) filter (where e.estado = 'devuelto')::integer,
         count(mt.fk_alumno) filter (where e.estado = 'aprobado')::integer
    from public.actividades a
    left join public.matricula mt on mt.fk_curso = a.fk_curso and mt.activa
    left join public.entrega_actividad e on e.fk_actividad = a.id and e.fk_alumno = mt.fk_alumno
   where a.fk_curso = p_curso and a.fk_materia = p_materia
   group by a.id
   order by a.fecha_incorpora_actividad, a.nombre;
end;
$$;


-- ---------------------------------------------------------------------
-- 2. Alta de un TP
-- ---------------------------------------------------------------------
create function public.crear_actividad(p_curso uuid, p_materia uuid, p_nombre text, p_contenidos text default null)
returns public.actividades
language plpgsql
security definer
set search_path = ''
as $$
declare
  v public.actividades;
begin
  perform public.exigir_carga(p_materia, p_curso, public.hoy_ar());
  if p_nombre is null or btrim(p_nombre) = '' then
    raise exception 'Escribí el nombre del trabajo práctico';
  end if;

  begin
    insert into public.actividades (fk_materia, fk_curso, nombre, contenidos, fecha_incorpora_actividad)
    values (p_materia, p_curso, btrim(p_nombre), nullif(btrim(p_contenidos), ''), public.hoy_ar())
    returning * into v;
  exception when unique_violation then
    raise exception 'Ya existe un trabajo práctico con ese nombre en esta materia y curso';
  end;
  return v;
end;
$$;


-- ---------------------------------------------------------------------
-- 3. Entregas de un TP (una fila por alumno con matrícula activa)
-- ---------------------------------------------------------------------
create function public.entregas_actividad(p_actividad uuid)
returns table (
  fk_alumno             uuid,
  apellido              text,
  nombre                text,
  estado                public.estado_entrega_enum,
  nota                  smallint,
  fecha_entrega         timestamptz,
  fecha_aprobacion      date,
  cantidad_devoluciones smallint,
  anotaciones           text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_act public.actividades;
begin
  select * into v_act from public.actividades a where a.id = p_actividad;
  if not found then
    raise exception 'El trabajo práctico no existe';
  end if;
  if not public.puede_consultar_materia(v_act.fk_materia) then
    raise exception 'No tenés acceso a esta materia' using errcode = '42501';
  end if;

  return query
  select al.id, al.apellido, al.nombre,
         coalesce(e.estado, 'pendiente'::public.estado_entrega_enum),
         e.nota, e.fecha_entrega, e.fecha_aprobacion,
         coalesce(e.cantidad_devoluciones, 0::smallint),
         e.anotaciones
    from public.matricula mt
    join public.alumnos al on al.id = mt.fk_alumno
    left join public.entrega_actividad e on e.fk_actividad = p_actividad and e.fk_alumno = al.id
   where mt.fk_curso = v_act.fk_curso and mt.activa
   order by al.apellido, al.nombre;
end;
$$;


-- ---------------------------------------------------------------------
-- 4. Cambiar el estado de una entrega
-- ---------------------------------------------------------------------
--   pendiente → deshace todo (vuelve a "no entregó")
--   entregado → guarda la PRIMERA fecha de entrega (un reentrego no la pisa)
--   devuelto  → suma una devolución (para corregir)
--   aprobado  → nota obligatoria de 7 a 10 y fecha de aprobación
create function public.registrar_entrega(
  p_actividad   uuid,
  p_alumno      uuid,
  p_estado      public.estado_entrega_enum,
  p_nota        smallint default null,
  p_anotaciones text default null
)
returns public.entrega_actividad
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_act public.actividades;
  v     public.entrega_actividad;
  v_yo  uuid := public.mi_personal_id();
begin
  select * into v_act from public.actividades a where a.id = p_actividad;
  if not found then
    raise exception 'El trabajo práctico no existe';
  end if;
  perform public.exigir_carga(v_act.fk_materia, v_act.fk_curso, public.hoy_ar());

  -- Fila del alumno (si no existe, se crea como pendiente).
  insert into public.entrega_actividad (fk_alumno, fk_actividad)
  values (p_alumno, p_actividad)
  on conflict on constraint entrega_actividad_unica_uk do nothing;
  select * into v from public.entrega_actividad e
   where e.fk_alumno = p_alumno and e.fk_actividad = p_actividad;

  if p_estado = 'pendiente' then
    update public.entrega_actividad
       set estado = 'pendiente', nota = null, fecha_aprobacion = null,
           fecha_entrega = null, fk_registrado_por = null
     where id = v.id returning * into v;

  elsif p_estado = 'entregado' then
    update public.entrega_actividad
       set estado = 'entregado', nota = null, fecha_aprobacion = null,
           fecha_entrega = coalesce(fecha_entrega, now()),
           fk_registrado_por = coalesce(fk_registrado_por, v_yo)
     where id = v.id returning * into v;

  elsif p_estado = 'devuelto' then
    if v.estado = 'pendiente' then
      raise exception 'No se puede devolver un trabajo que el alumno todavía no entregó';
    end if;
    update public.entrega_actividad
       set estado = 'devuelto', nota = null, fecha_aprobacion = null,
           cantidad_devoluciones = cantidad_devoluciones + (case when v.estado = 'devuelto' then 0 else 1 end),
           fecha_entrega = coalesce(fecha_entrega, now()),
           fk_registrado_por = coalesce(fk_registrado_por, v_yo)
     where id = v.id returning * into v;

  elsif p_estado = 'aprobado' then
    if p_nota is null or p_nota not between 7 and 10 then
      raise exception 'Para aprobar, la nota tiene que ser de 7 a 10';
    end if;
    update public.entrega_actividad
       set estado = 'aprobado', nota = p_nota, fecha_aprobacion = public.hoy_ar(),
           fecha_entrega = coalesce(fecha_entrega, now()),
           fk_registrado_por = coalesce(fk_registrado_por, v_yo)
     where id = v.id returning * into v;
  end if;

  if p_anotaciones is not null then
    update public.entrega_actividad set anotaciones = nullif(btrim(p_anotaciones), '')
     where id = v.id returning * into v;
  end if;

  return v;
end;
$$;


-- ---------------------------------------------------------------------
-- 5. Ficha del alumno (Información del alumno) para una materia y curso
-- ---------------------------------------------------------------------
create function public.ficha_alumno(p_alumno uuid, p_curso uuid, p_materia uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_area      public.area_enum;
  v_alumno    public.alumnos;
  v_curso_act uuid;
  v_contacto  boolean;
  v_resultado jsonb;
begin
  if not public.puede_consultar_materia(p_materia) then
    raise exception 'No tenés acceso a esta materia' using errcode = '42501';
  end if;
  if not exists (select 1 from public.matricula m where m.fk_alumno = p_alumno and m.fk_curso = p_curso) then
    raise exception 'El alumno no está ni estuvo matriculado en este curso';
  end if;

  select * into v_alumno from public.alumnos a where a.id = p_alumno;
  select m.area_asignatura into v_area from public.materias m where m.id = p_materia;
  v_curso_act := public.curso_actual(p_alumno);

  -- Contacto de la familia: solo docentes con asignación vigente en el curso
  -- actual del alumno (y el admin).
  v_contacto := public.es_admin() or public.es_sesion_sistema() or exists (
    select 1 from public.asignacion_dictado a
     where a.fk_personal = public.mi_personal_id()
       and a.fk_curso = v_curso_act
       and a.fecha_inactivacion is null
       and (a.tipo = 'titular' or public.hoy_ar() between a.fecha_asignacion and a.vigente_hasta)
  );

  with dias as (
    select c.fecha, d.presente, d.tarde, d.hora_asistencia, d.trabaja, d.participa_oralmente,
           (select count(*) from public.control_salidas cs where cs.fk_desempeno = d.id) as salidas
      from public.desempeno_diario_por_materia d
      join public.clases_dictadas c on c.id = d.fk_clase_dictada
     where d.fk_alumno = p_alumno and c.fk_curso = p_curso and c.fk_materia = p_materia
       and c.hubo_clase
  )
  select jsonb_build_object(
    'alumno', jsonb_build_object(
      'apellido', v_alumno.apellido,
      'nombre', v_alumno.nombre,
      'activo', v_alumno.activo,
      'curso_actual', (select c.agrupamiento || ' ' || c.turno || ' ' || c.anio_lectivo
                         from public.cursos c where c.id = v_curso_act),
      'observaciones', v_alumno.observaciones_generales
    ),
    'contacto', case when v_contacto then jsonb_build_object(
      'email_padre', v_alumno.email_padre, 'tel_padre', v_alumno.tel_padre,
      'email_madre', v_alumno.email_madre, 'tel_madre', v_alumno.tel_madre,
      'email_tutor', v_alumno.email_tutor, 'tel_tutor', v_alumno.tel_tutor,
      'email_personal', v_alumno.email_personal
    ) end,
    -- Lo ACUMULADO en esta materia y curso.
    'resumen', (
      select jsonb_build_object(
        'clases', count(*),
        'presentes', count(*) filter (where presente),
        'ausentes', count(*) filter (where not presente),
        'tardes', count(*) filter (where presente and tarde),
        'no_trabaja', count(*) filter (where presente and not trabaja),
        'participa', count(*) filter (where presente and participa_oralmente),
        'salidas', coalesce(sum(salidas), 0),
        'pct_asistencia', case when count(*) = 0 then null
                               else round(100.0 * count(*) filter (where presente) / count(*), 1) end
      ) from dias
    ),
    'dias', coalesce((
      select jsonb_agg(jsonb_build_object(
               'fecha', fecha, 'presente', presente, 'tarde', tarde,
               'hora', to_char(hora_asistencia, 'HH24:MI'),
               'trabaja', trabaja, 'participa', participa_oralmente, 'salidas', salidas
             ) order by fecha desc)
        from dias
    ), '[]'::jsonb),
    'salidas', coalesce((
      select jsonb_agg(jsonb_build_object(
               'fecha', c.fecha,
               'salida', to_char(cs.salida_clase, 'HH24:MI'),
               'regreso', to_char(cs.vuelta_clase, 'HH24:MI'),
               'minutos', (extract(epoch from cs.tiempo_salida) / 60)::integer,
               'motivo', cs.motivo, 'otro_motivo', cs.otro_motivo
             ) order by c.fecha desc, cs.salida_clase desc)
        from public.control_salidas cs
        join public.desempeno_diario_por_materia d on d.id = cs.fk_desempeno
        join public.clases_dictadas c on c.id = d.fk_clase_dictada
       where cs.fk_alumno = p_alumno and c.fk_curso = p_curso and c.fk_materia = p_materia
    ), '[]'::jsonb),
    'tps', coalesce((
      select jsonb_agg(jsonb_build_object(
               'nombre', a.nombre,
               'estado', coalesce(e.estado, 'pendiente'),
               'nota', e.nota,
               'devoluciones', coalesce(e.cantidad_devoluciones, 0),
               'fecha_entrega', e.fecha_entrega
             ) order by a.fecha_incorpora_actividad, a.nombre)
        from public.actividades a
        left join public.entrega_actividad e on e.fk_actividad = a.id and e.fk_alumno = p_alumno
       where a.fk_curso = p_curso and a.fk_materia = p_materia
    ), '[]'::jsonb),
    -- Trayectorias del área de esta materia, de 1° a 5°.
    'trayectorias', coalesce((
      select jsonb_agg(jsonb_build_object(
               'anio_del_ciclo', s.anio_del_ciclo,
               'anio_lectivo', s.anio_lectivo,
               'situacion', s.situacion,
               'via', s.aprobada_via,
               'origen', s.origen,
               'perdida_por_correlatividad', s.perdida_por_correlatividad,
               'proxima_a_rendir', s.proxima_a_rendir
             ) order by s.anio_del_ciclo)
        from public.v_trayectoria_situacion s
       where s.fk_alumno = p_alumno and s.area = v_area
    ), '[]'::jsonb),
    'area', v_area
  ) into v_resultado;

  return v_resultado;
end;
$$;


-- ---------------------------------------------------------------------
-- 6. Quién puede llamar a las funciones
-- ---------------------------------------------------------------------
do $$
declare
  f text;
begin
  foreach f in array array[
    'public.lista_actividades(uuid, uuid)',
    'public.crear_actividad(uuid, uuid, text, text)',
    'public.entregas_actividad(uuid)',
    'public.registrar_entrega(uuid, uuid, public.estado_entrega_enum, smallint, text)',
    'public.ficha_alumno(uuid, uuid, uuid)',
    'public.puede_cargar(uuid, uuid, date)'
  ]
  loop
    execute format('revoke execute on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated', f);
  end loop;
end;
$$;
