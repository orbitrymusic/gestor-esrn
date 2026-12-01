-- =====================================================================
-- GestorESRN · Migración 11 · Funciones y reglas de la pantalla de asistencia
-- =====================================================================
-- Cada botón de la pantalla de asistencia llama a una función de la base:
--   abrir_clase        → abre (o encuentra) la clase del día
--   lista_asistencia   → alumnos del curso con su estado en esa clase
--   marcar_asistencia  → Presente (y "Tarde" automático) / desmarcar
--   registrar_salida   → salida con motivo obligatorio
--   registrar_regreso  → regreso de la salida abierta
--   marcar_trabaja     → "No trabaja"
--   marcar_participa   → "Participa"
--
-- Reglas:
--   * La HORA la pone la base (hora de Argentina), no el celular.
--   * Tarde = más de 15 minutos después del primer presente de esa clase.
--   * Carga: solo el docente a cargo (o la suplencia vigente) y el admin.
--     Consulta: cualquier docente del área de la materia.
--   * Fechas pasadas y horas a mano: solo el admin (cargas atrasadas).
--   * La lista NO devuelve datos de contacto de las familias.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Hora y fecha de Argentina
-- ---------------------------------------------------------------------
create function public.ahora_ar()
returns timestamp
language sql
stable
as $$
  select now() at time zone 'America/Argentina/Buenos_Aires'
$$;

create function public.hoy_ar()
returns date
language sql
stable
as $$
  select (now() at time zone 'America/Argentina/Buenos_Aires')::date
$$;


-- ---------------------------------------------------------------------
-- 2. Permisos de carga y consulta
-- ---------------------------------------------------------------------

-- ¿El usuario logueado puede CARGAR la cursada de esta materia en este curso?
create function public.puede_cargar(p_materia uuid, p_curso uuid, p_fecha date default null)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.es_admin()
      or public.es_sesion_sistema()
      or (public.mi_personal_id() is not null
          and public.docente_a_cargo(p_materia, p_curso, coalesce(p_fecha, public.hoy_ar())) = public.mi_personal_id())
$$;

-- ¿El usuario logueado puede CONSULTAR esta materia? (docentes del área)
create function public.puede_consultar_materia(p_materia uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.es_admin()
      or public.es_sesion_sistema()
      or public.es_docente_del_area((select m.area_asignatura from public.materias m where m.id = p_materia))
$$;

create function public.exigir_carga(p_materia uuid, p_curso uuid, p_fecha date)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not public.puede_cargar(p_materia, p_curso, p_fecha) then
    raise exception 'No estás a cargo de esta materia en este curso: solo podés consultarla'
      using errcode = '42501';
  end if;
  if p_fecha <> public.hoy_ar() and not (public.es_admin() or public.es_sesion_sistema()) then
    raise exception 'Solo el administrador puede cargar asistencia de otra fecha'
      using errcode = '42501';
  end if;
end;
$$;

-- Hora a usar: la del servidor, o la escrita a mano (solo admin, para cargas atrasadas).
create function public.hora_a_usar(p_hora time)
returns time
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if p_hora is null then
    return public.ahora_ar()::time(0);
  end if;
  if not (public.es_admin() or public.es_sesion_sistema()) then
    raise exception 'Solo el administrador puede escribir la hora a mano'
      using errcode = '42501';
  end if;
  return p_hora;
end;
$$;

-- Datos de la clase + control de permisos de carga. Devuelve la fila de la clase.
create function public.clase_para_cargar(p_clase uuid)
returns public.clases_dictadas
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_clase public.clases_dictadas;
begin
  select * into v_clase from public.clases_dictadas where id = p_clase;
  if not found then
    raise exception 'La clase % no existe', p_clase;
  end if;
  perform public.exigir_carga(v_clase.fk_materia, v_clase.fk_curso, v_clase.fecha);
  if not v_clase.hubo_clase then
    raise exception 'Esta clase está marcada como "no hubo clase"';
  end if;
  return v_clase;
end;
$$;


-- ---------------------------------------------------------------------
-- 3. Abrir la clase del día
-- ---------------------------------------------------------------------
-- Si el usuario puede cargar y la clase no existe, la crea con una fila
-- "ausente" por cada alumno matriculado ese día. Si solo puede consultar,
-- devuelve la clase si ya existe (o null).
create function public.abrir_clase(p_curso uuid, p_materia uuid, p_fecha date default null)
returns table (clase_id uuid, puede_cargar boolean, fecha date)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_fecha  date := coalesce(p_fecha, public.hoy_ar());
  v_cargar boolean;
  v_clase  uuid;
  v_area   public.area_enum;
begin
  if not public.puede_consultar_materia(p_materia) then
    raise exception 'No tenés acceso a esta materia' using errcode = '42501';
  end if;

  v_cargar := public.puede_cargar(p_materia, p_curso, v_fecha)
              and (v_fecha = public.hoy_ar() or public.es_admin() or public.es_sesion_sistema());

  select c.id into v_clase
    from public.clases_dictadas c
   where c.fk_curso = p_curso and c.fk_materia = p_materia and c.fecha = v_fecha;

  if v_clase is null and v_cargar then
    insert into public.clases_dictadas (fk_curso, fk_materia, fecha, fk_docente_responsable)
    values (p_curso, p_materia, v_fecha,
            coalesce(public.mi_personal_id(), public.docente_a_cargo(p_materia, p_curso, v_fecha)))
    on conflict on constraint clases_dictadas_uk do nothing
    returning id into v_clase;

    if v_clase is null then  -- otro docente la creó en el mismo instante
      select c.id into v_clase from public.clases_dictadas c
       where c.fk_curso = p_curso and c.fk_materia = p_materia and c.fecha = v_fecha;
    end if;
  end if;

  -- Una fila por alumno matriculado ese día (ausente hasta que se toque Presente).
  if v_clase is not null and v_cargar then
    select m.area_asignatura into v_area from public.materias m where m.id = p_materia;
    insert into public.desempeno_diario_por_materia (fk_clase_dictada, fk_alumno, fk_trayectoria, presente)
    select v_clase, mt.fk_alumno,
           (select t.id from public.trayectoria t
             where t.fk_alumno = mt.fk_alumno and t.fk_curso = p_curso and t.area = v_area
             limit 1),
           false
      from public.matricula mt
     where mt.fk_curso = p_curso
       and v_fecha >= mt.fecha_desde
       and (mt.fecha_hasta is null or v_fecha <= mt.fecha_hasta)
    on conflict (fk_clase_dictada, fk_alumno) do nothing;
  end if;

  return query select v_clase, v_cargar, v_fecha;
end;
$$;


-- ---------------------------------------------------------------------
-- 4. Lista de la pantalla (sin datos de contacto)
-- ---------------------------------------------------------------------
create function public.lista_asistencia(p_curso uuid, p_materia uuid, p_fecha date default null)
returns table (
  fk_alumno            uuid,
  apellido             text,
  nombre               text,
  presente             boolean,
  tarde                boolean,
  hora_asistencia      time,
  trabaja              boolean,
  participa_oralmente  boolean,
  salidas              integer,
  salida_abierta       boolean,
  adeuda_area          boolean
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_fecha date := coalesce(p_fecha, public.hoy_ar());
  v_area  public.area_enum;
  v_anio  smallint;
  v_clase uuid;
begin
  if not public.puede_consultar_materia(p_materia) then
    raise exception 'No tenés acceso a esta materia' using errcode = '42501';
  end if;

  select m.area_asignatura into v_area from public.materias m where m.id = p_materia;
  select substring(c.agrupamiento from 1 for 1)::smallint into v_anio from public.cursos c where c.id = p_curso;
  select c.id into v_clase from public.clases_dictadas c
   where c.fk_curso = p_curso and c.fk_materia = p_materia and c.fecha = v_fecha;

  return query
  select a.id, a.apellido, a.nombre,
         coalesce(d.presente, false),
         coalesce(d.tarde, false),
         d.hora_asistencia,
         coalesce(d.trabaja, true),
         coalesce(d.participa_oralmente, false),
         coalesce(s.total, 0)::integer,
         coalesce(s.abiertas, 0) > 0,
         -- Rojo: adeuda una trayectoria de un año ANTERIOR, solo del área de esta materia.
         exists (
           select 1 from public.trayectoria t
            where t.fk_alumno = a.id and t.area = v_area
              and t.anio_del_ciclo < v_anio and t.estado = 'en curso'
         )
    from public.matricula mt
    join public.alumnos a on a.id = mt.fk_alumno
    left join public.desempeno_diario_por_materia d
           on d.fk_clase_dictada = v_clase and d.fk_alumno = a.id
    left join lateral (
      select count(*) as total, count(*) filter (where cs.vuelta_clase is null) as abiertas
        from public.control_salidas cs where cs.fk_desempeno = d.id
    ) s on true
   where mt.fk_curso = p_curso
     and v_fecha >= mt.fecha_desde
     and (mt.fecha_hasta is null or v_fecha <= mt.fecha_hasta)
   order by a.apellido, a.nombre;
end;
$$;


-- ---------------------------------------------------------------------
-- 5. Botones
-- ---------------------------------------------------------------------

-- Fila de desempeño del alumno en la clase (debe existir: la crea abrir_clase).
create function public.desempeno_de(p_clase uuid, p_alumno uuid)
returns public.desempeno_diario_por_materia
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v public.desempeno_diario_por_materia;
begin
  select * into v from public.desempeno_diario_por_materia
   where fk_clase_dictada = p_clase and fk_alumno = p_alumno;
  if not found then
    raise exception 'El alumno no figura en la lista de esta clase';
  end if;
  return v;
end;
$$;

-- Presente (p_presente = true) o desmarcar (false). Calcula "Tarde".
create function public.marcar_asistencia(p_clase uuid, p_alumno uuid, p_presente boolean, p_hora time default null)
returns public.desempeno_diario_por_materia
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_clase public.clases_dictadas := public.clase_para_cargar(p_clase);
  v_des   public.desempeno_diario_por_materia := public.desempeno_de(p_clase, p_alumno);
  v_hora  time;
  v_primer time;
begin
  if not p_presente then
    if exists (select 1 from public.control_salidas cs where cs.fk_desempeno = v_des.id) then
      raise exception 'No se puede quitar el presente: el alumno ya tiene salidas registradas en esta clase';
    end if;
    update public.desempeno_diario_por_materia set presente = false
     where id = v_des.id returning * into v_des;
    return v_des;
  end if;

  if v_des.presente then
    return v_des;  -- ya estaba presente: no se pisa la hora
  end if;

  v_hora := public.hora_a_usar(p_hora);

  -- El primer presente de la clase marca la hora de referencia para "Tarde".
  v_primer := coalesce(v_clase.hora_primer_presente, v_hora);
  if v_clase.hora_primer_presente is null or v_hora < v_clase.hora_primer_presente then
    update public.clases_dictadas set hora_primer_presente = v_hora where id = p_clase;
    v_primer := v_hora;
  end if;

  update public.desempeno_diario_por_materia
     set presente = true,
         hora_asistencia = v_hora,
         tarde = v_hora > v_primer + interval '15 minutes'
   where id = v_des.id
  returning * into v_des;
  return v_des;
end;
$$;

-- Salida: solo con motivo (obligatorio) y si no hay otra salida abierta.
create function public.registrar_salida(
  p_clase uuid, p_alumno uuid, p_motivo public.motivo_salida_enum, p_otro_motivo text default null, p_hora time default null
)
returns public.control_salidas
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_clase public.clases_dictadas := public.clase_para_cargar(p_clase);
  v_des   public.desempeno_diario_por_materia := public.desempeno_de(p_clase, p_alumno);
  v_sal   public.control_salidas;
begin
  if not v_des.presente then
    raise exception 'Para registrar una salida, primero marcá al alumno como presente';
  end if;
  if exists (select 1 from public.control_salidas cs where cs.fk_desempeno = v_des.id and cs.vuelta_clase is null) then
    raise exception 'El alumno ya está fuera del aula: primero registrá el regreso';
  end if;

  insert into public.control_salidas (fk_desempeno, fk_alumno, salida_clase, motivo, otro_motivo)
  values (v_des.id, p_alumno, public.hora_a_usar(p_hora), p_motivo, nullif(btrim(p_otro_motivo), ''))
  returning * into v_sal;
  return v_sal;
end;
$$;

-- Regreso de la salida abierta.
create function public.registrar_regreso(p_clase uuid, p_alumno uuid, p_hora time default null)
returns public.control_salidas
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_clase public.clases_dictadas := public.clase_para_cargar(p_clase);
  v_des   public.desempeno_diario_por_materia := public.desempeno_de(p_clase, p_alumno);
  v_sal   public.control_salidas;
begin
  update public.control_salidas
     set vuelta_clase = public.hora_a_usar(p_hora)
   where id = (select cs.id from public.control_salidas cs
                where cs.fk_desempeno = v_des.id and cs.vuelta_clase is null
                order by cs.salida_clase desc limit 1)
  returning * into v_sal;
  if not found then
    raise exception 'El alumno no tiene una salida abierta';
  end if;
  return v_sal;
end;
$$;

create function public.marcar_trabaja(p_clase uuid, p_alumno uuid, p_trabaja boolean)
returns public.desempeno_diario_por_materia
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_clase public.clases_dictadas := public.clase_para_cargar(p_clase);
  v_des   public.desempeno_diario_por_materia := public.desempeno_de(p_clase, p_alumno);
begin
  if not v_des.presente then
    raise exception 'Solo se marca "No trabaja" a alumnos presentes';
  end if;
  update public.desempeno_diario_por_materia set trabaja = p_trabaja
   where id = v_des.id returning * into v_des;
  return v_des;
end;
$$;

create function public.marcar_participa(p_clase uuid, p_alumno uuid, p_participa boolean)
returns public.desempeno_diario_por_materia
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_clase public.clases_dictadas := public.clase_para_cargar(p_clase);
  v_des   public.desempeno_diario_por_materia := public.desempeno_de(p_clase, p_alumno);
begin
  if not v_des.presente then
    raise exception 'Solo se marca "Participa" a alumnos presentes';
  end if;
  update public.desempeno_diario_por_materia set participa_oralmente = p_participa
   where id = v_des.id returning * into v_des;
  return v_des;
end;
$$;


-- ---------------------------------------------------------------------
-- 6. Quién puede llamar a las funciones
-- ---------------------------------------------------------------------
-- Solo usuarios logueados (adentro, cada función verifica si puede cargar o consultar).
do $$
declare
  f text;
begin
  foreach f in array array[
    'public.abrir_clase(uuid, uuid, date)',
    'public.lista_asistencia(uuid, uuid, date)',
    'public.marcar_asistencia(uuid, uuid, boolean, time)',
    'public.registrar_salida(uuid, uuid, public.motivo_salida_enum, text, time)',
    'public.registrar_regreso(uuid, uuid, time)',
    'public.marcar_trabaja(uuid, uuid, boolean)',
    'public.marcar_participa(uuid, uuid, boolean)'
  ]
  loop
    execute format('revoke execute on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated', f);
  end loop;
end;
$$;


-- ---------------------------------------------------------------------
-- 7. Alumnos (con datos de contacto): solo docentes del curso actual del alumno
-- ---------------------------------------------------------------------
-- La lista de asistencia no usa esta tabla directamente (no expone contactos).
-- Leer la ficha completa de un alumno, con teléfonos y mails de la familia,
-- queda para los docentes con asignación vigente en su curso actual (y el admin).
create policy alumnos_docentes_del_curso_actual on public.alumnos for select to authenticated
  using (
    exists (
      select 1 from public.asignacion_dictado a
       where a.fk_personal = public.mi_personal_id()
         and a.fk_curso = public.curso_actual(alumnos.id)
         and a.fecha_inactivacion is null
         and (a.tipo = 'titular' or public.hoy_ar() between a.fecha_asignacion and a.vigente_hasta)
    )
  );

-- curso_actual() se usa dentro de la política de alumnos: tiene que poder leer
-- matrícula aunque el docente no tenga permiso directo sobre esa tabla.
alter function public.curso_actual(uuid) security definer;
