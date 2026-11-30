# GestorESRN — Diseño de trayectorias

29 de noviembre de 2026 · Emiliano Spagnolo →



## Resumen

La trayectoria queda con dos estados guardados (en curso, aprobada) y desaparece vencida-perdida; "adeudada" se calcula: en curso con su año lectivo ya cerrado. Además se registra cómo se aprobó (cursada, mesa de la escuela, vía externa o forzada por SAGE), y la base bloquea aprobar un año si en esa área se adeuda uno anterior.

- Se suma una tabla de **instancias de regularización** (guía + defensa), con varios docentes por instancia.
- El admin tiene tres funciones propias: **cierre de año** (con vista previa), **carga externa** (FinEs, pases) y **forzar por SAGE** (con motivo obligatorio).
- No cambia: asistencia, desempeño, TPs, QR, mensajes ni informes. Lo hecho el 12/11 sigue valiendo.

Es un diseño para revisar entre los dos; todavía no hay código escrito.

## Reglas confirmadas

Cada área es una cadena independiente de 1° a 5°. El alumno nunca repite: pasa de año y acumula lo que adeuda.

| Tema | Regla |
| --- | --- |
| Cursada del año | Por cuatrimestre, todo o nada: el cuatrimestre del área se aprueba solo si aprueba todas sus materias. |
| Recuperar 1° cuatrimestre | Si aprobó el 2° y no el 1°, la nota del 2° se guarda hasta las fechas de diciembre. Rinde solo las materias desaprobadas. |
| Cierre de año | 15 de diciembre en general; 20 de diciembre como máximo. |
| Trayectoria adeudada | Se aprueba el área completa de una vez, no por materia. Cada instancia (guía + defensa) evalúa contenidos de todo el año. Hasta 6 instancias por año **por alumno en el área**, sumando todos los años que adeude (ej.: aprueba 1° en la 2ª instancia → le quedan 4 para 2°). Además, máximo 3 por cuatrimestre. La base bloquea la 7ª del año y la 4ª del cuatrimestre: el docente no tiene tiempo físico para más defensas orales. |
| Plazo | Ninguno: se adeuda hasta que se aprueba. |
| Orden | Se rinde siempre el año más antiguo adeudado. Se pueden aprobar varios años en un mismo año lectivo. |
| Correlatividad | Si al cierre adeuda el año anterior, pierde el año actual entero (sin conservar materias). Si aprueba el anterior antes del cierre, aprueba ambos. |
| SAGE | Manda sobre la escuela. Aprobar un año en SAGE aprueba todos los anteriores. Por ahora no hay conexión con la app. |
| Bloqueo | La app debe impedir aprobar un año si adeuda uno anterior en esa área. |
| Forzado | Solo el admin, con motivo escrito. Queda marcado como "forzado porque ya está así en SAGE". |
| Vías externas | FinEs, ofertas online del ministerio: el admin carga los años juntos y en orden (alumnos ya egresados). |
| Pases | El admin carga las trayectorias que trae el alumno (aprobadas o adeudadas) con el mismo mecanismo; después sigue cursando. |
| Quién aprueba | Un docente del área alcanza. Se pueden registrar todos los que participaron. |

## Estado actual

La base ya acumula trayectorias por área y año, pero tiene cinco choques con las reglas confirmadas.

**Lo que sirve tal cual**

- `trayectoria`: una fila por alumno, curso y área; un alumno de 5° puede adeudar 1° a 4° (casos A306 y A307 del mock).
- `trayectoria_materia`: checklist de materias con `primer_cuat_aprobado` y `segundo_cuat_aprobado`, justo lo que necesita la cursada por cuatrimestre.
- `audit_log`: ya guarda quién cambió qué; sirve de respaldo para el forzado y el cierre.

**Lo que choca**

1. **Pases y vías externas no se pueden cargar.** `trayectoria.fk_curso` es obligatorio, pero un alumno que llega a 3° no tiene curso de 1° en esta escuela, y FinEs tampoco.
2. **La regularización no se puede aprobar.** La regla "todo o nada" exige todas las materias aprobadas; una defensa aprueba el área completa sin pasar por las materias.
3. **No hay correlatividad ni orden.** Nada impide aprobar 4° si se adeuda 1°.
4. **Estado de más.** `vencida-perdida` mezcla "adeudada" con "perdida", y no existe "perdida para siempre". Se elimina.
5. **No se registra la vía de aprobación** (cursada, mesa, FinEs, pase, forzada), ni las instancias de guía y defensa.

**Del proyecto, para ordenar**

- En GitHub hay un solo commit (1 de octubre). La copia local tiene 3 commits más y la carpeta `supabase/` sin subir: tu compañero no ve nada de lo del 12/11.
- `assets/gestoresrn_er_diagram.svg` (el que muestra el README) tiene los nombres viejos con ñ. El actualizado está en "Archivos importantes"; el `.png` también está viejo.
- El README describe carpetas `(admin)`, `(teacher)` y `lib/data/client.ts`; en el código son `admin/`, `teacher/` y `lib/data/mock/client.ts`.

## Cambios en tablas y estados

Se cambia un enum, se modifica `trayectoria` y se agregan tres tablas chicas; el resto del esquema no se toca.

**Enums**

- `estado_trayectoria_enum`: solo `en curso` · `aprobada`. Desaparece `vencida-perdida`.
- "Adeudada" no se guarda: es una trayectoria `en curso` cuyo año lectivo ya tuvo el cierre (dato en `parametros_anio_lectivo`). "Cursando" es `en curso` con el año todavía abierto.
- Nuevo `via_aprobacion_enum`: `cursada` · `regularizacion` (guía + defensa en la escuela) · `externa` (FinEs, ministerio, otra escuela) · `forzada_sage`.
- Nuevo `resultado_instancia_enum`: `aprobado` · `desaprobado` · `ausente`.

**`trayectoria` (cambios)**

| Columna | Cambio | Para qué |
| --- | --- | --- |
| `anio_del_ciclo` | nueva, 1 a 5 | Ordenar la cadena sin depender del curso. |
| `fk_curso` | pasa a opcional | Pases y vías externas no tienen curso en esta escuela. |
| `anio_lectivo` | se mantiene | Debe coincidir con el curso solo cuando hay curso. |
| `aprobada_via` | nueva | Cursada, regularización, externa o forzada. |
| `origen` | nueva: `escuela` · `pase` · `externa` | Saber si la fila nació cursando acá o la cargó el admin. |
| `institucion_o_plan` | nueva, texto | "Plan FinEs 2027", "ESRN N° 12 Roca", etc. |
| `motivo_forzado`, `fk_forzado_por`, `forzado_en` | nuevas | Obligatorias solo si `aprobada_via = forzada_sage`. |
| `perdida_por_correlatividad` | nueva, booleano | Marca el año que se perdió en el cierre por adeudar el anterior. |

Clave única nueva: alumno + área + `anio_del_ciclo` (cada año de cada área existe una sola vez, porque nadie repite).

**Tablas nuevas**

| Tabla | Qué guarda | Columnas principales |
| --- | --- | --- |
| `instancia_regularizacion` | Cada fecha de guía + defensa de una trayectoria adeudada | trayectoria, fecha, contenidos seleccionados, guía entregada / devuelta, fecha de defensa, resultado, nota, observaciones, quién registró |
| `instancia_docente` | Los docentes que participaron de cada instancia | instancia, docente, responsable (sí/no) |
| `parametros_anio_lectivo` | Configuración por año | año lectivo, fin del 1° cuatrimestre, fecha de cierre (15/12 por defecto, nunca después del 20/12), cierre ejecutado en / por |

**`alumnos` (cambio)**

| Columna | Cambio | Para qué |
| --- | --- | --- |
| `fecha_egreso` | nueva, opcional | Registra que el alumno terminó su paso por la escuela (lo carga el admin). |

El título **no se guarda**: tiene título si todas las áreas de 1° a 5° están `aprobada`. Así, cuando el admin carga un FinEs, el alumno pasa solo a "egresado con título" sin que nadie tenga que cambiar un estado.

Más adelante, la tabla de eventos de escaneo (una fila por entrega o reentrega) puede servir también para la guía de regularización con QR.

## Reglas que controla la base

La regla central es el bloqueo: ninguna trayectoria pasa a `aprobada` si en esa área hay un año anterior sin aprobar o sin cargar. La única excepción es el forzado del admin.

```mermaid
stateDiagram-v2
    state "En curso (estado guardado)" as EnCurso {
        state "Cursando (año abierto)" as Cursando
        state "Adeudada (calculada: año cerrado)" as Adeudada
        Cursando --> Adeudada: cierre: falta un cuatrimestre o adeuda el año anterior
    }
    [*] --> Cursando
    Cursando --> Aprobada: cierre: cursada completa y año anterior aprobado
    Adeudada --> Aprobada: guía + defensa aprobada / carga externa o forzado SAGE
    [*] --> Adeudada: pase (carga del admin)
    [*] --> Aprobada: pase o vía externa (carga del admin)
```

Guardados hay solo dos estados. "Adeudada" es una trayectoria en curso cuyo año ya cerró; de ahí solo se sale aprobando, nunca hay "perdida para siempre".

**Al aprobar una trayectoria (trigger)**

1. Todos los años anteriores del área deben existir y estar `aprobada`. Si falta cargar uno (alumno de pase), el error lo dice: "faltan cargar las trayectorias anteriores".
2. Según la vía:
    - `cursada`: todas las materias con ambos cuatrimestres aprobados (el todo o nada actual).
    - `regularizacion`: debe existir una instancia con resultado `aprobado`. No exige materias.
    - `externa`: solo el admin; `institucion_o_plan` obligatorio.
    - `forzada_sage`: solo el admin; motivo obligatorio.
3. `ciclo_institucional` coherente con `anio_del_ciclo` (1° y 2° Básico; 3° a 5° Superior u Orientado), igual que en `materias`.

**Al registrar una instancia de regularización**

- Solo sobre la trayectoria adeudada **más antigua** del área (así se respeta el orden).
- Al menos un docente; quien la registra debe dictar en esa área (lo controla RLS).
- Máximo 6 instancias por alumno, área y año lectivo, contando todas sus trayectorias adeudadas del área, y máximo 3 por cuatrimestre. La 7ª del año o la 4ª del cuatrimestre se rechazan.
- El cuatrimestre de cada instancia sale de su fecha, comparada con la fecha de fin del 1° cuatrimestre en `parametros_anio_lectivo`.
- Resultado `aprobado` → la trayectoria pasa a `aprobada` con vía `regularizacion` y esa fecha.

**Forzar por SAGE (función del admin)**

Copia lo que hace SAGE: forzar 4° marca también 1°, 2° y 3° como `aprobada` con vía `forzada_sage`, el mismo motivo, quién y cuándo. La app muestra esas filas con una marca visible de "forzado por SAGE".

**Carga externa (función del admin)**

Una sola operación carga varios años en orden (FinEs: 1° a 5° juntos). Para un pase se cargan los años que trae, aprobados o adeudados, sin curso y con `origen = pase`.

**Cierre de año (función del admin, con vista previa)**

Primero muestra qué va a pasar con cada alumno y, solo si el admin confirma, aplica. Para cada trayectoria `en curso` del año:

1. Si algún cuatrimestre del área quedó sin aprobar → sigue `en curso` (desde ahora cuenta como adeudada).
2. Si la cursada está completa pero adeuda el año anterior → sigue `en curso`, marcada `perdida_por_correlatividad`.
3. Si la cursada está completa y el anterior está aprobado → `aprobada` por cursada.

Al terminar, registra el cierre en `parametros_anio_lectivo`: desde ese momento todas las `en curso` de ese año se consideran adeudadas.

No se ejecuta solo en una fecha: lo dispara el admin, porque el 15 o el 20 de diciembre puede variar.

## Flujos en la app

El docente ve en cada alumno la cadena 1°–5° de cada área y cuál es el próximo año que puede rendir; el admin tiene las tres operaciones especiales.

**Docente**

1. Ficha del alumno: por área, los cinco años con su estado y vía (aprobada · adeudada · cursando · forzada por SAGE; adeudada y cursando se calculan desde en curso).
2. Botón "Registrar instancia" solo sobre el año adeudado más antiguo; los demás aparecen bloqueados con el motivo.
3. Carga de la instancia: fecha, contenidos, guía entregada y devuelta, defensa, resultado, docentes que participaron.
4. Aviso en noviembre y diciembre: "cursada completa, pero si no aprueba 1° antes del cierre pierde 2°". Es la lista más útil para evitar pérdidas.

**Admin**

1. Cargar pase: alumno, área, años con su estado, escuela de origen.
2. Cargar vía externa (FinEs u otra): alumno, área, hasta qué año, plan, fecha.
3. Forzar por SAGE: alumno, área, año, motivo; la pantalla advierte que también aprueba los anteriores.
4. Cierre de año: elige la fecha (15/12 por defecto), mira la vista previa, confirma.
5. Registrar egreso: carga la fecha de egreso del alumno.

**Vistas de consulta (en la base)**

- Estado de la cadena por alumno y área, con el próximo año a rendir.
- Alumnos con cursada completa condicionada a un año anterior adeudado.
- Alumnos con trayectorias forzadas o externas, para revisar contra SAGE.
- Situación de cada alumno, calculada: **cursando** · **egresado con título** · **egresado sin título** (con lo que adeuda) · **baja** (sale de `fecha_egreso`, `activo` y las trayectorias).
- Instancias usadas y disponibles por alumno y área: en el año (de 6) y en el cuatrimestre (de 3).

## Permisos y acceso

Se apoya en la tabla que ya existe, `asignacion_dictado`, sin un sistema de permisos aparte. Regla general: dentro del área todos consultan, pero solo uno carga por materia y curso.

**Cambios en `asignacion_dictado`**

| Columna | Qué es |
| --- | --- |
| `a_cargo` | Sí/no. La base exige **un solo docente a cargo** por materia y curso. |
| `tipo` | `titular` · `suplente`. |
| `vigente_hasta` | Fecha de fin de una suplencia. Al vencer, la carga vuelve sola al titular. |

**Quién puede qué**

| Acción | Quién puede |
| --- | --- |
| Cargar la cursada de una materia (asistencia, TPs, aprobar cuatrimestres) | El docente a cargo de esa materia en ese curso, y el admin |
| Consultar la cursada (solo lectura) | Cualquier docente del área, en todos los cursos y turnos del área |
| Registrar y aprobar una trayectoria adeudada | Cualquier docente de esa área en el curso actual del alumno (ej.: Ciencia y Tecnología de 2°2°), y el admin |
| Cambiar quién está a cargo, crear suplencias, dar de baja | Solo el admin |
| Ver datos de contacto de las familias | Solo los docentes del área del curso actual del alumno, y el admin |

**Casos**

- **Materia individual** (ej.: Biología de 1°): un docente asignado y a cargo. Nadie más carga.
- **Taller** (varios docentes): todos asignados, uno a cargo. El admin pasa la carga a otro docente del taller (ej.: licencia por accidente).
- **Licencia o renuncia** (ej.: Física de 2°): el admin crea una asignación `suplente` con fechas, o cierra la del titular y crea la del docente nuevo.
- Lo que carga cada uno queda registrado con su nombre (`fk_registrado_por` y `audit_log`).

**Por qué la lectura es amplia (caso real)**

Un alumno pasó de 3°2° Mañana a 3°1° Tarde y aprobó el 2° cuatrimestre en la tarde. Nadie podía confirmar si había aprobado el 1° cuatrimestre en la mañana, y de eso dependía aprobar el área o rendir. Con lectura dentro del área, los docentes de la tarde lo habrían visto al instante.

Todo esto se aplica con políticas RLS en la base, no solo en las pantallas.

## Impacto en el código

Todo entra en una migración nueva más ajustes en mocks y seed; las pantallas actuales (login, asistencia) no se rompen.

| Archivo | Cambio |
| --- | --- |
| `supabase/migrations/` | Una migración nueva `…_trayectorias_regularizacion.sql` (enums, columnas, 3 tablas, triggers, funciones, vistas). Las 8 actuales no se tocan. Quitar un valor de un enum en Postgres obliga a recrear el tipo; va en esta misma migración. |
| `supabase/seed.sql` | `vencida-perdida` → `en curso` (con su año cerrado, cuentan como adeudadas); completar `anio_del_ciclo`, `origen`, `aprobada_via`; sumar un pase, un FinEs, un forzado y algunas instancias. |
| `mock/types.ts` | Nuevos estados y vías; campos nuevos en `Trayectoria`; tipos `InstanciaRegularizacion` e `InstanciaDocente`. |
| `mock/trayectoria.ts` | Los mismos cambios que el seed. |
| `alumnos` (migración, mock y seed) | Columna `fecha_egreso`; un egresado sin título y uno con título por FinEs en el seed. |
| `asignacion_dictado` (migración, mock y seed) | Columnas `a_cargo`, `tipo`, `vigente_hasta`; un solo docente a cargo por materia y curso; un ejemplo de suplencia en el seed. |
| `mock/` (nuevos) | `instancia_regularizacion.ts`, `instancia_docente.ts`. |
| `README_MOCK.md` y `supabase/README.md` | Documentar las reglas y los casos nuevos. |
| Diagrama ER | Regenerar `.svg` y `.png` y reemplazar el de `assets/`. |
| Pantallas | Ficha de trayectorias del alumno, registro de instancia, y las 3 pantallas del admin (próximas etapas). |

La alumna A207 (nueva, sin 1° en la escuela) es el caso para probar un pase.

## Preguntas abiertas y orden

Quedan decisiones chicas; ninguna frena el diseño.

- [x] **Cambio de división o turno en el año** (ej.: de 3°2° Mañana a 3°1° Tarde): una sola trayectoria por área y año que sigue al alumno; se actualiza su curso. Así los cuatrimestres aprobados en cada curso quedan juntos (decidido por el caso real de la sección Permisos).
- [x] **Datos de contacto de las familias**: los ven solo los docentes del área del curso actual del alumno y el admin.
- [x] **Límite de 6 instancias por año**: la base bloquea la 7ª. Cuentan por alumno en el área, sumando todos los años que adeude.
- [x] **3 por cuatrimestre**: la base también bloquea la 4ª instancia dentro del mismo cuatrimestre, por alumno en el área.
- [x] **Egresados sin título**: se guarda solo la `fecha_egreso`; el título se calcula desde las trayectorias.

**Orden de implementación propuesto**

1. Subir a GitHub lo que está local (commits + `supabase/`) para que los dos trabajen sobre lo mismo.
2. Migración de trayectorias + mocks + seed, probada con los casos A306, A307 y A207.
3. Instancias de regularización.
4. Funciones del admin: carga externa, forzar, cierre con vista previa.
5. Vistas de consulta.
6. Políticas RLS (carga del docente a cargo, lectura por área, adeudadas por curso actual) y `client.ts` con Supabase.
7. Pantallas.
