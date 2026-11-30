# Entorno de validación

Fecha de ejecución: 30 de noviembre de 2026 (America/Lima).

| Componente | Valor observado |
|---|---|
| Procesador | Intel Core i5-1035G1 @ 1,00 GHz, 4 núcleos y 8 procesadores lógicos |
| Memoria física | 16.951.066.624 bytes (aprox. 15,79 GiB) |
| Sistema operativo | Microsoft Windows 10 Pro, versión 10.0.19045, compilación 19045 |
| Generador | Grafana k6 2.4.0, commit dd9395906d, Go 1.26.11, Windows amd64 |
| Python | 3.12.15, AMD64 |
| uv | 0.13.1 |
| FastAPI / Uvicorn | 0.143.2 / 0.54.0 |
| SQLAlchemy / psycopg | 2.1.4 / 3.3.6 |
| Pydantic / argon2-cffi | 2.14.1 / 25.1.0 |
| PostgreSQL | 18.6, clúster local temporal, base `numifica_rendimiento` |
| Frontend disponible en el equipo | Node.js 24.22.0, npm 11.19.1 y Vite 8.4.0. La carga se dirigió a FastAPI. |
| Topología | k6, servidor y PostgreSQL en la misma máquina conectados por loopback |
| Servidor bajo carga | Un proceso Uvicorn en 127.0.0.1:8016, un worker, sin recarga ni registro de acceso por solicitud |
| Datos | 30 cuentas ficticias, 4 temas y 60 ejercicios de primer grado |

Procesador, RAM y sistema operativo consultados con CIM de Windows. Las versiones se obtuvieron mediante los ejecutables instalados y los metadatos del entorno Python. La versión del código y la huella del script se registran por corrida en `ejecucion.json`.
