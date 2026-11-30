-- =====================================================================
-- GestorESRN · Migración 08 · Seguridad por filas (RLS) activada
-- =====================================================================
-- Supabase expone por API todas las tablas del esquema `public`. Sin RLS,
-- cualquiera con la clave pública (anon) de la app podría leer y modificar
-- TODO, incluidos los datos de los alumnos.
--
-- Esta migración activa RLS en las 17 tablas SIN crear políticas todavía:
-- por defecto queda todo DENEGADO para la app (roles anon y authenticated).
-- Siguen funcionando: Supabase Studio, SQL directo, los seeds y las migraciones
-- (usan roles que no pasan por RLS).
--
-- PRÓXIMO PASO (migración de políticas): permitir
--   * admin    → leer y escribir todo;
--   * Profesor → solo lo de sus materias/cursos asignados.
-- Mientras tanto la app sigue usando los datos mock.
-- =====================================================================

alter table public.personal                     enable row level security;
alter table public.alumnos                      enable row level security;
alter table public.cursos                       enable row level security;
alter table public.matricula                    enable row level security;
alter table public.materias                     enable row level security;
alter table public.asignacion_dictado           enable row level security;
alter table public.actividades                  enable row level security;
alter table public.entrega_actividad            enable row level security;
alter table public.trayectoria                  enable row level security;
alter table public.trayectoria_materia          enable row level security;
alter table public.clases_dictadas              enable row level security;
alter table public.desempeno_diario_por_materia enable row level security;
alter table public.control_salidas              enable row level security;
alter table public.mensajes_potenciales         enable row level security;
alter table public.mensaje_familia_tutor        enable row level security;
alter table public.informes                     enable row level security;
alter table public.audit_log                    enable row level security;
