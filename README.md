
# Numifica

Numifica es una aplicación web de práctica matemática para estudiantes de primer grado de primaria (6 a 7 años). Incluye diagnóstico por tema, ejercicios de opción múltiple, retroalimentación inmediata y gamificación mediante XP, rangos y clasificación. Se desarrolló como aporte práctico de una tesis de Ingeniería de Sistemas.

## Banco de primer grado

Adaptación del **29 de noviembre de 2026** para estudiantes de primer grado de primaria (6 a 7 años).

| Tema | Ejercicios |
|---|---:|
| Secuencias ascendentes y descendentes | 15 |
| Sumas con y sin llevada (hasta dos cifras) | 15 |
| Números faltantes | 15 |
| Problemas de suma | 15 |
| **Total** | **60** |

Cada tema tiene cinco ejercicios por dificultad, cuatro alternativas por ejercicio y una explicación para la retroalimentación. El diagnóstico elige dos ejercicios de cada dificultad. La práctica elige al azar entre los ejercicios activos del tema, independientemente del resultado del diagnóstico.

Implementada mediante una arquitectura cliente-servidor, con frontend SPA en React, API REST en FastAPI y persistencia relacional en PostgreSQL.

## Stack tecnológico

| Componente | Tecnologías |
|---|---|
| Frontend | React 19, TypeScript, Vite 8 |
| UI | Tailwind CSS 4, Nunito |
| Routing | React Router 8 |
| Estado del servidor | TanStack Query 5 |
| Backend | Python 3.12+, FastAPI, Uvicorn |
| Validación | Pydantic |
| ORM | SQLAlchemy 2 |
| Base de datos | PostgreSQL, psycopg 3 |
| Autenticación | Argon2id, SHA-256, cookies HttpOnly |
| Gestión de dependencias | uv, npm |

## Funcionalidades

### Autenticación y autorización
- Autenticación mediante usuario y contraseña.
- Sesiones persistidas en PostgreSQL.
- Control de acceso basado en roles mediante dependencias de FastAPI.
- Expiración de sesiones por inactividad.

### Evaluación diagnóstica
- Diagnóstico independiente por estudiante y tema.
- Asignación de 6 ejercicios: 2 por nivel de dificultad.
- Persistencia de preguntas asignadas y resultados.
- Corrección automática y clasificación en niveles `BASICO`, `INTERMEDIO` y `AVANZADO`.
- Restricción de unicidad por estudiante y tema.

### Práctica matemática
- Banco de ejercicios organizado por competencias, temas y dificultades.
- Sesiones de 15 ejercicios de opción múltiple.
- Selección aleatoria de ejercicios activos, excluyendo cuando es posible los últimos 10 intentos.
- Corrección y retroalimentación inmediata.
- Registro de respuestas, tiempo empleado y XP obtenido.

### Gamificación
- XP según dificultad: 10, 15 y 20 puntos.
- Rangos: Aprendiz, Explorador, Estratega y Maestro.
- Ranking ordenado por XP acumulado.
- Seguimiento del progreso individual.

## Arquitectura

```text
frontend/
  React + TypeScript
         |
         | HTTP / JSON
         v
backend/
  FastAPI
    |
    +-- routers/       Endpoints REST
    +-- deps.py        Autenticación y autorización
    +-- security.py    Hash de contraseñas y tokens
    +-- motor.py       Selección de ejercicios
    +-- gamificacion.py
    |
    v
  SQLAlchemy 2
    |
    v
  PostgreSQL
```

El frontend utiliza TanStack Query para gestionar las consultas y mutaciones HTTP. Vite configura un proxy de `/api` hacia FastAPI durante el desarrollo.

## Estructura del repositorio

```text
numifica/
├── backend/
│   ├── app/
│   │   ├── routers/
│   │   │   ├── auth.py
│   │   │   ├── temas.py
│   │   │   ├── diagnostico.py
│   │   │   ├── practica.py
│   │   │   └── ranking.py
│   │   ├── models.py
│   │   ├── schemas.py
│   │   ├── db.py
│   │   ├── deps.py
│   │   ├── security.py
│   │   ├── motor.py
│   │   ├── gamificacion.py
│   │   └── main.py
│   ├── crear_usuarios.py
│   └── pyproject.toml
├── frontend/
│   ├── src/
│   │   ├── pages/
│   │   ├── components/
│   │   ├── api.ts
│   │   └── App.tsx
│   └── package.json
├── db/
│   ├── schema.sql
│   └── seed.sql
├── evidencias/
│   ├── casos/
│   ├── incidencias/
│   ├── metricas/
│   └── rendimiento/
└── README.md
```

## Instalación y ejecución

**Requisitos:** Python 3.12+, uv, Node.js 24 con npm y PostgreSQL con el cliente `psql`. La validación local utilizó PostgreSQL 18.

### 1. Clonar el repositorio

```bash
git clone https://github.com/Jair20024/numifica.git
cd numifica
```

### 2. Base de datos

Crear una base de datos PostgreSQL llamada `numifica_db` y un usuario con permisos sobre ella.

Ejecutar los scripts SQL en orden:

```bash
psql -v ON_ERROR_STOP=1 -U numifica_app -d numifica_db -f db/schema.sql
psql -v ON_ERROR_STOP=1 -U numifica_app -d numifica_db -f db/seed.sql
```

En una base existente con el esquema vigente, ejecuta solo `db/seed.sql`. El script desactiva el banco anterior y agrega los cuatro temas de primer grado sin eliminar ejercicios, alternativas, intentos, diagnósticos ni usuarios. Los temas archivados dejan de aparecer en el listado. Los diagnósticos de los temas nuevos son independientes de los históricos. Ejecutar el script de nuevo no duplica los ejercicios ni sus alternativas.

### 3. Backend

```bash
cd backend
uv sync --locked
```

Crear `backend/.env` localmente y reemplazar `USUARIO` y `CONTRASENA` con los valores de la base de desarrollo. Git excluye ese archivo:

```dotenv
DATABASE_URL=postgresql+psycopg://USUARIO:CONTRASENA@localhost:5432/numifica_db
FRONTEND_ORIGIN=http://localhost:5173
SESSION_MINUTES=30
COOKIE_SECURE=false
```

Para una base de demostración, inicializar las cuentas ficticias. El script solicita una clave local de al menos 12 caracteres y muestra cuántas cuentas creó. Una cuenta de ejemplo es `rayo`. Las cuentas existentes conservan su clave y sus datos.

```bash
uv run --locked python crear_usuarios.py
```

Iniciar el servidor:

```bash
uv run --locked uvicorn app.main:app --reload
```

API: `http://localhost:8000`

Documentación OpenAPI: `http://localhost:8000/docs`

### 4. Frontend

En otra terminal, desde la raíz del repositorio:

```bash
cd frontend
npm ci
npm run dev
```

Aplicación: `http://localhost:5173`

## Validación técnica

Las ejecuciones del **30 de noviembre de 2026 (America/Lima)** usaron bases PostgreSQL independientes y cuentas ficticias. Los reportes registran las versiones efectivamente probadas.

| Validación | Escenario | Resultado |
|---|---|---|
| Pruebas funcionales | Playwright con Microsoft Edge, API y verificaciones SQL | 10/10 aprobadas: OE1 6/6 y OE2 4/4 |
| Carga estable | k6, 30 VU durante 300 s luego de 60 s de subida; 30 s de bajada | p95 **38,577 ms** frente al límite de **2.000 ms** |
| Corrida de carga completa | k6, HTTP directo a la API local durante 390,001 s | 5.621 solicitudes, p95 **40,177 ms**, 0 errores HTTP y 5.621 comprobaciones exitosas |

### Pruebas funcionales

- [Reporte por caso con capturas](evidencias/casos/reporte_pruebas_funcionales.md), [CSV](evidencias/casos/resultados_pruebas_funcionales.csv) y [registro de la incidencia del ranking](evidencias/incidencias/registro.md).
- [Instrucciones de reproducción](evidencias/casos/README.md). Requiere Node.js, Playwright Core, Edge y una base PostgreSQL de prueba con tres cuentas ficticias. El guion verifica el flujo de navegador y usa consultas SQL para los casos que requieren comprobar persistencia.

### Rendimiento con k6

- [Reporte de rendimiento](evidencias/rendimiento/reporte_rendimiento.md), [CSV](evidencias/rendimiento/carga-20261130-051206425-utc/metricas.csv), [JSON original](evidencias/rendimiento/carga-20261130-051206425-utc/resultados.json) y [terminal original](evidencias/rendimiento/carga-20261130-051206425-utc/terminal.txt).
- [Entorno](evidencias/rendimiento/entorno.md) e [instrucciones de reproducción](evidencias/rendimiento/README.md). Requiere k6 2.4.0, una base PostgreSQL independiente y una instancia FastAPI dedicada. El guion reutiliza una sesión por VU y genera un UUID para cada intento.

## API REST

| Método | Endpoint | Descripción |
|---|---|---|
| POST | `/api/auth/login` | Crear sesión |
| GET | `/api/auth/me` | Obtener usuario autenticado |
| POST | `/api/auth/logout` | Cerrar sesión |
| GET | `/api/temas` | Listar temas |
| GET | `/api/temas/{tema_id}/diagnostico/estado` | Consultar diagnóstico |
| GET | `/api/temas/{tema_id}/diagnostico/preguntas` | Obtener preguntas asignadas |
| POST | `/api/temas/{tema_id}/diagnostico/entregar` | Evaluar diagnóstico |
| GET | `/api/temas/{tema_id}/siguiente` | Seleccionar ejercicio |
| POST | `/api/intentos` | Corregir y registrar intento |
| GET | `/api/estudiantes/me/progreso` | Consultar XP y rango |
| GET | `/api/ranking` | Obtener clasificación |

## Persistencia y seguridad

El esquema relacional se define en `db/schema.sql` e incluye las entidades `usuario`, `sesion_auth`, `competencia`, `tema`, `ejercicio`, `opcion_ejercicio`, `intento`, `diagnostico` y `diagnostico_pregunta`.

- **Contraseñas:** hash Argon2id mediante `argon2-cffi`.
- **Sesiones:** token aleatorio almacenado en una cookie `HttpOnly` y `SameSite=Lax`; hash SHA-256 persistido en PostgreSQL.
- **Autorización:** validación de roles con `Depends()` de FastAPI.
- **Integridad:** claves foráneas, restricciones `UNIQUE` y `CHECK`.
- **Idempotencia:** identificador UUID `token_envio` para evitar registros duplicados de intentos y XP.
- **Transacciones:** persistencia de intentos y actualización de XP mediante SQLAlchemy.
- **Validación:** contratos de entrada y salida definidos con Pydantic.
