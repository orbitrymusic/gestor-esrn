-- =====================================================================
-- GestorESRN · Migración 07 · Auditoría
-- =====================================================================
-- Registra QUIÉN cambió QUÉ y CUÁNDO en todas las tablas del sistema
-- (altas, modificaciones y bajas). Es clave porque el administrador puede
-- cargar datos retroactivos "a la fuerza" (planillas de papel de fin de año):
-- esas cargas quedan trazadas.
--
-- ATENCIÓN: old_data/new_data guardan COPIAS de las filas, incluidos datos
-- personales de menores. Tratar esta tabla como sensible: solo lectura para
-- administradores (políticas RLS, paso siguiente) y definir una política de retención.
-- =====================================================================

create table public.audit_log (
  id                 bigint generated always as identity primary key,
  occurred_at        timestamptz not null default now(),
  table_name         text not null,
  record_id          uuid not null,
  operation          text not null,
  old_data           jsonb,
  new_data           jsonb,
  changed_fields     text[],              -- solo en UPDATE: columnas que cambiaron
  actor_auth_id      uuid,                -- usuario de Supabase Auth (null: seed, Studio, SQL directo)
  actor_personal_id  uuid,                -- fila de personal de quien hizo el cambio (sin FK a propósito: el historial no debe bloquear ni perderse)
  actor_rol          text,                -- 'admin' / 'profesor' al momento del cambio
  db_role            text,                -- rol de base de datos (authenticated, service_role, postgres...)
  constraint audit_log_operation_ck check (operation in ('INSERT', 'UPDATE', 'DELETE'))
);

create index audit_log_tabla_registro_idx on public.audit_log (table_name, record_id);
create index audit_log_fecha_idx on public.audit_log (occurred_at desc);
create index audit_log_actor_idx on public.audit_log (actor_personal_id);

comment on table public.audit_log is
  'Bitácora de cambios (append-only). Contiene copias de datos personales: acceso restringido a administradores.';

-- ---------------------------------------------------------------------
-- Función de auditoría (se ejecuta con los permisos de su dueño para poder
-- escribir en audit_log aunque quien edita no tenga acceso a esa tabla).
-- ---------------------------------------------------------------------
create function public.audit_row_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_old       jsonb;
  v_new       jsonb;
  v_changed   text[];
  v_auth      uuid;
  v_personal  uuid;
  v_rol       text;
begin
  if tg_op = 'INSERT' then
    v_new := to_jsonb(new);
  elsif tg_op = 'UPDATE' then
    v_old := to_jsonb(old);
    v_new := to_jsonb(new);
    if v_old = v_new then
      return null;  -- no cambió nada: no ensuciar la bitácora
    end if;
    select coalesce(array_agg(n.key order by n.key), '{}')
      into v_changed
      from jsonb_each(v_new) as n
     where n.value is distinct from (v_old -> n.key);
  else
    v_old := to_jsonb(old);
  end if;

  v_auth := auth.uid();
  if v_auth is not null then
    select p.id, p.rol::text into v_personal, v_rol
      from public.personal p
     where p.auth_user_id = v_auth;
  end if;

  insert into public.audit_log
    (table_name, record_id, operation, old_data, new_data, changed_fields,
     actor_auth_id, actor_personal_id, actor_rol, db_role)
  values
    (tg_table_name,
     (coalesce(v_new, v_old) ->> 'id')::uuid,
     tg_op, v_old, v_new, v_changed,
     v_auth, v_personal, v_rol,
     coalesce(auth.role(), session_user));

  return null;  -- trigger AFTER: el valor de retorno se ignora
end;
$$;

-- ---------------------------------------------------------------------
-- La bitácora es append-only: nadie puede modificar ni borrar filas.
-- (TRUNCATE queda reservado al superusuario, para limpiar bases de demo.)
-- ---------------------------------------------------------------------
create function public.audit_log_block_mutation()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'audit_log es append-only: no se puede % registros', lower(tg_op)
    using errcode = '42501';
end;
$$;

create trigger audit_log_no_update_delete_trg
  before update or delete on public.audit_log
  for each row execute function public.audit_log_block_mutation();

-- ---------------------------------------------------------------------
-- Activar la auditoría en las 16 tablas del sistema.
-- (Si en el futuro se agrega una tabla, sumarla a esta lista.)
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
    'mensajes_potenciales', 'mensaje_familia_tutor',
    'informes'
  ]
  loop
    execute format(
      'create trigger %I after insert or update or delete on public.%I
         for each row execute function public.audit_row_change()',
      t || '_audit_trg', t);
  end loop;
end;
$$;

-- Nadie, salvo el dueño de la base, debe poder tocar la bitácora directamente.
revoke all on public.audit_log from anon, authenticated;
