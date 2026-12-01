-- =====================================================================
-- GestorESRN · Migración 10 · Reglas de seguridad (RLS) para el login
-- =====================================================================
-- Primera tanda de políticas, la necesaria para el login y "Mis materias":
--   * admin            → lee y escribe TODO (excepto la bitácora: solo lee).
--   * profesor         → lee su propia fila de personal, el catálogo de cursos
--                        y materias, los parámetros del año, y las asignaciones
--                        propias y de su área (para consultar otros cursos).
--   * anon (sin login) → nada.
--
-- El resto de las tablas (alumnos, asistencia, trayectorias, etc.) sigue
-- cerrado para el profesor: sus políticas se agregan con la pantalla de
-- asistencia, siguiendo supabase/diseno_trayectorias.md (Permisos y acceso).
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Función auxiliar: ¿el usuario logueado es docente del área?
-- ---------------------------------------------------------------------
-- security definer: se usa dentro de políticas de asignacion_dictado y no
-- debe volver a pasar por esas mismas políticas (evita recursión).
create function public.es_docente_del_area(p_area public.area_enum)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
      from public.asignacion_dictado a
      join public.materias m on m.id = a.fk_materia
     where a.fk_personal = public.mi_personal_id()
       and m.area_asignatura = p_area
       and a.fecha_inactivacion is null
       and (a.tipo = 'titular' or current_date between a.fecha_asignacion and a.vigente_hasta)
  )
$$;


-- ---------------------------------------------------------------------
-- 2. Admin: acceso total a todas las tablas del modelo
-- ---------------------------------------------------------------------
do $$
declare
  t text;
begin
  foreach t in array array[
    'personal', 'alumnos', 'cursos', 'matricula',
    'materias', 'asignacion_dictado', 'actividades', 'entrega_actividad',
    'trayectoria', 'trayectoria_materia',
    'clases_dictadas', 'desempeno_diario_por_materia', 'control_salidas',
    'mensajes_potenciales', 'mensaje_familia_tutor', 'informes',
    'parametros_anio_lectivo', 'instancia_regularizacion', 'instancia_docente'
  ]
  loop
    execute format(
      'create policy admin_todo on public.%I for all to authenticated
         using (public.es_admin()) with check (public.es_admin())',
      t);
  end loop;
end;
$$;

-- Bitácora: solo el admin la lee. Nadie escribe a mano (la llena el trigger).
grant select on public.audit_log to authenticated;
alter table public.audit_log enable row level security;
create policy admin_lee on public.audit_log for select to authenticated
  using (public.es_admin());


-- ---------------------------------------------------------------------
-- 3. Profesor (y cualquier usuario logueado de personal)
-- ---------------------------------------------------------------------

-- Su propia fila de personal (para saber quién es y su rol al entrar).
create policy personal_propio on public.personal for select to authenticated
  using (auth_user_id = auth.uid());

-- Catálogos que no tienen datos personales.
create policy cursos_lectura on public.cursos for select to authenticated
  using (public.mi_personal_id() is not null);

create policy materias_lectura on public.materias for select to authenticated
  using (public.mi_personal_id() is not null);

create policy parametros_lectura on public.parametros_anio_lectivo for select to authenticated
  using (public.mi_personal_id() is not null);

-- Asignaciones: las propias, y las de materias de su área (lectura por área).
create policy asignaciones_propias_y_del_area on public.asignacion_dictado for select to authenticated
  using (
    fk_personal = public.mi_personal_id()
    or public.es_docente_del_area(
         (select m.area_asignatura from public.materias m where m.id = fk_materia)
       )
  );
