# Base de datos de GestorESRN (Supabase local)

Migraciones SQL que crean las 16 tablas del modelo, la tabla de auditoría (`audit_log`) y activan la seguridad por filas (RLS).

## Cómo correrlo (Windows con Docker Desktop abierto)

```bash
# desde la carpeta gestor-esrn/ (las migraciones ya están en supabase/migrations/)
npx supabase init        # solo la primera vez: agrega supabase/config.toml
npx supabase start       # levanta Postgres, Auth, Studio, etc. en contenedores
npx supabase db reset    # recrea la base desde cero aplicando las migraciones en orden
```

Studio (panel para ver y editar tablas): http://127.0.0.1:54323

## Migraciones (se aplican por orden de nombre)

| Archivo | Contenido |
|---|---|
| `…120000_enums` | Tipos enumerados (rol, turno, ciclo, área, estados, motivos…) |
| `…120100_personal_alumnos_cursos_matricula` | Personal, Alumnos, Cursos, Matrícula + sincronía `activa`/`fecha_hasta` |
| `…120200_materias_dictado_actividades` | Materias, Asignación de dictado, Actividades (por materia **y curso**), Entregas (con campos QR) |
| `…120300_trayectorias` | Trayectoria y Trayectoria_Materia + regla "todo o nada" |
| `…120400_asistencia` | Clases dictadas, Desempeño diario, Control de salidas |
| `…120500_comunicaciones_informes` | Mensajes, firmas de familias, Informes |
| `…120600_audit_log` | Bitácora de cambios (append-only) y triggers en las 16 tablas |
| `…120700_enable_rls` | RLS activado en las 17 tablas (todo denegado hasta crear políticas) |
| `20261129120000_trayectorias_regularizacion_permisos` | Trayectoria con 2 estados (adeudada calculada), bloqueo por orden, vías de aprobación, instancias de regularización (6/año, 3/cuatrimestre), cierre de año con vista previa, pases/FinEs, forzado SAGE, docente a cargo y suplencias, `fecha_egreso`. Diseño: `diseno_trayectorias.md` |

## Reglas que ahora aplica la base (no solo la app)

- Una sola matrícula **activa** por alumno; `activa` y `fecha_hasta` nunca se contradicen (al desactivar completa la fecha sola).
- Una clase por curso + materia + fecha; un desempeño por alumno y clase.
- El alumno de un desempeño / salida / informe / mensaje debe coincidir con el de su trayectoria / matrícula.
- No se registra desempeño en una clase marcada "no hubo clase"; no se registra una salida de un alumno ausente.
- Una trayectoria solo pasa a `aprobada` si tiene materias cargadas y **todas** están aprobadas.
- `anio_lectivo` de la trayectoria = año de su curso.
- Notas de TP entre 7 y 10; nota y fecha de aprobación existen solo si el estado es `aprobado`.
- `tiempo_salida` lo calcula la base (vuelta − salida); no se escribe.
- Un TP (`actividades`) pertenece a una materia **en un curso**: solo se crea si esa materia tiene docente asignado en ese curso. Dos cursos pueden tener cada uno su "TP N°1", y un alumno que repite tiene TPs y entregas nuevas.
- Una entrega solo se carga para un alumno que está o estuvo matriculado en el curso del TP.
- El TP marcado en un desempeño diario debe ser del mismo curso y materia de la clase.
- Las **transiciones** de estado de las entregas no se bloquean en la base, para que el admin pueda cargar datos retroactivos.

## Qué cambia en el código de la app al conectar esta base

- Los `id` pasan a ser **uuid** (el mock usa códigos como `A101`). El seed los traduce; la app los trata como `string` igual que ahora.
- `control_salidas.tiempo_salida` no se envía al insertar (es calculada).
- `entrega_actividad.qr_generado_en` y `fecha_entrega` son `timestamptz` (con zona horaria; usar `-03:00` para Argentina).
- `personal.auth_user_id` es nuevo (ya agregado como opcional en `types.ts`).
- Ya no hay columnas con ñ: `año_lectivo` → `anio_lectivo`, `año_del_ciclo` → `anio_del_ciclo`, `fk_desempeño` → `fk_desempeno` (cambiado también en el mock y en `types.ts`).
- El rol se escribe en minúscula: `'admin'` / `'profesor'`.
- `actividades.fk_curso` es nuevo (también en el mock y en `types.ts`).

## Pendiente

1. `seed.sql` generado desde los mocks.
2. Políticas RLS (admin: todo; profesor: solo lo de sus materias asignadas) y vínculo con Supabase Auth.
3. `client.ts` real.

## Privacidad

`audit_log` guarda **copias** de las filas, incluidos datos personales de menores. Solo debe poder leerla un administrador, y conviene definir cuánto tiempo se conserva.
