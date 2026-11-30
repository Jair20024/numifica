# Reporte de rendimiento de Numifica

La versión local de `feature/primer-grado` **cumplió el criterio de rendimiento**. El p95 fue **38,577 ms** en la meseta y **40,177 ms** en la corrida completa. Se observaron **30 VU en las 4.866 muestras** de la meseta. k6 terminó con código 0.

## Ejecución y alcance

- Fecha real: **30 de noviembre de 2026**, America/Lima. Registro del proceso de 00:12:06 a 00:18:37 (UTC−05:00).
- Versión: commit base `efafe50174a23b723d25405c49fae9e1beef727e` y cambios locales de aplicación con huella Git `b74775192cc02156d10f25d78ce265ce35ed3aa5`. La huella SHA-256 del guion está en los metadatos.
- Perfil: subida de 0 a 30 VU en 60 s, meseta de 300 s y bajada a 0 VU en 30 s. Duración efectiva de k6: **390,001 s**, obtenida de solicitudes divididas entre la tasa que exportó k6. El proceso completo duró 390,610 s según el envoltorio.
- Tráfico HTTP directo a la API local. Cada VU inició sesión con una cuenta ficticia y reutilizó la cookie. Los ciclos incluyen consulta de temas, obtención de ejercicios, envío de respuestas con UUID único y ranking.
- Se usó PostgreSQL independiente. k6, FastAPI y PostgreSQL compartieron la máquina y se comunicaron por loopback. Los tiempos caracterizan esta configuración local de la API. No incluyen transporte por Internet ni renderizado del frontend.

## Comparación con las secciones 5.5 y 6.6

| Indicador | Tesis | Obtenido | Evaluación |
|---|---|---:|---|
| Concurrencia en la meseta | 30 VU | 30 VU en cada una de las 4.866 muestras | Cumple |
| Duración estable | 5 min después del incremento gradual | 300 s programados y completados sin interrupción de la corrida | Cumple |
| p95 | ≤ 2.000 ms | 38,577 ms en meseta; 40,177 ms global | Cumple en ambos alcances |
| Promedio | 320 ms reportados en la tabla 23 | 20,676 ms global | Comparación descriptiva |
| p95 previamente reportado | 850 ms en la tabla 23 | 38,577 ms en meseta; 40,177 ms global | Comparación descriptiva |
| Tasa de solicitudes fallidas | 0 % reportado en la tabla 23 | 0 % global | Coincide con el valor reportado |

La tesis establece el límite de p95 como criterio de aceptación. Los valores de la tabla 23 son antecedentes reportados. La configuración y salida original de aquella ejecución no están disponibles en la tesis, así que esta medición caracteriza la versión y el entorno actuales.

## Métricas de latencia HTTP

| Métrica | Corrida completa | Meseta |
|---|---:|---:|
| Promedio | 20,676 ms | 20,237 ms |
| Mediana | 18,587 ms | 18,579 ms |
| Mínimo | 0,587 ms | 0,587 ms |
| Máximo | 306,000 ms | 203,419 ms |
| p90 | 31,867 ms | 31,566 ms |
| p95 | 40,177 ms | 38,577 ms |
| p99 | 76,932 ms | 58,756 ms |
| Solicitudes | 5.621 | 4.866 |
| Solicitudes por segundo | 14,413 | 16,220 |

El cuadro redondea a tres decimales el JSON original. La terminal de k6 muestra menor precisión. La tasa de la meseta se calcula con 4.866 solicitudes divididas entre 300 s.

## Errores, comprobaciones y persistencia

- **HTTP:** 0 de 5.621 solicitudes fallidas (0 %).
- **Comprobaciones:** 5.621 exitosas y 0 fallidas. Fueron 30 autenticaciones, 943 consultas de temas, 943 obtenciones iniciales de ejercicio, 2.784 respuestas procesadas y 921 consultas de ranking.
- **Iteraciones completas:** 913. La bajada gradual retira VU y puede terminar ciclos en curso. Los conteos de operaciones se obtuvieron de solicitudes y comprobaciones, no multiplicando las iteraciones completas.
- **PostgreSQL:** 2.787 intentos persistidos con 2.787 UUID distintos y 30 cuentas con intentos. El total cuadra con 2.784 envíos de la corrida completa y 3 de la prueba preliminar. El XP acumulado de las cuentas (10.340) coincide con el XP registrado en los intentos.
- **Incidencias:** ninguna solicitud, comprobación ni umbral falló en k6. La prueba preliminar de un VU también pasó (7 de 7 comprobaciones) y queda archivada por separado.

## Evidencias y reproducción

- [Guion de k6](numifica.k6.js), [preparación de cuentas](preparar_cuentas.py), [ejecutor](ejecutar.ps1) y [pasos exactos](README.md).
- Corrida completa: [terminal original](carga-20261130-051206425-utc/terminal.txt), [JSON original](carga-20261130-051206425-utc/resultados.json), [metadatos de ejecución](carga-20261130-051206425-utc/ejecucion.json) y [CSV de métricas](carga-20261130-051206425-utc/metricas.csv).
- Base de prueba: [consulta de verificación](verificar_base.sql) y [salida de PostgreSQL](carga-20261130-051206425-utc/verificacion-postgresql.txt).
- Prueba preliminar: [terminal](humo-20261130-051152185-utc/terminal.txt), [JSON](humo-20261130-051152185-utc/resultados.json) y [metadatos](humo-20261130-051152185-utc/ejecucion.json).
- [Procesador, memoria, sistema operativo y versiones](entorno.md).
