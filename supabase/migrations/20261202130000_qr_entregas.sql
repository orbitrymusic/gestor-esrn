-- =====================================================================
-- GestorESRN · Migración 15 · Hojas QR de los TPs y escaneo de entregas
-- =====================================================================
--   generar_qr_actividad  → prepara las hojas QR de un TP: una entrega por alumno
--                           con matrícula activa (crea las que falten como
--                           "pendiente") y registra cuándo se generó el QR.
--   registrar_entrega_qr  → al escanear la hoja: marca "entregado" con la hora del
--                           servidor (guarda la PRIMERA fecha), cuenta una
--                           reentrega si estaba "devuelto" y avisa si ya estaba
--                           entregado o aprobado, sin cambiar nada.
--
-- El QR contiene solo:  gestoresrn:entrega:<id de la entrega>
-- (sin nombre ni DNI del alumno).
-- Permisos: solo el docente a cargo de la materia en el curso (o el admin).
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Preparar las hojas QR de un TP
-- ---------------------------------------------------------------------
create function public.generar_qr_actividad(p_actividad uuid)
returns table (
  entrega_id   uuid,
  codigo       text,
  apellido     text,
  nombre       text,
  estado       public.estado_entrega_enum,
  tp           text,
  materia      text,
  curso        text,
  anio_lectivo smallint
)
language plpgsql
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
  perform public.exigir_carga(v_act.fk_materia, v_act.fk_curso, public.hoy_ar());

  -- Una entrega por alumno con matrícula activa (las nuevas quedan "pendiente").
  insert into public.entrega_actividad (fk_alumno, fk_actividad)
  select mt.fk_alumno, p_actividad
    from public.matricula mt
   where mt.fk_curso = v_act.fk_curso and mt.activa
  on conflict on constraint entrega_actividad_unica_uk do nothing;

  -- Cuándo se generó el QR (la primera vez).
  update public.entrega_actividad e
     set qr_generado_en = coalesce(e.qr_generado_en, now())
   where e.fk_actividad = p_actividad
     and e.fk_alumno in (select mt.fk_alumno from public.matricula mt
                          where mt.fk_curso = v_act.fk_curso and mt.activa);

  return query
  select e.id,
         'gestoresrn:entrega:' || e.id::text,
         al.apellido, al.nombre, e.estado,
         v_act.nombre,
         m.nombre,
         c.agrupamiento || ' ' || c.turno,
         c.anio_lectivo
    from public.entrega_actividad e
    join public.alumnos al on al.id = e.fk_alumno
    join public.matricula mt on mt.fk_alumno = e.fk_alumno and mt.fk_curso = v_act.fk_curso and mt.activa
    join public.materias m on m.id = v_act.fk_materia
    join public.cursos c on c.id = v_act.fk_curso
   where e.fk_actividad = p_actividad
   order by al.apellido, al.nombre;
end;
$$;


-- ---------------------------------------------------------------------
-- 2. Registrar una entrega escaneando el QR
-- ---------------------------------------------------------------------
create function public.registrar_entrega_qr(p_codigo text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id     uuid;
  v        public.entrega_actividad;
  v_act    public.actividades;
  v_alumno text;
  v_res    text;
  v_txt    text := btrim(coalesce(p_codigo, ''));
begin
  if v_txt !~* '^gestoresrn:entrega:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
    raise exception 'Este QR no es de una entrega de GestorESRN';
  end if;
  v_id := substring(v_txt from 20)::uuid;

  select * into v from public.entrega_actividad e where e.id = v_id;
  if not found then
    raise exception 'La entrega de este QR no existe (¿se borró el TP?)';
  end if;
  select * into v_act from public.actividades a where a.id = v.fk_actividad;
  perform public.exigir_carga(v_act.fk_materia, v_act.fk_curso, public.hoy_ar());

  select al.apellido || ', ' || al.nombre into v_alumno from public.alumnos al where al.id = v.fk_alumno;

  if v.estado = 'pendiente' then
    update public.entrega_actividad
       set estado = 'entregado',
           fecha_entrega = coalesce(fecha_entrega, now()),
           fk_registrado_por = coalesce(fk_registrado_por, public.mi_personal_id())
     where id = v.id returning * into v;
    v_res := 'entregado';
  elsif v.estado = 'devuelto' then
    update public.entrega_actividad
       set estado = 'entregado'
     where id = v.id returning * into v;
    v_res := 'reentregado';
  elsif v.estado = 'entregado' then
    v_res := 'ya_entregado';
  else
    v_res := 'ya_aprobado';
  end if;

  return jsonb_build_object(
    'resultado', v_res,
    'alumno', v_alumno,
    'tp', v_act.nombre,
    'estado', v.estado,
    'devoluciones', v.cantidad_devoluciones
  );
end;
$$;


-- ---------------------------------------------------------------------
-- 3. Quién puede llamar a las funciones
-- ---------------------------------------------------------------------
revoke execute on function public.generar_qr_actividad(uuid) from public, anon;
revoke execute on function public.registrar_entrega_qr(text) from public, anon;
grant execute on function public.generar_qr_actividad(uuid) to authenticated;
grant execute on function public.registrar_entrega_qr(text) to authenticated;
