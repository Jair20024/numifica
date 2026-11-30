# Reporte de pruebas funcionales de Numifica

Ejecución local del **30 de noviembre de 2026** (America/Lima), entre las 00:03:49 y las 00:03:57. Se usaron los identificadores, objetivos específicos y resultados esperados de los capítulos V y VI de `T1_Tesis_BecerraCarrilloJair.docx`. Los resultados de este reporte proceden de una nueva ejecución técnica con datos ficticios.

- **Versión probada:** `feature/primer-grado @ efafe50174a2 + diff git:1158dddcf1debb5e7d627ba48807f030ed3ff56f`. Huella Git del diff de README, backend, base de datos y frontend sobre el commit indicado.
- **Entorno:** PostgreSQL 18.6 en una instancia temporal de localhost, base `numifica_funcional`; Python 3.12.15, uv 0.13.1, Node 24.22.0, npm 11.19.1, Vite 8.4.0 y Microsoft Edge 158.0.4370.45 con Playwright Core 1.65.1.
- **Datos de prueba:** `robot-qa` (0 XP iniciales), `cometa-qa` (120 XP) y `planeta-qa` (720 XP). Todos son ficticios.
- **Modalidad:** automatizada en navegador para los diez casos, con comprobaciones de API y consultas SQL auxiliares. CP-07 usa la API para reenviar el cuerpo exacto capturado en el navegador. Su PNG muestra el estado de la interfaz al reenviar; el JSON demuestra la idempotencia.
- **Resultado:** 10 ejecutados, 10 aprobados, 0 fallidos en la corrida final. OE1 obtuvo 6/6 y OE2, 4/4. 0 excepciones JavaScript de página capturadas. No hubo casos que requirieran intervención manual.
- **Control complementario de CP-09:** el rótulo de grado falló en la comprobación previa a la corrección. Véase [INC-01](../incidencias/registro.md).
- **Fuente de los resultados:** [JSON de ejecución](resultados-ejecucion.json), [CSV consolidado](resultados_pruebas_funcionales.csv) y [automatización Playwright](ejecutar.cjs).

## Casos ejecutados

### CP-01 · OE1

- **Precondiciones:** Base semilla y usuario ficticio activo, sin sesión.
- **Datos de entrada:** robot-qa y clave válida.
- **Procedimiento:** Ingresar desde el formulario y consultar la sesión.
- **Resultado esperado:** Acceso al sistema.
- **Resultado obtenido:** HTTP 200, saludo de inicio y sesión autenticada.
- **Estado:** aprobado.
- **Fecha de ejecución:** 2026-11-30 (America/Lima). Inicio UTC `2026-11-30T05:03:49.869Z`.
- **Versión:** `feature/primer-grado @ efafe50174a2 + diff git:1158dddcf1debb5e7d627ba48807f030ed3ff56f`.
- **Modalidad:** Automatizada, navegador + API.
- **Evidencia:** [CP-01.png](CP-01.png).

### CP-02 · OE1

- **Precondiciones:** Usuario ficticio activo y navegador sin cookie de sesión.
- **Datos de entrada:** robot-qa y clave incorrecta.
- **Procedimiento:** Limpiar cookies y enviar el formulario.
- **Resultado esperado:** Mensaje de error.
- **Resultado obtenido:** HTTP 401, mensaje de credenciales incorrectas y acceso denegado.
- **Estado:** aprobado.
- **Fecha de ejecución:** 2026-11-30 (America/Lima). Inicio UTC `2026-11-30T05:03:51.716Z`.
- **Versión:** `feature/primer-grado @ efafe50174a2 + diff git:1158dddcf1debb5e7d627ba48807f030ed3ff56f`.
- **Modalidad:** Automatizada, navegador + API.
- **Evidencia:** [CP-02.png](CP-02.png).

### CP-03 · OE1

- **Precondiciones:** Sesión válida y tema sin diagnóstico.
- **Datos de entrada:** Secuencias ascendentes y descendentes.
- **Procedimiento:** Abrir la tarjeta del tema y pulsar Realizar diagnóstico.
- **Resultado esperado:** Acceso a las actividades matemáticas.
- **Resultado obtenido:** Cuatro temas visibles en inicio. El tema seleccionado abrió el diagnóstico con seis preguntas.
- **Estado:** aprobado.
- **Fecha de ejecución:** 2026-11-30 (America/Lima). Inicio UTC `2026-11-30T05:03:52.212Z`.
- **Versión:** `feature/primer-grado @ efafe50174a2 + diff git:1158dddcf1debb5e7d627ba48807f030ed3ff56f`.
- **Modalidad:** Automatizada, navegador + API.
- **Evidencia:** [CP-03.png](CP-03.png).

### CP-04 · OE1

- **Precondiciones:** Diagnóstico del tema abierto; seis preguntas asignadas.
- **Datos de entrada:** Seis alternativas correctas del banco de prueba.
- **Procedimiento:** Marcar las seis respuestas, entregar y consultar el registro persistido.
- **Resultado esperado:** Registro del resultado.
- **Resultado obtenido:** Resultado visible 6/6, AVANZADO. PostgreSQL confirmó el registro.
- **Estado:** aprobado.
- **Fecha de ejecución:** 2026-11-30 (America/Lima). Inicio UTC `2026-11-30T05:03:52.711Z`.
- **Versión:** `feature/primer-grado @ efafe50174a2 + diff git:1158dddcf1debb5e7d627ba48807f030ed3ff56f`.
- **Modalidad:** Automatizada, navegador + API + SQL.
- **Evidencia:** [CP-04.png](CP-04.png).

### CP-05 · OE2

- **Precondiciones:** Diagnóstico completado y práctica disponible.
- **Datos de entrada:** Alternativa correcta del primer ejercicio sorteado.
- **Procedimiento:** Iniciar la práctica, responder y comparar el XP antes y después.
- **Resultado esperado:** Retroalimentación y asignación de XP.
- **Resultado obtenido:** Ejercicio 11, dificultad 3. La pantalla mostró +20 XP; total 20.
- **Estado:** aprobado.
- **Fecha de ejecución:** 2026-11-30 (America/Lima). Inicio UTC `2026-11-30T05:03:54.789Z`.
- **Versión:** `feature/primer-grado @ efafe50174a2 + diff git:1158dddcf1debb5e7d627ba48807f030ed3ff56f`.
- **Modalidad:** Automatizada, navegador + API.
- **Evidencia:** [CP-05.png](CP-05.png).

### CP-06 · OE2

- **Precondiciones:** Primera respuesta corregida y siguiente ejercicio disponible.
- **Datos de entrada:** Una alternativa incorrecta del segundo ejercicio.
- **Procedimiento:** Avanzar, seleccionar la alternativa y comprobar la retroalimentación y el saldo.
- **Resultado esperado:** Retroalimentación sin asignación de XP.
- **Resultado obtenido:** Ejercicio 9: se mostró la respuesta 29 y su explicación. Ganó 0 XP; saldo 20.
- **Estado:** aprobado.
- **Fecha de ejecución:** 2026-11-30 (America/Lima). Inicio UTC `2026-11-30T05:03:55.263Z`.
- **Versión:** `feature/primer-grado @ efafe50174a2 + diff git:1158dddcf1debb5e7d627ba48807f030ed3ff56f`.
- **Modalidad:** Automatizada, navegador + API.
- **Evidencia:** [CP-06.png](CP-06.png).

### CP-07 · OE1

- **Precondiciones:** Primer intento correcto registrado y sesión activa.
- **Datos de entrada:** Mismo cuerpo y UUID del intento de CP-05.
- **Procedimiento:** Reenviar por API y comparar el total de intentos registrados y el saldo XP antes y después.
- **Resultado esperado:** No se duplican los intentos ni los XP.
- **Resultado obtenido:** HTTP 200; 2 intentos y 20 XP antes y después. Una fila con el UUID repetido.
- **Estado:** aprobado.
- **Fecha de ejecución:** 2026-11-30 (America/Lima). Inicio UTC `2026-11-30T05:03:55.727Z`.
- **Versión:** `feature/primer-grado @ efafe50174a2 + diff git:1158dddcf1debb5e7d627ba48807f030ed3ff56f`.
- **Modalidad:** Automatizada, navegador + API + SQL.
- **Evidencia:** [CP-07.png](CP-07.png), [CP-07-solicitud-y-verificacion.json](CP-07-solicitud-y-verificacion.json).

### CP-08 · OE2

- **Precondiciones:** Sesión activa con intentos registrados.
- **Datos de entrada:** Cuenta ficticia con XP tras CP-05 y CP-06.
- **Procedimiento:** Salir de la práctica y comparar el rango y los XP de inicio con la API.
- **Resultado esperado:** Visualización de los puntos y rango.
- **Resultado obtenido:** Inicio mostró 20 XP y rango Aprendiz, concordantes con la API.
- **Estado:** aprobado.
- **Fecha de ejecución:** 2026-11-30 (America/Lima). Inicio UTC `2026-11-30T05:03:56.264Z`.
- **Versión:** `feature/primer-grado @ efafe50174a2 + diff git:1158dddcf1debb5e7d627ba48807f030ed3ff56f`.
- **Modalidad:** Automatizada, navegador + API.
- **Evidencia:** [CP-08.png](CP-08.png).

### CP-09 · OE2

- **Precondiciones:** Sesión activa y tres estudiantes ficticios con puntuaciones distintas.
- **Datos de entrada:** Clasificación de la base funcional.
- **Procedimiento:** Abrir Ranking y leer la columna XP en orden de presentación.
- **Resultado esperado:** Clasificación ordenada por XP.
- **Resultado obtenido:** Tres filas en orden descendente: 720, 120, 20 XP. Encabezado actualizado a primer grado.
- **Estado:** aprobado.
- **Fecha de ejecución:** 2026-11-30 (America/Lima). Inicio UTC `2026-11-30T05:03:56.631Z`.
- **Versión:** `feature/primer-grado @ efafe50174a2 + diff git:1158dddcf1debb5e7d627ba48807f030ed3ff56f`.
- **Modalidad:** Automatizada, navegador + API.
- **Evidencia:** [CP-09.png](CP-09.png).

### CP-10 · OE1

- **Precondiciones:** Sesión iniciada, con una ruta protegida abierta.
- **Datos de entrada:** Botón Salir.
- **Procedimiento:** Cerrar sesión, volver a una ruta privada y consultar /api/auth/me.
- **Resultado esperado:** Finalización de la sesión.
- **Resultado obtenido:** Logout HTTP 200, acceso a ranking redirigido a /login y API de sesión HTTP 401.
- **Estado:** aprobado.
- **Fecha de ejecución:** 2026-11-30 (America/Lima). Inicio UTC `2026-11-30T05:03:56.813Z`.
- **Versión:** `feature/primer-grado @ efafe50174a2 + diff git:1158dddcf1debb5e7d627ba48807f030ed3ff56f`.
- **Modalidad:** Automatizada, navegador + API.
- **Evidencia:** [CP-10.png](CP-10.png).

## Reejecución

Usar PostgreSQL temporal en `127.0.0.1:55487`, base `numifica_funcional`, con el esquema y el banco instalados. Preparar tres cuentas ficticias con XP distintos. Para repetir la secuencia completa, usar una cuenta ficticia sin diagnóstico previo para el tema de secuencias. Levantar FastAPI en `127.0.0.1:8000` y Vite en `localhost:5173`. Instalar `playwright-core` en un entorno separado y configurar `NUMIFICA_PLAYWRIGHT` con su ruta, `NUMIFICA_QA_USER` y `NUMIFICA_QA_PASSWORD` con la cuenta de prueba y `NUMIFICA_QA_VERSION` con la versión bajo prueba. Si Edge está en otra ruta, usar `NUMIFICA_EDGE`. Ejecutar `node evidencias/casos/ejecutar.cjs` desde la raíz de Numifica. El script vuelve a escribir los PNG y JSON de ejecución de la carpeta, así que conservar una copia de los artefactos antes de repetir.

Estas comprobaciones documentan el software en la versión indicada. La evaluación educativa y las mediciones de carga están fuera del alcance de esta ejecución.
