# Reproducir los casos funcionales

La [ejecución del 30 de noviembre de 2026](reporte_pruebas_funcionales.md) se conserva en esta carpeta. Para repetir los diez casos en Windows, utiliza PostgreSQL con `psql`, Python 3.12 con uv, Node.js 24 con npm, Microsoft Edge y Playwright Core 1.65.1. Ejecuta los comandos desde la raíz del repositorio salvo cuando se indique otro directorio.

## Base independiente y cuentas

Crea un clúster local desechable en el puerto 55487. Usa una base nueva por corrida. Si el puerto está ocupado, detén solo el clúster de pruebas anterior antes de continuar.

```powershell
$pgQaDir = Join-Path $env:TEMP ('numifica-funcional-' + [guid]::NewGuid().ToString('N'))
initdb -D $pgQaDir -U postgres --auth=trust --encoding=UTF8 --locale=C
pg_ctl -D $pgQaDir -l (Join-Path $pgQaDir 'server.log') -o '-p 55487 -h 127.0.0.1' -w start
$env:PGCLIENTENCODING = 'UTF8'
psql -X -h 127.0.0.1 -p 55487 -U postgres -d postgres -v ON_ERROR_STOP=1 -c 'CREATE DATABASE numifica_funcional'
psql -X -h 127.0.0.1 -p 55487 -U postgres -d numifica_funcional -v ON_ERROR_STOP=1 -f db/schema.sql -f db/seed.sql
$env:DATABASE_URL = 'postgresql+psycopg://postgres@127.0.0.1:55487/numifica_funcional'
$env:NUMIFICA_QA_PASSWORD = Read-Host 'Clave ficticia de la corrida funcional'
cd backend
$env:PYTHONPATH = (Get-Location).Path
uv sync --locked
uv run --locked python ../evidencias/casos/preparar_cuentas.py
uv run --locked uvicorn app.main:app --host 127.0.0.1 --port 8000
```

La preparación crea `robot-qa`, `cometa-qa` y `planeta-qa` con 0, 120 y 720 XP. Mantén FastAPI activo. En una segunda terminal, desde la raíz del repositorio, levanta Vite:

```powershell
cd frontend
npm ci
npm run dev -- --strictPort
```

## Navegador y ejecución

En una tercera terminal, desde la raíz del repositorio, copia el guion a una carpeta temporal nueva para preservar los PNG y los JSON originales. Ejecuta desde un commit con el directorio de trabajo limpio, para que la etiqueta de versión identifique el código probado.

```powershell
$qaRunDir = Join-Path $env:TEMP ('numifica-qa-run-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $qaRunDir | Out-Null
npm install --prefix $qaRunDir --no-package-lock playwright-core@1.65.1
Copy-Item -LiteralPath 'evidencias/casos/ejecutar.cjs' -Destination $qaRunDir
$env:NUMIFICA_PLAYWRIGHT = Join-Path $qaRunDir 'node_modules/playwright-core'
$env:NUMIFICA_QA_USER = 'robot-qa'
$env:NUMIFICA_QA_PASSWORD = Read-Host 'La misma clave ficticia usada al preparar las cuentas'
$env:NUMIFICA_QA_VERSION = git rev-parse HEAD
node (Join-Path $qaRunDir 'ejecutar.cjs')
```

Define `NUMIFICA_EDGE` con la ruta al ejecutable si la instalación de Edge difiere de la ruta predeterminada en el guion. El resultado se escribe en el directorio temporal mostrado por `$qaRunDir`. El guion devuelve código distinto de cero si un caso falla. La selección de ejercicios es aleatoria, por lo que los enunciados y XP de una repetición pueden variar. Al terminar, detén Vite y FastAPI con Ctrl+C y el clúster temporal con `pg_ctl -D $pgQaDir -w stop` desde la primera terminal.
