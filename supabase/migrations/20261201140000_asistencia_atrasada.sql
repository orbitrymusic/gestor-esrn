-- =====================================================================
-- GestorESRN · Migración 12 · Cargas atrasadas de asistencia (admin)
-- =====================================================================
-- abrir_clase ahora rechaza:
--   * fechas futuras;
--   * fechas fuera del año lectivo del curso.
-- El resto de las reglas sigue igual (solo el admin carga otra fecha y escribe
-- la hora a mano; ver migración 11).
-- =====================================================================

create or replace function public.abrir_clase(p_curso uuid, p_materia uuid, p_fecha date default null)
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

  -- Cargas atrasadas: nunca una fecha futura, y siempre dentro del año lectivo del curso.
  if v_fecha > public.hoy_ar() then
    raise exception 'No se puede cargar asistencia de una fecha futura (%)', to_char(v_fecha, 'DD/MM/YYYY');
  end if;
  if extract(year from v_fecha)::smallint is distinct from
     (select c.anio_lectivo from public.cursos c where c.id = p_curso) then
    raise exception 'La fecha % no corresponde al año lectivo del curso', to_char(v_fecha, 'DD/MM/YYYY');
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
